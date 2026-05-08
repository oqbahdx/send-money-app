import 'package:equatable/equatable.dart';

import '../../domain/entities/wallet_balance_entity.dart';

enum WalletStatus { initial, loading, success, failure }

class WalletState extends Equatable {
  const WalletState({
    this.status = WalletStatus.initial,
    this.balance,
    this.errorMessage,
  });

  final WalletStatus status;
  final WalletBalanceEntity? balance;
  final String? errorMessage;

  WalletState copyWith({
    WalletStatus? status,
    WalletBalanceEntity? balance,
    String? errorMessage,
    bool clearError = false,
  }) {
    return WalletState(
      status: status ?? this.status,
      balance: balance ?? this.balance,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, balance, errorMessage];
}
