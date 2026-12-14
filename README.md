# ⚔ Eclipse Terminal

Terminal **bash** para KDE Plasma con una **barra de símbolos** arriba: haz clic en `|`, `~`, `{ }`, `\`, `ñ`, `¿`… y se escriben en la terminal. Al pasar el ratón te dice cómo escribir cada símbolo con tu teclado.

Por dentro usa el **motor de Konsole**, así que conserva todo lo bueno de Konsole: imágenes en la terminal (sixel), fondo personalizado, pestañas, copiar/pegar y zoom. Viene con un tema oscuro de fantasía en negro, carmesí y hueso.

![Eclipse Terminal](screenshots/eclipse-terminal.png)

*[English summary below](#english)*

## Qué incluye

- **Barra de símbolos adaptable**: en pantalla completa ocupa una sola fila de borde a borde; en ventanas estrechas se acomoda en dos.
- **Pistas de teclado** por distribución: latinoamericano (`latam`) y US incluidos, y puedes crear la tuya con un JSON.
- **Prompt de bash** temático en dos líneas, con la carpeta actual, la rama de git, la hora y la duración de los comandos lentos.
- **Bienvenida con fastfetch**: una espada ASCII original, o la imagen que tú elijas (sixel).
- **Fondo de la terminal** (un eclipse abstracto incluido) que puedes cambiar por tu propia imagen.
- **Pestañas** que se abren en la misma carpeta.
- Instalación **solo para tu usuario**, sin `sudo`, y un desinstalador que deja todo como estaba.

## Requisitos

KDE Plasma 6 con Konsole, Qt 6 y KF6 KParts, más un compilador C++. `fastfetch` es opcional.

| Distribución | Paquetes |
|---|---|
| Arch / CachyOS / Manjaro | `sudo pacman -S --needed konsole qt6-base kparts gcc pkgconf fastfetch` |
| Fedora | `sudo dnf install konsole qt6-qtbase-devel kf6-kparts-devel gcc-c++ pkgconf fastfetch` |
| Debian / Ubuntu / KDE neon | `sudo apt install konsole qt6-base-dev libkf6parts-dev g++ pkg-config fastfetch` |

> Probado en **CachyOS con Plasma 6.8**. En otras distribuciones los nombres de los paquetes o las rutas de Qt pueden variar. Si algo falla, abre un *issue*.

Recomendado: una fuente Nerd Font, como **MesloLGS Nerd Font Mono**. El instalador la usa si la tienes instalada.

## Instalación

```bash
git clone https://github.com/nandrevi35-cell/eclipse-terminal.git
cd eclipse-terminal
./install.sh --set-default
```

Después ábrela desde el menú de aplicaciones como **Eclipse Terminal**.

### Opciones del instalador

| Opción | Qué hace |
|---|---|
| `--name NOMBRE` | Nombre que muestra el prompt (por defecto, tu usuario) |
| `--layout latam\|us\|archivo.json` | Distribución de teclado de la barra (por defecto `latam`) |
| `--background IMAGEN` | Tu propio fondo; se oscurece automáticamente si tienes ImageMagick |
| `--logo IMAGEN` | Tu propia imagen como logo de fastfetch, en lugar de la espada ASCII |
| `--font "FUENTE"` | Fuente monoespaciada |
| `--set-default` | La convierte en tu terminal predeterminada de KDE (Dolphin → «Abrir terminal aquí», etc.) |
| `--no-bashrc` | No toca `~/.bashrc` |
| `--no-fastfetch` | Sin bienvenida al abrir |

Ejemplo:

```bash
./install.sh --name guerrero --background ~/Imágenes/mi-fondo.jpg --logo ~/Imágenes/mi-logo.png --set-default
```

> **Sobre las imágenes:** este repositorio solo incluye recursos originales (el fondo del eclipse, el icono y la espada ASCII). Si usas fan art o imágenes de una obra, úsalas en tu propio equipo y no las subas a repositorios públicos sin permiso de sus autores.

## Atajos

| Atajo | Acción |
|---|---|
| `Ctrl+Shift+T` / botón `+` | Nueva pestaña (en la carpeta actual) |
| `Ctrl+Shift+W` | Cerrar pestaña |
| `Ctrl+RePág` / `Ctrl+AvPág` | Cambiar de pestaña |
| `Ctrl+Shift+B` | Ocultar / mostrar la barra de símbolos |
| `Ctrl+Shift+C` / `Ctrl+Shift+V` | Copiar / pegar |
| `Ctrl +` / `Ctrl -` | Zoom |

## Tu propia distribución de teclado

La barra se lee de `~/.config/eclipse-terminal/symbols.json`. Copia `layouts/latam.json` y edítala:

```json
{
  "split": 3,
  "groups": [
    { "name": "SHELL", "symbols": [
      { "label": "|", "hint": "AltGr + 1" },
      { "label": "&&", "insert": " && ", "hint": "Shift + 6, dos veces" },
      "~"
    ]}
  ]
}
```

- `label`: lo que se ve en el botón. `insert`: lo que se escribe (si es distinto). `hint`: la pista del tooltip.
- Un símbolo puede ser solo un texto (`"~"`).
- `split`: en qué grupo empieza la segunda fila cuando la ventana es estrecha.

Instálala con `./install.sh --layout mi-teclado.json`. Si haces una para otra distribución (es, br, fr…), ¡las *pull requests* son bienvenidas!

## Desinstalar

```bash
./uninstall.sh
```

Quita el programa, el perfil, la configuración y el bloque añadido a `~/.bashrc`, y restaura tu terminal predeterminada anterior.

## Cómo funciona

- `src/main.cpp`: una ventana Qt que carga el componente de Konsole (`konsolepart`, vía KParts) con el perfil `Eclipse-bash`, y envía los símbolos con `TerminalInterface::sendInput`.
- `config/`: el perfil y los colores de Konsole, el prompt de bash y la configuración de fastfetch. El prompt solo se activa dentro de Eclipse Terminal, así que tus otras terminales no cambian.
- `build.sh`: compila con `g++` sin necesidad de cmake.
- `scripts/make-background.py`: genera el fondo del eclipse (necesita Pillow).

## Licencia

[GPL-3.0-or-later](LICENSE).

---

## English

**Eclipse Terminal** is a bash terminal for KDE Plasma 6 with a clickable **symbol bar** on top. Hover a symbol to see how to type it on your keyboard layout. Under the hood it embeds **Konsole's engine** (KParts), so it supports sixel images, custom backgrounds, tabs and everything else Konsole does. It ships with a dark crimson theme, a themed bash prompt and a fastfetch greeting.

```bash
git clone https://github.com/nandrevi35-cell/eclipse-terminal.git
cd eclipse-terminal
./install.sh --layout us --set-default   # see ./install.sh --help
```

Requirements: Konsole, Qt 6 and KF6 KParts development files, a C++ compiler, and optionally fastfetch (see the table above). Layouts are JSON files in `layouts/`; contributions for other keyboard layouts are welcome. To remove everything: `./uninstall.sh`. License: GPL-3.0-or-later.
