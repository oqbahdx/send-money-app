import 'package:equatable/equatable.dart';

import 'transaction_entity.dart';

class TransactionPageEntity extends Equatable {
  const TransactionPageEntity({
    required this.transactions,
    required this.page,
    required this.pageSize,
    required this.hasMore,
  });

  final List<TransactionEntity> transactions;
  final int page;
  final int pageSize;
  final bool hasMore;

  @override
  List<Object?> get props => [transactions, page, pageSize, hasMore];
}
