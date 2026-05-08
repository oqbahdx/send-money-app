import '../../domain/entities/transaction_entity.dart';

class TransactionModel extends TransactionEntity {
  const TransactionModel({
    required super.id,
    required super.type,
    required super.counterparty,
    required super.amount,
    required super.currency,
    required super.status,
    required super.createdAt,
    super.note,
  });

  factory TransactionModel.fromJson(
    Map<String, dynamic> json, {
    String? currentUserId,
  }) {
    final senderId = json['senderId']?.toString() ?? '';
    final senderPhone = json['senderPhoneNumber']?.toString() ?? '';
    final receiverPhone = json['receiverPhoneNumber']?.toString() ?? '';

    final bool isIncoming;
    final String counterpartyPhone;

    if (currentUserId != null && currentUserId.isNotEmpty) {
      if (currentUserId == senderId) {
        isIncoming = false;
        counterpartyPhone = receiverPhone;
      } else {
        isIncoming = true;
        counterpartyPhone = senderPhone;
      }
    } else {
      isIncoming = senderId.isEmpty;
      counterpartyPhone = senderId.isEmpty ? receiverPhone : senderPhone;
    }

    return TransactionModel(
      id: (json['id'] ?? json['transactionId'] ?? '').toString(),
      type: isIncoming ? 'received' : 'sent',
      counterparty: counterpartyPhone,
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      currency: 'USD',
      status: (json['status'] ?? 'unknown').toString(),
      createdAt:
          DateTime.tryParse((json['createdAt'] ?? '').toString()) ??
          DateTime.now(),
      note: json['referenceNumber']?.toString(),
    );
  }
}
