# Mantenimiento

Actualizar, revisar las versiones fijas, lint y desinstalar.

[← Volver al índice](README.md)

## Actualizar

`scripts/dotfiles-update.sh` actualiza todo en un solo comando, sin `sudo` (lo pide cuando hace falta): los paquetes DNF, también los que se agregaron a `packages.txt` desde la última vez; el firmware (`fwupdmgr`, que pide confirmación por cada dispositivo); los enlaces nuevos de `scripts/lib/links.sh` (`dotfiles-install.sh --enlaces`, que no vuelve a cargar los ajustes de GNOME); Node.js (la última de Node 26, con fnm, que queda como predeterminada); lo de `extras-install.sh`, también Flutter, el Android SDK, Mailpit, los paquetes globales de npm y opencode (Zed y Android Studio se actualizan solos); los paquetes globales de Composer, uv y pipx. Si un paso falla, sigue con los demás y lo informa al final (`scripts/lib/steps.sh`, que también usa `extras-install.sh`).

Al terminar ejecuta `scripts/check-versions.sh`, que compara con su upstream los programas compilados o descargados en una versión o commit fijo (pgFormatter, tty-clock, Genesis Plus GX, tint, el tema de iconos Tela, el cursor Bibata, nikto, Mailpit, Bruno, DBeaver, En Croissant, Bitwarden, Zed, Go, Android Studio y ngrok) y, si hay algo más nuevo, indica el valor que debe ponerse en su script. No cambia nada.

`scripts/bump-version.sh` cambia la versión y el sha256 en el script:

- Los programas de un release de GitHub (Mailpit, Bruno, DBeaver, En Croissant, Bitwarden y Zed), con el digest que GitHub publica para el archivo, después de descargarlo y comprobar que coincide. Sin versión, toma la más nueva; con una, la fija. Si la versión ya es la fijada pero su sha256 no coincide con GitHub, lo corrige.
- Go, con el sha256 que publica go.dev, después de descargar el tarball y comprobarlo.
- Android Studio, con el archivo y el sha256 que publica JetBrains; no lo descarga (son 1,6 GB): lo comprueba el instalador.
- ngrok, que no publica sha256: descarga el tarball, comprueba que el binario informa la versión y calcula el sha256.

En Go, Android Studio y ngrok sólo toma la versión más nueva. Los demás (pgFormatter, tty-clock, Genesis Plus GX, tint, Tela, Bibata y nikto) se cambian a mano con los valores que indica `check-versions.sh`. Luego se ejecuta el `install-*.sh` correspondiente para instalar la versión nueva.

```bash
bash scripts/dotfiles-update.sh                      # todo
bash scripts/check-versions.sh                       # sólo revisar las versiones fijas
bash scripts/bump-version.sh install-dbeaver.sh      # actualizar a la más nueva
```

## Hook de pre-commit y revisiones

Antes de cada commit, `.githooks/pre-commit` formatea con [flowmark](editores.md#flowmark) el Markdown del stage (salvo los archivos con más cambios sin agregar) y ejecuta `scripts/lint.sh`, que revisa:

- los scripts de bash (`*.sh` y el propio hook) con **ShellCheck**, y su formato con **shfmt**, que toma las reglas de `.editorconfig` (en la raíz, un enlace a `editorconfig/editorconfig`);
- la sintaxis de los archivos de `zsh/` con `zsh -n` (ShellCheck no admite zsh);
- `tmux/tmux.conf`, cargándolo en un servidor de tmux aparte;
- las unidades de `systemd/` con `systemd-analyze verify`;
- que git pueda leer los `gitconfig`;
- los ajustes de Zed y opencode (JSON con comentarios, `scripts/lib/check-jsonc.py`);
- que tmux, screen, git, zsh (fzf), dircolors y pgcli sólo usen colores de `scripts/lib/dracula.palette` (`scripts/lib/check-palette.py`);
- el formato del Markdown con flowmark, un párrafo por línea (salvo en las skills de terceros de `skills/system/`);
- los enlaces relativos del Markdown: que exista el archivo y, si llevan `#ancla`, el título (`scripts/lib/check-md-links.py`);
- que existan los orígenes de `scripts/lib/links.sh` que están en el repositorio;
- que no haya secretos (contraseñas, tokens, llaves) con **gitleaks**, en los archivos y en todo el historial de git. Un falso positivo se acepta agregando su huella (`Fingerprint`) a `.gitleaksignore`.

Revisa los archivos versionados y también los nuevos aún sin `git add`. Si hay errores, el commit no se hace. `scripts/dotfiles-install.sh` activa el hook con `git config core.hooksPath .githooks`.

No hay CI: todo se revisa en local. Además del lint, hay dos revisiones más lentas, que no van en él:

- `scripts/check-packages.sh`, que comprueba que cada paquete de `packages.txt` exista en los repositorios (con RPM Fusion y los de `etc/yum.repos.d`) y que ninguno esté repetido, porque un nombre mal escrito haría fallar todo el `dnf install`. Consulta los repositorios, así que el hook sólo la ejecuta cuando `packages.txt` está en el *stage*; también puede ejecutarse a mano;
- `scripts/check-install.sh`, que ejecuta `dotfiles-install.sh` dos veces en un `$HOME` temporal y vacío, y comprueba que la segunda no cambie nada y que no queden enlaces rotos (después de cambiar `dotfiles-install.sh` o `scripts/lib/links.sh`). Corre sin la sesión del usuario (sin D-Bus y con GSettings en memoria), así que no toca GNOME, la foto de perfil, `systemd --user` ni el `$HOME` real.

```bash
bash scripts/lint.sh             # revisar a mano
bash scripts/check-packages.sh   # comprobar packages.txt
bash scripts/check-install.sh    # probar dotfiles-install.sh en un $HOME temporal
shfmt -w scripts/archivo.sh      # corregir el formato de un script
mdfmt docs/archivo.md            # corregir el formato de un documento
git commit --no-verify           # saltar el hook en un commit puntual
```

## Respaldos

Antes de reemplazar un archivo, los scripts lo respaldan como `<archivo>.bak.<fecha>`: `dotfiles-install.sh` (los destinos de los enlaces y el BIOS de PlayStation), `install-minidlna.sh` (`/etc/minidlna.conf`) e `install-docker.sh` (`/etc/docker/daemon.json`). De cada archivo se guardan los **tres respaldos más recientes**; los más antiguos se borran al volver a ejecutar el script. La cantidad está en `backups_keep`, en `scripts/lib/backups.sh`.

## Desinstalar

`scripts/dotfiles-uninstall.sh` quita de `$HOME` los enlaces que apuntan a este repositorio (los de `scripts/lib/links.sh`) y, si hay respaldos, restaura el más reciente de cada uno. Antes desactiva el timer del saludo matutino. Lo que no es un enlace al repositorio no se toca. Pide confirmación; con `--si`, no.

```bash
bash scripts/dotfiles-uninstall.sh
```

No deshace el resto de la instalación: paquetes, servicios, grupos, PostgreSQL, ajustes de GNOME y de Ptyxis, fuentes, la configuración de RetroArch, la conexión de la VPN ([WireGuard](seguridad.md#vpn-wireguard)), los enlaces a Nextcloud (`~/.ssh` y `~/.bwsecrets`), `~/.pgpass`, `~/.config/git/allowed_signers` ni `npmrc-effective`.
