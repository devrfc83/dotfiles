#!/usr/bin/env bash
set -euo pipefail

# Copia la licencia de Intelephense de Nextcloud (Importante/Intelephense/LICENSE)
# a ~/.config/intelephense/global/licence.txt, la carpeta global de Intelephense
# (oculta, dentro de ~/.config). La clave no entra en el repositorio: sólo se lee
# del archivo sincronizado. Si el archivo no existe en este equipo, avisa y
# termina sin error. Sólo escribe si la clave cambió; el archivo queda con
# permisos 600. Lo ejecuta extras-install.sh.

scripts_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib/nextcloud.sh
source "${scripts_dir}/lib/nextcloud.sh"

license_remote="Importante/Intelephense/LICENSE"
license_dir="${HOME}/.config/intelephense/global"
license_file="${license_dir}/licence.txt"

if ! license_src="$(nextcloud_path "${license_remote}")"; then
  echo "Advertencia: ${license_remote} no está sincronizado; no se instaló la licencia de Intelephense." >&2
  exit 0
fi

# $(<archivo) quita los saltos de línea finales; la clave debe ser una sola línea
# sin espacios. No se imprime nunca.
license_key="$(<"${license_src}")"
if [[ -z "${license_key}" || "${license_key}" == *[[:space:]]* ]]; then
  echo "Error: ${license_remote} debe tener una sola línea, sin espacios; no se copió." >&2
  exit 1
fi

# mkdir -p no cambia los permisos de la carpeta si ya existe (la usa Intelephense).
mkdir -p "${license_dir}"
if [[ -f "${license_file}" ]] && [[ "$(<"${license_file}")" == "${license_key}" ]]; then
  echo "Correcto  ~/.config/intelephense/global/licence.txt"
  exit 0
fi

(umask 077 && printf '%s\n' "${license_key}" >"${license_file}")
chmod 600 "${license_file}"
echo "Copiado   ~/.config/intelephense/global/licence.txt (Nextcloud: ${license_remote})"
