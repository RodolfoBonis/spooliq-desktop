#!/usr/bin/env bash
# Gera dist/SpoolIQ-<versão>.dmg a partir do build release (flavor production).
#
# Uso: scripts/build_macos_dmg.sh [--skip-build]
#
# Assinatura opcional (sem as variáveis, o app sai com assinatura ad-hoc):
#   MACOS_SIGN_IDENTITY  "Developer ID Application: Nome (TEAMID)" (no keychain)
#   APPLE_API_KEY_PATH, APPLE_API_KEY_ID, APPLE_API_ISSUER_ID  notarização
#                        (chave .p8 da App Store Connect)
set -euo pipefail
cd "$(dirname "$0")/.."

FLUTTER="flutter"
command -v fvm >/dev/null 2>&1 && FLUTTER="fvm flutter"

if [[ "${1:-}" != "--skip-build" ]]; then
  # SENTRY_DSN vazio = Sentry desligado (o app só inicializa com DSN).
  $FLUTTER build macos --release --flavor production -t lib/main_production.dart \
    --dart-define=SENTRY_DSN="${SENTRY_DSN:-}"
fi

APP="build/macos/Build/Products/Release-production/SpoolIQ.app"
VERSION=$(grep '^version:' pubspec.yaml | sed 's/version: //; s/+.*//')
OUT="dist/SpoolIQ-${VERSION}.dmg"
STAGE=$(mktemp -d)
trap 'rm -rf "$STAGE"' EXIT

if [[ -n "${MACOS_SIGN_IDENTITY:-}" ]]; then
  # Hardened runtime + entitlements de release: exigências da notarização.
  # De dentro para fora: só o app recebe os entitlements, não os frameworks.
  sign() { codesign --force --options runtime --timestamp --sign "$MACOS_SIGN_IDENTITY" "$@"; }
  find "$APP/Contents/Frameworks" -mindepth 1 -maxdepth 1 \
    \( -name '*.framework' -o -name '*.dylib' \) -print0 |
    while IFS= read -r -d '' lib; do sign "$lib"; done
  sign --entitlements macos/Runner/Release.entitlements "$APP"
  codesign --verify --deep --strict --verbose=2 "$APP"
fi

mkdir -p dist
cp -R "$APP" "$STAGE/"
ln -s /Applications "$STAGE/Applications"
rm -f "$OUT"
hdiutil create -volname "SpoolIQ" -srcfolder "$STAGE" -ov -format UDZO "$OUT" >/dev/null

if [[ -n "${MACOS_SIGN_IDENTITY:-}" ]]; then
  codesign --force --timestamp --sign "$MACOS_SIGN_IDENTITY" "$OUT"
  if [[ -n "${APPLE_API_KEY_PATH:-}" ]]; then
    xcrun notarytool submit "$OUT" --wait --timeout 30m \
      --key "$APPLE_API_KEY_PATH" --key-id "$APPLE_API_KEY_ID" --issuer "$APPLE_API_ISSUER_ID"
    xcrun stapler staple "$OUT"
    spctl --assess --type open --context context:primary-signature --verbose=2 "$OUT"
  fi
fi
echo "✓ $OUT ($(du -h "$OUT" | cut -f1))"
