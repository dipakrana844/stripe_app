import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/usecases/get_payment_history_usecase.dart';
import 'payment_history_event.dart';
import 'payment_history_state.dart';

class PaymentHistoryBloc extends Bloc<PaymentHistoryEvent, PaymentHistoryState> {
  final GetPaymentHistoryUseCase _getPaymentHistoryUseCase;
  static const int _pageSize = 10;

  PaymentHistoryBloc({
    required GetPaymentHistoryUseCase getPaymentHistoryUseCase,
  })  : _getPaymentHistoryUseCase = getPaymentHistoryUseCase,
        super(PaymentHistoryState.initial()) {
    on<FetchPaymentHistoryEvent>(_onFetchPaymentHistory);
  }

  Future<void> _onFetchPaymentHistory(
    FetchPaymentHistoryEvent event,
    Emitter<PaymentHistoryState> emit,
  ) async {
    // 1. Prevent overlapping requests or fetching when there is no more data
    if (!event.isRefresh && (state.status == PaymentHistoryStatus.loading || !state.hasMore)) {
      return;
    }

    // 2. Set loading state
    if (event.isRefresh) {
      emit(state.copyWith(
        status: PaymentHistoryStatus.loading,
        transactions: [],
        hasMore: true,
        lastId: null,
      ));
    } else {
      emit(state.copyWith(status: PaymentHistoryStatus.loading));
    }

    try {
      // 3. Fetch from use case
      final result = await _getPaymentHistoryUseCase(
        limit: _pageSize,
        startingAfter: event.isRefresh ? null : state.lastId,
      );

      final updatedTransactions = event.isRefresh
          ? result.transactions
          : [...state.transactions, ...result.transactions];

      final String? nextLastId = result.transactions.isNotEmpty
          ? result.transactions.last.id
          : state.lastId;

      emit(state.copyWith(
        status: PaymentHistoryStatus.success,
        transactions: updatedTransactions,
        hasMore: result.hasMore,
        lastId: nextLastId,
      ));
    } on Failure catch (e) {
      emit(state.copyWith(
        status: PaymentHistoryStatus.failure,
        errorMessage: e.message,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: PaymentHistoryStatus.failure,
        errorMessage: 'An unexpected error occurred loading payment history.',
      ));
    }
  }
}
