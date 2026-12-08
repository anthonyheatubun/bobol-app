/// Konfigurasi sumber metadata pembaruan APK (GitHub Releases).
///
/// Saat merilis APK baru:
/// 1. Naikkan `version` di pubspec.yaml (mis. `1.0.1+2`).
/// 2. Build APK: `flutter build apk --release`.
/// 3. Buat GitHub Release (tag `v1.0.1`) dan upload:
///    - `bobol-app.apk`
///    - `version.json` (lihat contoh di root repo) dengan `apk_url` ke asset APK.
/// 4. Pastikan [versionJsonUrl] mengarah ke release yang berisi `version.json`
///    (pola `.../latest/download/version.json` mengikuti release terbaru).
abstract final class AppUpdateConfig {
  /// Ganti OWNER/REPO jika nama repositori GitHub berbeda.
  static const versionJsonUrl =
      'https://github.com/anthonyheatubun/bobol-app/releases/latest/download/version.json';
}
