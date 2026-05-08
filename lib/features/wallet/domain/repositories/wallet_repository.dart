import '../../../../core/error/result.dart';
import '../entities/wallet_balance_entity.dart';

abstract class WalletRepository {
  Future<Result<WalletBalanceEntity>> getBalance({bool forceRefresh = false});
}
