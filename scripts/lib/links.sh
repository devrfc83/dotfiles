# shellcheck shell=bash
# Enlaces de los dotfiles en $HOME: la lista única. La usan dotfiles-install.sh,
# que los crea (con --mostrar, los imprime como órdenes ln -sf), y
# dotfiles-uninstall.sh, que los quita. docs/instalacion.md y CLAUDE.md remiten aquí.
# Se carga con source.

# origen (relativo al repositorio, o ruta absoluta):destino (relativo a $HOME)
# shellcheck disable=SC2034
links=(
  "curl/curlrc:.curlrc"
  "editorconfig/editorconfig:.editorconfig"
  "flowmark/flowmark.toml:.flowmark.toml"
  "fontconfig/conf.d/50-aptos-display.conf:.config/fontconfig/conf.d/50-aptos-display.conf"
  "fontconfig/conf.d/60-noto-color-emoji.conf:.config/fontconfig/conf.d/60-noto-color-emoji.conf"
  "gnome/background.jpg:.config/background"
  "gnome/menus/gnome-applications.menu:.config/menus/gnome-applications.menu"
  "git/gitconfig:.gitconfig"
  "git/gitconfig-personal:.gitconfig-personal"
  "git/gitconfig-seadragon:.gitconfig-seadragon"
  "git/gitignore:.gitignore"
  "git/gitattributes:.gitattributes"
  "git/hooks:.config/git/hooks"
  "input/dircolors:.dircolors"
  "input/inputrc:.inputrc"
  "mc/skins/dracula.ini:.local/share/mc/skins/dracula.ini"
  "opencode/opencode.json:.config/opencode/opencode.json"
  "opencode/tui.json:.config/opencode/tui.json"
  "pgcli/config:.config/pgcli/config"
  "postgresql/psqlrc:.psqlrc"
  "psysh/config.php:.config/psysh/config.php"
  "ripgrep/ripgreprc:.config/ripgrep/ripgreprc"
  "screen/screenrc:.screenrc"
  # Instrucciones globales de Claude Code (se cargan al inicio de cada sesión)
  "claude/CLAUDE.md:.claude/CLAUDE.md"
  # Skills globales de Claude Code, archivo por archivo: ~/.claude/skills es un
  # directorio real, porque Claude guarda ahí las sincronizadas (synced/)
  "skills/personal-shell-env/SKILL.md:.claude/skills/personal-shell-env/SKILL.md"
  "skills/system/run-workflow/SKILL.md:.claude/skills/system/run-workflow/SKILL.md"
  # Spotify (Flatpak) por X11: así no muestra el panel azul (spotify/)
  "spotify/flatpak-override:.local/share/flatpak/overrides/com.spotify.Client"
  "spotify/spotify-flags.conf:.var/app/com.spotify.Client/config/spotify-flags.conf"
  "tmux/tmux.conf:.tmux.conf"
  "tmux/tmux-weather.sh:.local/bin/tmux-weather"
  "tmux/clipboard-copy.sh:.local/bin/clipboard-copy"
  "vim/vimrc:.vimrc"
  "vim/gvim.desktop:.local/share/applications/gvim.desktop"
  "node/npmrc:.npmrc"
  "zed/settings.json:.config/zed/settings.json"
  "zed/debug.json:.config/zed/debug.json"
  "zed/keymap.json:.config/zed/keymap.json"
  "zed/snippets/javascript.json:.config/zed/snippets/javascript.json"
  "zed/snippets/typescript.json:.config/zed/snippets/typescript.json"
  "zed/snippets/tsx.json:.config/zed/snippets/tsx.json"
  "zsh/zlogout:.zlogout"
  "zsh/zshenv:.zshenv"
  "zsh/zshrc:.zshrc"
  "zsh/zshoptions:.zshoptions"
  "zsh/zshaliases:.zshaliases"
  "zsh/zshfunctions:.zshfunctions"
  "zsh/scripts/buenos_dias.zsh:.local/bin/buenos-dias"
  "zsh/scripts/bw2kp.py:.local/bin/bw2kp"
  "systemd/buenos-dias.service:.config/systemd/user/buenos-dias.service"
  "systemd/buenos-dias.timer:.config/systemd/user/buenos-dias.timer"
  "systemd/bw2kp.service:.config/systemd/user/bw2kp.service"
  "systemd/bw2kp.timer:.config/systemd/user/bw2kp.timer"
  "systemd/mailpit.service:.config/systemd/user/mailpit.service"
  # vimx (Vim con portapapeles, paquete vim-X11) con los nombres de siempre;
  # Vim elige el modo según el nombre (vimdiff compara, view abre en sólo lectura)
  "/usr/bin/vimx:.local/bin/vim"
  "/usr/bin/vimx:.local/bin/vi"
  "/usr/bin/vimx:.local/bin/vimdiff"
  "/usr/bin/vimx:.local/bin/view"
)

# link_source <origen>: la ruta absoluta del origen de un enlace
link_source() {
  if [[ "$1" == /* ]]; then
    echo "$1"
  else
    echo "${repo_root:?}/$1"
  fi
}
