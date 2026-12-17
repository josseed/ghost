#!/usr/bin/env bash
# =============================================================================
#  Ghost — desinstalador
#  Cierra Ghost (liberando sus aserciones de energía), quita el inicio automático,
#  borra Ghost.app, el comando `ghost`, la línea de PATH que añadió install.sh y la
#  autorización del servicio de energía. Avisa si queda una regla antigua.
#
#  Uso:  ./uninstall.sh [--purge]
#        --purge  borra también las preferencias (atajo, triggers, umbrales…)
#
#  Requiere confirmación en Ghost. Si algo requiere sudo, lo indica
#  con el comando exacto para ejecutarlo a mano.
# =============================================================================
set -euo pipefail

APP_NAME="Ghost"
BUNDLE_ID="com.kutamma.ghost"
LEGACY_BUNDLE_ID="dev.ghost.Ghost"
PROC_PATTERN="$APP_NAME.app/Contents/MacOS/$APP_NAME([[:space:]]|$)"
LSREGISTER="/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister"
PATH_MARKER_BEGIN="# >>> ghost cli >>>"
PATH_MARKER_END="# <<< ghost cli <<<"
PURGE=0

for arg in "$@"; do
  case "$arg" in
    --purge) PURGE=1 ;;
    -h|--help) sed -n '3,11p' "$0" | sed -E 's/^# ?//'; exit 0 ;;
    *) printf 'Argumento desconocido: %s\n' "$arg" >&2; exit 2 ;;
  esac
done

ok()   { printf '  \033[32m✔\033[0m %s\n' "$*"; }
warn() { printf '  \033[33m⚠\033[0m %s\n' "$*"; }
MANUAL_STEPS=()

remove_path() {
  local target="$1"
  if rm -rf "$target" 2>/dev/null && [ ! -e "$target" ] && [ ! -L "$target" ]; then
    ok "Eliminado $target"
  elif sudo -n true 2>/dev/null && sudo rm -rf "$target"; then
    ok "Eliminado $target (sudo)"
  else
    warn "No se pudo eliminar $target"
    MANUAL_STEPS+=("sudo rm -rf \"$target\"")
  fi
}

printf '\033[1;35m👻 Desinstalando Ghost\033[0m\n'

[ "$(uname -s)" = "Darwin" ] || { echo "Este script es solo para macOS." >&2; exit 10; }

APPS=()
for candidate in "/Applications/$APP_NAME.app" "$HOME/Applications/$APP_NAME.app"; do
  [ -d "$candidate" ] && APPS+=("$candidate")
done

# 1. Quitar inicio automático y cerrar la app. Si no está abierta, se lanza un instante
#    en segundo plano solo para que se dé de baja de Ítems de inicio y se cierre.
if [ "${#APPS[@]}" -gt 0 ] || pgrep -f "$PROC_PATTERN" >/dev/null 2>&1; then
  echo "Confirma la desinstalación en Ghost. Desactiva antes el modo tapa cerrada."
  open -g "ghost://prepare-uninstall" || exit 1
  sleep 1
  for _ in $(seq 1 240); do
    pgrep -f "$PROC_PATTERN" >/dev/null 2>&1 || break
    sleep 0.25
  done
  if pgrep -f "$PROC_PATTERN" >/dev/null 2>&1 || [ -e /private/var/db/com.kutamma.ghost.lid.active ]; then
    warn "Ghost o su servicio continúan activos. Se cancela la desinstalación."
    exit 1
  fi
  ok "Ghost cerrado y retirado del inicio de sesión"
fi

# 1b. Nunca eliminar una regla sin comprobar su contenido.
if [ -e /etc/sudoers.d/ghost ]; then
  warn "Queda una regla antigua. Comprueba el reposo y revisa /etc/sudoers.d/ghost antes de retirarla."
  MANUAL_STEPS+=("sudo visudo -f /etc/sudoers.d/ghost")
fi

# 2. App
if [ "${#APPS[@]}" -eq 0 ]; then
  ok "Ghost.app no estaba instalada"
else
  for app in "${APPS[@]}"; do
    [ -x "$LSREGISTER" ] && "$LSREGISTER" -u "$app" >/dev/null 2>&1 || true
    remove_path "$app"
  done
fi

# 3. CLI (solo enlaces que apuntan a Ghost.app)
for link in /usr/local/bin/ghost "$HOME/.local/bin/ghost"; do
  if [ -L "$link" ]; then
    case "$(readlink "$link")" in
      *"$APP_NAME.app/Contents/Resources/ghost") remove_path "$link" ;;
      *) warn "$link no pertenece a Ghost; se deja intacto" ;;
    esac
  fi
done

# 4. Línea de PATH añadida por install.sh
for rc in "$HOME/.zshrc" "$HOME/.bash_profile"; do
  if [ -f "$rc" ] && grep -qF "$PATH_MARKER_BEGIN" "$rc"; then
    sed -i '' "/^$PATH_MARKER_BEGIN\$/,/^$PATH_MARKER_END\$/d" "$rc"
    ok "Quitada la línea de PATH de $rc"
  fi
done

# 5. Estado y (opcional) preferencias
rm -rf "$HOME/Library/Application Support/Ghost"
ok "Eliminado el archivo de estado"
if [ "$PURGE" -eq 1 ]; then
  for id in "$BUNDLE_ID" "$LEGACY_BUNDLE_ID"; do
    defaults delete "$id" >/dev/null 2>&1 || true
    rm -f "$HOME/Library/Preferences/$id.plist"
  done
  ok "Preferencias eliminadas"
fi

if [ "${#MANUAL_STEPS[@]}" -gt 0 ]; then
  printf '\n\033[33mPasos pendientes (requieren contraseña de administrador):\033[0m\n'
  for cmd in "${MANUAL_STEPS[@]}"; do
    printf '  %s\n' "$cmd"
  done
  exit 1
fi

printf '\n\033[32m✔ Ghost desinstalado.\033[0m El Mac vuelve a su gestión de energía normal.\n'
