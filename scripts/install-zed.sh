#!/usr/bin/env bash
set -euo pipefail

# Instala Zed (no está en Fedora) con el tarball de sus releases de GitHub, en una
# versión fija y con su sha256: lo deja en ~/.local/zed.app, con el enlace
# ~/.local/bin/zed y su entrada en el menú de aplicaciones, como su instalador
# oficial (https://zed.dev/install.sh), pero sin ejecutar un script remoto sin
# verificar. Si ya está, no hace nada: Zed se actualiza solo, así que la versión
# fija sólo cuenta en una instalación nueva. Lo ejecuta extras-install.sh; los
# ajustes están en zed/settings.json.
#
# Para actualizar: bash scripts/bump-version.sh install-zed.sh (cambia version y
# sha256 con el digest que GitHub publica para el archivo, tras comprobarlo);
# check-versions.sh avisa cuando hay una versión nueva.

version="1.33.0"
sha256="6faf1458d6b77315b9db8d1e5d2ce8d38bf0b0ed31b70d546abc040760da3eba"
repo_url="https://github.com/zed-industries/zed.git"
tag_prefix="v"
asset="zed-linux-x86_64.tar.gz"
archive_url="${repo_url%.git}/releases/download/${tag_prefix}${version}/${asset}"
app_dir="${HOME}/.local/zed.app"
bin="${HOME}/.local/bin/zed"
desktop_file="${XDG_DATA_HOME:-${HOME}/.local/share}/applications/dev.zed.Zed.desktop"

if [[ -x "${app_dir}/bin/zed" ]]; then
  echo "Zed ya está instalado (se actualiza solo)."
  exit 0
fi

echo "Instalando Zed ${version}..."
# En el mismo sistema de archivos que el destino (/tmp suele estar en RAM): así el
# mv del final es un cambio de nombre y no una copia que pueda quedar a medias
mkdir -p "$(dirname "${app_dir}")"
download_dir="$(mktemp -d "${app_dir}.XXXXXX")"
trap 'rm -rf "${download_dir}"' EXIT

curl --proto '=https' --tlsv1.2 -sSfL -o "${download_dir}/zed.tar.gz" "${archive_url}"
echo "${sha256}  ${download_dir}/zed.tar.gz" | sha256sum -c --quiet
# El tarball trae zed.app/ en la raíz
tar -C "${download_dir}" -xzf "${download_dir}/zed.tar.gz"
if [[ ! -x "${download_dir}/zed.app/bin/zed" ]]; then
  echo "El tarball de Zed ${version} no trae zed.app/bin/zed; no se instala." >&2
  exit 1
fi

install -d "$(dirname "${bin}")" "$(dirname "${desktop_file}")"
rm -rf "${app_dir}"
mv "${download_dir}/zed.app" "${app_dir}"
ln -sf "${app_dir}/bin/zed" "${bin}"

# La entrada del menú, con el ícono y el ejecutable en rutas absolutas (lo mismo
# que hace el instalador oficial)
sed -e "s|Icon=zed|Icon=${app_dir}/share/icons/hicolor/512x512/apps/zed.png|g" \
  -e "s|Exec=zed|Exec=${app_dir}/bin/zed|g" \
  "${app_dir}/share/applications/dev.zed.Zed.desktop" >"${desktop_file}"

# Bibliotecas que falten (el instalador oficial también lo revisa)
missing="$(ldd "${app_dir}/libexec/zed-editor" 2>/dev/null | sed -n 's/^[[:space:]]*\(.*\) => not found$/\1/p' || true)"
if [[ -n "${missing}" ]]; then
  echo "Advertencia: faltan bibliotecas que Zed necesita:" >&2
  while IFS= read -r lib; do
    echo "  ${lib}" >&2
  done <<<"${missing}"
fi

echo "Zed ${version} instalado en ${app_dir}."
