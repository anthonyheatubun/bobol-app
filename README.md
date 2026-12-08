# Bobol

Offline-first Flutter companion for [spending.anthonyheatubun.com](https://spending.anthonyheatubun.com).

## Stack

- Flutter + Material 3 (`flex_color_scheme`)
- Riverpod
- Drift (SQLite) — local source of truth for expenses & masters cache
- Dio + cookie auth against the live spending API
- Incremental `/api/sync` push/pull
- `fl_chart` + Phosphor icons

## Run

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

## Offline + sync

1. Login once (session cookie persisted)
2. Add transactions anytime — saved locally as `pending`
3. Sync runs after save, pull-to-refresh, or **Settings → Sync now**
4. Failed rows are re-queued on the next sync
5. Pull cursor (`expensesUpdatedSince`) is stored so later syncs are incremental
6. Dashboard falls back to the last cached snapshot when offline

Debug-only: **Force sync without health** skips `/api/health` (hidden in release builds).

## Pembaruan APK (GitHub Releases)

Tombol **Pengaturan → Cek Pembaruan** membaca `version.json` dari release terbaru:

`https://github.com/anthonyheatubun/bobol-app/releases/latest/download/version.json`

Saat merilis:

1. Naikkan `version` di `pubspec.yaml` (mis. `1.0.1+2` → `version_name` + `build_number`)
2. `flutter build apk --release`
3. Buat GitHub Release, upload `bobol-app.apk` dan `version.json` (lihat contoh di root)
4. Pastikan `apk_url` di `version.json` mengarah ke asset APK release tersebut
5. Sesuaikan URL di `lib/core/update/app_update_config.dart` jika nama repo berbeda

## Tests / CI

```bash
flutter analyze
flutter test
```

GitHub Actions runs analyze + test on push/PR.
