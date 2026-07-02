import 'package:equatable/equatable.dart';

enum PaymentStateStatus {
  initial,
  loadingIntent,
  loadingSheet,
  success,
  cancelled,
  failure,
}

class PaymentState extends Equatable {
  final PaymentStateStatus status;
  final String? message;
  final String? clientSecret;
  final String? paymentIntentId;

  const PaymentState({
    required this.status,
    this.message,
    this.clientSecret,
    this.paymentIntentId,
  });

  factory PaymentState.initial() {
    return const PaymentState(status: PaymentStateStatus.initial);
  }

  PaymentState copyWith({
    PaymentStateStatus? status,
    String? message,
    String? clientSecret,
    String? paymentIntentId,
  }) {
    return PaymentState(
      status: status ?? this.status,
      message: message ?? this.message,
      clientSecret: clientSecret ?? this.clientSecret,
      paymentIntentId: paymentIntentId ?? this.paymentIntentId,
    );
  }

  @override
  List<Object?> get props => [status, message, clientSecret, paymentIntentId];
}
