# b-terminal

[![Compilar e instalar](https://github.com/nandrevi35-cell/b-terminal/actions/workflows/build.yml/badge.svg)](https://github.com/nandrevi35-cell/b-terminal/actions/workflows/build.yml)

**b-terminal** es una terminal de Linux que trae una **barra de símbolos** en la parte de arriba. Si no sabes cómo escribir `|`, `~`, `{`, `\` o `&&` con tu teclado, solo haz clic en el botón y el símbolo aparece en la terminal. Al pasar el ratón por encima, te dice qué teclas usar para escribirlo tú mismo.

Además **mejora el autocompletado** de bash: escribes el comienzo de un nombre, pulsas `Tab` y la terminal lo completa por ti.

Funciona en **Ubuntu** (24.04 y 26.04) y en **CachyOS** (y otras distribuciones basadas en Arch). Por dentro usa el motor de Konsole, la terminal de KDE, así que es estable y rápida.

*[English summary at the end](#english)*

---

## Índice

1. [¿Qué hace exactamente?](#qué-hace-exactamente)
2. [Antes de empezar: cómo abrir una terminal](#antes-de-empezar-cómo-abrir-una-terminal)
3. [Instalación en Ubuntu](#instalación-en-ubuntu)
4. [Instalación en CachyOS / Arch](#instalación-en-cachyos--arch)
5. [Cómo se usa](#cómo-se-usa)
6. [Opciones del instalador](#opciones-del-instalador)
7. [Actualizar a una versión nueva](#actualizar-a-una-versión-nueva)
8. [Desinstalar](#desinstalar)
9. [Problemas comunes](#problemas-comunes)

---

## ¿Qué hace exactamente?

- **Barra de símbolos** con botones agrupados (paréntesis, símbolos de la shell, rutas, comillas y letras del español como `ñ`, `á` o `¿`). Ocupa una fila cuando la ventana es ancha y se acomoda en dos filas cuando es estrecha.
- **Pistas de teclado**: al pasar el ratón por un botón te dice cómo escribir ese símbolo. Vienen pistas para teclado **latinoamericano** y **estadounidense (US)**.
- **Autocompletado mejorado**:
  - `Tab` completa nombres de archivos, carpetas y comandos. Si hay varias opciones, cada `Tab` pasa a la siguiente **en la misma línea**, y `Shift+Tab` vuelve a la anterior.
  - No distingue mayúsculas: `desc` + `Tab` completa `Descargas/`.
  - Las flechas `↑` y `↓` buscan en tu historial los comandos que empiezan igual que lo que ya escribiste.
  - Completa opciones de programas como `git`, `apt`, `pacman` o `systemctl`.
- **Pestañas**: abre varias terminales en la misma ventana.
- **Aspecto normal**: usa los colores y la fuente de tu sistema; no cambia nada del tema visual.
- **No modifica tus otras terminales**: el autocompletado mejorado solo se activa dentro de b-terminal.
- **Se quita con un solo comando** si no te gusta.

---

## Antes de empezar: cómo abrir una terminal

Para instalar b-terminal vas a copiar y pegar unos comandos en la terminal que ya trae tu sistema:

- **Ubuntu**: pulsa `Ctrl + Alt + T`, o busca «Terminal» en el menú de aplicaciones.
- **CachyOS**: abre el menú de aplicaciones y busca **Konsole**.

**Consejos si nunca has usado una terminal:**

- Para **pegar** un comando dentro de la terminal usa `Ctrl + Shift + V`; el `Ctrl + V` normal no funciona ahí.
- Pega **un comando a la vez** y pulsa `Enter`. Espera a que termine antes de pegar el siguiente: volverás a ver la línea donde puedes escribir.
- Cuando un comando empieza con `sudo`, te pedirá **tu contraseña**. Mientras la escribes **no se ve nada en pantalla**, ni puntos ni asteriscos; es normal. Escríbela y pulsa `Enter`.
- Si te pregunta `¿Desea continuar? [S/n]` o `[Y/n]`, pulsa `Enter` para aceptar.

---

## Instalación en Ubuntu

Funciona en **Ubuntu 24.04 LTS** y **Ubuntu 26.04 LTS**, también en Kubuntu, Xubuntu y otras variantes. No hace falta usar el escritorio KDE: en el Ubuntu normal (GNOME) también funciona.

### Paso 1: instala git

`git` es el programa que descarga proyectos de GitHub.

```bash
sudo apt update && sudo apt install -y git
```

### Paso 2: descarga b-terminal

```bash
git clone https://github.com/nandrevi35-cell/b-terminal.git ~/b-terminal
```

Esto crea la carpeta `b-terminal` dentro de tu carpeta personal.

### Paso 3: instala lo que b-terminal necesita

```bash
cd ~/b-terminal && ./scripts/instalar-dependencias.sh
```

El script detecta tu versión de Ubuntu e instala los paquetes correctos. Te pedirá tu contraseña. Tarda unos minutos.

> **¿Qué instala?** El motor de Konsole (`konsole-kpart`), las librerías para compilar (Qt y KParts), el compilador `g++`, `pkg-config` y `bash-completion`. Si usas el Ubuntu normal con GNOME, también descarga algunas librerías de KDE: es normal y no cambia tu escritorio.

### Paso 4: instala b-terminal

```bash
./install.sh
```

Este paso **no** necesita contraseña: instala b-terminal solo para tu usuario. Al terminar verás:

```
✓ ¡Listo! Busca «b-terminal» en tu menú de aplicaciones.
```

### Paso 5: ábrela

Busca **b-terminal** en el menú de aplicaciones. En Ubuntu con GNOME, pulsa la tecla `Super` (la del logo de Windows) y escribe `b-terminal`.

Si quieres tenerla a mano, haz clic derecho en su icono y elige **Añadir a favoritos** (GNOME) o **Anclar al gestor de tareas** (KDE).

---

## Instalación en CachyOS / Arch

Funciona en **CachyOS**, **Arch Linux**, **EndeavourOS**, **Manjaro** y otras basadas en Arch, con el escritorio KDE Plasma 6.

### Paso 1: descarga b-terminal

CachyOS ya trae `git` instalado:

```bash
git clone https://github.com/nandrevi35-cell/b-terminal.git ~/b-terminal
```

> Si te dice `git: orden no encontrada`, instálalo primero con `sudo pacman -S git`.

### Paso 2: instala lo que b-terminal necesita

```bash
cd ~/b-terminal && ./scripts/instalar-dependencias.sh
```

Te pedirá tu contraseña. Si `pacman` pregunta algo, pulsa `Enter` para aceptar.

> **¿Qué instala?** `konsole`, `qt6-base`, `kparts`, `gcc`, `pkgconf` y `bash-completion`. En CachyOS con KDE la mayoría ya vienen instalados.

### Paso 3: instala b-terminal

```bash
./install.sh
```

Si además quieres que sea **tu terminal predeterminada**, para que Dolphin la use con «Abrir terminal aquí», usa:

```bash
./install.sh --set-default
```

### Paso 4: ábrela

Busca **b-terminal** en el menú de aplicaciones. Para anclarla al panel, haz clic derecho en el icono y elige **Anclar al gestor de tareas**.

> **Nota para CachyOS:** la terminal de CachyOS usa `fish` por defecto. b-terminal siempre abre **bash**, sin cambiar la configuración de tu sistema ni de Konsole.

---

## Cómo se usa

### La barra de símbolos

Haz clic en cualquier botón y el símbolo se escribe donde está el cursor. Algunos botones escriben más de un carácter, por ejemplo `&&`, `||`, `2>&1` o `..`, que escribe `../`.

Pasa el ratón por encima de un botón para ver cómo escribirlo con tu teclado. Por ejemplo, con teclado latinoamericano, `|` se escribe con `AltGr + 1`.

Para ocultar o mostrar la barra, pulsa `Ctrl + Shift + B`.

### El autocompletado

Pruébalo así:

1. Escribe `cd Doc` y pulsa `Tab` → se completa `cd Documentos/`.
2. Escribe `cd D` y pulsa `Tab` varias veces → va pasando por `Descargas/`, `Documentos/`, … en la misma línea. `Shift + Tab` retrocede.
3. Escribe `git` y pulsa `↑` → aparece el último comando que empezaba por `git`. Sigue pulsando `↑` para ver los anteriores.
4. Escribe solo el nombre de una carpeta, por ejemplo `Descargas`, y pulsa `Enter` → entras en ella sin escribir `cd`.

### Atajos de teclado

| Atajo | Qué hace |
|---|---|
| `Ctrl + Shift + T` o el botón `+` | Abrir una pestaña nueva, en la misma carpeta |
| `Ctrl + Shift + W` | Cerrar la pestaña |
| `Ctrl + RePág` / `Ctrl + AvPág` | Ir a la pestaña anterior o siguiente |
| `Ctrl + Shift + B` | Ocultar o mostrar la barra de símbolos |
| `Ctrl + Shift + C` / `Ctrl + Shift + V` | Copiar / pegar |
| `Ctrl + +` / `Ctrl + -` | Agrandar o achicar el texto |
| `Tab` / `Shift + Tab` | Autocompletar: opción siguiente o anterior |
| `↑` / `↓` | Buscar en el historial lo que empieza igual |

---

## Opciones del instalador

Puedes combinar estas opciones al ejecutar `./install.sh`:

| Opción | Qué hace |
|---|---|
| `--layout us` | Muestra las pistas para teclado estadounidense; la opción por defecto es latinoamericano, `latam` |
| `--layout mi-teclado.json` | Usa tu propia lista de símbolos, como se explica abajo |
| `--set-default` | La convierte en tu terminal predeterminada (solo en KDE Plasma) |
| `--no-bashrc` | Instala la terminal sin el autocompletado mejorado |

Por ejemplo, para teclado US y como terminal predeterminada:

```bash
./install.sh --layout us --set-default
```

### Crear tu propia barra de símbolos

Los símbolos se guardan en un archivo de texto en formato JSON. Copia uno de los que vienen y edítalo:

```bash
cp layouts/latam.json mi-teclado.json
```

Cada símbolo puede ser solo el texto (`"~"`) o llevar más detalles:

```json
{ "label": "&&", "insert": " && ", "hint": "Shift + 6, dos veces" }
```

- `label`: lo que se ve en el botón.
- `insert`: lo que se escribe en la terminal, si es distinto de lo que se ve.
- `hint`: la pista que aparece al pasar el ratón.
- `split`, al principio del archivo: en qué grupo empieza la segunda fila cuando la ventana es estrecha.

Después instálalo con `./install.sh --layout mi-teclado.json`.

Si haces la de otro teclado (España, Brasil, Francia…), ¡compártela con un *pull request*!

---

## Actualizar a una versión nueva

```bash
cd ~/b-terminal && git pull && ./install.sh
```

---

## Desinstalar

```bash
cd ~/b-terminal && ./uninstall.sh
```

Esto quita el programa, el acceso del menú, la configuración y las líneas que se añadieron a tu `~/.bashrc`. Si la habías puesto como terminal predeterminada, vuelve a dejar la que tenías antes.

Después puedes borrar también la carpeta descargada:

```bash
rm -rf ~/b-terminal
```

Los paquetes instalados en el Paso 3 (Ubuntu) o en el Paso 2 (CachyOS) se quedan en el sistema, porque otros programas también pueden usarlos.

---

## Problemas comunes

**«Permiso denegado» al ejecutar `./install.sh`**
Dale permiso de ejecución y vuelve a intentarlo:

```bash
chmod +x install.sh uninstall.sh build.sh scripts/*.sh
```

**«No se pudo compilar» o «Faltan las librerías de desarrollo»**
No se instalaron las dependencias. Vuelve a ejecutar `./scripts/instalar-dependencias.sh` y fíjate si aparece algún error.

**«El motor de Konsole no carga»**
En Ubuntu falta el paquete `konsole-kpart`:

```bash
sudo apt install konsole-kpart
```

Para comprobarlo en cualquier momento:

```bash
~/.local/bin/b-terminal --check
```

Si todo está bien, responde `✓ Motor de Konsole cargado`.

**No aparece en el menú de aplicaciones**
Cierra sesión y vuelve a entrar. También puedes abrirla directamente con `~/.local/bin/b-terminal`.

**El autocompletado no funciona como se describe**
Comprueba que lo estás probando dentro de **b-terminal** y no en otra terminal: las demás no cambian. Si instalaste con `--no-bashrc`, vuelve a ejecutar `./install.sh` sin esa opción.

**Mi distribución no es Ubuntu ni Arch**
Instala a mano el equivalente de: Konsole (con su KPart), las librerías de desarrollo de Qt y KParts, `g++` y `pkg-config`. Después ejecuta `./install.sh`. En Fedora, por ejemplo:

```bash
sudo dnf install konsole qt6-qtbase-devel kf6-kparts-devel gcc-c++ pkgconf bash-completion
```

¿Otro problema? Abre un *issue* en GitHub contando tu distribución y qué mensaje apareció.

---

## Cómo está hecho

- `src/main.cpp`: una ventana Qt que carga el motor de Konsole (`konsolepart`, mediante KParts) y le envía los símbolos al hacer clic. Compila con Qt 6 / KDE 6 y con Qt 5 / KDE 5.
- `build.sh`: compila con `g++`, sin necesidad de cmake.
- `config/bashrc`: los ajustes de autocompletado de bash.
- `layouts/`: las barras de símbolos, en JSON.
- `.github/workflows/build.yml`: en cada cambio, GitHub instala y prueba b-terminal en Ubuntu 24.04, Ubuntu 26.04 y Arch Linux siguiendo estos mismos pasos.

## Licencia

[GPL-3.0-or-later](LICENSE): puedes usarlo, modificarlo y compartirlo libremente, siempre que tus cambios también sean libres.

---

## English

**b-terminal** is a bash terminal for Linux with a clickable **symbol bar** on top. Hover a button to see how to type that symbol on your keyboard; latin-american and US layouts are included. It also improves bash **tab completion**: `Tab` cycles through matches in place, and `↑`/`↓` search your history by prefix. It embeds Konsole's engine (KParts) and works on Ubuntu 24.04/26.04 and CachyOS/Arch.

```bash
git clone https://github.com/nandrevi35-cell/b-terminal.git ~/b-terminal
cd ~/b-terminal
./scripts/instalar-dependencias.sh   # installs build dependencies (asks for sudo)
./install.sh --layout us             # per-user install, no sudo
```

To remove it, run `./uninstall.sh`. License: GPL-3.0-or-later.
