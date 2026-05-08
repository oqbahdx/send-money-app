import '../../domain/entities/transaction_page_entity.dart';
import 'transaction_model.dart';

class TransactionPageModel extends TransactionPageEntity {
  const TransactionPageModel({
    required super.transactions,
    required super.page,
    required super.pageSize,
    required super.hasMore,
  });

  factory TransactionPageModel.fromJson(
    Map<String, dynamic> json, {
    String? currentUserId,
  }) {
    final listRaw = json['items'] ?? json['transactions'] ?? json['data'];
    final list = listRaw is List
        ? listRaw
              .whereType<Map<String, dynamic>>()
              .map(
                (e) =>
                    TransactionModel.fromJson(e, currentUserId: currentUserId),
              )
              .toList()
        : <TransactionModel>[];

    final page = (json['page'] as num?)?.toInt() ?? 1;
    final pageSize = (json['pageSize'] as num?)?.toInt() ?? list.length;
    final totalPages = (json['totalPages'] as num?)?.toInt();
    final hasMoreFromResponse = json['hasMore'] as bool?;

    final hasMore =
        hasMoreFromResponse ??
        (totalPages != null
            ? page < totalPages
            : list.length >= pageSize && pageSize > 0);

    return TransactionPageModel(
      transactions: list,
      page: page,
      pageSize: pageSize,
      hasMore: hasMore,
    );
  }
}
