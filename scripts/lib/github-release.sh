# shellcheck shell=bash
# Consultas a los releases de GitHub de los programas de descarga fija (los
# install-*.sh con repo_url, tag_prefix, asset, version y sha256). La usan
# check-versions.sh, que avisa de versiones nuevas, y bump-version.sh, que las
# aplica. Requiere curl y jq. Se carga con source. Si gh está autenticado, sus
# consultas usan su token: sin él, la API de GitHub limita a 60 por hora.

# gh_get <url>: GET a la API de GitHub con el token de gh (si hay sesión). El
# token va por la entrada estándar de curl (-K -), no en la línea de órdenes, y
# sólo se envía a api.github.com.
gh_get() {
  local token=""
  if command -v gh >/dev/null 2>&1; then
    token="$(gh auth token 2>/dev/null || true)"
  fi
  if [[ -n "${token}" ]]; then
    printf 'header = "Authorization: Bearer %s"\n' "${token}" |
      curl -sf --max-time 15 -K - "$1"
  else
    curl -sf --max-time 15 "$1"
  fi
}

# pinned_value <archivo> <variable>: el valor de <variable>="..." en el archivo,
# sin expandir (asset conserva ${version})
pinned_value() {
  sed -n "s/^$2=\"\([^\"]*\)\".*/\1/p" "$1" | head -n 1 || true
}

# release_asset <archivo> <versión>: nombre del archivo del release, con ${version}
# sustituido por <versión>
release_asset() {
  local raw
  raw="$(pinned_value "$1" asset)"
  printf '%s\n' "${raw//\$\{version\}/$2}"
}

# latest_release <repo_url> <prefijo>: versión del release publicado más nuevo cuyo
# tag empieza por <prefijo> (sin borradores ni prerelease). Vacío si no se pudo
# consultar. No se usa el último tag: hay proyectos, como DBeaver, con tags que nunca
# se publican, y repositorios, como el de Bitwarden, con releases de varios programas.
latest_release() {
  local api tag
  api="${1%.git}"
  api="https://api.github.com/repos/${api#https://github.com/}/releases?per_page=100"
  tag="$(gh_get "${api}" 2>/dev/null | jq -r --arg p "$2" \
    '[.[] | select((.draft or .prerelease | not) and (.tag_name | startswith($p)))][0].tag_name // empty' \
    2>/dev/null || true)"
  tag="${tag#"$2"}"
  printf '%s\n' "${tag}"
}

# release_digest <repo_url> <tag> <archivo>: sha256 que GitHub publica para el archivo
# del release (vacío si no lo publica)
release_digest() {
  local api
  api="${1%.git}"
  api="https://api.github.com/repos/${api#https://github.com/}/releases/tags/$2"
  gh_get "${api}" 2>/dev/null | jq -r --arg n "$3" \
    '.assets[] | select(.name == $n) | (.digest // empty)' 2>/dev/null |
    sed -n 's/^sha256://p' | head -n 1 || true
}
