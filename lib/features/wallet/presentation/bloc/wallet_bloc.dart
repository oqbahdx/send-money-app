import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/get_balance_usecase.dart';
import 'wallet_event.dart';
import 'wallet_state.dart';

class WalletBloc extends Bloc<WalletEvent, WalletState> {
  WalletBloc(this._getBalanceUseCase) : super(const WalletState()) {
    on<WalletRequested>(_onWalletRequested);
  }

  final GetBalanceUseCase _getBalanceUseCase;

  Future<void> _onWalletRequested(
    WalletRequested event,
    Emitter<WalletState> emit,
  ) async {
    emit(state.copyWith(status: WalletStatus.loading, clearError: true));

    final result = await _getBalanceUseCase(
      BalanceParams(forceRefresh: event.forceRefresh),
    );

    if (result.isSuccess) {
      emit(state.copyWith(status: WalletStatus.success, balance: result.data));
      return;
    }

    emit(
      state.copyWith(
        status: WalletStatus.failure,
        errorMessage: result.failure?.message ?? 'Failed to load balance',
      ),
    );
  }
}
