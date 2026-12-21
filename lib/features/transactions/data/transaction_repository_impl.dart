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
    required bool Function() isOfflineSession,
    Uuid? uuid,
  })  : _local = local,
        _sync = syncService,
        _isOfflineSession = isOfflineSession,
        _uuid = uuid ?? const Uuid();

  final TransactionLocalDs _local;
  final SyncService _sync;
  final bool Function() _isOfflineSession;
  final Uuid _uuid;

  @override
  Stream<List<SpendingTransaction>> watchAll() => _local.watchAll();

  @override
  Stream<int> watchPendingCount() => _local.watchPendingCount();

  @override
  Future<SpendingTransaction?> getById(String id) => _local.getById(id);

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
    final offline = _isOfflineSession();
    final tx = SpendingTransaction(
      id: _uuid.v4(),
      amount: amount,
      spendingItemId: spendingItemId,
      spendingItemName: spendingItemName,
      categoryId: categoryId,
      categoryName: categoryName ?? '',
      spentAt: spentAt,
      note: note?.trim().isEmpty == true ? null : note?.trim(),
      syncStatus: offline ? SyncStatus.synced : SyncStatus.pending,
      createdAt: now,
      updatedAt: now,
    );

    await _local.insert(tx);
    if (!offline) {
      await _sync.trySync();
    }
  }

  @override
  Future<void> update({
    required String id,
    required int amount,
    required String spendingItemId,
    required String spendingItemName,
    String? categoryId,
    String? categoryName,
    required DateTime spentAt,
    String? note,
  }) async {
    final existing = await _local.getById(id);
    if (existing == null) {
      throw StateError('Transaksi tidak ditemukan');
    }
    final offline = _isOfflineSession();
    final now = DateTime.now();
    final updated = SpendingTransaction(
      id: existing.id,
      amount: amount,
      spendingItemId: spendingItemId,
      spendingItemName: spendingItemName,
      categoryId: categoryId,
      categoryName: categoryName ?? '',
      spentAt: spentAt,
      note: note?.trim().isEmpty == true ? null : note?.trim(),
      syncStatus: offline ? SyncStatus.synced : SyncStatus.pending,
      createdAt: existing.createdAt,
      updatedAt: now,
      serverId: existing.serverId,
    );
    await _local.update(updated);
    if (!offline) {
      await _sync.trySync();
    }
  }

  @override
  Future<void> delete(String id) async {
    final existing = await _local.getById(id);
    if (existing == null) return;

    final offline = _isOfflineSession();
    // Belum pernah tersinkron ke server → cukup hapus lokal.
    if (offline || existing.serverId == null) {
      await _local.delete(id);
      return;
    }

    // Sudah ada di server → kirim tombstone lewat outbox agar tidak
    // muncul kembali saat pull berikutnya.
    await _local.markDeleted(id);
    await _sync.trySync();
  }
}
