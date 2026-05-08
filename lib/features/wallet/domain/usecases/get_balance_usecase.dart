import '../../../../core/error/result.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/wallet_balance_entity.dart';
import '../repositories/wallet_repository.dart';

class GetBalanceUseCase implements UseCase<WalletBalanceEntity, BalanceParams> {
  GetBalanceUseCase(this._repository);

  final WalletRepository _repository;

  @override
  Future<Result<WalletBalanceEntity>> call(BalanceParams params) {
    return _repository.getBalance(forceRefresh: params.forceRefresh);
  }
}

class BalanceParams {
  const BalanceParams({this.forceRefresh = false});

  final bool forceRefresh;
}
