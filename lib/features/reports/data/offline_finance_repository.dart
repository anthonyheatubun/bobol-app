import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';

const assetTypeLabels = <String, String>{
  'CASH': 'Tunai',
  'BANK': 'Rekening',
  'INVESTASI': 'Investasi',
  'LAINNYA': 'Lainnya',
};

/// CRUD plan (per bulan) + aset untuk mode offline.
class OfflineFinanceRepository {
  OfflineFinanceRepository(this._db, {Uuid? uuid})
      : _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final Uuid _uuid;

  Future<void> ensureMonthlyPlan(String month, {int buffer = 0}) {
    return _db.upsertMonthlyPlan(
      MonthlyPlansCompanion.insert(month: month, buffer: Value(buffer)),
    );
  }

  Future<void> setBuffer(String month, int buffer) async {
    await _db.upsertMonthlyPlan(
      MonthlyPlansCompanion(
        month: Value(month),
        buffer: Value(buffer),
      ),
    );
  }

  Future<void> upsertPlanLine({
    String? id,
    required String month,
    required String kind,
    required String name,
    required int planned,
    int realized = 0,
  }) {
    return _db.upsertPlanLine(
      PlanLinesCompanion.insert(
        id: id ?? _uuid.v4(),
        month: month,
        kind: kind,
        name: name.trim(),
        planned: planned,
        realized: Value(realized),
      ),
    );
  }

  Future<void> deletePlanLine(String id) => _db.deletePlanLine(id);

  Future<List<PlanLine>> planLines(String month) => _db.getPlanLines(month);

  Future<List<PlanSpendLine>> planSpendLines(String month) =>
      _db.getPlanSpendLines(month);

  Future<void> upsertPlanSpendLine({
    String? id,
    required String month,
    required String spendingItemId,
    required int planned,
    int sort = 0,
  }) async {
    var lineId = id;
    if (lineId == null || lineId.isEmpty) {
      final existing = await _db.getPlanSpendLine(
        month: month,
        spendingItemId: spendingItemId,
      );
      lineId = existing?.id ?? _uuid.v4();
    }
    await _db.upsertPlanSpendLine(
      PlanSpendLinesCompanion.insert(
        id: lineId,
        month: month,
        spendingItemId: spendingItemId,
        planned: planned,
        sort: Value(sort),
      ),
    );
  }

  Future<void> deletePlanSpendLine(String id) => _db.deletePlanSpendLine(id);

  Future<List<String>> monthsWithPlans() => _db.getMonthsWithPlans();

  /// Salin buffer + income/saving + spend planned dari [fromMonth] ke [toMonth].
  /// Realized tidak di-clone.
  Future<void> clonePlan({
    required String fromMonth,
    required String toMonth,
  }) async {
    if (fromMonth == toMonth) {
      throw StateError('Bulan sumber dan tujuan sama');
    }
    final sourcePlan = await _db.getMonthlyPlan(fromMonth);
    final sourceLines = await _db.getPlanLines(fromMonth);
    final sourceSpends = await _db.getPlanSpendLines(fromMonth);
    if (sourcePlan == null && sourceLines.isEmpty && sourceSpends.isEmpty) {
      throw StateError('Bulan sumber belum punya plan');
    }

    await _db.transaction(() async {
      await _db.deletePlanLinesForMonth(toMonth);
      await _db.deletePlanSpendLinesForMonth(toMonth);
      await _db.upsertMonthlyPlan(
        MonthlyPlansCompanion.insert(
          month: toMonth,
          buffer: Value(sourcePlan?.buffer ?? 0),
        ),
      );
      for (final line in sourceLines) {
        await _db.upsertPlanLine(
          PlanLinesCompanion.insert(
            id: _uuid.v4(),
            month: toMonth,
            kind: line.kind,
            name: line.name,
            planned: line.planned,
            realized: const Value(0),
            sort: Value(line.sort),
          ),
        );
      }
      for (final spend in sourceSpends) {
        await _db.upsertPlanSpendLine(
          PlanSpendLinesCompanion.insert(
            id: _uuid.v4(),
            month: toMonth,
            spendingItemId: spend.spendingItemId,
            planned: spend.planned,
            sort: Value(spend.sort),
          ),
        );
      }
    });
  }

  Future<void> upsertAsset({
    String? id,
    required String name,
    required String typeKey,
    int sort = 0,
  }) {
    return _db.upsertAsset(
      AssetsCompanion.insert(
        id: id ?? _uuid.v4(),
        name: name.trim(),
        typeKey: typeKey,
        typeLabel: Value(assetTypeLabels[typeKey] ?? typeKey),
        sort: Value(sort),
      ),
    );
  }

  Future<void> deleteAsset(String id) => _db.softDeleteAsset(id);

  Future<void> upsertAssetMonth({
    String? entryId,
    required String assetId,
    required String month,
    required int opening,
    required int penambah,
    required int actual,
    int? untungRugi,
  }) async {
    final ur = untungRugi ?? (actual - opening - penambah);
    var id = entryId;
    if (id == null || id.isEmpty) {
      final existing =
          await _db.getAssetMonthEntry(assetId: assetId, month: month);
      id = existing?.id ?? _uuid.v4();
    }
    await _db.upsertAssetMonthEntry(
      AssetMonthEntriesCompanion.insert(
        id: id,
        assetId: assetId,
        month: month,
        opening: Value(opening),
        penambah: Value(penambah),
        actual: Value(actual),
        untungRugi: Value(ur),
      ),
    );
  }
}
