import 'package:equatable/equatable.dart';

import '../../domain/entities/transaction_entity.dart';

enum HistoryStatus { initial, loading, success, failure, loadingMore }

enum SendMoneyStatus { idle, loading, success, failure }

class TransactionState extends Equatable {
  const TransactionState({
    this.historyStatus = HistoryStatus.initial,
    this.sendMoneyStatus = SendMoneyStatus.idle,
    this.transactions = const <TransactionEntity>[],
    this.page = 1,
    this.pageSize = 20,
    this.hasMore = true,
    this.errorMessage,
    this.sendMoneyMessage,
  });

  final HistoryStatus historyStatus;
  final SendMoneyStatus sendMoneyStatus;
  final List<TransactionEntity> transactions;
  final int page;
  final int pageSize;
  final bool hasMore;
  final String? errorMessage;
  final String? sendMoneyMessage;

  TransactionState copyWith({
    HistoryStatus? historyStatus,
    SendMoneyStatus? sendMoneyStatus,
    List<TransactionEntity>? transactions,
    int? page,
    int? pageSize,
    bool? hasMore,
    String? errorMessage,
    String? sendMoneyMessage,
    bool clearError = false,
    bool clearSendMessage = false,
  }) {
    return TransactionState(
      historyStatus: historyStatus ?? this.historyStatus,
      sendMoneyStatus: sendMoneyStatus ?? this.sendMoneyStatus,
      transactions: transactions ?? this.transactions,
      page: page ?? this.page,
      pageSize: pageSize ?? this.pageSize,
      hasMore: hasMore ?? this.hasMore,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      sendMoneyMessage: clearSendMessage
          ? null
          : (sendMoneyMessage ?? this.sendMoneyMessage),
    );
  }

  @override
  List<Object?> get props => [
    historyStatus,
    sendMoneyStatus,
    transactions,
    page,
    pageSize,
    hasMore,
    errorMessage,
    sendMoneyMessage,
  ];
}
