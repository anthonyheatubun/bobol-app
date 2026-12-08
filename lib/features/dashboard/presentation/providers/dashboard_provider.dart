import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../data/dashboard_api.dart';

final dashboardApiProvider = Provider<DashboardApi>((ref) {
  return DashboardApi(ref.watch(dioProvider).requireValue);
});

class DashboardDayTotal {
  const DashboardDayTotal({
    required this.date,
    required this.total,
  });

  final DateTime date;
  final double total;

  /// Sen…Min dari tanggal aktual (bukan hardcoded Senin–Minggu).
  String get weekdayLabel {
    const labels = {
      DateTime.monday: 'Sen',
      DateTime.tuesday: 'Sel',
      DateTime.wednesday: 'Rab',
      DateTime.thursday: 'Kam',
      DateTime.friday: 'Jum',
      DateTime.saturday: 'Sab',
      DateTime.sunday: 'Min',
    };
    return labels[date.weekday] ?? '';
  }
}

class DashboardViewData {
  const DashboardViewData({
    required this.month,
    required this.spent,
    required this.remaining,
    required this.monthlyCap,
    required this.percent,
    required this.statusLabel,
    required this.paceLabel,
    required this.paceMessage,
    required this.last7Days,
    required this.breakdown,
    required this.recent,
    this.fromCache = false,
  });

  final String month;
  final double spent;
  final double remaining;
  final double monthlyCap;
  final double percent;
  final String statusLabel;
  final String paceLabel;
  final String paceMessage;

  /// Oldest → newest (hari ini di index terakhir / kanan chart).
  final List<DashboardDayTotal> last7Days;
  final List<({String label, double total, double percent})> breakdown;
  final List<
      ({
        String name,
        String category,
        double amount,
        String spentAt,
      })> recent;
  final bool fromCache;

  List<double> get dailyTotals => last7Days.map((d) => d.total).toList();
}

DashboardViewData _parseDashboard(
  Map<String, dynamic> raw, {
  bool fromCache = false,
}) {
  final pace = raw['pace'] as Map<String, dynamic>? ?? {};
  final last7 = raw['last7Days'] as List<dynamic>? ?? const [];
  final breakdownRaw = raw['breakdown'] as List<dynamic>? ?? const [];
  final recentRaw = raw['recent'] as List<dynamic>? ?? const [];

  final parsedDays = <DashboardDayTotal>[];
  for (final item in last7) {
    if (item is! Map) continue;
    final dateRaw = item['date']?.toString();
    final parsed = dateRaw == null ? null : DateTime.tryParse(dateRaw);
    if (parsed == null) continue;
    parsedDays.add(
      DashboardDayTotal(
        date: DateTime(parsed.year, parsed.month, parsed.day),
        total: (item['total'] as num?)?.toDouble() ?? 0,
      ),
    );
  }
  parsedDays.sort((a, b) => a.date.compareTo(b.date));

  return DashboardViewData(
    month: (raw['month'] as String?) ?? '',
    spent: (raw['spent'] as num?)?.toDouble() ?? 0,
    remaining: (raw['remaining'] as num?)?.toDouble() ?? 0,
    monthlyCap: (raw['monthlyCap'] as num?)?.toDouble() ?? 0,
    percent: (raw['percent'] as num?)?.toDouble() ?? 0,
    statusLabel: (raw['statusLabel'] as String?) ?? '-',
    paceLabel: (pace['label'] as String?) ?? '',
    paceMessage: (pace['message'] as String?) ?? '',
    last7Days: parsedDays,
    breakdown: breakdownRaw.map((rawItem) {
      final b = rawItem as Map<String, dynamic>;
      return (
        label: (b['label'] as String?) ?? '-',
        total: (b['total'] as num?)?.toDouble() ?? 0,
        percent: (b['percentOfSpent'] as num?)?.toDouble() ?? 0,
      );
    }).toList(),
    recent: recentRaw.take(8).map((rawItem) {
      final t = rawItem as Map<String, dynamic>;
      final item = t['spendingItem'] as Map<String, dynamic>?;
      final cat = t['category'] as Map<String, dynamic>?;
      return (
        name: (item?['name'] as String?) ?? '-',
        category: (cat?['name'] as String?) ?? '',
        amount: (t['amount'] as num?)?.toDouble() ?? 0,
        spentAt: (t['spentAt'] as String?) ?? '',
      );
    }).toList(),
    fromCache: fromCache,
  );
}

DashboardViewData? _readCachedDashboard(Ref ref) {
  final raw =
      ref.read(sharedPreferencesProvider).getString(SettingsKeys.dashboardCache);
  if (raw == null || raw.isEmpty) return null;
  try {
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return _parseDashboard(map, fromCache: true);
  } catch (_) {
    return null;
  }
}

Future<void> _writeCachedDashboard(Ref ref, Map<String, dynamic> raw) async {
  await ref.read(sharedPreferencesProvider).setString(
        SettingsKeys.dashboardCache,
        jsonEncode(raw),
      );
}

final dashboardRemoteProvider =
    FutureProvider.autoDispose<DashboardViewData>((ref) async {
  try {
    final raw = await ref.watch(dashboardApiProvider).fetch();
    await _writeCachedDashboard(ref, raw);
    return _parseDashboard(raw);
  } on DioException catch (e) {
    if (e.response?.statusCode == 401) {
      throw StateError('Belum login / session habis. Login dulu.');
    }
    final cached = _readCachedDashboard(ref);
    if (cached != null) return cached;
    rethrow;
  } catch (_) {
    final cached = _readCachedDashboard(ref);
    if (cached != null) return cached;
    rethrow;
  }
});
