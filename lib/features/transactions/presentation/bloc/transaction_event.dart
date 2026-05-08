import 'package:equatable/equatable.dart';

abstract class TransactionEvent extends Equatable {
  const TransactionEvent();

  @override
  List<Object?> get props => [];
}

class TransactionHistoryRequested extends TransactionEvent {
  const TransactionHistoryRequested({this.refresh = false});

  final bool refresh;

  @override
  List<Object?> get props => [refresh];
}

class TransactionHistoryLoadMoreRequested extends TransactionEvent {
  const TransactionHistoryLoadMoreRequested();
}

class SendMoneyRequested extends TransactionEvent {
  const SendMoneyRequested({
    required this.recipient,
    required this.amount,
    this.note,
  });

  final String recipient;
  final double amount;
  final String? note;

  @override
  List<Object?> get props => [recipient, amount, note];
}

class SendMoneyStatusReset extends TransactionEvent {
  const SendMoneyStatusReset();
}
