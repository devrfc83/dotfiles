#!/usr/bin/env bash
set -euo pipefail

# Genera la fuente «Emoji para Zed» (~/.local/share/fonts/EmojiParaZed.ttf), con la
# que Zed muestra en color todos los emojis. Es una copia de Noto Color Emoji (la de
# mapas de bits, que dotfiles-install.sh copia desde Nextcloud) con otro nombre y una
# «m» en blanco: Zed descarta como respaldo las fuentes sin esa letra y, sin
# respaldo, toma de DejaVu Sans los emojis que ésta trae en blanco y negro (☕, ♟).
# La usan buffer_font_fallbacks y terminal.font_fallbacks en zed/settings.json;
# fontconfig/conf.d/60-noto-color-emoji.conf la oculta a los demás programas.
# Requiere uv (packages.txt), que descarga fonttools. Si el resultado no cambió, no
# hace nada. Debe ejecutarse de nuevo al actualizar Noto Color Emoji. Lo ejecuta
# extras-install.sh.

fonttools_version="4.68.0"
scripts_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fonts_dir="${XDG_DATA_HOME:-${HOME}/.local/share}/fonts"
source_font="${fonts_dir}/NotoColorEmoji.ttf"
target_font="${fonts_dir}/EmojiParaZed.ttf"

if [[ ! -f "${source_font}" ]]; then
  echo "No se encontró ${source_font} (Respaldos/Fonts de Nextcloud; dotfiles-install.sh)." >&2
  exit 1
fi

tmp_dir="$(mktemp -d)"
trap 'rm -rf "${tmp_dir}"' EXIT
uv run --quiet --no-project --with "fonttools==${fonttools_version}" \
  python "${scripts_dir}/lib/emoji-zed.py" "${source_font}" "${tmp_dir}/EmojiParaZed.ttf"

if cmp -s "${tmp_dir}/EmojiParaZed.ttf" "${target_font}"; then
  echo "Emoji para Zed ya está al día."
  exit 0
fi
install -m 644 "${tmp_dir}/EmojiParaZed.ttf" "${target_font}"
if command -v fc-cache >/dev/null 2>&1; then
  fc-cache -f
fi
echo "Emoji para Zed instalada en ${target_font}. Debe reiniciarse Zed."
