import '../../domain/entities/send_money_receipt_entity.dart';

class SendMoneyReceiptModel extends SendMoneyReceiptEntity {
  const SendMoneyReceiptModel({
    required super.transactionId,
    required super.message,
    super.newBalance,
  });

  factory SendMoneyReceiptModel.fromJson(Map<String, dynamic> json) {
    return SendMoneyReceiptModel(
      transactionId: (json['transactionId'] ?? json['id'] ?? '').toString(),
      message: (json['message'] ?? 'Transfer completed').toString(),
      newBalance: (json['newBalance'] as num?)?.toDouble(),
    );
  }
}
