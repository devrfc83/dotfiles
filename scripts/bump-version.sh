#!/usr/bin/env bash
set -euo pipefail

# Actualiza un programa de descarga fija (los install-*.sh de release: Mailpit,
# Bruno, DBeaver, En Croissant y Bitwarden) a una versión publicada en GitHub:
# cambia version y sha256 en su script. El sha256 es el digest que GitHub publica
# para el archivo; antes de escribirlo, el archivo se descarga y se comprueba que
# coincide con ese digest. Si la versión es la fijada pero su sha256 no coincide
# con GitHub, lo corrige (así repara un sha256 mal copiado). No instala nada:
# después se ejecuta el install-*.sh. Requiere curl y jq.
#
# Uso: bash scripts/bump-version.sh install-mailpit.sh [versión]
#   Sin versión, toma la del release más nuevo (ver check-versions.sh).

scripts_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib/github-release.sh
source "${scripts_dir}/lib/github-release.sh"

script="${1:-}"
file="${scripts_dir}/${script}"
if [[ -z "${script}" || ! -f "${file}" ]]; then
  echo "Uso: bash scripts/bump-version.sh install-<programa>.sh [versión]" >&2
  exit 1
fi
if ! grep -q '^tag_prefix=' "${file}" || ! grep -q '^asset=' "${file}"; then
  echo "${script} no es un programa de release (faltan tag_prefix o asset)." >&2
  exit 1
fi

url="$(pinned_value "${file}" repo_url)"
prefix="$(pinned_value "${file}" tag_prefix)"
current="$(pinned_value "${file}" version)"
pinned_sha="$(pinned_value "${file}" sha256)"

version="${2:-$(latest_release "${url}" "${prefix}")}"
if [[ -z "${version}" ]]; then
  echo "No se pudo consultar el release de ${url}." >&2
  exit 1
fi

tag="${prefix}${version}"
asset="$(release_asset "${file}" "${version}")"
digest="$(release_digest "${url}" "${tag}" "${asset}")"
if [[ -z "${digest}" ]]; then
  echo "GitHub no publica sha256 para ${asset} en ${tag}; no se cambia nada." >&2
  exit 1
fi
if [[ "${version}" == "${current}" && "${digest}" == "${pinned_sha}" ]]; then
  echo "${script} ya está en ${version} (sha256 verificado)."
  exit 0
fi

# Se descarga y se comprueba antes de escribir: el digest viene de la API de GitHub
download_dir="$(mktemp -d)"
trap 'rm -rf "${download_dir}"' EXIT
echo "Descargando ${asset} (${tag}) para comprobar su sha256..."
curl --proto '=https' --tlsv1.2 -sSfL -o "${download_dir}/${asset}" "${url%.git}/releases/download/${tag}/${asset}"
actual="$(sha256sum "${download_dir}/${asset}" | cut -d ' ' -f 1)"
if [[ "${actual}" != "${digest}" ]]; then
  echo "El archivo descargado (${actual}) no coincide con el digest de GitHub (${digest}); no se cambia nada." >&2
  exit 1
fi

sed -i -e "s/^version=\".*\"/version=\"${version}\"/" -e "s/^sha256=\".*\"/sha256=\"${digest}\"/" "${file}"
echo "${script}: ${current} -> ${version} (sha256 ${digest})"
echo "Siguiente paso: bash scripts/${script} (instala la versión nueva)."
