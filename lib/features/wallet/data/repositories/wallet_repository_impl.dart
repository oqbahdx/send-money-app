import '../../../../core/error/error_mapper.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/wallet_balance_entity.dart';
import '../../domain/repositories/wallet_repository.dart';
import '../datasources/wallet_local_data_source.dart';
import '../datasources/wallet_remote_data_source.dart';

class WalletRepositoryImpl implements WalletRepository {
  WalletRepositoryImpl({
    required WalletRemoteDataSource remoteDataSource,
    required WalletLocalDataSource localDataSource,
  }) : _remoteDataSource = remoteDataSource,
       _localDataSource = localDataSource;

  final WalletRemoteDataSource _remoteDataSource;
  final WalletLocalDataSource _localDataSource;

  @override
  Future<Result<WalletBalanceEntity>> getBalance({
    bool forceRefresh = false,
  }) async {
    try {
      if (!forceRefresh) {
        final cached = await _localDataSource.getCachedBalance();
        if (cached != null) {
          return Result.success(cached);
        }
      }

      final remote = await _remoteDataSource.getBalance();
      await _localDataSource.cacheBalance(remote);
      return Result.success(remote);
    } catch (e) {
      final cached = await _localDataSource.getCachedBalance();
      if (cached != null) {
        return Result.success(cached);
      }

      return Result.error(ErrorMapper.mapExceptionToFailure(e));
    }
  }
}
