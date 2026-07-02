import 'package:equatable/equatable.dart';
import '../../domain/entities/transaction.dart';

enum PaymentHistoryStatus {
  initial,
  loading,
  success,
  failure,
}

class PaymentHistoryState extends Equatable {
  final PaymentHistoryStatus status;
  final List<TransactionEntity> transactions;
  final bool hasMore;
  final String? lastId;
  final String? errorMessage;

  const PaymentHistoryState({
    required this.status,
    required this.transactions,
    required this.hasMore,
    this.lastId,
    this.errorMessage,
  });

  factory PaymentHistoryState.initial() {
    return const PaymentHistoryState(
      status: PaymentHistoryStatus.initial,
      transactions: [],
      hasMore: true,
      lastId: null,
      errorMessage: null,
    );
  }

  PaymentHistoryState copyWith({
    PaymentHistoryStatus? status,
    List<TransactionEntity>? transactions,
    bool? hasMore,
    String? lastId,
    String? errorMessage,
  }) {
    return PaymentHistoryState(
      status: status ?? this.status,
      transactions: transactions ?? this.transactions,
      hasMore: hasMore ?? this.hasMore,
      lastId: lastId ?? this.lastId,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, transactions, hasMore, lastId, errorMessage];
}
