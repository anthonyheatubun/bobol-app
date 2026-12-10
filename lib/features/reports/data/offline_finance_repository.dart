import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';

const assetTypeLabels = <String, String>{
  'CASH': 'Tunai',
  'BANK': 'Rekening',
  'INVESTASI': 'Investasi',
  'LAINNYA': 'Lainnya',
};

/// CRUD plan lines + aset untuk mode offline.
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
