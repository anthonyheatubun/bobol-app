import 'package:uuid/uuid.dart';

import '../../../core/database/tables/transactions_table.dart';
import '../../../core/sync/sync_service.dart';
import '../domain/transaction.dart';
import '../domain/transaction_repository.dart';
import 'transaction_local_ds.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  TransactionRepositoryImpl({
    required TransactionLocalDs local,
    required SyncService syncService,
    Uuid? uuid,
  })  : _local = local,
        _sync = syncService,
        _uuid = uuid ?? const Uuid();

  final TransactionLocalDs _local;
  final SyncService _sync;
  final Uuid _uuid;

  @override
  Stream<List<SpendingTransaction>> watchAll() => _local.watchAll();

  @override
  Stream<int> watchPendingCount() => _local.watchPendingCount();

  @override
  Future<void> add({
    required int amount,
    required String spendingItemId,
    required String spendingItemName,
    String? categoryId,
    String? categoryName,
    required DateTime spentAt,
    String? note,
  }) async {
    final now = DateTime.now();
    final tx = SpendingTransaction(
      id: _uuid.v4(),
      amount: amount,
      spendingItemId: spendingItemId,
      spendingItemName: spendingItemName,
      categoryId: categoryId,
      categoryName: categoryName ?? '',
      spentAt: spentAt,
      note: note?.trim().isEmpty == true ? null : note?.trim(),
      syncStatus: SyncStatus.pending,
      createdAt: now,
      updatedAt: now,
    );

    await _local.insert(tx);
    await _sync.trySync();
  }
}
