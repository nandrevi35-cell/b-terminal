#!/usr/bin/env bash
# Instala lo necesario para compilar b-terminal. Detecta Ubuntu/Debian o CachyOS/Arch.
# Pide tu contraseña (sudo) porque instala paquetes del sistema.
set -euo pipefail
YES=""; [[ ${1-} == "-y" ]] && YES=1
SUDO=sudo; [[ $EUID -eq 0 ]] && SUDO=""

if command -v pacman >/dev/null; then
  echo "Sistema: CachyOS / Arch Linux"
  $SUDO pacman -S --needed ${YES:+--noconfirm} konsole qt6-base kparts gcc pkgconf bash-completion
elif command -v apt-get >/dev/null; then
  export DEBIAN_FRONTEND=noninteractive
  $SUDO apt-get update
  if apt-cache show libkf6parts-dev >/dev/null 2>&1; then
    echo "Sistema: Ubuntu/Debian con KDE 6 (p. ej. Ubuntu 26.04)"
    pkgs=(konsole-kpart libkf6parts-dev qt6-base-dev qt6-base-dev-tools)
  else
    echo "Sistema: Ubuntu/Debian con KDE 5 (p. ej. Ubuntu 24.04)"
    pkgs=(konsole-kpart libkf5parts-dev qtbase5-dev qtbase5-dev-tools)
  fi
  $SUDO apt-get install ${YES:+-y} --no-install-recommends "${pkgs[@]}" g++ pkg-config bash-completion
else
  echo "No reconozco este sistema. Instala a mano: Konsole (con su KPart), Qt y KParts para desarrollo, g++ y pkg-config."
  exit 1
fi
echo "✓ Dependencias instaladas"
