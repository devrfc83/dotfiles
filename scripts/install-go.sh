#!/usr/bin/env bash
set -euo pipefail

# Instala Go con el tarball oficial de go.dev en /usr/local/go (Fedora va una
# versión menor atrás), y luego gopls (servidor de lenguaje), delve (depurador),
# govulncheck (vulnerabilidades conocidas en las dependencias) y shfmt (formato de
# scripts de shell; no está en Fedora 45) con go install. El GOPATH es
# ~/.local/go en vez de ~/go: se fija con go env -w (en ~/.config/go/env, que Go
# lee siempre, también desde los editores), así que los programas quedan en
# ~/.local/go/bin. Si ya está la versión fijada, no descarga Go; los programas se
# actualizan siempre a la última. El PATH lo agrega zsh/zshenv.
# Lo ejecuta extras-install.sh.
#
# Para actualizar: bash scripts/bump-version.sh install-go.sh (cambia go_version y
# go_sha256 con los de https://go.dev/dl/?mode=json, después de comprobar el
# tarball); check-versions.sh avisa cuando hay una versión nueva.

go_version="1.27.5"
go_sha256="174b28eaedab04ef98bf14ee72d24122d14f66fcde618c76028b61d9f88fff91"
go_url="https://go.dev/dl/go${go_version}.linux-amd64.tar.gz"
go_root="/usr/local/go"
go_bin="${go_root}/bin/go"

if [[ "$(head -n 1 "${go_root}/VERSION" 2>/dev/null)" == "go${go_version}" ]]; then
  echo "Go ${go_version} ya está instalado."
else
  echo "Instalando Go ${go_version} (go.dev)..."
  download_dir="$(mktemp -d)"
  trap 'rm -rf "${download_dir}"' EXIT

  curl --proto '=https' --tlsv1.2 -sSfL -o "${download_dir}/go.tar.gz" "${go_url}"
  echo "${go_sha256}  ${download_dir}/go.tar.gz" | sha256sum -c --quiet

  # go.dev indica no extraer encima de una versión anterior: quedarían archivos
  # viejos. Se extrae al lado y se reemplaza al final: si tar falla, la versión
  # anterior sigue instalada
  go_new="${go_root}.new"
  sudo rm -rf "${go_new}"
  sudo install -d -m 755 "${go_new}"
  sudo tar -C "${go_new}" --strip-components=1 -xzf "${download_dir}/go.tar.gz"
  sudo rm -rf "${go_root}"
  sudo mv -T "${go_new}" "${go_root}"
  echo "Go ${go_version} instalado en ${go_root}."
fi

# La caché de módulos (GOMODCACHE) cuelga del GOPATH y se mueve con él
"${go_bin}" env -w GOPATH="${HOME}/.local/go"

echo "── gopls, delve, govulncheck y shfmt ──"
"${go_bin}" install golang.org/x/tools/gopls@latest
"${go_bin}" install github.com/go-delve/delve/cmd/dlv@latest
"${go_bin}" install golang.org/x/vuln/cmd/govulncheck@latest
"${go_bin}" install mvdan.cc/sh/v3/cmd/shfmt@latest
