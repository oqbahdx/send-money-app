import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/transaction_entity.dart';
import '../../domain/usecases/get_transaction_history_usecase.dart';
import '../../domain/usecases/send_money_usecase.dart';
import 'transaction_event.dart';
import 'transaction_state.dart';

class TransactionBloc extends Bloc<TransactionEvent, TransactionState> {
  TransactionBloc({
    required GetTransactionHistoryUseCase getTransactionHistoryUseCase,
    required SendMoneyUseCase sendMoneyUseCase,
  }) : _getTransactionHistoryUseCase = getTransactionHistoryUseCase,
       _sendMoneyUseCase = sendMoneyUseCase,
       super(const TransactionState()) {
    on<TransactionHistoryRequested>(_onTransactionHistoryRequested);
    on<TransactionHistoryLoadMoreRequested>(
      _onTransactionHistoryLoadMoreRequested,
    );
    on<SendMoneyRequested>(_onSendMoneyRequested);
    on<SendMoneyStatusReset>(_onSendMoneyStatusReset);
  }

  final GetTransactionHistoryUseCase _getTransactionHistoryUseCase;
  final SendMoneyUseCase _sendMoneyUseCase;

  Future<void> _onTransactionHistoryRequested(
    TransactionHistoryRequested event,
    Emitter<TransactionState> emit,
  ) async {
    final shouldKeepData = event.refresh && state.transactions.isNotEmpty;

    emit(
      state.copyWith(
        historyStatus: HistoryStatus.loading,
        page: 1,
        hasMore: true,
        transactions: shouldKeepData
            ? state.transactions
            : <TransactionEntity>[],
        clearError: true,
      ),
    );

    final result = await _getTransactionHistoryUseCase(
      TransactionHistoryParams(page: 1, pageSize: state.pageSize),
    );

    if (result.isSuccess && result.data != null) {
      emit(
        state.copyWith(
          historyStatus: HistoryStatus.success,
          transactions: result.data!.transactions,
          page: result.data!.page,
          pageSize: result.data!.pageSize,
          hasMore: result.data!.hasMore,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        historyStatus: HistoryStatus.failure,
        errorMessage: result.failure?.message ?? 'Failed to load transactions',
      ),
    );
  }

  Future<void> _onTransactionHistoryLoadMoreRequested(
    TransactionHistoryLoadMoreRequested event,
    Emitter<TransactionState> emit,
  ) async {
    if (!state.hasMore || state.historyStatus == HistoryStatus.loadingMore) {
      return;
    }

    emit(
      state.copyWith(
        historyStatus: HistoryStatus.loadingMore,
        clearError: true,
      ),
    );

    final nextPage = state.page + 1;
    final result = await _getTransactionHistoryUseCase(
      TransactionHistoryParams(page: nextPage, pageSize: state.pageSize),
    );

    if (result.isSuccess && result.data != null) {
      emit(
        state.copyWith(
          historyStatus: HistoryStatus.success,
          transactions: <TransactionEntity>[
            ...state.transactions,
            ...result.data!.transactions,
          ],
          page: result.data!.page,
          hasMore: result.data!.hasMore,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        historyStatus: HistoryStatus.failure,
        errorMessage: result.failure?.message ?? 'Failed to load more',
      ),
    );
  }

  Future<void> _onSendMoneyRequested(
    SendMoneyRequested event,
    Emitter<TransactionState> emit,
  ) async {
    emit(
      state.copyWith(
        sendMoneyStatus: SendMoneyStatus.loading,
        clearError: true,
        clearSendMessage: true,
      ),
    );

    final result = await _sendMoneyUseCase(
      SendMoneyParams(
        recipient: event.recipient,
        amount: event.amount,
        note: event.note,
      ),
    );

    if (result.isSuccess) {
      emit(
        state.copyWith(
          sendMoneyStatus: SendMoneyStatus.success,
          sendMoneyMessage: result.data?.message ?? 'Money sent successfully',
        ),
      );
      add(const TransactionHistoryRequested(refresh: true));
      return;
    }

    emit(
      state.copyWith(
        sendMoneyStatus: SendMoneyStatus.failure,
        errorMessage: result.failure?.message ?? 'Transfer failed',
      ),
    );
  }

  void _onSendMoneyStatusReset(
    SendMoneyStatusReset event,
    Emitter<TransactionState> emit,
  ) {
    emit(
      state.copyWith(
        sendMoneyStatus: SendMoneyStatus.idle,
        clearSendMessage: true,
        clearError: true,
      ),
    );
  }
}
