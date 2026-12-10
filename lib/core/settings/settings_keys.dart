abstract final class SettingsKeys {
  static const baseUrl = 'base_url';
  static const mockServerOnline = 'mock_server_online';
  static const username = 'auth_username';
  static const themeMode = 'theme_mode';
  static const deviceId = 'device_id';
  static const expensesUpdatedSince = 'expenses_updated_since';
  static const lastSyncAt = 'last_sync_at';
  static const mastersLastPulled = 'masters_last_pulled';
  static const dashboardCache = 'dashboard_cache_json';

  /// `offline` | `hybrid` — null/empty = belum login.
  static const sessionType = 'session_type';

  /// Kredensial login lokal (mode offline).
  static const localUsername = 'local_auth_username';
  static const localPasswordHash = 'local_auth_password_hash';
  static const localPasswordSalt = 'local_auth_password_salt';
  static const localSessionActive = 'local_session_active';

  /// Setelah true, login offline berikutnya mempertahankan data lokal user.
  static const offlineWorkspaceInitialized = 'offline_workspace_initialized';

  static String reportCache(String kind, String month) =>
      'report_cache_${kind}_$month';

  static const defaultBaseUrl = 'https://spending.anthonyheatubun.com';
}
