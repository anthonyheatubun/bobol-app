import 'package:bobol_app/core/database/app_database.dart';
import 'package:bobol_app/core/database/tables/transactions_table.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  TransactionsCompanion tx({
    required String id,
    required SyncStatus status,
    String? serverId,
  }) {
    final now = DateTime.now();
    return TransactionsCompanion.insert(
      id: id,
      amount: 10000,
      spendingItemId: 'item-1',
      spentAt: now,
      syncStatus: status,
      createdAt: now,
      updatedAt: now,
      spendingItemName: const Value('Kopi'),
      categoryId: const Value('cat-1'),
      categoryName: const Value('Food'),
      serverId: Value(serverId),
    );
  }

  test('outbox includes pending and failed rows', () async {
    await db.upsertTransaction(
      tx(id: 'p1', status: SyncStatus.pending),
    );
    await db.upsertTransaction(
      tx(id: 'f1', status: SyncStatus.failed),
    );
    await db.upsertTransaction(
      tx(id: 's1', status: SyncStatus.synced, serverId: 'srv-1'),
    );

    final outbox = await db.getPendingTransactions();
    expect(outbox.map((e) => e.id), containsAll(['p1', 'f1']));
    expect(outbox.map((e) => e.id), isNot(contains('s1')));
  });

  test('requeueFailed moves failed to pending', () async {
    await db.upsertTransaction(
      tx(id: 'f1', status: SyncStatus.failed),
    );

    await db.requeueFailed();
    final rows = await db.getPendingTransactions();
    expect(rows, hasLength(1));
    expect(rows.first.syncStatus, SyncStatus.pending);
  });

  test('upsertPulledExpenses does not clobber pending or failed', () async {
    await db.upsertTransaction(
      tx(id: 'local-1', status: SyncStatus.pending),
    );
    await db.upsertTransaction(
      tx(id: 'local-2', status: SyncStatus.failed),
    );

    final now = DateTime.now();
    await db.upsertPulledExpenses([
      TransactionsCompanion(
        id: const Value('local-1'),
        amount: const Value(1),
        spendingItemId: const Value('x'),
        spendingItemName: const Value('server'),
        spentAt: Value(now),
        syncStatus: const Value(SyncStatus.synced),
        createdAt: Value(now),
        updatedAt: Value(now),
        serverId: const Value('srv-a'),
      ),
      TransactionsCompanion(
        id: const Value('local-2'),
        amount: const Value(2),
        spendingItemId: const Value('x'),
        spendingItemName: const Value('server'),
        spentAt: Value(now),
        syncStatus: const Value(SyncStatus.synced),
        createdAt: Value(now),
        updatedAt: Value(now),
        serverId: const Value('srv-b'),
      ),
    ]);

    final pending = await (db.select(db.transactions)
          ..where((t) => t.id.equals('local-1')))
        .getSingle();
    final failed = await (db.select(db.transactions)
          ..where((t) => t.id.equals('local-2')))
        .getSingle();

    expect(pending.syncStatus, SyncStatus.pending);
    expect(pending.amount, 10000);
    expect(failed.syncStatus, SyncStatus.failed);
    expect(failed.amount, 10000);
  });

  test('watchPendingCount counts pending and failed', () async {
    await db.upsertTransaction(
      tx(id: 'p1', status: SyncStatus.pending),
    );
    await db.upsertTransaction(
      tx(id: 'f1', status: SyncStatus.failed),
    );
    await db.upsertTransaction(
      tx(id: 's1', status: SyncStatus.synced, serverId: 'srv'),
    );

    final count = await db.watchPendingCount().first;
    expect(count, 2);
  });
}
