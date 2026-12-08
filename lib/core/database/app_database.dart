import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'tables/transactions_table.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Transactions, Categories, SpendingItems])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          // Never wipe user data. Create missing tables only; add column
          // migrations here when the schema evolves.
          if (from < 3) {
            await m.createAll();
          }
        },
      );

  Stream<List<Transaction>> watchAllTransactions() {
    return (select(transactions)
          ..orderBy([
            (t) => OrderingTerm(
                  expression: t.spentAt,
                  mode: OrderingMode.desc,
                ),
          ]))
        .watch();
  }

  /// Pending + failed rows awaiting (re)push.
  Stream<int> watchPendingCount() {
    final countExp = transactions.id.count();
    final query = selectOnly(transactions)
      ..addColumns([countExp])
      ..where(
        transactions.syncStatus.isInValues([
          SyncStatus.pending,
          SyncStatus.failed,
        ]),
      );
    return query.map((row) => row.read(countExp) ?? 0).watchSingle();
  }

  /// Outbox for sync push: pending and previously failed rows.
  Future<List<Transaction>> getPendingTransactions() {
    return (select(transactions)
          ..where(
            (t) => t.syncStatus.isInValues([
              SyncStatus.pending,
              SyncStatus.failed,
            ]),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .get();
  }

  Future<void> upsertTransaction(TransactionsCompanion entry) {
    return into(transactions).insertOnConflictUpdate(entry);
  }

  /// Upsert pulled server expenses without clobbering local pending rows.
  Future<void> upsertPulledExpenses(List<TransactionsCompanion> rows) async {
    if (rows.isEmpty) return;
    await transaction(() async {
      for (final row in rows) {
        final id = row.id.value;
        final existing = await (select(transactions)
              ..where((t) => t.id.equals(id)))
            .getSingleOrNull();
        if (existing != null &&
            (existing.syncStatus == SyncStatus.pending ||
                existing.syncStatus == SyncStatus.failed)) {
          continue;
        }
        final serverId = row.serverId.present ? row.serverId.value : null;
        if (serverId != null && serverId.isNotEmpty) {
          final byServer = await (select(transactions)
                ..where((t) => t.serverId.equals(serverId)))
              .getSingleOrNull();
          if (byServer != null && byServer.id != id) {
            if (byServer.syncStatus == SyncStatus.pending ||
                byServer.syncStatus == SyncStatus.failed) {
              continue;
            }
            await (delete(transactions)..where((t) => t.id.equals(byServer.id)))
                .go();
          }
        }
        await into(transactions).insertOnConflictUpdate(row);
      }
    });
  }

  Future<void> markSynced({
    required String id,
    required String serverId,
  }) {
    return (update(transactions)..where((t) => t.id.equals(id))).write(
      TransactionsCompanion(
        syncStatus: const Value(SyncStatus.synced),
        serverId: Value(serverId),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> markFailed(String id) {
    return (update(transactions)..where((t) => t.id.equals(id))).write(
      TransactionsCompanion(
        syncStatus: const Value(SyncStatus.failed),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Reset failed rows to pending before a push attempt.
  Future<void> requeueFailed() {
    return (update(transactions)
          ..where((t) => t.syncStatus.equalsValue(SyncStatus.failed)))
        .write(
      TransactionsCompanion(
        syncStatus: const Value(SyncStatus.pending),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Stream<List<Category>> watchCategories() {
    return (select(categories)
          ..where((t) => t.active.equals(true))
          ..orderBy([
            (t) => OrderingTerm.asc(t.sort),
            (t) => OrderingTerm.asc(t.name),
          ]))
        .watch();
  }

  Stream<List<SpendingItem>> watchSpendingItems() {
    return (select(spendingItems)
          ..where((t) => t.active.equals(true))
          ..orderBy([(t) => OrderingTerm.asc(t.sort)]))
        .watch();
  }

  Future<void> replaceMasters({
    required List<CategoriesCompanion> cats,
    required List<SpendingItemsCompanion> items,
  }) async {
    await transaction(() async {
      await delete(categories).go();
      await delete(spendingItems).go();
      await batch((b) {
        b.insertAll(categories, cats);
        b.insertAll(spendingItems, items);
      });
    });
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'bobol_app.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
