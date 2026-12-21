import 'package:bobol_app/core/database/app_database.dart';
import 'package:bobol_app/features/reports/data/offline_finance_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late OfflineFinanceRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = OfflineFinanceRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('clonePlan copies buffer, lines, spend lines and resets realized',
      () async {
    await repo.ensureMonthlyPlan('2026-01', buffer: 5000);
    await repo.upsertPlanLine(
      month: '2026-01',
      kind: 'income',
      name: 'Gaji',
      planned: 10000000,
      realized: 750000,
    );
    await repo.upsertPlanLine(
      month: '2026-01',
      kind: 'saving',
      name: 'Dana darurat',
      planned: 2000000,
    );
    await repo.upsertPlanSpendLine(
      month: '2026-01',
      spendingItemId: 'item-kopi',
      planned: 300000,
      sort: 2,
    );

    await repo.clonePlan(fromMonth: '2026-01', toMonth: '2026-02');

    final plan = await db.getMonthlyPlan('2026-02');
    expect(plan, isNotNull);
    expect(plan!.buffer, 5000);

    final sourceLines = await repo.planLines('2026-01');
    final clonedLines = await repo.planLines('2026-02');
    expect(clonedLines, hasLength(sourceLines.length));
    for (final src in sourceLines) {
      final match = clonedLines.firstWhere((e) => e.name == src.name);
      expect(match.kind, src.kind);
      expect(match.planned, src.planned);
      expect(match.realized, 0);
      expect(match.id, isNot(src.id));
    }

    final clonedSpends = await repo.planSpendLines('2026-02');
    expect(clonedSpends, hasLength(1));
    expect(clonedSpends.single.spendingItemId, 'item-kopi');
    expect(clonedSpends.single.planned, 300000);
    expect(clonedSpends.single.sort, 2);
    final sourceSpends = await repo.planSpendLines('2026-01');
    expect(clonedSpends.single.id, isNot(sourceSpends.single.id));

    // Sumber tidak berubah.
    final sourceIncome =
        sourceLines.firstWhere((e) => e.kind == 'income');
    expect(sourceIncome.realized, 750000);
  });

  test('clonePlan replaces existing target lines and rejects invalid input',
      () async {
    await repo.upsertPlanLine(
      month: '2026-01',
      kind: 'income',
      name: 'Gaji',
      planned: 100,
    );
    await repo.upsertPlanLine(
      month: '2026-02',
      kind: 'income',
      name: 'Lama',
      planned: 999,
    );

    await repo.clonePlan(fromMonth: '2026-01', toMonth: '2026-02');
    final target = await repo.planLines('2026-02');
    expect(target.single.name, 'Gaji');
    expect(target.single.planned, 100);

    expect(
      () => repo.clonePlan(fromMonth: '2026-01', toMonth: '2026-01'),
      throwsA(isA<StateError>()),
    );
    expect(
      () => repo.clonePlan(fromMonth: '2025-12', toMonth: '2026-03'),
      throwsA(isA<StateError>()),
    );
  });

  test('upsertPlanSpendLine reuses existing row for same month + item',
      () async {
    await repo.upsertPlanSpendLine(
      month: '2026-03',
      spendingItemId: 'item-a',
      planned: 1000,
    );
    final first = await repo.planSpendLines('2026-03');
    expect(first, hasLength(1));

    await repo.upsertPlanSpendLine(
      month: '2026-03',
      spendingItemId: 'item-a',
      planned: 2500,
    );
    final second = await repo.planSpendLines('2026-03');
    expect(second, hasLength(1));
    expect(second.single.id, first.single.id);
    expect(second.single.planned, 2500);
  });

  test('asset month upsert computes untungRugi and reuses entry id', () async {
    await repo.upsertAsset(
      id: 'asset-1',
      name: 'BCA',
      typeKey: 'BANK',
    );
    final assets = await db.getActiveAssets();
    expect(assets.single.name, 'BCA');
    expect(assets.single.typeLabel, 'Rekening');

    await repo.upsertAssetMonth(
      assetId: 'asset-1',
      month: '2026-01',
      opening: 1000,
      penambah: 200,
      actual: 1500,
    );
    final entries = await db.getAssetMonthEntries('2026-01');
    expect(entries, hasLength(1));
    expect(entries.single.untungRugi, 300);

    await repo.upsertAssetMonth(
      assetId: 'asset-1',
      month: '2026-01',
      opening: 1000,
      penambah: 200,
      actual: 1100,
      untungRugi: -100,
    );
    final updated = await db.getAssetMonthEntries('2026-01');
    expect(updated, hasLength(1));
    expect(updated.single.id, entries.single.id);
    expect(updated.single.untungRugi, -100);

    await repo.deleteAsset('asset-1');
    expect(await db.getActiveAssets(), isEmpty);
  });
}
