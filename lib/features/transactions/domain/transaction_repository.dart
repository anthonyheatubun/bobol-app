import 'transaction.dart';

abstract class TransactionRepository {
  Stream<List<SpendingTransaction>> watchAll();

  Stream<int> watchPendingCount();

  Future<SpendingTransaction?> getById(String id);

  Future<void> add({
    required int amount,
    required String spendingItemId,
    required String spendingItemName,
    String? categoryId,
    String? categoryName,
    required DateTime spentAt,
    String? note,
  });

  Future<void> update({
    required String id,
    required int amount,
    required String spendingItemId,
    required String spendingItemName,
    String? categoryId,
    String? categoryName,
    required DateTime spentAt,
    String? note,
  });

  Future<void> delete(String id);
}
