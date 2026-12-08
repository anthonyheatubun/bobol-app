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

## Pembaruan APK (private GitHub Releases)

- **Public:** repo ini (`bobol-app`) — source saja, **tanpa** APK di Releases.
- **Private:** [`bobol-app-releases`](https://github.com/anthonyheatubun/bobol-app-releases) — `bobol-app.apk` + `version.json`.
- App mengunduh lewat GitHub API + fine-grained PAT, lalu menolak APK yang **signing certificate**-nya tidak cocok dengan app terpasang.

### Token (wajib untuk build yang bisa Cek Pembaruan)

1. Buat Fine-grained PAT: https://github.com/settings/personal-access-tokens/new  
   - Resource owner: akun Anda  
   - Repository access: only `bobol-app-releases`  
   - Permissions: **Contents → Read-only**
2. Simpan lokal (jangan commit):

```bash
mkdir -p .secrets
echo 'github_pat_...' > .secrets/gh_release_token
```

3. Build:

```bash
flutter build apk --release \
  --dart-define=BOBOL_GH_RELEASE_TOKEN=$(cat .secrets/gh_release_token)
cp build/app/outputs/flutter-apk/app-release.apk \
   build/app/outputs/flutter-apk/bobol-app.apk
```

4. Upload ke repo **private** saja:

```bash
bash tool/release_private_apk.sh
```

## Tests / CI

```bash
flutter analyze
flutter test
```
