#!/usr/bin/env bash
set -euo pipefail

# Copia al portapapeles la entrada estándar (o el archivo indicado): wl-copy si
# hay sesión Wayland ($WAYLAND_DISPLAY), xclip en X11. La usan tmux y screen en
# el modo copia; también sirve en la terminal (comando | clipboard-copy).
#
# Uso: clipboard-copy [archivo]

input="${1:-/dev/stdin}"

if [[ -n "${WAYLAND_DISPLAY:-}" ]] && command -v wl-copy >/dev/null 2>&1; then
  exec wl-copy <"${input}"
fi
if [[ -n "${DISPLAY:-}" ]] && command -v xclip >/dev/null 2>&1; then
  exec xclip -selection clipboard <"${input}"
fi
echo "clipboard-copy: no hay wl-copy (Wayland) ni xclip con DISPLAY (X11)." >&2
exit 1
