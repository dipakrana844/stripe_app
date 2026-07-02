import 'package:equatable/equatable.dart';

abstract class PaymentHistoryEvent extends Equatable {
  const PaymentHistoryEvent();

  @override
  List<Object?> get props => [];
}

class FetchPaymentHistoryEvent extends PaymentHistoryEvent {
  final bool isRefresh;

  const FetchPaymentHistoryEvent({this.isRefresh = false});

  @override
  List<Object?> get props => [isRefresh];
}
