import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/transaction.dart';

class TransactionLocalDs {
  TransactionLocalDs(this._db);

  final AppDatabase _db;

  Stream<List<SpendingTransaction>> watchAll() {
    return _db.watchAllTransactions().map(
          (rows) => rows.map(_mapRow).toList(growable: false),
        );
  }

  Stream<int> watchPendingCount() => _db.watchPendingCount();

  Future<SpendingTransaction?> getById(String id) async {
    final row = await _db.getTransactionById(id);
    return row == null ? null : _mapRow(row);
  }

  Future<void> insert(SpendingTransaction tx) {
    return _db.upsertTransaction(_toCompanion(tx));
  }

  Future<void> update(SpendingTransaction tx) {
    return _db.upsertTransaction(_toCompanion(tx));
  }

  Future<void> delete(String id) => _db.deleteTransactionById(id);

  Future<void> markDeleted(String id) => _db.markTransactionDeleted(id);

  TransactionsCompanion _toCompanion(SpendingTransaction tx) {
    return TransactionsCompanion(
      id: Value(tx.id),
      amount: Value(tx.amount),
      spendingItemId: Value(tx.spendingItemId),
      spendingItemName: Value(tx.spendingItemName),
      categoryId: Value(tx.categoryId),
      categoryName: Value(tx.categoryName),
      spentAt: Value(tx.spentAt),
      note: Value(tx.note),
      syncStatus: Value(tx.syncStatus),
      createdAt: Value(tx.createdAt),
      updatedAt: Value(tx.updatedAt),
      serverId: Value(tx.serverId),
    );
  }

  SpendingTransaction _mapRow(Transaction row) {
    return SpendingTransaction(
      id: row.id,
      amount: row.amount,
      spendingItemId: row.spendingItemId,
      spendingItemName: row.spendingItemName,
      categoryId: row.categoryId,
      categoryName: row.categoryName,
      spentAt: row.spentAt,
      note: row.note,
      syncStatus: row.syncStatus,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
      serverId: row.serverId,
    );
  }
}
