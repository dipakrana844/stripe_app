import 'package:equatable/equatable.dart';

enum PaymentStatus {
  initial,
  loading,
  success,
  failed,
  cancelled,
}

class PaymentResponseEntity extends Equatable {
  final PaymentStatus status;
  final String message;
  final String? paymentIntentId;

  const PaymentResponseEntity({
    required this.status,
    required this.message,
    this.paymentIntentId,
  });

  @override
  List<Object?> get props => [status, message, paymentIntentId];
}
