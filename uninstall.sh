#!/usr/bin/env bash
# Desinstala Eclipse Terminal y deja todo como estaba.
set -uo pipefail
CFG="${XDG_CONFIG_HOME:-$HOME/.config}/eclipse-terminal"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
if [[ -f $CFG/previous-terminal ]] && command -v kwriteconfig6 >/dev/null; then
  . "$CFG/previous-terminal"
  kwriteconfig6 --file kdeglobals --group General --key TerminalApplication "${APP:-}"
  kwriteconfig6 --file kdeglobals --group General --key TerminalService "${SERVICE:-}"
fi
if [[ -f $HOME/.bashrc ]]; then
  sed -i '/# >>> eclipse-terminal >>>/,/# <<< eclipse-terminal <<</d' "$HOME/.bashrc"
fi
rm -f "$HOME/.local/bin/eclipse-terminal" "$DATA/applications/eclipse-terminal.desktop" \
      "$DATA/icons/hicolor/scalable/apps/eclipse-terminal.svg" \
      "$DATA/konsole/Eclipse-bash.profile" "$DATA/konsole/EclipseCrimson.colorscheme"
rm -rf "$DATA/eclipse-terminal" "$CFG"
command -v kbuildsycoca6 >/dev/null && kbuildsycoca6 >/dev/null 2>&1
echo "Eclipse Terminal desinstalada."
