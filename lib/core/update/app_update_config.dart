/// Konfigurasi pembaruan APK dari **private** GitHub Releases.
///
/// Source code boleh di repo public (`bobol-app`). Artifact APK hanya di repo
/// private [`releasesRepo`] dan diunduh lewat GitHub API.
///
/// Dua mode distribusi:
///
/// 1. **Token langsung** (default, tanpa proxy)
///    Sisipkan PAT read-only saat build:
///    ```bash
///    flutter build apk --release \
///      --dart-define=BOBOL_GH_RELEASE_TOKEN=github_pat_...
///    ```
///    Untuk rotasi mulus, beberapa token bisa dipisah koma lewat
///    `BOBOL_GH_RELEASE_TOKENS` (dicoba berurutan saat 401/403):
///    ```bash
///    --dart-define=BOBOL_GH_RELEASE_TOKENS=github_pat_new,github_pat_old
///    ```
///
/// 2. **Proxy unduhan** (disarankan — PAT tidak ikut ke APK)
///    ```bash
///    --dart-define=BOBOL_UPDATE_PROXY_URL=https://bobol-update.example.workers.dev \
///    --dart-define=BOBOL_UPDATE_PROXY_KEY=secret-acak
///    ```
///    Proxy (lihat `tool/update_proxy_worker.js`) memegang PAT GitHub di
///    sisi server dan memverifikasi `X-Bobol-Key`. Rotasi key cukup di server
///    + rebuild ATAU gunakan key lama/new di proxy selama masa transisi.
abstract final class AppUpdateConfig {
  static const owner = 'anthonyheatubun';

  /// Repo private khusus artifact (APK + version.json).
  static const releasesRepo = 'bobol-app-releases';

  static const versionAssetName = 'version.json';
  static const defaultApkAssetName = 'bobol-app.apk';

  /// Token tunggal (kompatibel dengan build lama).
  static const releaseToken = String.fromEnvironment(
    'BOBOL_GH_RELEASE_TOKEN',
  );

  /// Daftar token dipisah koma untuk rotasi (prioritas dicoba berurutan).
  static const releaseTokensRaw = String.fromEnvironment(
    'BOBOL_GH_RELEASE_TOKENS',
  );

  /// Base URL proxy unduhan (tanpa slash akhir). Kosong = langsung ke GitHub.
  static const proxyBaseUrl = String.fromEnvironment(
    'BOBOL_UPDATE_PROXY_URL',
  );

  /// Kunci bersama untuk proxy (opsional, dikirim via `X-Bobol-Key`).
  static const proxyKey = String.fromEnvironment(
    'BOBOL_UPDATE_PROXY_KEY',
  );

  static const proxyKeyHeader = 'X-Bobol-Key';

  static bool get usesProxy => proxyBaseUrl.trim().isNotEmpty;

  static String get _apiBase {
    if (usesProxy) return proxyBaseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    return 'https://api.github.com';
  }

  static List<String> get releaseTokens => parseTokenList(
        '$releaseToken,$releaseTokensRaw',
      );

  static List<String> parseTokenList(String raw) {
    final seen = <String>{};
    final result = <String>[];
    for (final part in raw.split(',')) {
      final token = part.trim();
      if (token.isNotEmpty && seen.add(token)) result.add(token);
    }
    return result;
  }

  static bool get hasReleaseToken => usesProxy || releaseTokens.isNotEmpty;

  static String get latestReleaseApiUrl => usesProxy
      ? '$_apiBase/releases/latest'
      : 'https://api.github.com/repos/$owner/$releasesRepo/releases/latest';

  static String assetDownloadApiUrl(int assetId) => usesProxy
      ? '$_apiBase/releases/assets/$assetId'
      : 'https://api.github.com/repos/$owner/$releasesRepo/releases/assets/$assetId';
}
