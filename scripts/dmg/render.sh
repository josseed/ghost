#!/usr/bin/env bash
# Exporta scripts/dmg/background.html a Assets/dmg/background.png (640×400) y
# background@2x.png (1280×800). Ejecútalo tras cambiar el fondo; requiere Google Chrome
# (CHROME=… para usar otro).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
CHROME="${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"
OUT="$ROOT/Assets/dmg"
mkdir -p "$OUT"

for scale in 1 2; do
  name="background.png"
  [[ $scale -eq 2 ]] && name="background@2x.png"
  "$CHROME" --headless=new --disable-gpu --hide-scrollbars --force-color-profile=srgb \
    --force-device-scale-factor="$scale" --window-size=640,400 \
    --screenshot="$OUT/$name" "file://$ROOT/scripts/dmg/background.html" >/dev/null 2>&1
  size="$(sips -g pixelWidth -g pixelHeight "$OUT/$name" | awk '/pixel/ { printf "%s ", $2 }')"
  [[ "$size" == "$((640 * scale)) $((400 * scale)) " ]] || { echo "$name mide $size" >&2; exit 1; }
  echo "Escrito Assets/dmg/$name"
done
