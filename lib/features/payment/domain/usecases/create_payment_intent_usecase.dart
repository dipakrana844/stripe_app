import '../../domain/repositories/payment_repository.dart';
import '../../domain/entities/payment_intent_entity.dart';

class CreatePaymentIntentUseCase {
  final PaymentRepository _repository;

  CreatePaymentIntentUseCase(this._repository);

  Future<PaymentIntentEntity> call({
    required int amountInCents,
    required String currency,
  }) async {
    return await _repository.createPaymentIntent(
      amountInCents: amountInCents,
      currency: currency,
    );
  }
}
