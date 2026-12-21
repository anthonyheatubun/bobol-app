import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'tables/transactions_table.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [
  Transactions,
  SpendingGroups,
  Categories,
  SpendingItems,
  PlanLines,
  MonthlyPlans,
  PlanSpendLines,
  Assets,
  AssetMonthEntries,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          // Never wipe user data. Create missing tables only; add column
          // migrations here when the schema evolves.
          if (from < 3) {
            await m.createAll();
          }
          if (from < 4) {
            await m.createTable(planLines);
            await m.createTable(monthlyPlans);
            await m.createTable(assets);
            await m.createTable(assetMonthEntries);
          }
          if (from < 5) {
            await m.createTable(spendingGroups);
          }
          if (from < 6) {
            await m.createTable(planSpendLines);
          }
          if (from < 7) {
            await m.addColumn(transactions, transactions.deletedAt);
          }
        },
      );

  Stream<List<Transaction>> watchAllTransactions() {
    return (select(transactions)
          ..where((t) => t.deletedAt.isNull())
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

  /// Tandai transaksi yang sudah ada di server untuk dihapus (tombstone).
  /// Baris tetap di outbox sebagai `pending` sampai push delete berhasil.
  Future<void> markTransactionDeleted(String id) {
    final now = DateTime.now();
    return (update(transactions)..where((t) => t.id.equals(id))).write(
      TransactionsCompanion(
        deletedAt: Value(now),
        syncStatus: const Value(SyncStatus.pending),
        updatedAt: Value(now),
      ),
    );
  }

  /// Selesaikan push untuk satu baris. Tombstone dihapus permanen setelah
  /// server mengonfirmasi; transaksi biasa ditandai `synced` + `serverId`.
  Future<void> completePush({
    required String id,
    required String serverId,
  }) async {
    final row = await getTransactionRowById(id);
    if (row == null) return;
    if (row.deletedAt != null) {
      await deleteTransactionById(id);
      return;
    }
    await markSynced(id: id, serverId: serverId);
  }

  Future<bool> hasAnyBusinessData() async {
    final tx = await (select(transactions)..limit(1)).get();
    if (tx.isNotEmpty) return true;
    final groups = await (select(spendingGroups)..limit(1)).get();
    if (groups.isNotEmpty) return true;
    final cats = await (select(categories)..limit(1)).get();
    if (cats.isNotEmpty) return true;
    final items = await (select(spendingItems)..limit(1)).get();
    if (items.isNotEmpty) return true;
    final plans = await (select(planLines)..limit(1)).get();
    if (plans.isNotEmpty) return true;
    final monthly = await (select(monthlyPlans)..limit(1)).get();
    if (monthly.isNotEmpty) return true;
    final planSpend = await (select(planSpendLines)..limit(1)).get();
    if (planSpend.isNotEmpty) return true;
    final assetRows = await (select(assets)..limit(1)).get();
    if (assetRows.isNotEmpty) return true;
    final entries = await (select(assetMonthEntries)..limit(1)).get();
    return entries.isNotEmpty;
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

  Future<void> upsertCategoryRow(CategoriesCompanion row) {
    return into(categories).insertOnConflictUpdate(row);
  }

  Future<void> softDeleteCategory(String id) {
    return (update(categories)..where((t) => t.id.equals(id))).write(
      const CategoriesCompanion(active: Value(false)),
    );
  }

  Future<void> upsertSpendingItemRow(SpendingItemsCompanion row) {
    return into(spendingItems).insertOnConflictUpdate(row);
  }

  Future<void> softDeleteSpendingItem(String id) {
    return (update(spendingItems)..where((t) => t.id.equals(id))).write(
      const SpendingItemsCompanion(active: Value(false)),
    );
  }

  Future<Transaction?> getTransactionById(String id) {
    return (select(transactions)
          ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
        .getSingleOrNull();
  }

  /// Termasuk tombstone (dipakai internal sync).
  Future<Transaction?> getTransactionRowById(String id) {
    return (select(transactions)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<void> deleteTransactionById(String id) {
    return (delete(transactions)..where((t) => t.id.equals(id))).go();
  }

  Future<List<Transaction>> getAllTransactions() {
    return (select(transactions)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([
            (t) => OrderingTerm(
                  expression: t.spentAt,
                  mode: OrderingMode.desc,
                ),
          ]))
        .get();
  }

  Future<List<Category>> getActiveCategories() {
    return (select(categories)
          ..where((t) => t.active.equals(true))
          ..orderBy([
            (t) => OrderingTerm.asc(t.sort),
            (t) => OrderingTerm.asc(t.name),
          ]))
        .get();
  }

  Future<List<SpendingItem>> getActiveSpendingItems() {
    return (select(spendingItems)
          ..where((t) => t.active.equals(true))
          ..orderBy([(t) => OrderingTerm.asc(t.sort)]))
        .get();
  }

  // —— Plan (offline) ——

  Future<MonthlyPlan?> getMonthlyPlan(String month) {
    return (select(monthlyPlans)..where((t) => t.month.equals(month)))
        .getSingleOrNull();
  }

  Future<void> upsertMonthlyPlan(MonthlyPlansCompanion row) {
    return into(monthlyPlans).insertOnConflictUpdate(row);
  }

  Future<List<PlanLine>> getPlanLines(String month) {
    return (select(planLines)
          ..where((t) => t.month.equals(month))
          ..orderBy([(t) => OrderingTerm.asc(t.sort)]))
        .get();
  }

  Future<void> upsertPlanLine(PlanLinesCompanion row) {
    return into(planLines).insertOnConflictUpdate(row);
  }

  Future<void> deletePlanLine(String id) {
    return (delete(planLines)..where((t) => t.id.equals(id))).go();
  }

  Future<List<PlanSpendLine>> getPlanSpendLines(String month) {
    return (select(planSpendLines)
          ..where((t) => t.month.equals(month))
          ..orderBy([(t) => OrderingTerm.asc(t.sort)]))
        .get();
  }

  Future<PlanSpendLine?> getPlanSpendLine({
    required String month,
    required String spendingItemId,
  }) {
    return (select(planSpendLines)
          ..where(
            (t) =>
                t.month.equals(month) & t.spendingItemId.equals(spendingItemId),
          ))
        .getSingleOrNull();
  }

  Future<void> upsertPlanSpendLine(PlanSpendLinesCompanion row) {
    return into(planSpendLines).insertOnConflictUpdate(row);
  }

  Future<void> deletePlanSpendLine(String id) {
    return (delete(planSpendLines)..where((t) => t.id.equals(id))).go();
  }

  Future<void> deletePlanSpendLinesForMonth(String month) {
    return (delete(planSpendLines)..where((t) => t.month.equals(month))).go();
  }

  Future<void> deletePlanLinesForMonth(String month) {
    return (delete(planLines)..where((t) => t.month.equals(month))).go();
  }

  Future<List<String>> getMonthsWithPlans() async {
    final buffers = await select(monthlyPlans).get();
    final lines = await select(planLines).get();
    final spends = await select(planSpendLines).get();
    return {
      ...buffers.map((e) => e.month),
      ...lines.map((e) => e.month),
      ...spends.map((e) => e.month),
    }.toList()
      ..sort((a, b) => b.compareTo(a));
  }

  // —— Assets (offline) ——

  Stream<List<Asset>> watchActiveAssets() {
    return (select(assets)
          ..where((t) => t.active.equals(true))
          ..orderBy([(t) => OrderingTerm.asc(t.sort)]))
        .watch();
  }

  Future<List<Asset>> getActiveAssets() {
    return (select(assets)
          ..where((t) => t.active.equals(true))
          ..orderBy([(t) => OrderingTerm.asc(t.sort)]))
        .get();
  }

  Future<void> upsertAsset(AssetsCompanion row) {
    return into(assets).insertOnConflictUpdate(row);
  }

  Future<void> softDeleteAsset(String id) {
    return (update(assets)..where((t) => t.id.equals(id))).write(
      const AssetsCompanion(active: Value(false)),
    );
  }

  Future<AssetMonthEntry?> getAssetMonthEntry({
    required String assetId,
    required String month,
  }) {
    return (select(assetMonthEntries)
          ..where(
            (t) => t.assetId.equals(assetId) & t.month.equals(month),
          ))
        .getSingleOrNull();
  }

  Future<List<AssetMonthEntry>> getAssetMonthEntries(String month) {
    return (select(assetMonthEntries)..where((t) => t.month.equals(month)))
        .get();
  }

  Future<void> upsertAssetMonthEntry(AssetMonthEntriesCompanion row) {
    return into(assetMonthEntries).insertOnConflictUpdate(row);
  }

  Future<void> deleteAssetMonthEntry(String id) {
    return (delete(assetMonthEntries)..where((t) => t.id.equals(id))).go();
  }

  Stream<List<SpendingGroup>> watchActiveSpendingGroups() {
    return (select(spendingGroups)
          ..where((t) => t.active.equals(true))
          ..orderBy([
            (t) => OrderingTerm.asc(t.sort),
            (t) => OrderingTerm.asc(t.label),
          ]))
        .watch();
  }

  Future<List<SpendingGroup>> getActiveSpendingGroups() {
    return (select(spendingGroups)
          ..where((t) => t.active.equals(true))
          ..orderBy([
            (t) => OrderingTerm.asc(t.sort),
            (t) => OrderingTerm.asc(t.label),
          ]))
        .get();
  }

  Future<SpendingGroup?> getSpendingGroupByKey(String key) {
    return (select(spendingGroups)
          ..where((t) => t.key.equals(key) & t.active.equals(true)))
        .getSingleOrNull();
  }

  Future<void> upsertSpendingGroup(SpendingGroupsCompanion row) {
    return into(spendingGroups).insertOnConflictUpdate(row);
  }

  Future<void> softDeleteSpendingGroup(String id) {
    return (update(spendingGroups)..where((t) => t.id.equals(id))).write(
      const SpendingGroupsCompanion(active: Value(false)),
    );
  }

  /// Kosongkan semua data bisnis lokal (untuk login offline pertama).
  Future<void> clearAllBusinessData() async {
    await transaction(() async {
      await delete(transactions).go();
      await delete(spendingGroups).go();
      await delete(categories).go();
      await delete(spendingItems).go();
      await delete(planLines).go();
      await delete(planSpendLines).go();
      await delete(monthlyPlans).go();
      await delete(assetMonthEntries).go();
      await delete(assets).go();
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
