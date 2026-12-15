#!/usr/bin/env bash
# Compila b-terminal en ./build/b-terminal. Funciona con KDE 6 (Qt 6) y KDE 5 (Qt 5).
set -euo pipefail
cd "$(dirname "$0")"
die() { printf '\e[1;31m✗\e[0m %s\n' "$*" >&2; exit 1; }

# ¿KDE 6 o KDE 5?
if pkg-config --exists Qt6Widgets && { [[ -f /usr/include/KF6/KParts/kde_terminal_interface.h ]] || [[ -f /usr/local/include/KF6/KParts/kde_terminal_interface.h ]]; }; then
  QT=Qt6; KF=KF6
elif pkg-config --exists Qt5Widgets && { [[ -f /usr/include/KF5/KParts/kde_terminal_interface.h ]] || [[ -f /usr/local/include/KF5/KParts/kde_terminal_interface.h ]]; }; then
  QT=Qt5; KF=KF5
else
  die "Faltan las librerías de desarrollo de Qt y KParts. Revisa el paso de instalar dependencias del README."
fi
INC=/usr/include/$KF; [[ -d $INC ]] || INC=/usr/local/include/$KF

# moc (generador de código de Qt)
MOC=""
if [[ $QT == Qt6 ]]; then
  cands=(/usr/lib/qt6/moc /usr/lib/qt6/libexec/moc /usr/lib64/qt6/libexec/moc /usr/lib/x86_64-linux-gnu/qt6/libexec/moc /usr/lib/aarch64-linux-gnu/qt6/libexec/moc)
  command -v qmake6 >/dev/null && cands+=("$(qmake6 -query QT_HOST_LIBEXECS 2>/dev/null)/moc")
else
  cands=(/usr/lib/qt5/bin/moc /usr/lib/x86_64-linux-gnu/qt5/bin/moc /usr/lib64/qt5/bin/moc /usr/bin/moc-qt5)
fi
for c in "${cands[@]}"; do [[ -x $c ]] && MOC=$c && break; done
[[ -n $MOC ]] || die "No encuentro 'moc' de $QT."

CXX=${CXX:-g++}
command -v "$CXX" >/dev/null || die "Falta el compilador de C++ (g++)."
echo "Compilando con $QT / $KF…"
mkdir -p build
"$MOC" src/main.cpp -o build/main.moc
"$CXX" -O2 -std=c++17 -fPIC -Ibuild src/main.cpp -o build/b-terminal \
  $(pkg-config --cflags ${QT}Widgets) \
  -I"$INC/KParts" -I"$INC/KCoreAddons" -I"$INC/KXmlGui" -I"$INC/KConfigCore" -I"$INC/KConfig" -I"$INC/KWidgetsAddons" \
  $(pkg-config --libs ${QT}Widgets) -l${KF}Parts -l${KF}CoreAddons -l${KF}XmlGui
echo "✓ Compilado: build/b-terminal"
