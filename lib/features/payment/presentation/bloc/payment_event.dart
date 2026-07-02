import 'package:equatable/equatable.dart';

abstract class PaymentEvent extends Equatable {
  const PaymentEvent();

  @override
  List<Object?> get props => [];
}

class ExecuteStripePaymentEvent extends PaymentEvent {
  final double amount;
  final String currency;

  const ExecuteStripePaymentEvent({
    required this.amount,
    required this.currency,
  });

  @override
  List<Object?> get props => [amount, currency];
}

class ResetPaymentStatusEvent extends PaymentEvent {
  const ResetPaymentStatusEvent();
}
