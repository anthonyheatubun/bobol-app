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

### Login saat server down

- Sesi hybrid yang sudah aktif tetap dipertahankan walau server tidak
  terjangkau (hanya HTTP 401 yang mengeluarkan user ke halaman login).
- Login hybrid yang berhasil menyimpan turunan kredensial (hash PBKDF2 di
  secure storage) sehingga saat server down user bisa masuk dengan akun yang
  sama lewat fallback offline, atau memilih **Masuk mode offline** secara
  eksplisit.
- Workspace offline pertama kali tidak di-reset jika masih ada transaksi
  pending/failed yang belum tersinkron.

### Hapus transaksi (tombstone)

- Transaksi yang belum pernah tersinkron dihapus langsung secara lokal.
- Transaksi yang sudah ada di server ditandai tombstone (`deleted_at`) dan
  dikirim di outbox dengan `op: "delete"`; baris baru dihapus permanen setelah
  server mengonfirmasi `pushed`.
- Pull tidak menimpa baris yang masih `pending`/`failed` (termasuk tombstone).

### Keamanan lokal

- Password mode offline: PBKDF2-HMAC-SHA256 (60.000 iterasi, salt acak 16 byte)
  dan disimpan di secure storage (`flutter_secure_storage`), bukan
  SharedPreferences. Kredensial format lama dimigrasikan otomatis saat login.
- Android tidak mengizinkan cleartext HTTP (`usesCleartextTraffic` dihapus).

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

3. Build (pilih salah satu mode):

**A. Token langsung di APK**

```bash
flutter build apk --release \
  --dart-define=BOBOL_GH_RELEASE_TOKEN=$(cat .secrets/gh_release_token)
# Rotasi mulus (dicoba berurutan saat 401/403):
#   --dart-define=BOBOL_GH_RELEASE_TOKENS="$(cat .secrets/gh_release_token_new),$(cat .secrets/gh_release_token)"
cp build/app/outputs/flutter-apk/app-release.apk \
   build/app/outputs/flutter-apk/bobol-app.apk
```

**B. Proxy unduhan (disarankan — PAT tidak ikut ke APK)**

```bash
flutter build apk --release \
  --dart-define=BOBOL_UPDATE_PROXY_URL=https://<worker>.workers.dev \
  --dart-define=BOBOL_UPDATE_PROXY_KEY=<kunci-acak>
cp build/app/outputs/flutter-apk/app-release.apk \
   build/app/outputs/flutter-apk/bobol-app.apk
```

Proxy Worker ada di `tool/update_proxy_worker.js` (Cloudflare Worker). Secret
`GITHUB_TOKEN` (Fine-grained PAT, Contents Read-only ke `bobol-app-releases`)
dan `PROXY_KEY` disimpan di sisi Worker:

```bash
wrangler secret put GITHUB_TOKEN
wrangler secret put PROXY_KEY
wrangler deploy
```

4. Upload ke repo **private** saja:

```bash
bash tool/release_private_apk.sh
```

### Strategi rotasi token / kunci

- **Proxy (rekomendasi):** PAT hanya ada di server Worker. Untuk rotasi,
  set `PROXY_KEY` menjadi `"<kunci_baru>,<kunci_lama>"`, rilis APK dengan
  kunci baru, lalu hapus kunci lama setelah pengguna update. Repository
  GitHub private tetap aman meski APK dibongkar.
- **Token langsung (fallback):** jika tidak memakai proxy, build dengan
  `BOBOL_GH_RELEASE_TOKENS="<baru>,<lama>"` agar app mencoba token baru lalu
  token lama saat GitHub menolak (401/403). Setelah adopsi cukup, cabut token
  lama di GitHub dan hapus `.secrets/gh_release_token` lama. Rotasi berkala
  disarankan tiap rilis besar atau minimal tiap 90 hari.

## Tests / CI

```bash
flutter analyze
flutter test
```
