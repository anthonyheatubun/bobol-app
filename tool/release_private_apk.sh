#!/usr/bin/env bash
# Upload APK + version.json ke private repo bobol-app-releases.
# Source tetap di bobol-app (public); artifact tidak publik.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

OWNER="${BOBOL_GH_OWNER:-anthonyheatubun}"
RELEASES_REPO="${BOBOL_GH_RELEASES_REPO:-bobol-app-releases}"
APK_SRC="${1:-build/app/outputs/flutter-apk/bobol-app.apk}"
VERSION_JSON="${2:-version.json}"

if [[ ! -f "$APK_SRC" ]]; then
  echo "APK tidak ditemukan: $APK_SRC" >&2
  echo "Build dulu: flutter build apk --release --dart-define=BOBOL_GH_RELEASE_TOKEN=..." >&2
  exit 1
fi
if [[ ! -f "$VERSION_JSON" ]]; then
  echo "version.json tidak ditemukan: $VERSION_JSON" >&2
  exit 1
fi

VERSION_NAME="$(python3 - <<PY
import json
print(json.load(open("$VERSION_JSON"))["version_name"])
PY
)"
TAG="v${VERSION_NAME}"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
cp "$APK_SRC" "$TMP/bobol-app.apk"
cp "$VERSION_JSON" "$TMP/version.json"

NOTES="$(python3 - <<PY
import json
info = json.load(open("$VERSION_JSON"))
print(f"Bobol {info['version_name']} (build {info['build_number']})")
print()
print(info.get("changelog") or "")
PY
)"

if gh release view "$TAG" --repo "$OWNER/$RELEASES_REPO" >/dev/null 2>&1; then
  echo "Release $TAG sudah ada — menghapus lalu membuat ulang..."
  gh release delete "$TAG" --repo "$OWNER/$RELEASES_REPO" --yes
fi

gh release create "$TAG" \
  "$TMP/bobol-app.apk" \
  "$TMP/version.json" \
  --repo "$OWNER/$RELEASES_REPO" \
  --title "$TAG" \
  --notes "$NOTES"

echo "OK: private release $TAG di https://github.com/$OWNER/$RELEASES_REPO/releases/tag/$TAG"
echo "Pastikan APK tidak di-upload ke repo public bobol-app."
