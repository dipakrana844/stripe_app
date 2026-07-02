import '../../domain/repositories/payment_repository.dart';
import '../../domain/entities/payment_response_entity.dart';

class ProcessStripePaymentUseCase {
  final PaymentRepository _repository;

  ProcessStripePaymentUseCase(this._repository);

  Future<PaymentResponseEntity> call({
    required String clientSecret,
  }) async {
    return await _repository.processStripePayment(
      clientSecret: clientSecret,
    );
  }
}
