# shellcheck shell=bash
# Consultas al upstream de los programas de descarga fija que no publican en
# GitHub: Go (go.dev), Android Studio (la lista de JetBrains) y ngrok (su descarga
# estable). La usan check-versions.sh, que avisa de versiones nuevas, y
# bump-version.sh, que las aplica. Requiere curl, jq y tar. Se carga con source.
# Cada función imprime una línea vacía si no se pudo consultar.

# go_latest: «<versión> <sha256>» de la versión estable más nueva de Go, con el
# sha256 de su tarball linux-amd64 (sin el prefijo go)
go_latest() {
  local release
  release="$(curl -sf --max-time 15 'https://go.dev/dl/?mode=json' 2>/dev/null |
    jq -r '.[0] | .version + " " + (.files[] | select(.os == "linux" and .arch == "amd64" and .kind == "archive") | .sha256)' \
      2>/dev/null || true)"
  printf '%s\n' "${release#go}"
}

# studio_latest: «<versión> <archivo> <sha256>» de la versión estable más nueva
# (Release o Patch) de Android Studio, con el nombre y el sha256 de su tarball de
# Linux
studio_latest() {
  curl -sfL --max-time 15 https://jb.gg/android-studio-releases-list.json 2>/dev/null |
    jq -r '[.content.item[] | select(.channel == "Release" or .channel == "Patch")][0] |
      .version + " " + (.download[] | select(.link | endswith("-linux.tar.gz")) | (.link | split("/") | last) + " " + .checksum)' \
      2>/dev/null || true
}

# ngrok_url <versión|stable>: URL del tarball linux-amd64 de ngrok
ngrok_url() {
  printf 'https://bin.equinox.io/c/bNyj1mQVY4c/ngrok-v3-%s-linux-amd64.tgz\n' "$1"
}

# ngrok_version <archivo.tgz>: la versión que informa el binario del tarball. ngrok
# no publica sus versiones, así que se pregunta al propio binario
ngrok_version() {
  local dir
  dir="$(mktemp -d)"
  if tar -xzf "$1" -C "${dir}" ngrok 2>/dev/null; then
    "${dir}/ngrok" version 2>/dev/null | awk '{print $3}' || true
  fi
  rm -rf "${dir}"
}

# ngrok_latest: versión de la descarga estable de ngrok
ngrok_latest() {
  local dir
  dir="$(mktemp -d)"
  if curl -sfL --max-time 60 -o "${dir}/ngrok.tgz" "$(ngrok_url stable)"; then
    ngrok_version "${dir}/ngrok.tgz"
  else
    echo
  fi
  rm -rf "${dir}"
}
