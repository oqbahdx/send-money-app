import 'package:equatable/equatable.dart';

class WalletBalanceEntity extends Equatable {
  const WalletBalanceEntity({
    required this.balance,
    required this.currency,
    required this.updatedAt,
  });

  final double balance;
  final String currency;
  final DateTime updatedAt;

  @override
  List<Object?> get props => [balance, currency, updatedAt];
}
