/// Konfigurasi pembaruan APK dari **private** GitHub Releases.
///
/// Source code boleh di repo public (`bobol-app`). Artifact APK hanya di repo
/// private [`releasesRepo`] dan diunduh lewat GitHub API + token baca-saja.
///
/// Token **jangan di-commit**. Sisipkan saat build:
/// ```bash
/// flutter build apk --release \
///   --dart-define=BOBOL_GH_RELEASE_TOKEN=github_pat_...
/// ```
///
/// Token: Fine-grained PAT → Contents: Read pada repo `bobol-app-releases` saja.
abstract final class AppUpdateConfig {
  static const owner = 'anthonyheatubun';

  /// Repo private khusus artifact (APK + version.json).
  static const releasesRepo = 'bobol-app-releases';

  static const versionAssetName = 'version.json';
  static const defaultApkAssetName = 'bobol-app.apk';

  /// Token baca-saja (dari `--dart-define=BOBOL_GH_RELEASE_TOKEN=...`).
  static const releaseToken = String.fromEnvironment(
    'BOBOL_GH_RELEASE_TOKEN',
  );

  static bool get hasReleaseToken => releaseToken.trim().isNotEmpty;

  static String get latestReleaseApiUrl =>
      'https://api.github.com/repos/$owner/$releasesRepo/releases/latest';

  static String assetDownloadApiUrl(int assetId) =>
      'https://api.github.com/repos/$owner/$releasesRepo/releases/assets/$assetId';
}
