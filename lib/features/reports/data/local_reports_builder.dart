import '../../../core/database/app_database.dart';
import '../../../core/utils/budget_variance.dart';

/// Bangun payload laporan yang cocok dengan layar hybrid, dari Drift lokal.
class LocalReportsBuilder {
  LocalReportsBuilder(this._db);

  final AppDatabase _db;

  static String monthLabel(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}';

  static DateTime parseMonth(String month) {
    final parts = month.split('-');
    final y = int.parse(parts[0]);
    final m = int.parse(parts[1]);
    return DateTime(y, m, 1);
  }

  static DateTime monthStart(String month) => parseMonth(month);

  static DateTime monthEndExclusive(String month) {
    final s = parseMonth(month);
    return DateTime(s.year, s.month + 1, 1);
  }

  static String prevMonthLabel(String month) {
    final s = parseMonth(month);
    final p = DateTime(s.year, s.month - 1, 1);
    return monthLabel(p);
  }

  List<String> availableMonths(List<Transaction> txs, {int extra = 6}) {
    final set = <String>{};
    for (final t in txs) {
      set.add(monthLabel(t.spentAt));
    }
    final now = DateTime.now();
    for (var i = 0; i < extra; i++) {
      set.add(monthLabel(DateTime(now.year, now.month - i, 1)));
    }
    final list = set.toList()..sort((a, b) => b.compareTo(a));
    return list;
  }

  Future<Map<String, dynamic>> history(String month) async {
    final txs = await _db.getAllTransactions();
    final start = monthStart(month);
    final end = monthEndExclusive(month);
    final prev = prevMonthLabel(month);
    final prevStart = monthStart(prev);
    final prevEnd = monthEndExclusive(prev);

    final monthTxs = txs
        .where((t) => !t.spentAt.isBefore(start) && t.spentAt.isBefore(end))
        .toList();
    final prevTxs = txs
        .where(
          (t) => !t.spentAt.isBefore(prevStart) && t.spentAt.isBefore(prevEnd),
        )
        .toList();

    final total = monthTxs.fold<int>(0, (s, t) => s + t.amount);
    final prevTotal = prevTxs.fold<int>(0, (s, t) => s + t.amount);
    final delta = total - prevTotal;
    final deltaPercent = prevTotal == 0
        ? (total == 0 ? 0.0 : 100.0)
        : (delta / prevTotal) * 100;

    // Weekly series within month (W1..).
    final series = <Map<String, dynamic>>[];
    var cursor = start;
    var week = 1;
    while (cursor.isBefore(end)) {
      final weekEnd = cursor.add(const Duration(days: 7));
      final cut = weekEnd.isBefore(end) ? weekEnd : end;
      final sum = monthTxs
          .where(
            (t) => !t.spentAt.isBefore(cursor) && t.spentAt.isBefore(cut),
          )
          .fold<int>(0, (s, t) => s + t.amount);
      series.add({'label': 'W$week', 'total': sum});
      cursor = cut;
      week++;
    }

    final byCat = <String, int>{};
    for (final t in monthTxs) {
      final label =
          t.categoryName.trim().isEmpty ? 'Lainnya' : t.categoryName.trim();
      byCat[label] = (byCat[label] ?? 0) + t.amount;
    }
    final breakdown = byCat.entries
        .map((e) => {'label': e.key, 'total': e.value})
        .toList()
      ..sort(
        (a, b) => ((b['total'] as int).compareTo(a['total'] as int)),
      );

    final transactions = monthTxs.take(50).map((t) {
      return {
        'amount': t.amount,
        'spentAt': t.spentAt.toIso8601String(),
        'note': t.note,
        'spendingItem': {'name': t.spendingItemName},
        'category': {'name': t.categoryName},
      };
    }).toList();

    return {
      'month': month,
      'prevMonth': prev,
      'total': total,
      'delta': delta,
      'deltaPercent': double.parse(deltaPercent.toStringAsFixed(1)),
      'months': availableMonths(txs),
      'series': series,
      'breakdown': breakdown,
      'transactions': transactions,
    };
  }

  Future<int> spendCapForMonth(String month) async {
    final spends = await _db.getPlanSpendLines(month);
    return spends.fold<int>(0, (s, e) => s + e.planned);
  }

  Future<Map<String, dynamic>> plan(String month) async {
    final txs = await _db.getAllTransactions();
    final cats = await _db.getActiveCategories();
    final items = await _db.getActiveSpendingItems();
    final lines = await _db.getPlanLines(month);
    final spendLines = await _db.getPlanSpendLines(month);
    final monthly = await _db.getMonthlyPlan(month);

    final start = monthStart(month);
    final end = monthEndExclusive(month);
    final monthTxs = txs
        .where((t) => !t.spentAt.isBefore(start) && t.spentAt.isBefore(end))
        .toList();

    final realizedByItem = <String, int>{};
    for (final t in monthTxs) {
      realizedByItem[t.spendingItemId] =
          (realizedByItem[t.spendingItemId] ?? 0) + t.amount;
    }

    final itemById = {for (final i in items) i.id: i};
    final catById = {for (final c in cats) c.id: c};
    final spends = <Map<String, dynamic>>[];
    final byGroup = <String, ({int planned, int realized})>{};

    var spendPlanned = 0;
    var spendRealized = 0;

    // Baris plan spend untuk bulan ini (+ realisasi item yang ada di plan).
    final plannedItemIds = <String>{};
    for (final line in spendLines) {
      plannedItemIds.add(line.spendingItemId);
      final item = itemById[line.spendingItemId];
      final planned = line.planned;
      final realized = realizedByItem[line.spendingItemId] ?? 0;
      spendPlanned += planned;
      spendRealized += realized;
      final cat = item == null ? null : catById[item.categoryId];
      final groupLabel = cat == null
          ? 'Lainnya'
          : (cat.groupLabel.isEmpty ? cat.groupKey : cat.groupLabel);
      final percent = planned <= 0
          ? (realized > 0 ? 100.0 : 0.0)
          : (realized / planned) * 100;
      spends.add({
        'id': line.id,
        'spendingItemId': line.spendingItemId,
        'name': item?.name ?? 'Item dihapus',
        'categoryName': cat?.name ?? 'Lainnya',
        'groupLabel': groupLabel,
        'planned': planned,
        'realized': realized,
        'percent': double.parse(percent.toStringAsFixed(1)),
      });
      final g = byGroup[groupLabel] ?? (planned: 0, realized: 0);
      byGroup[groupLabel] = (
        planned: g.planned + planned,
        realized: g.realized + realized,
      );
    }

    // Item terpakai di bulan ini tapi belum masuk plan — realized saja.
    for (final entry in realizedByItem.entries) {
      if (plannedItemIds.contains(entry.key) || entry.value <= 0) continue;
      final item = itemById[entry.key];
      final realized = entry.value;
      spendRealized += realized;
      final cat = item == null ? null : catById[item.categoryId];
      final groupLabel = cat == null
          ? 'Lainnya'
          : (cat.groupLabel.isEmpty ? cat.groupKey : cat.groupLabel);
      spends.add({
        'spendingItemId': entry.key,
        'name': item?.name ?? 'Item dihapus',
        'categoryName': cat?.name ?? 'Lainnya',
        'groupLabel': groupLabel,
        'planned': 0,
        'realized': realized,
        'percent': 100.0,
      });
      final g = byGroup[groupLabel] ?? (planned: 0, realized: 0);
      byGroup[groupLabel] = (
        planned: g.planned,
        realized: g.realized + realized,
      );
    }

    final incomes = lines
        .where((l) => l.kind == 'income')
        .map(
          (l) => {
            'id': l.id,
            'name': l.name,
            'planned': l.planned,
            'realized': l.realized,
          },
        )
        .toList();
    final savings = lines
        .where((l) => l.kind == 'saving')
        .map(
          (l) => {
            'id': l.id,
            'name': l.name,
            'planned': l.planned,
            'realized': l.realized,
          },
        )
        .toList();

    final incomePlanned =
        incomes.fold<int>(0, (s, e) => s + (e['planned'] as int));
    final incomeRealized =
        incomes.fold<int>(0, (s, e) => s + (e['realized'] as int));
    final savingPlanned =
        savings.fold<int>(0, (s, e) => s + (e['planned'] as int));
    final savingRealized =
        savings.fold<int>(0, (s, e) => s + (e['realized'] as int));

    final buffer = monthly?.buffer ?? 0;
    final exists = spendLines.isNotEmpty ||
        incomes.isNotEmpty ||
        savings.isNotEmpty ||
        monthly != null;

    return {
      'exists': exists,
      'plan': {
        'month': month,
        'buffer': buffer,
        'summary': {
          'spendPlanned': spendPlanned,
          'spendRealized': spendRealized,
          'savingPlanned': savingPlanned,
          'savingRealized': savingRealized,
          'incomePlanned': incomePlanned,
          'incomeRealized': incomeRealized,
          'buffer': buffer,
        },
        'incomes': incomes,
        'savings': savings,
        'spends': spends,
        'spendByGroup': byGroup.entries
            .map(
              (e) => {
                'label': e.key,
                'planned': e.value.planned,
                'realized': e.value.realized,
              },
            )
            .toList(),
      },
    };
  }

  Future<Map<String, dynamic>> wealth(String month) async {
    final assets = await _db.getActiveAssets();
    final entries = await _db.getAssetMonthEntries(month);
    final entryByAsset = {for (final e in entries) e.assetId: e};

    final assetRows = <Map<String, dynamic>>[];
    var opening = 0;
    var penambah = 0;
    var untungRugi = 0;
    var closing = 0;

    for (final a in assets) {
      final e = entryByAsset[a.id];
      final o = e?.opening ?? 0;
      final p = e?.penambah ?? 0;
      final act = e?.actual ?? 0;
      final ur = e?.untungRugi ?? (act - o - p);
      final expected = o + p;
      final selisih = act - expected;
      final status = selisih >= 0 ? 'BERHASIL' : 'KEBOCORAN';
      final statusLabel = selisih >= 0 ? 'Berhasil' : 'Kebocoran';
      opening += o;
      penambah += p;
      untungRugi += ur;
      closing += act;
      assetRows.add({
        'id': a.id,
        'entryId': e?.id,
        'name': a.name,
        'typeKey': a.typeKey,
        'typeLabel': a.typeLabel.isEmpty ? a.typeKey : a.typeLabel,
        'opening': o,
        'penambah': p,
        'actual': act,
        'untungRugi': ur,
        'status': status,
        'statusLabel': statusLabel,
      });
    }

    final expected = opening + penambah;
    final selisih = closing - expected;
    final status = assets.isEmpty
        ? 'KOSONG'
        : (selisih >= 0 ? 'BERHASIL' : 'KEBOCORAN');
    final statusLabel = assets.isEmpty
        ? 'Belum ada aset'
        : (selisih >= 0 ? 'Berhasil' : 'Kebocoran');

    return {
      'month': month,
      'totals': {
        'opening': opening,
        'penambah': penambah,
        'untungRugi': untungRugi,
        'closing': closing,
        'selisih': selisih,
        'status': status,
        'statusLabel': statusLabel,
      },
      'assets': assetRows,
    };
  }

  Future<Map<String, dynamic>> evaluasi({
    required String month,
    required int range,
  }) async {
    final txs = await _db.getAllTransactions();
    final items = await _db.getActiveSpendingItems();
    final cats = await _db.getActiveCategories();
    final itemById = {for (final i in items) i.id: i};
    final catById = {for (final c in cats) c.id: c};

    final anchor = parseMonth(month);
    final months = <String>[];
    for (var i = range - 1; i >= 0; i--) {
      months.add(monthLabel(DateTime(anchor.year, anchor.month - i, 1)));
    }

    final spendingTrend = <Map<String, dynamic>>[];
    var monthsAman = 0;
    var monthsMepet = 0;
    var monthsBobol = 0;
    var totalSpent = 0;

    for (final m in months) {
      final start = monthStart(m);
      final end = monthEndExclusive(m);
      final monthTxs = txs
          .where((t) => !t.spentAt.isBefore(start) && t.spentAt.isBefore(end))
          .toList();
      final spent = monthTxs.fold<int>(0, (s, t) => s + t.amount);
      totalSpent += spent;

      final cap = await spendCapForMonth(m);
      final variance = BudgetVariance(planned: cap, realized: spent);
      final status = variance.statusLabel;
      if (variance.health == BudgetHealth.aman) monthsAman++;
      if (variance.health == BudgetHealth.mepet) monthsMepet++;
      if (variance.health == BudgetHealth.bobol) monthsBobol++;

      spendingTrend.add({
        'month': m,
        'spent': spent,
        'percent': double.parse(variance.percentOfPlan.toStringAsFixed(1)),
        'status': variance.health.name.toUpperCase(),
        'statusLabel': status,
      });
    }

    final worstMonths = [...spendingTrend]
      ..sort(
        (a, b) => ((b['spent'] as int).compareTo(a['spent'] as int)),
      );

    // Leaks: item over plan spend line across months in range.
    final leakAgg = <String, ({String name, String group, int monthsOver, int monthsPresent, int totalOver})>{};
    for (final m in months) {
      final start = monthStart(m);
      final end = monthEndExclusive(m);
      final spendLines = await _db.getPlanSpendLines(m);
      final plannedByItem = {for (final l in spendLines) l.spendingItemId: l.planned};
      final realizedByItem = <String, int>{};
      for (final t in txs) {
        if (t.spentAt.isBefore(start) || !t.spentAt.isBefore(end)) continue;
        realizedByItem[t.spendingItemId] =
            (realizedByItem[t.spendingItemId] ?? 0) + t.amount;
      }
      final itemIds = {...plannedByItem.keys, ...realizedByItem.keys};
      for (final itemId in itemIds) {
        final planned = plannedByItem[itemId] ?? 0;
        final realized = realizedByItem[itemId] ?? 0;
        if (realized <= 0 && planned <= 0) continue;
        final item = itemById[itemId];
        final cat = item == null ? null : catById[item.categoryId];
        final group = cat == null
            ? 'Lainnya'
            : (cat.groupLabel.isEmpty ? cat.groupKey : cat.groupLabel);
        final prev = leakAgg[itemId] ??
            (
              name: item?.name ?? 'Item',
              group: group,
              monthsOver: 0,
              monthsPresent: 0,
              totalOver: 0,
            );
        final over = planned > 0 && realized > planned ? realized - planned : 0;
        leakAgg[itemId] = (
          name: item?.name ?? 'Item',
          group: group,
          monthsOver: prev.monthsOver + (over > 0 ? 1 : 0),
          monthsPresent: prev.monthsPresent + (realized > 0 ? 1 : 0),
          totalOver: prev.totalOver + over,
        );
      }
    }

    final leaks = leakAgg.values
        .where((e) => e.monthsOver > 0)
        .map(
          (e) => {
            'name': e.name,
            'groupLabel': e.group,
            'monthsOver': e.monthsOver,
            'monthsPresent': e.monthsPresent,
            'totalOver': e.totalOver,
          },
        )
        .toList()
      ..sort(
        (a, b) =>
            ((b['totalOver'] as int).compareTo(a['totalOver'] as int)),
      );

    String verdict;
    if (monthsBobol > monthsAman) {
      verdict = 'Bobol';
    } else if (monthsMepet >= monthsAman) {
      verdict = 'Mepet';
    } else {
      verdict = 'Aman';
    }

    final avgSpent = months.isEmpty ? 0.0 : totalSpent / months.length;

    return {
      'summary': {
        'verdictLabel': verdict,
        'monthsAman': monthsAman,
        'monthsMepet': monthsMepet,
        'monthsBobol': monthsBobol,
        'avgSpent': avgSpent.round(),
        'savingRate': 0,
        'savingAchievePct': 0,
      },
      'spendingTrend': spendingTrend,
      'worstMonths': worstMonths.take(3).toList(),
      'leaks': leaks,
    };
  }
}
