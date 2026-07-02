import '../repositories/payment_repository.dart';

class GetPaymentHistoryUseCase {
  final PaymentRepository _repository;

  GetPaymentHistoryUseCase(this._repository);

  Future<PaymentHistoryResult> call({
    required int limit,
    String? startingAfter,
  }) async {
    return await _repository.getPaymentHistory(
      limit: limit,
      startingAfter: startingAfter,
    );
  }
}
