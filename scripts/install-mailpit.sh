#!/usr/bin/env bash
set -euo pipefail

# Mailpit (correo de desarrollo: recibe por SMTP lo que mandan las aplicaciones y
# lo muestra en una interfaz web) no está en Fedora: se instala el binario de los
# releases del upstream, en una versión fija y con su sha256, en
# ~/.local/bin/mailpit, y se habilita systemd/mailpit.service (unidad de usuario
# que enlaza dotfiles-install.sh; SMTP en 127.0.0.1:1025, web en 127.0.0.1:8025,
# también como https://mailpit.lvh.me por Caddy). Si ya está esa versión, solo
# comprueba el servicio. Lo ejecuta extras-install.sh.
#
# Para actualizar: bash scripts/bump-version.sh install-mailpit.sh (cambia version y
# sha256 con el digest que GitHub publica para el archivo, tras comprobarlo);
# check-versions.sh avisa cuando hay una versión nueva.

version="1.34.1"
sha256="018fb5d931f8d3725ea46839622fcb89ab2440a104186c7f410a74ada04895cc"
repo_url="https://github.com/axllent/mailpit.git"
tag_prefix="v"
asset="mailpit-linux-amd64.tar.gz"
archive_url="${repo_url%.git}/releases/download/${tag_prefix}${version}/${asset}"
bin="${HOME}/.local/bin/mailpit"
data_dir="${XDG_DATA_HOME:-${HOME}/.local/share}/mailpit"
version_file="${data_dir}/version"
unit="${XDG_CONFIG_HOME:-${HOME}/.config}/systemd/user/mailpit.service"

# El servicio requiere la sesión del usuario y la unidad enlazada (scripts/lib/links.sh)
enable_service() {
  if [[ ! -f "${unit}" ]]; then
    echo "Advertencia: no está enlazada mailpit.service; debe ejecutarse dotfiles-install.sh." >&2
    return
  fi
  if systemctl --user daemon-reload && systemctl --user enable --now mailpit.service; then
    echo "Activado  mailpit.service (SMTP 127.0.0.1:1025, web http://localhost:8025)"
  else
    echo "Advertencia: no se pudo activar mailpit.service; debe ejecutarse a mano:" >&2
    echo "  systemctl --user enable --now mailpit.service" >&2
  fi
}

if [[ -x "${bin}" ]] && [[ "$(cat "${version_file}" 2>/dev/null)" == "${version}" ]]; then
  echo "Mailpit ${version} ya está instalado."
  enable_service
  exit 0
fi

echo "Instalando Mailpit ${version}..."
download_dir="$(mktemp -d)"
trap 'rm -rf "${download_dir}"' EXIT

curl --proto '=https' --tlsv1.2 -sSfL -o "${download_dir}/${asset}" "${archive_url}"
echo "${sha256}  ${download_dir}/${asset}" | sha256sum -c --quiet
tar -C "${download_dir}" -xzf "${download_dir}/${asset}" mailpit

install -D -m 755 "${download_dir}/mailpit" "${bin}"
install -d "${data_dir}"
echo "${version}" >"${version_file}"
echo "Mailpit ${version} instalado en ${bin}."

enable_service
# Con el binario nuevo, si ya estaba en marcha
systemctl --user try-restart mailpit.service 2>/dev/null || true
