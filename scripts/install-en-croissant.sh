#!/usr/bin/env bash
set -euo pipefail

# En Croissant (interfaz de ajedrez: análisis con motores como Stockfish, que
# descarga desde la propia aplicación, bases de partidas y repertorios) no está
# en Fedora: se instala el RPM de los releases del upstream (paquete
# en-croissant), en una versión fija y con su sha256 (scripts/lib/release-rpm.sh).
# Si ya está esa versión, no hace nada. Lo ejecuta extras-install.sh.
#
# Para actualizar: bash scripts/bump-version.sh install-en-croissant.sh (cambia
# version y sha256 con el digest que GitHub publica para el archivo, tras
# comprobarlo); check-versions.sh avisa cuando hay una versión nueva.

scripts_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib/release-rpm.sh
source "${scripts_dir}/lib/release-rpm.sh"

version="0.16.2"
sha256="4667ce05aa4859930ed3b69d5f9df3ceb070b1758b83839b619a666483daf564"
repo_url="https://github.com/franciscoBSalgueiro/en-croissant.git"
tag_prefix="v"
asset="en-croissant-${version}-1.x86_64.rpm"
rpm_url="${repo_url%.git}/releases/download/${tag_prefix}${version}/${asset}"

install_release_rpm en-croissant "${version}" "${rpm_url}" "${sha256}"
