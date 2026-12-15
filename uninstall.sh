#!/usr/bin/env bash
# Desinstala b-terminal y deja todo como estaba.
set -uo pipefail
CFG="${XDG_CONFIG_HOME:-$HOME/.config}/b-terminal"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
if [[ -f $CFG/previous-terminal ]]; then
  . "$CFG/previous-terminal"
  for v in 6 5; do
    if command -v kwriteconfig$v >/dev/null; then
      kwriteconfig$v --file kdeglobals --group General --key TerminalApplication "${APP:-}"
      kwriteconfig$v --file kdeglobals --group General --key TerminalService "${SERVICE:-}"
      break
    fi
  done
fi
[[ -f $HOME/.bashrc ]] && sed -i '/# >>> b-terminal >>>/,/# <<< b-terminal <<</d' "$HOME/.bashrc"
rm -f "$HOME/.local/bin/b-terminal" "$DATA/applications/b-terminal.desktop" "$DATA/konsole/b-terminal.profile"
rm -rf "$CFG"
for k in kbuildsycoca6 kbuildsycoca5; do command -v $k >/dev/null && { $k >/dev/null 2>&1; break; }; done
echo "✓ b-terminal desinstalada."
