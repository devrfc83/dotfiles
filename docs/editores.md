# Editores

Vim, vimdiff, Meld, Zed, opencode, EditorConfig, flowmark y pandoc.

[← Volver al índice](README.md)

## Vim

Los directorios de trabajo (`~/.vim/backup`, `swap`, `undodir` y `snippets`) los crea `scripts/dotfiles-install.sh`. El esquema de colores y los plugins (sistema `pack` de Vim) los instala o actualiza:

```bash
bash scripts/install-vim-plugins.sh
```

El script clona en `~/.vim/pack/` lo que falte, actualiza con `git pull` lo que ya existe y regenera la ayuda (`:help`) de los plugins. Lo ejecuta también `scripts/extras-install.sh`. No hay servidor de lenguaje ni compilación: se quitó YouCompleteMe (1,8 GB para un completado que casi no se usaba), y el completado de Vim (`Ctrl-n`) junto con el de UltiSnips bastan.

En el `vimrc` de este repositorio se usa `colorscheme dracula`, el tema oficial [dracula/vim](https://github.com/dracula/vim), que también trae el de airline. La lista de plugins y su uso se documentan en `vim/instrucciones.md`.

El enlace `~/.vimrc` → `vim/vimrc` debe existir ([Enlazar los dotfiles](instalacion.md#enlazar-los-dotfiles)).

**Portapapeles (vimx):** el `vim` de Fedora (`vim-enhanced`) está compilado sin portapapeles (`-clipboard`), así que `set clipboard=unnamedplus` no tendría efecto. Por eso se instala `vim-X11` (bloque DNF), que trae `vimx`: el mismo Vim en terminal, con `+clipboard`. En GNOME con Wayland usa directamente el portapapeles de Wayland (`+wayland_clipboard`, Vim 9.2), y lo copiado sigue disponible al cerrar Vim.

Para usarlo con los nombres de siempre, `scripts/dotfiles-install.sh` crea en `~/.local/bin` (que va primero en el `PATH`) los enlaces `vim`, `vi`, `vimdiff` y `view` hacia `/usr/bin/vimx`. Vim elige el modo según el nombre con que se invoca: `vimdiff` compara archivos y `view` abre en sólo lectura. `EDITOR`, `VISUAL` y `core.editor` de git apuntan directamente a `/usr/bin/vimx`.

Para comprobarlo: `vim --version | grep clipboard` debe mostrar `+clipboard`.

`vim-X11` trae también GVim, con su entrada en el menú de aplicaciones. No se usa, así que `vim/gvim.desktop` (enlazado en `~/.local/share/applications/`, que tiene prioridad sobre `/usr/share/applications/`) la oculta con `NoDisplay=true`; los binarios (`gvim`, `gvimdiff`) siguen instalados.

**Valores por defecto:** el `vimrc` carga `$VIMRUNTIME/defaults.vim` (Vim no lo hace sólo si existe `~/.vimrc`), que aporta `ttimeoutlen` (Esc sin demora), `incsearch`, `wildmenu`, `showcmd` y `filetype plugin indent on`.

**Formato al guardar (ALE):** prettier (CSS, HTML, JS, JSON, SCSS, TS, Vue), pint (PHP), ruff (Python; paquete `ruff` del bloque DNF), rustfmt, shfmt, pgFormatter (SQL) y [flowmark](#flowmark) (Markdown). prettier y pint se buscan en `node_modules/.bin` y `vendor/bin` de cada proyecto; si un formateador no está instalado, ALE lo omite sin error.

## Vimdiff

**vimdiff** es el modo diff de Vim; no se instala por separado. Sirve para comparar dos o más archivos en terminal:

```bash
vimdiff archivo1 archivo2
# o
vim -d archivo1 archivo2
```

Se usa la misma configuración que `~/.vimrc`.

## Meld

**Meld** (bloque DNF) compara archivos y carpetas con interfaz gráfica, de dos o tres en dos o tres, y permite copiar los cambios de un lado al otro. En un repositorio, `meld .` muestra los archivos modificados y abre el diff de cada uno. Para git, Meld es `diff.tool` y `merge.tool` (en `git/gitconfig`): `git dt` y `git mt` lo abren. Meld se usa también a mano:

```bash
meld archivo1 archivo2
meld carpeta1 carpeta2
meld .   # cambios del repositorio actual
```

## Zed

Zed no está en los repos de Fedora (sólo en Terra, un repositorio de la comunidad, y en Flathub). `scripts/install-zed.sh` (lo ejecuta `extras-install.sh`) descarga el tarball de su release de GitHub, en una versión fija y con su sha256, y lo deja en `~/.local/zed.app`, con el enlace `~/.local/bin/zed` y su entrada en el menú de aplicaciones, igual que el instalador oficial (que no se usa porque no verifica la descarga). Si ya está instalado no hace nada: Zed se actualiza solo, así que la versión fija sólo cuenta en una instalación nueva (`scripts/bump-version.sh install-zed.sh` la actualiza).

**Configuración:** `zed/settings.json` se enlaza en `~/.config/zed/settings.json`; los cambios hechos desde la interfaz quedan en el repositorio. Ajustes principales:

- **Tema e iconos:** **Aura Dark** (`aura-theme`) con iconos **Warm Charmed** (`charmed-icons`), y paleta Dracula en la terminal integrada.
- **Extensiones:** Zed instala solo, al abrirse, las 17 extensiones de `auto_install_extensions` (`aura-theme`, `charmed-icons`, `php`, `blade`, `dart`, `html`, `emmet`, `sql`, `toml`, `xml`, `vala`, `dockerfile`, `docker-compose`, `env`, `make`, `bruno` y `git-firefly`). Rust, Python, TypeScript y Go vienen con Zed.
- **Fuentes:** **Aptos** en la interfaz; **JetBrainsMono Nerd Font Mono** (con respaldo `EnvyCodeR Nerd Font Mono` y, para los emojis, `Emoji para Zed`) en el editor y en la terminal integrada.
- **Emojis:** Zed no dibuja las fuentes COLRv1 ([zed#42255](https://github.com/zed-industries/zed/issues/42255)), el formato de la Noto Color Emoji de Fedora: deja un espacio vacío. Se usa la versión de mapas de bits (`NotoColorEmoji.ttf`, en `~/.local/share/fonts/`), y `fontconfig/conf.d/60-noto-color-emoji.conf` rechaza la de Fedora. Zed lee los directorios de fuentes sin aplicar ese rechazo, así que además hay que desinstalarla: `sudo dnf remove google-noto-color-emoji-fonts default-fonts-core-emoji`. Para que salgan en color también los emojis que DejaVu Sans trae en blanco y negro (☕, ♟), el editor y la terminal usan como respaldo **Emoji para Zed**, una copia adaptada que genera `scripts/install-emoji-zed.sh` (lo ejecuta `extras-install.sh`); hay que volver a ejecutarlo al actualizar `NotoColorEmoji.ttf`.
- **Atajos y barra de título:** esquema VSCode (`vim_mode` desactivado al inicio; `Ctrl+Alt+V` lo alterna); barra de título con proyecto y rama.
- **Reglas de longitud:** columna 132, con ajuste de línea visual en la misma columna; en Markdown, ajuste visual a 80, sin guía.
- **Formato al guardar** activado, con el formateador de cada lenguaje ([flowmark](#flowmark) en Markdown).
- **Ventanas y confianza:** cada directorio se abre en su propia ventana, y Zed pregunta antes de confiar en un proyecto nuevo.
- **Telemetría** desactivada (diagnósticos y métricas).

**Claude Code dentro de Zed:** Zed conecta agentes externos con ACP (*Agent Client Protocol*). `agent_servers` declara sólo **Claude Code** (`claude-acp`), desde el registro. El agente propio de Zed no tiene un modelo configurado.

## opencode

opencode es un agente de programación para la terminal. No está en Fedora: `scripts/install-opencode.sh` (lo ejecuta `extras-install.sh`, así que `dotfiles-update.sh` también lo actualiza) usa el instalador oficial con `--no-modify-path`, que deja el binario en `~/.opencode/bin` sin tocar `~/.zshrc`; ese directorio lo agrega al `PATH` `zsh/zshenv`. Si ya está la última versión, el instalador no descarga nada. Descarga por HTTPS sin verificar checksums.

**Configuración** (en `~/.config/opencode/`, enlaces a `opencode/`):

- `tui.json`: la interfaz. Tema `dracula`, que viene incluido en opencode (en opencode 2 el tema va aquí, no en `opencode.json`).
- `opencode.json`: la configuración global, que se combina con el `opencode.json` de cada proyecto. Pregunta antes de editar archivos y de ejecutar órdenes (`permissions`; el formato anterior, `permission`, quedó obsoleto en opencode 2).

## EditorConfig

No se requiere paquete: basta con el enlace `~/.editorconfig` → `editorconfig/editorconfig`. Los editores con soporte EditorConfig leerán las reglas al abrir un proyecto. El repositorio tiene además su propio `.editorconfig` (un enlace al mismo archivo), para que sus reglas valgan recién clonado, antes de `dotfiles-install.sh`. Vim y Zed usan el archivo directamente.

## flowmark

**flowmark** formatea el Markdown: deja cada párrafo en una sola línea (el ajuste en pantalla lo hacen Vim y Zed), pone comillas curvas y puntos suspensivos tipográficos y unifica listas, tablas y espacios, sin tocar el código. `extras-install.sh` instala con uv su versión en Rust (`flowmark-rs`).

```bash
mdfmt README.md              # alias de flowmark --auto
mdfmt .                      # todo el directorio (respeta .gitignore)
flowmark --auto --check .    # sólo revisar
```

**Configuración:** `flowmark/flowmark.toml` se enlaza en `~/.flowmark.toml` y vale para todo lo que esté bajo `$HOME`; un proyecto puede tener la suya, y excluir archivos con `.flowmarkignore`. `--auto` sólo toma de ahí el ancho; las demás opciones repiten las de `--auto` para Vim y Zed, que usan la entrada estándar.

**Dónde actúa:** al guardar en Vim y en Zed y, en este repositorio, en el [pre-commit](mantenimiento.md#hook-de-pre-commit-y-revisiones).

**Enlaces simbólicos:** al formatear un enlace, flowmark lo reemplaza por un archivo normal. Los archivos de los dotfiles se formatean en el repositorio, no en `$HOME`.

## pandoc

**pandoc** convierte documentos entre formatos (Markdown, HTML, DOCX, ODT, EPUB, reStructuredText…). En Fedora el paquete se llama `pandoc-cli` (bloque DNF); no existe uno llamado `pandoc`. Para generar PDF necesita además un motor como LaTeX (lo trae el paquete `pandoc-pdf`, que no se instala por su tamaño).

```bash
pandoc README.md -o README.html
pandoc informe.md -o informe.docx
pandoc documento.docx -t gfm -o documento.md   # a Markdown de GitHub
```
