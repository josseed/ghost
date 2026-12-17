#!/usr/bin/env bash
# =============================================================================
#  Ghost — release descargable
#  Compila Ghost.app universal (Apple Silicon + Intel) con Sparkle, la firma y arma
#  dist/Ghost-<versión>.dmg (con acceso directo a Aplicaciones) y su .sha256.
#
#  Uso:  scripts/build-release.sh <versión>        p. ej. scripts/build-release.sh 1.1.0
#
#  Firma:
#    sin variables          firma ad-hoc (solo para probar en este Mac)
#    GHOST_SIGN_IDENTITY    "Developer ID Application: …" con hardened runtime
#  Notarización (requiere GHOST_SIGN_IDENTITY), una de las dos:
#    GHOST_NOTARY_PROFILE   perfil de `xcrun notarytool store-credentials`
#    APPLE_API_KEY_PATH + APPLE_API_KEY_ID + APPLE_API_ISSUER   clave .p8 de App Store Connect
# =============================================================================
set -euo pipefail

VERSION="${1:?Uso: scripts/build-release.sh <versión>}"
[[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "Versión inválida: $VERSION (usa X.Y.Z)" >&2; exit 2; }

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DIST="$ROOT/dist"
APP="$DIST/Ghost.app"
DMG="$DIST/Ghost-$VERSION.dmg"
IDENTITY="${GHOST_SIGN_IDENTITY:-}"

NOTARY=()
if [[ -n "${GHOST_NOTARY_PROFILE:-}" ]]; then
  NOTARY=(xcrun notarytool submit --keychain-profile "$GHOST_NOTARY_PROFILE" --wait --timeout 30m)
elif [[ -n "${APPLE_API_KEY_PATH:-}" ]]; then
  : "${APPLE_API_KEY_ID:?}" "${APPLE_API_ISSUER:?}"
  NOTARY=(xcrun notarytool submit --key "$APPLE_API_KEY_PATH" --key-id "$APPLE_API_KEY_ID" --issuer "$APPLE_API_ISSUER" --wait --timeout 30m)
fi
if [[ ${#NOTARY[@]} -gt 0 && -z "$IDENTITY" ]]; then
  echo "Notarizar requiere GHOST_SIGN_IDENTITY (Developer ID)." >&2
  exit 2
fi

step() { printf '\n▸ %s\n' "$*"; }

# 1. Binario universal: una compilación por arquitectura y lipo (no requiere Xcode completo).
step "Compilando Ghost $VERSION (arm64 + x86_64)"
bins=()
helpers=()
for arch in arm64 x86_64; do
  swift build -c release --package-path "$ROOT" --arch "$arch" >&2
  bin_dir="$(swift build -c release --package-path "$ROOT" --arch "$arch" --show-bin-path)"
  helpers+=("$bin_dir/GhostLidService")
  bins+=("$bin_dir/Ghost")
done
# Sparkle.framework de los artefactos de SwiftPM ya es universal: sirve el de cualquier arquitectura.
SPARKLE_SRC="$bin_dir/Sparkle.framework"
[[ -d "$SPARKLE_SRC" ]] || { echo "No se encontró Sparkle.framework en $bin_dir" >&2; exit 1; }

# 2. Bundle
step "Empaquetando Ghost.app"
rm -rf "$APP" "$DMG" "$DMG.sha256"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources" "$APP/Contents/Frameworks"
lipo -create "${bins[@]}" -output "$APP/Contents/MacOS/Ghost"
mkdir -p "$APP/Contents/Library/LaunchDaemons"
cp "$ROOT/Assets/com.kutamma.ghost.lid.plist" "$APP/Contents/Library/LaunchDaemons/"
lipo -create "${helpers[@]}" -output "$APP/Contents/MacOS/GhostLidService"
# Sparkle (actualizaciones). Sus servicios XPC son solo para apps con sandbox; Ghost no lo usa.
SPARKLE="$APP/Contents/Frameworks/Sparkle.framework"
ditto "$SPARKLE_SRC" "$SPARKLE"
rm -rf "$SPARKLE/Versions/B/XPCServices" "$SPARKLE/XPCServices"
cp "$ROOT/Sources/Ghost/Resources/Info.plist" "$APP/Contents/Info.plist"
plutil -replace CFBundleShortVersionString -string "$VERSION" "$APP/Contents/Info.plist"
plutil -replace CFBundleVersion -string "$VERSION" "$APP/Contents/Info.plist"
# Actualizaciones: el appcast del último release, firmado con la clave EdDSA cuya mitad pública
# es Assets/sparkle-public-key.txt (sin clave no hay actualizador, p. ej. en un fork).
ED_KEY="$(tr -d '[:space:]' < "$ROOT/Assets/sparkle-public-key.txt" 2>/dev/null || true)"
if [[ "$ED_KEY" =~ ^[A-Za-z0-9+/]{43}=$ ]]; then
  plist="$APP/Contents/Info.plist"
  plutil -insert SUFeedURL -string "https://github.com/josseed/ghost/releases/latest/download/appcast.xml" "$plist"
  plutil -insert SUPublicEDKey -string "$ED_KEY" "$plist"
  plutil -insert SURequireSignedFeed -bool true "$plist"
  plutil -insert SUVerifyUpdateBeforeExtraction -bool true "$plist"
  plutil -insert SUEnableAutomaticChecks -bool true "$plist"
fi
printf 'APPL????' > "$APP/Contents/PkgInfo"
install -m 755 "$ROOT/bin/ghost" "$APP/Contents/Resources/ghost"

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
iconset="$WORK/AppIcon.iconset"
mkdir -p "$iconset"
for size in 16 32 128 256 512; do
  sips -z "$size" "$size" "$ROOT/Assets/AppIcon.png" --out "$iconset/icon_${size}x${size}.png" >/dev/null
  sips -z $((size * 2)) $((size * 2)) "$ROOT/Assets/AppIcon.png" --out "$iconset/icon_${size}x${size}@2x.png" >/dev/null
done
iconutil -c icns "$iconset" -o "$APP/Contents/Resources/AppIcon.icns"

# 3. Firma, de dentro hacia fuera: ayudantes de Sparkle, el framework y la app.
SIGN=(codesign --force --sign)
if [[ -n "$IDENTITY" ]]; then
  step "Firmando con $IDENTITY"
  SIGN+=("$IDENTITY" --timestamp --options runtime)
else
  step "Firmando ad-hoc (sin GHOST_SIGN_IDENTITY)"
  SIGN+=(-)
fi
"${SIGN[@]}" "$SPARKLE/Versions/B/Autoupdate"
"${SIGN[@]}" "$SPARKLE/Versions/B/Updater.app"
"${SIGN[@]}" "$SPARKLE"
"${SIGN[@]}" --identifier com.kutamma.ghost.lid "$APP/Contents/MacOS/GhostLidService"
"${SIGN[@]}" "$APP"
codesign --verify --strict --deep "$APP"

# 4. Notarizar la app y graparle el ticket (abre sin conexión)
if [[ ${#NOTARY[@]} -gt 0 ]]; then
  step "Notarizando Ghost.app"
  ditto -c -k --keepParent "$APP" "$WORK/Ghost.zip"
  "${NOTARY[@]}" "$WORK/Ghost.zip"
  xcrun stapler staple "$APP"
fi

# 5. DMG: ventana con fondo (scripts/dmg/), la app y un enlace a Aplicaciones para arrastrarla
step "Creando $(basename "$DMG")"
python3 -c 'import sys; sys.exit(sys.version_info < (3, 11))' || { echo "dmgbuild requiere Python 3.11+" >&2; exit 1; }
python3 -m venv "$WORK/venv"
"$WORK/venv/bin/pip" install --quiet --disable-pip-version-check --require-hashes --only-binary :all: \
  -r "$ROOT/scripts/dmg/requirements.txt"
"$WORK/venv/bin/dmgbuild" -s "$ROOT/scripts/dmg/settings.py" -D app="$APP" -D root="$ROOT" \
  -D icon="$APP/Contents/Resources/AppIcon.icns" "Ghost $VERSION" "$DMG" >/dev/null
if [[ -n "$IDENTITY" ]]; then
  codesign --force --timestamp --sign "$IDENTITY" "$DMG"
fi
if [[ ${#NOTARY[@]} -gt 0 ]]; then
  step "Notarizando el DMG"
  "${NOTARY[@]}" "$DMG"
  xcrun stapler staple "$DMG"
  spctl --assess --type open --context context:primary-signature --verbose=2 "$DMG"
  spctl --assess --type execute --verbose=2 "$APP"
fi

(cd "$DIST" && shasum -a 256 "$(basename "$DMG")" > "$(basename "$DMG").sha256")
cat "$DMG.sha256"
echo "Listo: $DMG"
