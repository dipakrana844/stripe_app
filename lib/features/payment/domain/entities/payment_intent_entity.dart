import 'package:equatable/equatable.dart';

class PaymentIntentEntity extends Equatable {
  final String id;
  final String clientSecret;
  final String status;

  const PaymentIntentEntity({
    required this.id,
    required this.clientSecret,
    required this.status,
  });

  @override
  List<Object?> get props => [id, clientSecret, status];
}
