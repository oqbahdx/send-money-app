import '../../../../core/error/result.dart';
import '../entities/send_money_receipt_entity.dart';
import '../entities/transaction_page_entity.dart';

abstract class TransactionRepository {
  Future<Result<SendMoneyReceiptEntity>> sendMoney({
    required String recipient,
    required double amount,
    String? note,
  });

  Future<Result<TransactionPageEntity>> getHistory({
    required int page,
    required int pageSize,
  });
}
