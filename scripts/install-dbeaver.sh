#!/usr/bin/env bash
set -euo pipefail

# DBeaver Community Edition (cliente de bases de datos: PostgreSQL, SQLite, MySQL
# y otras por JDBC) no está en Fedora: se instala el RPM de los releases del
# upstream (paquete dbeaver-ce, con su propio JRE: no depende del Java del
# sistema), en una versión fija y con su sha256 (scripts/lib/release-rpm.sh). Si
# ya está esa versión, no hace nada. Lo ejecuta extras-install.sh.
#
# Para actualizar: bash scripts/bump-version.sh install-dbeaver.sh (cambia version y
# sha256 con el digest que GitHub publica para el archivo, tras comprobarlo);
# check-versions.sh avisa cuando hay una versión nueva.

scripts_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib/release-rpm.sh
source "${scripts_dir}/lib/release-rpm.sh"

version="26.3.0"
sha256="ce1a04b5a424b5eb67686f7876ea1cb0a85b6e7badc6ad5d10f1544afc96d894"
repo_url="https://github.com/dbeaver/dbeaver.git"
tag_prefix=""
asset="dbeaver-ce-${version}-linux-x86_64.rpm"
rpm_url="${repo_url%.git}/releases/download/${tag_prefix}${version}/${asset}"

# El RPM rompe /usr/bin/dbeaver al actualizar: el %post del paquete nuevo hace
# ln -s sin -f (falla si el enlace existe, y dnf termina con error) y después el
# %preun del viejo borra el enlace. Antes de actualizar se quita, para que el
# %post no falle, y al final se vuelve a crear si falta.
link="/usr/bin/dbeaver"
installed="$(rpm -q --qf '%{VERSION}' dbeaver-ce 2>/dev/null || true)"
if [[ -n "${installed}" && "${installed}" != "${version}" && -L "${link}" ]]; then
  sudo rm -f "${link}"
fi

install_release_rpm dbeaver-ce "${version}" "${rpm_url}" "${sha256}"

if [[ ! -e "${link}" ]]; then
  sudo ln -sfn /usr/share/dbeaver-ce/dbeaver "${link}"
  echo "Enlazado  ${link} (lo borró la actualización del RPM)"
fi
