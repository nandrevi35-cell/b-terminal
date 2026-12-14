#!/usr/bin/env bash
# Compila Eclipse Terminal en ./build/eclipse-terminal (no necesita cmake).
set -euo pipefail
cd "$(dirname "$0")"
MOC=""
for c in /usr/lib/qt6/moc /usr/lib/qt6/libexec/moc /usr/lib64/qt6/libexec/moc /usr/lib/x86_64-linux-gnu/qt6/libexec/moc; do
  [[ -x $c ]] && MOC=$c && break
done
[[ -z $MOC ]] && command -v qmake6 >/dev/null && MOC="$(qmake6 -query QT_HOST_LIBEXECS)/moc"
[[ -x $MOC ]] || { echo "✗ No encuentro 'moc' de Qt 6 (paquete de desarrollo de qt6-base)."; exit 1; }
KF6=""
for d in /usr/include/KF6 /usr/local/include/KF6; do [[ -f $d/KParts/kde_terminal_interface.h ]] && KF6=$d && break; done
[[ -n $KF6 ]] || { echo "✗ No encuentro las cabeceras de KF6 KParts (paquete de desarrollo de kparts)."; exit 1; }
CXX=${CXX:-g++}
mkdir -p build
"$MOC" src/main.cpp -o build/main.moc
"$CXX" -O2 -std=c++20 -fPIC -Ibuild src/main.cpp -o build/eclipse-terminal \
  $(pkg-config --cflags Qt6Widgets) \
  -I"$KF6/KParts" -I"$KF6/KCoreAddons" -I"$KF6/KXmlGui" -I"$KF6/KConfigCore" -I"$KF6/KConfig" \
  $(pkg-config --libs Qt6Widgets) -lKF6Parts -lKF6CoreAddons -lKF6XmlGui
echo "✓ Compilado: build/eclipse-terminal"
