import 'package:equatable/equatable.dart';

class TransactionEntity extends Equatable {
  final String id;
  final int amount;
  final String currency;
  final String status;
  final int created; // Unix timestamp
  final String cardBrand;
  final String cardLast4;
  final String description;

  const TransactionEntity({
    required this.id,
    required this.amount,
    required this.currency,
    required this.status,
    required this.created,
    required this.cardBrand,
    required this.cardLast4,
    required this.description,
  });

  double get amountDouble => amount / 100.0;

  DateTime get createdDateTime => DateTime.fromMillisecondsSinceEpoch(created * 1000);

  @override
  List<Object?> get props => [
        id,
        amount,
        currency,
        status,
        created,
        cardBrand,
        cardLast4,
        description,
      ];
}
