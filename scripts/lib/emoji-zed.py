"""Genera «Emoji para Zed» a partir de Noto Color Emoji (lo usa install-emoji-zed.sh).

Uso: emoji-zed.py <NotoColorEmoji.ttf> <destino.ttf>

Agrega una «m» en blanco (el glifo del espacio) y cambia el nombre de la familia.
"""

import sys

from fontTools.ttLib import TTFont

FAMILY = "Emoji para Zed"
POSTSCRIPT = "EmojiParaZed"

source, target = sys.argv[1:]
# Sin recalcTimestamp: con la misma fuente, el resultado es siempre idéntico
font = TTFont(source, recalcTimestamp=False)

if "CBDT" not in font:
    sys.exit(f"{source} no es la versión de mapas de bits (CBDT), la que Zed dibuja.")

added = False
for table in font["cmap"].tables:
    # El formato 14 sólo tiene secuencias de variación
    if table.format != 14 and ord(" ") in table.cmap:
        table.cmap[ord("m")] = table.cmap[ord(" ")]
        added = True
if not added:
    sys.exit(f"{source} no tiene el glifo del espacio.")

# 1 y 16: familia; 4: nombre completo; 6: nombre PostScript
for record in font["name"].names:
    if record.nameID in (1, 4, 16):
        record.string = FAMILY
    elif record.nameID == 6:
        record.string = POSTSCRIPT

font.save(target)
