#!/usr/bin/env bash
# Instala b-terminal para tu usuario (no necesita sudo).
set -euo pipefail
cd "$(dirname "$0")"
CFG="${XDG_CONFIG_HOME:-$HOME/.config}/b-terminal"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
BIN="$HOME/.local/bin/b-terminal"
LAYOUT="latam" SET_DEFAULT=0 BASHRC=1

usage() { cat <<'U'
Uso: ./install.sh [opciones]
  --layout latam|us|ARCHIVO.json   Teclado para las pistas de la barra (por defecto: latam)
  --set-default                    Usarla como terminal predeterminada de KDE
  --no-bashrc                      No activar el autocompletado mejorado de bash
  -h, --help                       Mostrar esta ayuda
U
}
while [[ $# -gt 0 ]]; do
  case $1 in
    --layout) LAYOUT=${2:?falta el valor de --layout}; shift 2 ;;
    --set-default) SET_DEFAULT=1; shift ;;
    --no-bashrc) BASHRC=0; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Opción desconocida: $1"; usage; exit 1 ;;
  esac
done
ok()  { printf '\e[1;32m✓\e[0m %s\n' "$*"; }
die() { printf '\e[1;31m✗\e[0m %s\n' "$*" >&2; exit 1; }

# 1. Compilar
./build.sh || die "No se pudo compilar. ¿Ejecutaste antes ./scripts/instalar-dependencias.sh ?"
install -Dm755 build/b-terminal "$BIN"
"$BIN" --check || die "El motor de Konsole no carga. En Ubuntu instala el paquete 'konsole-kpart'."
ok "Programa instalado en $BIN"

# 2. Perfil de Konsole (bash, aspecto por defecto)
install -Dm644 config/b-terminal.profile "$DATA/konsole/b-terminal.profile"

# 3. Barra de símbolos
mkdir -p "$CFG"
case $LAYOUT in
  latam|us) cp "layouts/$LAYOUT.json" "$CFG/symbols.json" ;;
  *) [[ -f $LAYOUT ]] || die "No existe el archivo: $LAYOUT"; cp "$LAYOUT" "$CFG/symbols.json" ;;
esac
ok "Barra de símbolos con teclado: $LAYOUT"

# 4. Autocompletado de bash (solo dentro de b-terminal)
cp config/bashrc "$CFG/bashrc"
if [[ $BASHRC == 1 ]]; then
  touch "$HOME/.bashrc"
  if ! grep -q '>>> b-terminal >>>' "$HOME/.bashrc"; then
    cp "$HOME/.bashrc" "$CFG/bashrc.backup"
    cat >> "$HOME/.bashrc" <<'B'

# >>> b-terminal >>>
[[ $TERM_PROGRAM == b-terminal && -r ~/.config/b-terminal/bashrc ]] && . ~/.config/b-terminal/bashrc
# <<< b-terminal <<<
B
  fi
  ok "Autocompletado de bash activado"
fi

# 5. Acceso en el menú de aplicaciones
mkdir -p "$DATA/applications"
sed "s#@BIN@#$BIN#" config/b-terminal.desktop > "$DATA/applications/b-terminal.desktop"
for k in kbuildsycoca6 kbuildsycoca5; do command -v $k >/dev/null && { $k >/dev/null 2>&1 || true; break; }; done
command -v update-desktop-database >/dev/null && update-desktop-database -q "$DATA/applications" 2>/dev/null || true
ok "Acceso directo creado en el menú de aplicaciones"

# 6. Terminal predeterminada (KDE)
if [[ $SET_DEFAULT == 1 ]]; then
  KW=""; KR=""
  for v in 6 5; do command -v kwriteconfig$v >/dev/null && { KW=kwriteconfig$v; KR=kreadconfig$v; break; }; done
  if [[ -n $KW ]]; then
    [[ -f $CFG/previous-terminal ]] || {
      echo "APP=$($KR --file kdeglobals --group General --key TerminalApplication)"
      echo "SERVICE=$($KR --file kdeglobals --group General --key TerminalService)"; } > "$CFG/previous-terminal"
    $KW --file kdeglobals --group General --key TerminalApplication "$BIN"
    $KW --file kdeglobals --group General --key TerminalService b-terminal.desktop
    ok "Ahora es tu terminal predeterminada de KDE"
  else
    echo "  (--set-default solo funciona en KDE Plasma; en otros escritorios ábrela desde el menú)"
  fi
fi
echo; ok "¡Listo! Busca «b-terminal» en tu menú de aplicaciones."
