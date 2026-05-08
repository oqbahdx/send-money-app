import 'package:equatable/equatable.dart';

class SendMoneyReceiptEntity extends Equatable {
  const SendMoneyReceiptEntity({
    required this.transactionId,
    required this.message,
    this.newBalance,
  });

  final String transactionId;
  final String message;
  final double? newBalance;

  @override
  List<Object?> get props => [transactionId, message, newBalance];
}
