import '../../../../core/error/result.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/send_money_receipt_entity.dart';
import '../repositories/transaction_repository.dart';

class SendMoneyUseCase
    implements UseCase<SendMoneyReceiptEntity, SendMoneyParams> {
  SendMoneyUseCase(this._repository);

  final TransactionRepository _repository;

  @override
  Future<Result<SendMoneyReceiptEntity>> call(SendMoneyParams params) {
    return _repository.sendMoney(
      recipient: params.recipient,
      amount: params.amount,
      note: params.note,
    );
  }
}

class SendMoneyParams {
  const SendMoneyParams({
    required this.recipient,
    required this.amount,
    this.note,
  });

  final String recipient;
  final double amount;
  final String? note;
}
