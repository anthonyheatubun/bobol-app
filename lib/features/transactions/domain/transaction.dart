import '../../../core/database/tables/transactions_table.dart';

class SpendingTransaction {
  const SpendingTransaction({
    required this.id,
    required this.amount,
    required this.spendingItemId,
    required this.spendingItemName,
    required this.spentAt,
    required this.syncStatus,
    required this.createdAt,
    required this.updatedAt,
    this.categoryId,
    this.categoryName = '',
    this.note,
    this.serverId,
  });

  final String id;
  final int amount;
  final String spendingItemId;
  final String spendingItemName;
  final String? categoryId;
  final String categoryName;
  final DateTime spentAt;
  final String? note;
  final SyncStatus syncStatus;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? serverId;

  bool get isPending =>
      syncStatus == SyncStatus.pending || syncStatus == SyncStatus.failed;

  String get title => spendingItemName;
}
