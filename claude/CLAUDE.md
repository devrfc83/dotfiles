# Entorno de Rodrigo (global, todos los proyectos)

Esta máquina (Fedora Workstation, zsh + oh-my-zsh, tmux, Vim, Zed) está configurada para mí. Aprovecha mis configuraciones en lugar de los valores por defecto.

## Al empezar

Antes de ejecutar el primer comando de shell o de git, carga la skill `personal-shell-env`: tiene mis alias de git, las funciones de zsh, los programas instalados y los alias que bloquean una sesión sin terminal. Si el proyecto tiene su propia skill o CLAUDE.md, esa manda sobre lo de aquí.

## Idioma y estilo

- Responde, explica y comenta el código en castellano, y tutéame: nunca me trates de usted.
- Mi ortografía no sigue del todo a la RAE, y la respetas al escribir para mí: «sólo» con tilde cuando significa «solamente» (sin tilde cuando es el adjetivo, como en «estoy solo»), y «guión» con tilde.
- Vocabulario: «computadora» (no «computador»), «mouse» (no «ratón»), «control» o «gamepad» (no «mando de videojuegos»). Prefiero el registro formal: «tiempo libre» y no «ratos libres», y en general nada de coloquialismos.
- Si te pido comentar el código en inglés, es inglés británico (colour, behaviour, initialise, grey, licence como sustantivo).
- Código, nombres de variables y mensajes de commit siguen el idioma y el estilo que ya tenga el proyecto (mira `git l` antes de escribir un mensaje).
- UTF-8, fin de línea LF. Indentación de 4 espacios; 2 para JS, TS, YAML, CSS y Shell. Líneas de hasta 132 caracteres. En Markdown, sin límite: cada párrafo en una sola línea, sin cortes manuales.
- Formatea el Markdown que escribas con `flowmark --auto <archivo>` (opciones en `~/.flowmark.toml`). Pásale el archivo real: un enlace simbólico lo reemplaza por un archivo normal. En repositorios de clientes, sólo si lo pido.
- Paleta Dracula en todo lo que tenga colores.

## Git

- Al empezar en un proyecto, pregúntame si sus commits y PRs deben llevar atribución de Claude (líneas `Co-Authored-By`). Hasta que conteste, no la añadas.
- Usa mis alias, no los comandos largos: `git s`, `git a`, `git all`, `git df`, `git l`, `git sw`, `git pr`, `git ps`. Ojo: `git st` es stash, no status.
- Para commitear usa siempre `git ci -m "..."` (nunca `git commit`): firma con mi llave SSH y agrega `Signed-off-by`. Variantes: `git cia`, `git cian`.
- Si la firma falla, avísame. No uses `--no-gpg-sign`, `--no-verify` ni cambies `user.email`: hay includes por remoto (GitHub personal, Sea Dragon).
- Usa `git --no-pager` cuando vayas a leer la salida (el pager es `delta`).
- Commit, push, `git psf`/`psr`, `git cl`, `git uc`, borrar ramas y cualquier reescritura de historia: sólo si lo pido, y confirma antes.
- Antes de commitear, revisa que no vayan secretos (`gitleaks`).

## Shell

- `cp`, `mv` y `rm` tienen `-i` y `ls` es `eza`: usa `command cp`, `command rm` y `command ls`.
- Busca con `rg` y `fd`; lee con `bat --paging=never` o `jq`, `yq`.
- Nunca ejecutes comandos que no terminan (`t`, `www`, `pglog`, `ncdu`, `btop`, `mc`, `tmux`, `fzf`, `tig`) ni los que piden `sudo`: dame el comando.
- Si un programa no existe, comprueba con `command -v` y dime qué usaste.

## Stack

Siempre las últimas versiones estables: PHP 8.6 y Composer, Node con fnm, Python con `uv` y `ruff`, PostgreSQL 19 (`psql` con las variables `PG*` ya exportadas), Go en `/usr/local/go`, Rust con rustup, Java 21 (Temurin) como JDK, Docker CE y Podman. Sin dependencias de macOS, Windows ni Snap.

## Antes de actuar

Pregunta antes de modificar o borrar algo que no pedí, y antes de acciones que no se pueden deshacer. Si algo no cuadra con esta guía, dímelo en vez de improvisar.

# graphify

- **graphify** (`~/.claude/skills/graphify/SKILL.md`) - any input to knowledge graph. Trigger: `/graphify` When the user types `/graphify`, use the installed graphify skill or instructions before doing anything else.
