# Dotfiles — Rodrigo Fuentealba Cartes

Todas las explicaciones y comentarios deberían estar en idioma castellano.

Siempre confirma antes de modificar algo.

Antes de un commit o un push, carga la skill dotfiles-workflow.

## Sistema

- Fedora Linux 45+ (Workstation) x86_64
- Shell: zsh + oh-my-zsh (tema pygmalion)
- Terminal: Ptyxis (VTE) + tmux
- Editor GUI: Zed
- Editor terminal: Vim 9.2

## Estructura

Cada dato vive en un solo lugar: lo que hace un script, en su cabecera; cómo se
usa cada cosa, en docs/ (índice en docs/README.md); qué se instala y qué se
enlaza, en packages.txt y scripts/lib/links.sh. Al cambiar algo, se actualiza
ese lugar y no se repite aquí.

- README.md — inicio rápido; docs/ — documentación por tema
- claude/ — CLAUDE.md global (se enlaza en ~/.claude/CLAUDE.md): el prompt de
  arranque con mis reglas de git, shell e idioma para todos los proyectos;
  CLAUDE.md.template es su copia para restaurarlo (lint revisa que coincidan)
- Un directorio por programa con su configuración: btop/, curl/,
  editorconfig/, encroissant/, fontconfig/, gh/, git/ (con hooks/, los hooks
  globales), input/, mc/, node/, opencode/, pgcli/, php/, postgresql/,
  retroarch/, ripgrep/, screen/, spotify/, tmux/, vim/, zed/, zsh/
- gnome/ — ajustes del escritorio que carga dotfiles-install y vuelca
  export-gnome-settings
- systemd/ — unidades de usuario (saludo matutino, copia de Bitwarden a
  KeePassXC con bw2kp y Mailpit)
- etc/ — archivos de /etc que instalan los scripts (repositorios, mirrors,
  Docker, sshd, políticas de Google Chrome, el Caddyfile, la plantilla de
  MiniDLNA y la configuración local de rkhunter)
- scripts/ — instalación (fedora-install, dotfiles-install, extras-install,
  install-*), mantenimiento (dotfiles-update, dotfiles-uninstall,
  export-gnome-settings) y revisiones (lint, check-*); lib/ con lo compartido
- packages.txt — lista única de paquetes DNF; scripts/lib/links.sh — lista
  única de enlaces
- skills/ — skills globales de Claude Code (cada archivo se enlaza en
  ~/.claude/skills, que es un directorio real, incluyendo skills/system/; las
  sincronizadas de Claude, en ~/.claude/skills/synced, no se versionan ni se
  enlazan);
  .claude/skills/ — skills de este repositorio (dotfiles-workflow);
  .claude/settings.json y .claude/hooks/ — el hook git-guard, que bloquea los
  commits y pushes fuera del flujo de dotfiles-workflow
- .githooks/ — pre-commit de este repositorio (scripts/lint.sh y, si cambió
  packages.txt, scripts/check-packages.sh); .editorconfig — enlace a
  editorconfig/editorconfig. Sin CI: las revisiones corren en local

## Principios de diseño

- Paleta de colores: **Dracula** en todo, definida una sola vez en
  scripts/lib/dracula.palette (lint revisa que tmux, screen, git, fzf,
  dircolors, pgcli, ripgrep y psysh sólo usen esos colores): Ptyxis (paleta
  dracula; la fija dotfiles-install), bat, btop, pgcli, pspg, mc, ripgrep,
  psysh, Vim (dracula/vim), opencode (tema dracula), terminal integrada de Zed
  (Zed usa Aura Dark con iconos Warm Charmed) y GNOME (tema Adwaita, iconos
  Tela-dracula-dark, acento morado; el fondo es propio)
- Configuraciones coordinadas entre sí (gitconfig, dircolors, fzf, tmux, vim)
- Herramientas opcionales habilitadas sólo si el comando existe
- Sin dependencias de macOS, Windows o Snap (soporte Linux orientado a Fedora)
- `git/gitignore` contempla Laravel, Node, Python, Go, Dart/Flutter, Android,
  Rust y Vala
- `git/gitattributes` incluye tipos de Go (`*.go`), Dart (`*.dart`), Kotlin
  (`*.kt`, `*.kts`), Rust (`*.rs`) y Vala (`*.vala`, `*.vapi`)

## Stack de desarrollo

Siempre las últimas versiones estables de:

- PHP 8.6 (repositorio php86 de Remi, porque Fedora 45 trae 8.5) y Composer
  (Fedora)
- Node (fnm)
- Python + virtualenv (y uv en los proyectos propios)
- PostgreSQL 19 + PostGIS + pgRouting (repositorio PGDG: Fedora no tiene 19)
- Rust (rustup stable + rust-analyzer)
- Go (tarball oficial de go.dev + gopls y delve)
- Flutter (con Dart) + Android SDK + Android Studio
- Java 21 (Temurin, repositorio de Adoptium) como JDK por defecto: Gradle no
  funciona con Java 25
- Vala + GTK4 + libadwaita + Meson

## Fuentes de paquetes

De dónde sale cada paquete (DNF con RPM Fusion y mirrors fijos, repositorios RPM
con llaves verificadas por huella, Cargo, pipx, compilados desde el upstream en
versión fija y Flatpak): docs/instalacion.md, sección «Fuentes de paquetes».

## Convenciones

- Encoding: UTF-8
- EOL: LF
- Indentación: 4 espacios por defecto, 2 para JS/TS/YAML/CSS/Shell
- Longitud máxima de línea: 132 (80 en Markdown, también en las tablas: la que
  no cabe se escribe como lista; los bloques de código y los títulos no tienen
  límite)
- Scripts en `scripts/`: bash con shebang `#!/usr/bin/env bash`; las
  bibliotecas de `scripts/lib/*.sh` se cargan con `source`, sin shebang y con
  `# shellcheck shell=bash`
- Todos los scripts pasan por ShellCheck y shfmt

## Symlinks

Todos los archivos se enlazan desde el repositorio a $HOME. La lista única es el
arreglo `links` de `scripts/lib/links.sh` (la usan dotfiles-install y
dotfiles-uninstall); `bash scripts/dotfiles-install.sh --mostrar` la imprime
como órdenes `mkdir -p` y `ln -sf`. Al agregar o quitar un enlace, se cambia
sólo ahí.

## No tocar

- Paleta de colores — siempre Dracula (scripts/lib/dracula.palette)
- `zsh/zshfunctions` — las funciones pgstart/pgstop/pglog/pgstatus usan la
  unidad `postgresql` (alias de `postgresql-19`; pglog resuelve la unidad real)
- `git/gitconfig` — las URLs insteadOf son intencionales
- `postgresql/template_full.sql` — no modificar sin probar primero
- `postgresql/template_full_es.sql` — no modificar sin probar primero
- Scripts en `scripts/` — siempre con `set -euo pipefail` (las bibliotecas de
  `scripts/lib/` heredan las opciones del script que las carga)
