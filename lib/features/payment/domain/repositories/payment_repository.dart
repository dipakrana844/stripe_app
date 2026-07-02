import '../../domain/entities/payment_intent_entity.dart';
import '../../domain/entities/payment_response_entity.dart';
import '../../domain/entities/transaction.dart';

class PaymentHistoryResult {
  final List<TransactionEntity> transactions;
  final bool hasMore;

  const PaymentHistoryResult({
    required this.transactions,
    required this.hasMore,
  });
}

abstract class PaymentRepository {
  /// Calls remote backend to generate PaymentIntent client secret.
  Future<PaymentIntentEntity> createPaymentIntent({
    required int amountInCents,
    required String currency,
  });

  /// Initializes and presents Stripe Payment Sheet.
  Future<PaymentResponseEntity> processStripePayment({
    required String clientSecret,
  });

  /// Retrieves a paginated list of transaction history from server.
  Future<PaymentHistoryResult> getPaymentHistory({
    required int limit,
    String? startingAfter,
  });
}
