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

  static String reportCache(String kind, String month) =>
      'report_cache_${kind}_$month';

  static const defaultBaseUrl = 'https://spending.anthonyheatubun.com';
}
