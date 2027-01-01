import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../data/assets_api.dart';
import '../../data/local_reports_builder.dart';
import '../../data/offline_finance_repository.dart';
import '../../data/reports_api.dart';

final reportsApiProvider = Provider<ReportsApi>((ref) {
  return ReportsApi(ref.watch(dioProvider).requireValue);
});

final assetsApiProvider = Provider<AssetsApi>((ref) {
  return AssetsApi(ref.watch(dioProvider).requireValue);
});

/// Semua aset (aktif + nonaktif) untuk layar Kelola aset.
final assetsListProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  return ref.watch(assetsApiProvider).list(includeInactive: true);
});

final localReportsBuilderProvider = Provider<LocalReportsBuilder>((ref) {
  return LocalReportsBuilder(ref.watch(databaseProvider));
});

final offlineFinanceRepositoryProvider =
    Provider<OfflineFinanceRepository>((ref) {
  return OfflineFinanceRepository(ref.watch(databaseProvider));
});

String currentMonthLabel([DateTime? at]) {
  final d = at ?? DateTime.now();
  return '${d.year}-${d.month.toString().padLeft(2, '0')}';
}

final selectedReportMonthProvider =
    StateProvider<String>((ref) => currentMonthLabel());

class ReportBundle {
  const ReportBundle({
    required this.data,
    this.fromCache = false,
  });

  final Map<String, dynamic> data;
  final bool fromCache;
}

Map<String, dynamic>? _readReportCache(Ref ref, String kind, String month) {
  final raw = ref
      .read(sharedPreferencesProvider)
      .getString(SettingsKeys.reportCache(kind, month));
  if (raw == null || raw.isEmpty) return null;
  try {
    return jsonDecode(raw) as Map<String, dynamic>;
  } catch (_) {
    return null;
  }
}

Future<void> _writeReportCache(
  Ref ref,
  String kind,
  String month,
  Map<String, dynamic> data,
) async {
  await ref.read(sharedPreferencesProvider).setString(
        SettingsKeys.reportCache(kind, month),
        jsonEncode(data),
      );
}

Future<ReportBundle> _fetchReport(
  Ref ref, {
  required String kind,
  required String month,
  required Future<Map<String, dynamic>> Function() fetch,
  Future<Map<String, dynamic>> Function()? offlineBuild,
}) async {
  final offline = ref.watch(isOfflineSessionProvider);
  if (offline) {
    if (offlineBuild != null) {
      final data = await offlineBuild();
      return ReportBundle(data: data);
    }
    final cached = _readReportCache(ref, kind, month);
    if (cached != null) {
      return ReportBundle(data: cached, fromCache: true);
    }
    return ReportBundle(
      data: {
        'month': month,
        'offline': true,
        'series': const <dynamic>[],
        'items': const <dynamic>[],
        'categories': const <dynamic>[],
        'message': 'Laporan server tidak tersedia di mode offline',
      },
      fromCache: true,
    );
  }
  try {
    final data = await fetch();
    await _writeReportCache(ref, kind, month, data);
    return ReportBundle(data: data);
  } on DioException catch (e) {
    if (e.response?.statusCode == 401) {
      throw StateError('Belum login / session habis. Login dulu.');
    }
    final cached = _readReportCache(ref, kind, month);
    if (cached != null) return ReportBundle(data: cached, fromCache: true);
    rethrow;
  } catch (_) {
    final cached = _readReportCache(ref, kind, month);
    if (cached != null) return ReportBundle(data: cached, fromCache: true);
    rethrow;
  }
}

final historyProvider =
    FutureProvider.autoDispose<ReportBundle>((ref) async {
  final month = ref.watch(selectedReportMonthProvider);
  final builder = ref.watch(localReportsBuilderProvider);
  return _fetchReport(
    ref,
    kind: 'history',
    month: month,
    fetch: () =>
        ref.watch(reportsApiProvider).history(month: month, grain: 'week'),
    offlineBuild: () => builder.history(month),
  );
});

final planProvider = FutureProvider.autoDispose<ReportBundle>((ref) async {
  final month = ref.watch(selectedReportMonthProvider);
  final builder = ref.watch(localReportsBuilderProvider);
  return _fetchReport(
    ref,
    kind: 'plan',
    month: month,
    fetch: () => ref.watch(reportsApiProvider).plan(month: month),
    offlineBuild: () => builder.plan(month),
  );
});

final wealthProvider = FutureProvider.autoDispose<ReportBundle>((ref) async {
  final month = ref.watch(selectedReportMonthProvider);
  final builder = ref.watch(localReportsBuilderProvider);
  return _fetchReport(
    ref,
    kind: 'wealth',
    month: month,
    fetch: () => ref.watch(reportsApiProvider).wealth(month: month),
    offlineBuild: () => builder.wealth(month),
  );
});

final evaluasiRangeProvider = StateProvider<int>((ref) => 6);

final evaluasiProvider =
    FutureProvider.autoDispose<ReportBundle>((ref) async {
  final month = ref.watch(selectedReportMonthProvider);
  final range = ref.watch(evaluasiRangeProvider);
  final builder = ref.watch(localReportsBuilderProvider);
  return _fetchReport(
    ref,
    kind: 'evaluasi_$range',
    month: month,
    fetch: () =>
        ref.watch(reportsApiProvider).evaluasi(month: month, range: range),
    offlineBuild: () => builder.evaluasi(month: month, range: range),
  );
});
