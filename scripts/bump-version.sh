#!/usr/bin/env bash
set -euo pipefail

# Actualiza la versión fija de un programa de descarga y su sha256 en su
# install-*.sh. No instala nada: después se ejecuta el install-*.sh. Requiere curl,
# jq y tar. Programas que entiende:
#
# - Los de release en GitHub (los install-*.sh con tag_prefix y asset: Mailpit,
#   Bruno, DBeaver, En Croissant, Bitwarden y Zed), a la versión indicada o a la
#   más nueva. El sha256 es el digest que GitHub publica para el archivo; antes
#   de escribirlo, el archivo se descarga y se comprueba que coincide. Si la
#   versión es la fijada pero su sha256 no coincide con GitHub, lo corrige (así
#   repara un sha256 mal copiado).
# - Go (install-go.sh): la versión más nueva de go.dev, con el sha256 que publica;
#   el tarball (unos 70 MB) se descarga y se comprueba antes de escribirlo.
# - Android Studio (install-android-studio.sh): la versión estable más nueva de la
#   lista de JetBrains, con el nombre y el sha256 que publica. No se descarga (son
#   1,6 GB): install-android-studio.sh comprueba el sha256 al instalar.
# - ngrok (install-ngrok.sh): no publica sha256, así que se descarga el tarball
#   versionado, se comprueba que el binario informa esa versión y se calcula.
#
# En Go, Android Studio y ngrok sólo puede elegirse la versión más nueva.
#
# Uso: bash scripts/bump-version.sh install-<programa>.sh [versión]
#   Sin versión, toma la más nueva (ver check-versions.sh).

scripts_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib/github-release.sh
source "${scripts_dir}/lib/github-release.sh"
# shellcheck source=scripts/lib/upstream.sh
source "${scripts_dir}/lib/upstream.sh"

script="${1:-}"
wanted="${2:-}"
file="${scripts_dir}/${script}"
if [[ -z "${script}" || ! -f "${file}" ]]; then
  echo "Uso: bash scripts/bump-version.sh install-<programa>.sh [versión]" >&2
  exit 1
fi

download_dir="$(mktemp -d)"
trap 'rm -rf "${download_dir}"' EXIT

# download <url> <archivo>: descarga a download_dir
download() {
  curl --proto '=https' --tlsv1.2 -sSfL -o "${download_dir}/$2" "$1"
}

# sha_of <archivo>: sha256 de un archivo de download_dir
sha_of() {
  sha256sum "${download_dir}/$1" | cut -d ' ' -f 1
}

# only_latest <más nueva>: falla si se pidió otra versión, o si no se pudo consultar
only_latest() {
  if [[ -z "$1" ]]; then
    echo "No se pudo consultar la versión más nueva de ${script}." >&2
    exit 1
  fi
  if [[ -n "${wanted}" && "${wanted}" != "$1" ]]; then
    echo "${script} sólo puede actualizarse a la versión más nueva ($1)." >&2
    exit 1
  fi
}

# set_values <variable>=<valor>...: reemplaza las líneas variable="..." del script
set_values() {
  local pair args=()
  for pair in "$@"; do
    args+=(-e "s|^${pair%%=*}=\".*\"|${pair%%=*}=\"${pair#*=}\"|")
  done
  sed -i "${args[@]}" "${file}"
}

# done_msg <antes> <después> <sha256>
done_msg() {
  echo "${script}: $1 -> $2 (sha256 $3)"
  echo "Siguiente paso: bash scripts/${script} (instala la versión nueva)."
}

bump_go() {
  local current latest sha actual
  current="$(pinned_value "${file}" go_version)"
  read -r latest sha <<<"$(go_latest)" || true
  only_latest "${latest}"
  if [[ "${latest}" == "${current}" && "${sha}" == "$(pinned_value "${file}" go_sha256)" ]]; then
    echo "${script} ya está en ${latest} (sha256 verificado)."
    return
  fi
  echo "Descargando go${latest}.linux-amd64.tar.gz para comprobar su sha256..."
  download "https://go.dev/dl/go${latest}.linux-amd64.tar.gz" go.tar.gz
  actual="$(sha_of go.tar.gz)"
  if [[ "${actual}" != "${sha}" ]]; then
    echo "El archivo descargado (${actual}) no coincide con el de go.dev (${sha}); no se cambia nada." >&2
    exit 1
  fi
  set_values "go_version=${latest}" "go_sha256=${sha}"
  done_msg "${current}" "${latest}" "${sha}"
}

bump_studio() {
  local current latest studio_file sha
  current="$(pinned_value "${file}" studio_version)"
  read -r latest studio_file sha <<<"$(studio_latest)" || true
  only_latest "${latest}"
  if [[ -z "${studio_file}" || ! "${sha}" =~ ^[0-9a-f]{64}$ ]]; then
    echo "La lista de JetBrains no trae el tarball de Linux de ${latest} con su sha256; no se cambia nada." >&2
    exit 1
  fi
  if [[ "${latest}" == "${current}" && "${sha}" == "$(pinned_value "${file}" studio_sha256)" ]]; then
    echo "${script} ya está en ${latest}."
    return
  fi
  set_values "studio_version=${latest}" "studio_file=${studio_file}" "studio_sha256=${sha}"
  done_msg "${current}" "${latest}" "${sha}"
  echo "(El sha256 es el que publica JetBrains; ${script} lo comprueba al descargar.)"
}

bump_ngrok() {
  local current latest sha reported
  current="$(pinned_value "${file}" version)"
  latest="$(ngrok_latest)"
  only_latest "${latest}"
  echo "Descargando ngrok ${latest} para calcular su sha256..."
  download "$(ngrok_url "${latest}")" ngrok.tgz
  reported="$(ngrok_version "${download_dir}/ngrok.tgz")"
  if [[ "${reported}" != "${latest}" ]]; then
    echo "El binario descargado informa la versión «${reported}», no ${latest}; no se cambia nada." >&2
    exit 1
  fi
  sha="$(sha_of ngrok.tgz)"
  if [[ "${latest}" == "${current}" && "${sha}" == "$(pinned_value "${file}" sha256)" ]]; then
    echo "${script} ya está en ${latest} (sha256 verificado)."
    return
  fi
  set_values "version=${latest}" "sha256=${sha}"
  done_msg "${current}" "${latest}" "${sha}"
}

bump_release() {
  local url prefix current pinned_sha version tag asset digest actual
  if ! grep -q '^tag_prefix=' "${file}" || ! grep -q '^asset=' "${file}"; then
    echo "${script} no es un programa que bump-version.sh sepa actualizar." >&2
    exit 1
  fi
  url="$(pinned_value "${file}" repo_url)"
  prefix="$(pinned_value "${file}" tag_prefix)"
  current="$(pinned_value "${file}" version)"
  pinned_sha="$(pinned_value "${file}" sha256)"

  version="${wanted:-$(latest_release "${url}" "${prefix}")}"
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
    return
  fi

  # Se descarga y se comprueba antes de escribir: el digest viene de la API de GitHub
  echo "Descargando ${asset} (${tag}) para comprobar su sha256..."
  download "${url%.git}/releases/download/${tag}/${asset}" "${asset}"
  actual="$(sha_of "${asset}")"
  if [[ "${actual}" != "${digest}" ]]; then
    echo "El archivo descargado (${actual}) no coincide con el digest de GitHub (${digest}); no se cambia nada." >&2
    exit 1
  fi
  set_values "version=${version}" "sha256=${digest}"
  done_msg "${current}" "${version}" "${digest}"
}

case "${script}" in
install-go.sh) bump_go ;;
install-android-studio.sh) bump_studio ;;
install-ngrok.sh) bump_ngrok ;;
*) bump_release ;;
esac
