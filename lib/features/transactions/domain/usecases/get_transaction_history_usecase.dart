import '../../../../core/error/result.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/transaction_page_entity.dart';
import '../repositories/transaction_repository.dart';

class GetTransactionHistoryUseCase
    implements UseCase<TransactionPageEntity, TransactionHistoryParams> {
  GetTransactionHistoryUseCase(this._repository);

  final TransactionRepository _repository;

  @override
  Future<Result<TransactionPageEntity>> call(TransactionHistoryParams params) {
    return _repository.getHistory(page: params.page, pageSize: params.pageSize);
  }
}

class TransactionHistoryParams {
  const TransactionHistoryParams({required this.page, required this.pageSize});

  final int page;
  final int pageSize;
}
