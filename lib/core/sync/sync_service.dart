import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/transactions/data/transaction_remote_ds.dart';
import '../database/app_database.dart';
import '../network/connectivity_gate.dart';
import '../settings/settings_keys.dart';
import 'sync_status.dart';

class SyncService {
  SyncService({
    required AppDatabase db,
    required TransactionRemoteDs remote,
    required ConnectivityGate connectivityGate,
    required SharedPreferences prefs,
    required String deviceId,
    required bool Function() forceMockOnline,
    required bool Function() isOfflineSession,
  })  : _db = db,
        _remote = remote,
        _gate = connectivityGate,
        _prefs = prefs,
        _deviceId = deviceId,
        _forceMockOnline = forceMockOnline,
        _isOfflineSession = isOfflineSession {
    final raw = _prefs.getString(SettingsKeys.lastSyncAt);
    if (raw != null) {
      _lastSyncAt = DateTime.tryParse(raw);
    }
  }

  final AppDatabase _db;
  final TransactionRemoteDs _remote;
  final ConnectivityGate _gate;
  final SharedPreferences _prefs;
  final String _deviceId;
  final bool Function() _forceMockOnline;
  final bool Function() _isOfflineSession;

  /// Overlap fallback saat server tidak mengirim cursor, untuk menoleransi
  /// perbedaan jam client/server.
  static const _cursorOverlap = Duration(minutes: 2);

  DateTime? _lastSyncAt;
  String? _lastError;
  Future<int>? _activeSync;
  bool _rerunRequested = false;

  DateTime? get lastSyncAt => _lastSyncAt;
  String? get lastError => _lastError;

  Future<SyncUiStatus> currentStatus({required int pendingCount}) async {
    if (_isOfflineSession()) {
      return SyncUiStatus(
        isNetworkUp: true,
        isServerReachable: false,
        pendingCount: 0,
        lastSyncAt: _lastSyncAt,
        lastError: null,
        offlineMode: true,
      );
    }
    final network = await _gate.hasNetwork();
    final server = await _gate.canSync(forceMockOnline: _forceMockOnline());
    return SyncUiStatus(
      isNetworkUp: network,
      isServerReachable: server,
      pendingCount: pendingCount,
      lastSyncAt: _lastSyncAt,
      lastError: _lastError,
    );
  }

  /// Push pending/failed local txs + incremental pull from server.
  ///
  /// Locking + coalescing: panggilan saat sync sedang berjalan tidak
  /// membuang pekerjaan — ia menandai satu putaran ulang dan menunggu
  /// future yang sama selesai.
  Future<int> trySync() {
    if (_isOfflineSession()) {
      _lastError = null;
      return Future.value(0);
    }
    final active = _activeSync;
    if (active != null) {
      _rerunRequested = true;
      return active;
    }
    final future = _runSyncLoop();
    _activeSync = future;
    return future.whenComplete(() {
      _activeSync = null;
    });
  }

  Future<int> _runSyncLoop() async {
    var total = 0;
    do {
      _rerunRequested = false;
      total += await _syncOnce();
    } while (_rerunRequested);
    return total;
  }

  Future<int> _syncOnce() async {
    var synced = 0;
    try {
      final allowed = await _gate.canSync(forceMockOnline: _forceMockOnline());
      if (!allowed) {
        _lastError = 'Sync dilewati: jaringan/server belum siap';
        return 0;
      }

      // Include failed rows in the outbox, then normalize them to pending.
      await _db.requeueFailed();
      final pending = await _db.getPendingTransactions();
      final cursor = _prefs.getString(SettingsKeys.expensesUpdatedSince);

      final result = await _remote.syncPush(
        pending: pending,
        deviceId: _deviceId,
        expensesUpdatedSince: cursor,
      );

      for (final item in result.pushed) {
        await _db.completePush(id: item.clientId, serverId: item.serverId);
        synced++;
      }
      for (final item in result.failed) {
        if (item.clientId.isNotEmpty) {
          await _db.markFailed(item.clientId);
        }
      }

      synced += result.pulledExpenses;

      final now = DateTime.now().toUtc();
      _lastSyncAt = now;
      await _prefs.setString(SettingsKeys.lastSyncAt, now.toIso8601String());
      // Utamakan cursor dari server; fallback ke waktu lokal dengan overlap
      // kecil agar tidak melewatkan perubahan akibat beda jam.
      final nextCursor = result.nextCursor ??
          now.subtract(_cursorOverlap).toIso8601String();
      await _prefs.setString(SettingsKeys.expensesUpdatedSince, nextCursor);

      _lastError = result.failed.isEmpty
          ? null
          : result.failed.map((e) => e.error).join('; ');
      return synced;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        _lastError = 'Belum login / session habis. Login dulu.';
      } else {
        _lastError = e.message ?? e.toString();
      }
      return synced;
    } catch (e) {
      _lastError = e.toString();
      return synced;
    }
  }

  Future<void> pullMasters() async {
    if (_isOfflineSession()) {
      throw StateError('Mode offline — sync master dimatikan');
    }
    final allowed = await _gate.canSync(forceMockOnline: _forceMockOnline());
    if (!allowed) {
      throw StateError('Server tidak reachable');
    }
    final remote = _remote;
    if (remote is ApiTransactionRemoteDs) {
      try {
        await remote.pullMastersOnly();
        final now = DateTime.now().toUtc().toIso8601String();
        await _prefs.setString(SettingsKeys.mastersLastPulled, now);
      } on DioException catch (e) {
        if (e.response?.statusCode == 401) {
          throw StateError('Belum login / session habis. Login dulu.');
        }
        rethrow;
      }
    }
  }
}
