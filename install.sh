#!/usr/bin/env bash
# Instala Eclipse Terminal para el usuario actual (sin sudo).
set -euo pipefail
cd "$(dirname "$0")"
SRC=$PWD
CFG="${XDG_CONFIG_HOME:-$HOME/.config}/eclipse-terminal"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
BIN="$HOME/.local/bin/eclipse-terminal"

NAME="" LAYOUT="latam" BG="" LOGO="" FONT="" SET_DEFAULT=0 BASHRC=1 FASTFETCH=1
usage() { cat <<'U'
Uso: ./install.sh [opciones]
  --name NOMBRE        Nombre que muestra el prompt (por defecto: tu usuario)
  --layout latam|us|ARCHIVO.json
                       Distribución de teclado para la barra de símbolos (por defecto: latam)
  --background IMAGEN  Fondo propio para la terminal (se oscurece para que el texto se lea)
  --logo IMAGEN        Imagen propia como logo de fastfetch (sixel) en lugar de la espada ASCII
  --font "FUENTE"      Fuente monoespaciada (por defecto: MesloLGS Nerd Font Mono si existe)
  --set-default        Usarla como terminal predeterminada de KDE
  --no-bashrc          No tocar ~/.bashrc (sin prompt ni bienvenida)
  --no-fastfetch       No mostrar fastfetch al abrir
  -h, --help           Mostrar esta ayuda
U
}
while [[ $# -gt 0 ]]; do
  case $1 in
    --name) NAME=$2; shift 2 ;;
    --layout) LAYOUT=$2; shift 2 ;;
    --background) BG=$2; shift 2 ;;
    --logo) LOGO=$2; shift 2 ;;
    --font) FONT=$2; shift 2 ;;
    --set-default) SET_DEFAULT=1; shift ;;
    --no-bashrc) BASHRC=0; shift ;;
    --no-fastfetch) FASTFETCH=0; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Opción desconocida: $1"; usage; exit 1 ;;
  esac
done
ok() { printf '\e[38;2;214;37;46m⚔\e[0m %s\n' "$*"; }
die() { printf '\e[1;31m✗\e[0m %s\n' "$*"; exit 1; }

# --- dependencias
PART=$(find /usr/lib /usr/lib64 /usr/local/lib -path '*kf6/parts/konsolepart.so' 2>/dev/null | head -1 || true)
[[ -n $PART ]] || die "Falta Konsole (konsolepart). Instala el paquete 'konsole'."
command -v "${CXX:-g++}" >/dev/null || die "Falta un compilador C++ (g++)."
pkg-config --exists Qt6Widgets || die "Faltan las cabeceras de Qt 6 (qt6-base / qt6-base-dev)."
command -v bash >/dev/null || die "Falta bash."

# --- compilar
./build.sh
install -Dm755 build/eclipse-terminal "$BIN"
ok "Binario en $BIN"

# --- fondo
mkdir -p "$DATA/eclipse-terminal" "$CFG"
if [[ -n $BG ]]; then
  [[ -f $BG ]] || die "No existe la imagen de fondo: $BG"
  if command -v magick >/dev/null; then
    magick "$BG" -resize 1920x1080^ -gravity center -extent 1920x1080 -modulate 40,85 -quality 90 "$DATA/eclipse-terminal/background.jpg"
  else
    cp "$BG" "$DATA/eclipse-terminal/background.jpg"; echo "  (sin ImageMagick: el fondo no se oscureció)"
  fi
else
  cp assets/background.jpg "$DATA/eclipse-terminal/background.jpg"
fi

# --- perfil y colores de Konsole
if [[ -z $FONT ]]; then
  FONT="Monospace"
  fams=$(fc-list : family 2>/dev/null || true)
  grep -qx 'MesloLGS Nerd Font Mono' <<<"$fams" && FONT="MesloLGS Nerd Font Mono"
fi
mkdir -p "$DATA/konsole"
sed "s#@BACKGROUND@#$DATA/eclipse-terminal/background.jpg#" config/EclipseCrimson.colorscheme > "$DATA/konsole/EclipseCrimson.colorscheme"
sed "s#@FONT@#$FONT#" config/Eclipse-bash.profile > "$DATA/konsole/Eclipse-bash.profile"
ok "Perfil de Konsole Eclipse-bash (fuente: $FONT)"

# --- símbolos
case $LAYOUT in
  latam|us) cp "layouts/$LAYOUT.json" "$CFG/symbols.json" ;;
  *) [[ -f $LAYOUT ]] || die "No existe el archivo de distribución: $LAYOUT"; cp "$LAYOUT" "$CFG/symbols.json" ;;
esac
ok "Barra de símbolos: $LAYOUT"

# --- fastfetch
cp config/sword.txt "$CFG/sword.txt"
cp config/fastfetch.jsonc "$CFG/fastfetch.jsonc"
if [[ -n $LOGO ]]; then
  [[ -f $LOGO ]] || die "No existe la imagen del logo: $LOGO"
  ext="${LOGO##*.}"; cp "$LOGO" "$CFG/logo.$ext"
  python3 - "$CFG/fastfetch.jsonc" "$CFG/logo.$ext" <<'PY'
import re, sys
p, img = sys.argv[1], sys.argv[2]
s = open(p).read()
s = re.sub(r'"logo": \{.*?\n  \},', '"logo": {\n    "type": "sixel",\n    "source": "%s",\n    "width": 14,\n    "height": 18,\n    "padding": { "top": 1, "left": 2, "right": 3 }\n  },' % img, s, flags=re.S)
open(p, "w").write(s)
PY
  ok "Logo de fastfetch: tu imagen"
fi

# --- prompt y bienvenida en bash
{
  [[ -n $NAME ]] && printf 'ECLIPSE_PROMPT_NAME=%q\n' "$NAME"
  echo "ECLIPSE_FASTFETCH=$FASTFETCH"
} > "$CFG/env"
cp config/bashrc "$CFG/bashrc"
if [[ $BASHRC == 1 ]]; then
  touch "$HOME/.bashrc"
  if ! grep -q '>>> eclipse-terminal >>>' "$HOME/.bashrc"; then
    cp "$HOME/.bashrc" "$CFG/bashrc.backup"
    cat >> "$HOME/.bashrc" <<'B'

# >>> eclipse-terminal >>>
[[ $TERM_PROGRAM == eclipse-terminal && -r ~/.config/eclipse-terminal/bashrc ]] && . ~/.config/eclipse-terminal/bashrc
# <<< eclipse-terminal <<<
B
  fi
  ok "Prompt de bash activado (solo dentro de Eclipse Terminal)"
fi

# --- lanzador e icono
mkdir -p "$DATA/applications"
install -Dm644 assets/eclipse-terminal.svg "$DATA/icons/hicolor/scalable/apps/eclipse-terminal.svg"
sed "s#@BIN@#$BIN#" config/eclipse-terminal.desktop > "$DATA/applications/eclipse-terminal.desktop"
command -v kbuildsycoca6 >/dev/null && kbuildsycoca6 >/dev/null 2>&1 || true
command -v gtk-update-icon-cache >/dev/null && gtk-update-icon-cache -q -t "$DATA/icons/hicolor" 2>/dev/null || true
ok "Lanzador en el menú de aplicaciones"

# --- terminal predeterminada
if [[ $SET_DEFAULT == 1 ]] && command -v kwriteconfig6 >/dev/null; then
  if [[ ! -f $CFG/previous-terminal ]]; then
    { echo "APP=$(kreadconfig6 --file kdeglobals --group General --key TerminalApplication)"
      echo "SERVICE=$(kreadconfig6 --file kdeglobals --group General --key TerminalService)"; } > "$CFG/previous-terminal"
  fi
  kwriteconfig6 --file kdeglobals --group General --key TerminalApplication "$BIN"
  kwriteconfig6 --file kdeglobals --group General --key TerminalService eclipse-terminal.desktop
  ok "Ahora es tu terminal predeterminada"
fi
echo; ok "Listo. Ábrela desde el menú (Eclipse Terminal) o con: $BIN"
