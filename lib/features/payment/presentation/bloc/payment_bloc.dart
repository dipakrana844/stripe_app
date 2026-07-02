import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/usecases/create_payment_intent_usecase.dart';
import '../../domain/usecases/process_stripe_payment_usecase.dart';
import 'payment_event.dart';
import 'payment_state.dart';

class PaymentBloc extends Bloc<PaymentEvent, PaymentState> {
  final CreatePaymentIntentUseCase _createPaymentIntentUseCase;
  final ProcessStripePaymentUseCase _processStripePaymentUseCase;

  PaymentBloc({
    required CreatePaymentIntentUseCase createPaymentIntentUseCase,
    required ProcessStripePaymentUseCase processStripePaymentUseCase,
  })  : _createPaymentIntentUseCase = createPaymentIntentUseCase,
        _processStripePaymentUseCase = processStripePaymentUseCase,
        super(PaymentState.initial()) {
    on<ExecuteStripePaymentEvent>(_onExecuteStripePayment);
    on<ResetPaymentStatusEvent>(_onResetPaymentStatus);
  }

  Future<void> _onExecuteStripePayment(
    ExecuteStripePaymentEvent event,
    Emitter<PaymentState> emit,
  ) async {
    // 1. Validate inputs locally
    if (event.amount <= 0) {
      emit(state.copyWith(
        status: PaymentStateStatus.failure,
        message: 'Invalid amount. Amount must be greater than zero.',
      ));
      return;
    }

    emit(state.copyWith(status: PaymentStateStatus.loadingIntent));

    try {
      // Stripe requires amount in the smallest currency unit (e.g. cents).
      // Convert dollars to cents (Multiply by 100)
      final int amountInCents = (event.amount * 100).round();

      // 2. Request client secret from Backend
      final paymentIntent = await _createPaymentIntentUseCase(
        amountInCents: amountInCents,
        currency: event.currency.toLowerCase(),
      );

      emit(state.copyWith(
        status: PaymentStateStatus.loadingSheet,
        clientSecret: paymentIntent.clientSecret,
        paymentIntentId: paymentIntent.id,
      ));

      // 3. Launch & Complete Stripe Payment Sheet
      final response = await _processStripePaymentUseCase(
        clientSecret: paymentIntent.clientSecret,
      );

      emit(state.copyWith(
        status: PaymentStateStatus.success,
        message: response.message,
        paymentIntentId: paymentIntent.id,
      ));
    } on PaymentCancelledFailure catch (e) {
      emit(state.copyWith(
        status: PaymentStateStatus.cancelled,
        message: e.message,
      ));
    } on Failure catch (e) {
      emit(state.copyWith(
        status: PaymentStateStatus.failure,
        message: e.message,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: PaymentStateStatus.failure,
        message: 'An unexpected error occurred. Please try again.',
      ));
    }
  }

  void _onResetPaymentStatus(
    ResetPaymentStatusEvent event,
    Emitter<PaymentState> emit,
  ) {
    emit(PaymentState.initial());
  }
}
