import 'dart:developer' as developer;
import 'package:flutter_stripe/flutter_stripe.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/services/stripe_service.dart';
import '../../domain/entities/payment_intent_entity.dart';
import '../../domain/entities/payment_response_entity.dart';
import '../../domain/repositories/payment_repository.dart';
import '../datasource/payment_remote_data_source.dart';

class PaymentRepositoryImpl implements PaymentRepository {
  final PaymentRemoteDataSource _remoteDataSource;
  final StripeService _stripeService;

  PaymentRepositoryImpl(this._remoteDataSource, this._stripeService);

  @override
  Future<PaymentIntentEntity> createPaymentIntent({
    required int amountInCents,
    required String currency,
  }) async {
    try {
      // Validate inputs
      if (amountInCents <= 0) {
        throw const ValidationFailure('Amount must be greater than zero.');
      }
      
      // Request PaymentIntent from remote source
      return await _remoteDataSource.createPaymentIntent(
        amountInCents: amountInCents,
        currency: currency,
      );
    } catch (e) {
      developer.log('[PaymentRepository] Error creating payment intent: $e', error: e);
      if (e is Failure) rethrow;
      throw ServerFailure('Failed to connect to payment server: ${e.toString()}');
    }
  }

  @override
  Future<PaymentResponseEntity> processStripePayment({
    required String clientSecret,
  }) async {
    try {
      if (clientSecret.isEmpty) {
        throw const ValidationFailure('Stripe Client Secret is invalid/empty.');
      }

      // 1. Initialize Payment Sheet
      await _stripeService.initPaymentSheet(
        clientSecret: clientSecret,
        merchantDisplayName: 'Premium Store Inc.',
      );

      // 2. Present Payment Sheet
      await _stripeService.presentPaymentSheet();

      // If we reach here, payment was successful
      return const PaymentResponseEntity(
        status: PaymentStatus.success,
        message: 'Payment completed successfully!',
      );
    } on StripeException catch (e) {
      developer.log('[Stripe SDK Error]: ${e.error.localizedMessage}', error: e);
      
      // Check if user cancelled
      if (e.error.code == FailureCode.Canceled) {
        throw const PaymentCancelledFailure();
      }

      // Map other exceptions from Stripe
      throw StripeFailure(
        e.error.localizedMessage ?? 'An error occurred during Stripe authentication.',
        code: e.error.code.toString(),
      );
    } catch (e) {
      developer.log('[PaymentRepository] General checkout error: $e', error: e);
      if (e is Failure) rethrow;
      throw StripeFailure('Checkout failed: ${e.toString()}');
    }
  }

  @override
  Future<PaymentHistoryResult> getPaymentHistory({
    required int limit,
    String? startingAfter,
  }) async {
    try {
      if (limit <= 0) {
        throw const ValidationFailure('Limit must be a positive integer.');
      }

      final response = await _remoteDataSource.getPaymentHistory(
        limit: limit,
        startingAfter: startingAfter,
      );

      return PaymentHistoryResult(
        transactions: response.transactions,
        hasMore: response.hasMore,
      );
    } catch (e) {
      developer.log('[PaymentRepository] Error fetching payment history: $e', error: e);
      if (e is Failure) rethrow;
      throw ServerFailure('Failed to load transaction history from server: ${e.toString()}');
    }
  }
}
