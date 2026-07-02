import '../../domain/entities/transaction.dart';

class TransactionModel extends TransactionEntity {
  const TransactionModel({
    required super.id,
    required super.amount,
    required super.currency,
    required super.status,
    required super.created,
    required super.cardBrand,
    required super.cardLast4,
    required super.description,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'] as String,
      amount: json['amount'] as int,
      currency: json['currency'] as String,
      status: json['status'] as String,
      created: json['created'] as int,
      cardBrand: json['cardBrand'] as String? ?? 'unknown',
      cardLast4: json['cardLast4'] as String? ?? 'xxxx',
      description: json['description'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount,
      'currency': currency,
      'status': status,
      'created': created,
      'cardBrand': cardBrand,
      'cardLast4': cardLast4,
      'description': description,
    };
  }
}
