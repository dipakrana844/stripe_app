import 'package:equatable/equatable.dart';

/// Base class for all custom application errors and exceptions.
abstract class Failure extends Equatable {
  final String message;
  final String? code;

  const Failure(this.message, {this.code});

  @override
  List<Object?> get props => [message, code];
}

/// Represent network connection issues or generic server failures.
class ServerFailure extends Failure {
  const ServerFailure(super.message, {super.code});
}

/// Represent any issues or validation errors coming from Stripe's platform or PaymentSheet.
class StripeFailure extends Failure {
  const StripeFailure(super.message, {super.code});
}

/// Represent invalid client-side validation errors (e.g. invalid amount format, unsupported currency).
class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

/// Represent action cancelled by the user (specifically PaymentSheet cancellation).
class PaymentCancelledFailure extends Failure {
  const PaymentCancelledFailure([super.message = 'Payment was cancelled by the user.']);
}
