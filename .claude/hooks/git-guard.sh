#!/usr/bin/env bash
set -euo pipefail

# Hook PreToolUse de Claude Code para este repositorio (lo declara
# .claude/settings.json): bloquea las órdenes de Bash que harían un commit o un
# push fuera del flujo de la skill dotfiles-workflow. El repositorio no guarda
# historial: los cambios se funden en el único commit con git rfc y se suben con
# git psr origin seadragon. Se permiten git rfc, git psr y git push con un lease
# explícito (--force-with-lease=<rama>:<commit>); se bloquean git commit, git
# push sin ese lease y sus alias (ci, cia, cie, cian, ps, psf, psu).
# Recibe en la entrada estándar el JSON de la herramienta; sale con 2 y un
# mensaje en stderr para bloquear (Claude lo lee), o con 0 para dejar pasar.

if ! command -v jq >/dev/null 2>&1; then
  echo "Bloqueado por .claude/hooks/git-guard.sh: falta jq." >&2
  exit 2
fi

command="$(jq -r '.tool_input.command // empty')"

# git (o ruta a git), con opciones globales opcionales (-C/-c, --git-dir, --no-pager...), y el subcomando
git_opt='(-[Cc][[:space:]]+([^[:space:]]+|"[^"]*"|'\''[^'\'']*'\'')|--git-dir(=[^[:space:]]+|[[:space:]]+[^[:space:]]+)|--work-tree(=[^[:space:]]+|[[:space:]]+[^[:space:]]+)|--no-pager)'
git_re="(^|[;&|(\`[:space:]])(/[^[:space:]]+/)?git([[:space:]]+${git_opt})*[[:space:]]+"
# Fin del subcomando: espacio, separador de órdenes o fin de línea
end_re='([[:space:];&|)]|$)'
commit_re="${git_re}(commit|ci|cia|cie|cian)${end_re}"
push_re="${git_re}(push|ps|psf|psu)${end_re}"
lease_re='--force-with-lease=[^[:space:]]+:[0-9a-f]{7,}'

block() {
  echo "Bloqueado por .claude/hooks/git-guard.sh: $1" >&2
  echo "Carga la skill dotfiles-workflow antes de un commit o un push: este repositorio" \
    "no guarda historial (git rfc para fundir los cambios, git psr origin seadragon para subirlos)." >&2
  exit 2
}

if [[ "${command}" =~ ${commit_re} ]]; then
  block "commit nuevo o enmienda sin git rfc."
fi

# Comprueba cada segmento separado por ;, &&, ||, |, & o salto de línea para evitar
# que un push con lease en un segmento encubra otro push sin lease.
while IFS= read -r segment; do
  if [[ "${segment}" =~ ${push_re} ]] && ! [[ "${segment}" =~ ${lease_re} ]]; then
    block "push sin un lease explícito."
  fi
done < <(printf '%s\n' "${command}" | sed -E 's/(&&|\|\||[;|&])/\n/g')

exit 0
