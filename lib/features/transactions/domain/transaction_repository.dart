import 'transaction.dart';

abstract class TransactionRepository {
  Stream<List<SpendingTransaction>> watchAll();

  Stream<int> watchPendingCount();

  Future<void> add({
    required int amount,
    required String spendingItemId,
    required String spendingItemName,
    String? categoryId,
    String? categoryName,
    required DateTime spentAt,
    String? note,
  });
}
