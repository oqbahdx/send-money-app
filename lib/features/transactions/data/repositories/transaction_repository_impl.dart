import '../../../../core/error/error_mapper.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/send_money_receipt_entity.dart';
import '../../domain/entities/transaction_page_entity.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../datasources/transaction_remote_data_source.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  TransactionRepositoryImpl(this._remoteDataSource);

  final TransactionRemoteDataSource _remoteDataSource;

  @override
  Future<Result<SendMoneyReceiptEntity>> sendMoney({
    required String recipient,
    required double amount,
    String? note,
  }) async {
    try {
      final response = await _remoteDataSource.sendMoney(
        recipient: recipient,
        amount: amount,
        note: note,
      );
      return Result.success(response);
    } catch (e) {
      return Result.error(ErrorMapper.mapExceptionToFailure(e));
    }
  }

  @override
  Future<Result<TransactionPageEntity>> getHistory({
    required int page,
    required int pageSize,
  }) async {
    try {
      final response = await _remoteDataSource.getHistory(
        page: page,
        pageSize: pageSize,
      );
      return Result.success(response);
    } catch (e) {
      return Result.error(ErrorMapper.mapExceptionToFailure(e));
    }
  }
}
