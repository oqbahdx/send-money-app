import 'package:equatable/equatable.dart';

class TransactionEntity extends Equatable {
  const TransactionEntity({
    required this.id,
    required this.type,
    required this.counterparty,
    required this.amount,
    required this.currency,
    required this.status,
    required this.createdAt,
    this.note,
  });

  final String id;
  final String type;
  final String counterparty;
  final double amount;
  final String currency;
  final String status;
  final DateTime createdAt;
  final String? note;

  @override
  List<Object?> get props => [
    id,
    type,
    counterparty,
    amount,
    currency,
    status,
    createdAt,
    note,
  ];
}
