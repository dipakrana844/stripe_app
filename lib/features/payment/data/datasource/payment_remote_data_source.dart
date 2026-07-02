import 'dart:math';
import 'package:dio/dio.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/api_client.dart';
import '../models/payment_intent_model.dart';
import '../models/transaction_model.dart';

class PaymentHistoryResponseModel {
  final List<TransactionModel> transactions;
  final bool hasMore;

  PaymentHistoryResponseModel({
    required this.transactions,
    required this.hasMore,
  });
}

abstract class PaymentRemoteDataSource {
  /// Calls the backend server to create a Stripe PaymentIntent.
  Future<PaymentIntentModel> createPaymentIntent({
    required int amountInCents,
    required String currency,
  });

  /// Fetches paginated transaction history from the backend.
  Future<PaymentHistoryResponseModel> getPaymentHistory({
    required int limit,
    String? startingAfter,
  });
}

class PaymentRemoteDataSourceImpl implements PaymentRemoteDataSource {
  final ApiClient _apiClient;

  PaymentRemoteDataSourceImpl(this._apiClient);

  // Cryptographically secure idempotency key generation
  String _generateIdempotencyKey() {
    final random = Random.secure();
    final values = List<int>.generate(16, (i) => random.nextInt(256));
    return values.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  @override
  Future<PaymentIntentModel> createPaymentIntent({
    required int amountInCents,
    required String currency,
  }) async {
    try {
      final idempotencyKey = _generateIdempotencyKey();

      final response = await _apiClient.post(
        AppConstants.createPaymentIntentEndpoint,
        data: {
          'amount': amountInCents,
          'currency': currency.toLowerCase(),
        },
        options: Options(
          headers: {
            'Idempotency-Key': idempotencyKey,
          },
        ),
      );

      if (response.statusCode == 200 && response.data != null) {
        return PaymentIntentModel.fromJson(response.data as Map<String, dynamic>);
      } else {
        throw Exception(response.data?['error'] ?? 'Failed to create PaymentIntent');
      }
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<PaymentHistoryResponseModel> getPaymentHistory({
    required int limit,
    String? startingAfter,
  }) async {
    try {
      final Map<String, dynamic> queryParameters = {
        'limit': limit,
      };

      if (startingAfter != null && startingAfter.isNotEmpty) {
        queryParameters['starting_after'] = startingAfter;
      }

      final response = await _apiClient.get(
        AppConstants.paymentHistoryEndpoint,
        queryParameters: queryParameters,
      );

      if (response.statusCode == 200 && response.data != null) {
        final dataMap = response.data as Map<String, dynamic>;
        final rawList = dataMap['data'] as List<dynamic>;
        final hasMore = dataMap['hasMore'] as bool? ?? false;

        final transactions = rawList
            .map((item) => TransactionModel.fromJson(item as Map<String, dynamic>))
            .toList();

        return PaymentHistoryResponseModel(
          transactions: transactions,
          hasMore: hasMore,
        );
      } else {
        throw Exception(response.data?['error'] ?? 'Failed to fetch payment history');
      }
    } catch (e) {
      rethrow;
    }
  }
}
