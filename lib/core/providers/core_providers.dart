import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../features/masters/data/masters_remote_ds.dart';
import '../../features/masters/data/masters_repository.dart';
import '../../features/transactions/data/transaction_local_ds.dart';
import '../../features/transactions/data/transaction_remote_ds.dart';
import '../../features/transactions/data/transaction_repository_impl.dart';
import '../../features/transactions/domain/transaction_repository.dart';
import '../auth/auth_service.dart';
import '../auth/local_auth_service.dart';
import '../auth/session_type.dart';
import '../database/app_database.dart';
import '../network/connectivity_gate.dart';
import '../network/dio_client.dart';
import '../settings/settings_keys.dart';
import '../sync/sync_service.dart';
import '../sync/sync_status.dart';
import '../update/app_update_service.dart';

export '../auth/session_type.dart';
export '../settings/settings_keys.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
});

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final baseUrlProvider =
    StateNotifierProvider<BaseUrlController, String>((ref) {
  return BaseUrlController(ref.watch(sharedPreferencesProvider));
});

class BaseUrlController extends StateNotifier<String> {
  BaseUrlController(this._prefs) : super(_resolveInitial(_prefs));

  final SharedPreferences _prefs;

  static String _resolveInitial(SharedPreferences prefs) {
    final saved = prefs.getString(SettingsKeys.baseUrl);
    // Prefer public spending URL; migrate local tunnel / emulator aliases.
    if (saved == null ||
        saved.contains('10.0.2.2') ||
        saved.contains('127.0.0.1') ||
        saved.contains('localhost')) {
      // Persist migration so later reads (and old APK prefs) stay on public URL.
      prefs.setString(SettingsKeys.baseUrl, SettingsKeys.defaultBaseUrl);
      return SettingsKeys.defaultBaseUrl;
    }
    return saved;
  }

  Future<void> setBaseUrl(String value) async {
    final trimmed = value.trim();
    state = trimmed.isEmpty ? SettingsKeys.defaultBaseUrl : trimmed;
    await _prefs.setString(SettingsKeys.baseUrl, state);
  }
}

final themeModeProvider =
    StateNotifierProvider<ThemeModeController, ThemeMode>((ref) {
  return ThemeModeController(ref.watch(sharedPreferencesProvider));
});

class ThemeModeController extends StateNotifier<ThemeMode> {
  ThemeModeController(this._prefs) : super(_read(_prefs));

  final SharedPreferences _prefs;

  static ThemeMode _read(SharedPreferences prefs) {
    switch (prefs.getString(SettingsKeys.themeMode)) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> setMode(ThemeMode mode) async {
    state = mode;
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await _prefs.setString(SettingsKeys.themeMode, value);
  }
}

final authUsernameProvider =
    StateNotifierProvider<AuthUsernameController, String>((ref) {
  return AuthUsernameController(ref.watch(sharedPreferencesProvider));
});

class AuthUsernameController extends StateNotifier<String> {
  AuthUsernameController(this._prefs)
      : super(_prefs.getString(SettingsKeys.username) ?? '');

  final SharedPreferences _prefs;

  Future<void> setUsername(String value) async {
    state = value.trim();
    await _prefs.setString(SettingsKeys.username, state);
  }
}

/// Sesi aktif: offline (lokal) / hybrid (server) / null (belum login).
final sessionTypeProvider =
    StateNotifierProvider<SessionTypeController, SessionType?>((ref) {
  return SessionTypeController(ref.watch(sharedPreferencesProvider));
});

class SessionTypeController extends StateNotifier<SessionType?> {
  SessionTypeController(this._prefs) : super(_read(_prefs));

  final SharedPreferences _prefs;

  static SessionType? _read(SharedPreferences prefs) {
    final type = SessionType.tryParse(prefs.getString(SettingsKeys.sessionType));
    if (type == SessionType.offline) {
      final active = prefs.getBool(SettingsKeys.localSessionActive) ?? false;
      return active ? SessionType.offline : null;
    }
    return type;
  }

  Future<void> setSession(SessionType type) async {
    state = type;
    await _prefs.setString(SettingsKeys.sessionType, type.storageValue);
    if (type.isOffline) {
      await _prefs.setBool(SettingsKeys.localSessionActive, true);
    }
  }

  Future<void> clear() async {
    state = null;
    await _prefs.remove(SettingsKeys.sessionType);
    await _prefs.setBool(SettingsKeys.localSessionActive, false);
  }
}

final localAuthServiceProvider = Provider<LocalAuthService>((ref) {
  return LocalAuthService(
    ref.watch(sharedPreferencesProvider),
    SecureSecretStore(),
  );
});

final isOfflineSessionProvider = Provider<bool>((ref) {
  return ref.watch(sessionTypeProvider)?.isOffline ?? false;
});

final isHybridSessionProvider = Provider<bool>((ref) {
  return ref.watch(sessionTypeProvider)?.isHybrid ?? false;
});

final mockServerOnlineProvider =
    StateNotifierProvider<MockServerOnlineController, bool>((ref) {
  return MockServerOnlineController(ref.watch(sharedPreferencesProvider));
});

class MockServerOnlineController extends StateNotifier<bool> {
  MockServerOnlineController(this._prefs)
      : super(
          kDebugMode &&
              (_prefs.getBool(SettingsKeys.mockServerOnline) ?? false),
        );

  final SharedPreferences _prefs;

  Future<void> setOnline(bool value) async {
    if (!kDebugMode) {
      state = false;
      await _prefs.setBool(SettingsKeys.mockServerOnline, false);
      return;
    }
    state = value;
    await _prefs.setBool(SettingsKeys.mockServerOnline, value);
  }
}

final deviceIdProvider = Provider<String>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  final existing = prefs.getString(SettingsKeys.deviceId);
  if (existing != null && existing.isNotEmpty) return existing;
  final id = const Uuid().v4();
  // Fire-and-forget persist; next read will hit cache.
  prefs.setString(SettingsKeys.deviceId, id);
  return id;
});

/// Bumped by Dio on HTTP 401 so auth redirects without a provider cycle.
final authSessionTickProvider = StateProvider<int>((ref) => 0);

final dioProvider = FutureProvider<Dio>((ref) async {
  final baseUrl = ref.watch(baseUrlProvider);
  return createDioClient(
    baseUrl: baseUrl,
    onUnauthorized: () {
      ref.read(authSessionTickProvider.notifier).state++;
    },
  );
});

final authServiceProvider = Provider<AuthService>((ref) {
  final dio = ref.watch(dioProvider).requireValue;
  return AuthService(dio);
});

final connectivityGateProvider = Provider<ConnectivityGate>((ref) {
  return ConnectivityGate(
    dio: () => ref.read(dioProvider).requireValue,
  );
});

final transactionRemoteDsProvider = Provider<TransactionRemoteDs>((ref) {
  final dio = ref.watch(dioProvider).requireValue;
  return ApiTransactionRemoteDs(dio, ref.watch(databaseProvider));
});

final transactionLocalDsProvider = Provider<TransactionLocalDs>((ref) {
  return TransactionLocalDs(ref.watch(databaseProvider));
});

final syncServiceProvider = Provider<SyncService>((ref) {
  return SyncService(
    db: ref.watch(databaseProvider),
    remote: ref.watch(transactionRemoteDsProvider),
    connectivityGate: ref.watch(connectivityGateProvider),
    prefs: ref.watch(sharedPreferencesProvider),
    deviceId: ref.watch(deviceIdProvider),
    forceMockOnline: () => ref.read(mockServerOnlineProvider),
    isOfflineSession: () => ref.read(sessionTypeProvider)?.isOffline ?? false,
  );
});

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return TransactionRepositoryImpl(
    local: ref.watch(transactionLocalDsProvider),
    syncService: ref.watch(syncServiceProvider),
    isOfflineSession: () => ref.read(sessionTypeProvider)?.isOffline ?? false,
  );
});

final pendingCountProvider = StreamProvider<int>((ref) {
  return ref.watch(transactionRepositoryProvider).watchPendingCount();
});

final spendingItemsProvider = StreamProvider((ref) {
  return ref.watch(databaseProvider).watchSpendingItems();
});

final categoriesProvider = StreamProvider((ref) {
  return ref.watch(databaseProvider).watchCategories();
});

final spendingGroupsProvider = StreamProvider((ref) {
  return ref.watch(databaseProvider).watchActiveSpendingGroups();
});

final mastersRemoteDsProvider = Provider<MastersRemoteDs>((ref) {
  final dio = ref.watch(dioProvider).requireValue;
  final remote = ref.watch(transactionRemoteDsProvider);
  if (remote is! ApiTransactionRemoteDs) {
    throw StateError('Masters membutuhkan ApiTransactionRemoteDs');
  }
  return MastersRemoteDs(dio, ref.watch(databaseProvider), remote);
});

final mastersRepositoryProvider = Provider<MastersRepository>((ref) {
  return MastersRepository(
    db: ref.watch(databaseProvider),
    remote: ref.watch(mastersRemoteDsProvider),
    isOfflineSession: () => ref.read(sessionTypeProvider)?.isOffline ?? false,
  );
});

final mastersLastPulledProvider = StateProvider<DateTime?>((ref) {
  final raw =
      ref.watch(sharedPreferencesProvider).getString(SettingsKeys.mastersLastPulled);
  if (raw == null) return null;
  return DateTime.tryParse(raw);
});

final syncUiStatusProvider = FutureProvider<SyncUiStatus>((ref) async {
  final session = ref.watch(sessionTypeProvider);
  if (session?.isOffline ?? false) {
    return const SyncUiStatus(
      isNetworkUp: true,
      isServerReachable: false,
      pendingCount: 0,
      offlineMode: true,
    );
  }
  final pending = await ref.watch(pendingCountProvider.future);
  ref.watch(mockServerOnlineProvider);
  ref.watch(baseUrlProvider);
  return ref.watch(syncServiceProvider).currentStatus(pendingCount: pending);
});

final authLoggedInProvider = FutureProvider<bool>((ref) async {
  final session = ref.watch(sessionTypeProvider);
  if (session == null) {
    // Migrasi build lama: cookie server masih valid → anggap hybrid.
    try {
      ref.watch(baseUrlProvider);
      ref.watch(authSessionTickProvider);
      await ref.watch(dioProvider.future);
      final state = await ref.read(authServiceProvider).checkSessionState();
      if (state == AuthSessionState.loggedIn) {
        Future.microtask(() {
          ref.read(sessionTypeProvider.notifier).setSession(SessionType.hybrid);
        });
        return true;
      }
    } catch (_) {}
    return false;
  }
  if (session.isOffline) {
    return ref.read(localAuthServiceProvider).hasLocalSession;
  }
  ref.watch(baseUrlProvider);
  ref.watch(authSessionTickProvider);
  await ref.watch(dioProvider.future);
  final state = await ref.read(authServiceProvider).checkSessionState();
  // Server down/tidak terjangkau: pertahankan sesi hybrid (data lokal tetap
  // bisa dipakai, sync otomatis dilewati oleh ConnectivityGate). Hanya 401
  // yang mengeluarkan user ke halaman login.
  if (state == AuthSessionState.unreachable) return true;
  return state == AuthSessionState.loggedIn;
});

final appUpdateServiceProvider = Provider<AppUpdateService>((ref) {
  return AppUpdateService();
});
