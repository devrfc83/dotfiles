# Zed

Configuración de Zed: Aura Dark sin bordes, iconos Warm Charmed, Aptos en la
interfaz y JetBrainsMono Nerd Font Mono en el editor y la terminal. Archivos a
la izquierda, agentes ACP (Google Antigravity, Claude Code y opencode) a la
derecha, terminal abajo. Atajos de VSCode, con Vim a demanda.

| Archivo         | Enlace en `$HOME`               | Para qué                        |
| --------------- | ------------------------------- | ------------------------------- |
| `settings.json` | `~/.config/zed/settings.json`   | Toda la configuración           |
| `keymap.json`   | `~/.config/zed/keymap.json`     | Atajos propios (toggle de Vim)  |
| `debug.json`    | `~/.config/zed/debug.json`      | Perfiles de depuración          |
| `snippets/`     | `~/.config/zed/snippets/*.json` | Snippets JS, TS y TSX           |

Zed recarga los archivos al guardarlos: no hace falta reiniciar. Si algo está
mal escrito, aparece un aviso arriba a la derecha.

## Primer arranque

1. Abrir Zed: instala solo las extensiones de `auto_install_extensions`.
2. Abrir el panel del agente (`Ctrl+?`), elegir **Google Antigravity**,
   **Claude Code** u **opencode** en el menú de agentes e iniciar sesión cuando
   lo pida.
3. Abrir un proyecto: `zed ~/Code/proyecto` desde la terminal, o
   `Ctrl+K Ctrl+O`.

## Los diez atajos para empezar

| Atajo              | Qué hace                                         |
| ------------------ | ------------------------------------------------ |
| `Ctrl+Shift+P`     | Paleta de comandos: **todo** está aquí           |
| `Ctrl+P`           | Abrir archivo por nombre                         |
| `Ctrl+Shift+F`     | Buscar en el proyecto                            |
| `Ctrl+Shift+E`     | Foco en el árbol de archivos (izquierda)         |
| `Ctrl+B`           | Mostrar/ocultar el panel izquierdo               |
| `Ctrl+Alt+B`       | Mostrar/ocultar el panel derecho (agente)        |
| `Ctrl+?`           | Foco en el agente                                |
| `` Ctrl+` ``       | Terminal abajo                                   |
| `Ctrl+Shift+O`     | Ir a un símbolo del archivo                      |
| `Ctrl+Alt+V`       | Activar/desactivar Vim                           |

Otros útiles: `F12` ir a la definición, `Shift+F12`
referencias, `F2` renombrar, `Ctrl+.` acciones de código, `Ctrl+D` siguiente
coincidencia (multicursor), `Ctrl+\` dividir el editor, `Ctrl+Shift+M`
diagnósticos del proyecto, `Ctrl+Shift+G` panel de git.

Si un atajo no responde, buscar la acción en la paleta: muestra el atajo al
lado.
Al empezar una combinación (por ejemplo `Ctrl+K`), una ventanita lista las
teclas que la completan (`which_key`).

## Vim a demanda

`Ctrl+Alt+V` activa o desactiva Vim al instante, en todas las ventanas. Zed
guarda ese cambio en `settings.json` (`"vim_mode": true/false`), así que
la próxima vez abre en el último modo usado; es normal ver ese cambio en
`git diff` de Dotfiles. Con Vim activo, el portapapeles es el del sistema
(`y` y `p` funcionan con `Ctrl+C`/`Ctrl+V` de otras aplicaciones) y `:w`, `:q`,
`:vsp`, `gd`, `gr` funcionan como se espera.

## El agente (Claude Code)

- `Ctrl+?` abre el panel; `Ctrl+Alt+B` lo oculta para volver al editor limpio.
- `@archivo` o `@símbolo` en el mensaje agrega contexto; también se puede
  arrastrar un archivo desde el árbol.
- Seleccionar código y `Ctrl+Enter` abre el asistente sobre la selección.
- Los cambios del agente aparecen como diff: aceptar o rechazar por bloque, o
  todos desde la barra de revisión (`agent_review`).
- Las sugerencias grises mientras se escribe (edit predictions) están apagadas.
  Para probarlas: `"show_edit_predictions": true`.

## Lenguajes y formato al guardar

Se formatea al guardar (`format_on_save`). Cada proyecto manda con sus propios
archivos de configuración (`.editorconfig`, `pint.json`, `.prettierrc`,
`pyproject.toml`, `rustfmt.toml`).

| Lenguaje                         | Servidor de lenguaje       | Formato                  |
| -------------------------------- | -------------------------- | ------------------------ |
| PHP / Laravel                    | Intelephense               | `vendor/bin/pint`        |
| Blade                            | extensión `blade`          | —                        |
| Python                           | basedpyright + Ruff        | Ruff                     |
| Rust                             | rust-analyzer              | rustfmt                  |
| Go                               | gopls                      | gofmt                    |
| React (JSX/TSX), JS, TS, CSS, HTML, JSON, YAML | integrados (vtsls, Tailwind, ESLint) | Prettier (integrado) |
| Dart / Flutter                   | extensión `dart`           | `dart format`            |
| Vala, SQL, XML, TOML, Docker     | extensiones                | —                        |

Los servidores de lenguaje los descarga Zed la primera vez que abre un
archivo del lenguaje (abajo a la izquierda se ve el progreso). Excepciones que
tienen que estar instaladas en el sistema: `go`/`gopls`, `rustup`
(rust-analyzer), `dart`/`flutter` y `composer` en cada proyecto PHP (para tener
`vendor/bin/pint`).
Sin Pint en el proyecto, los archivos PHP se guardan sin formatear.

Para no formatear un archivo puntual: paleta → `workspace: save without format`.

## Ocultar `vendor`, `cache` y similares

Zed respeta el `.gitignore`: lo ignorado no aparece en `Ctrl+P` ni en la
búsqueda (el botón *Include ignored* de la búsqueda lo incluye). En Laravel,
`vendor/` y `storage/framework/cache/` ya están en `.gitignore`. Intelephense
sigue indexando `vendor/` igual.

## Snippets de React

`zed/snippets/` tiene los 175 snippets de
es7-react-js-snippets (licencia MIT, en
`LICENSE-es7-react-js-snippets.txt`) para JavaScript (JSX), TypeScript y TSX.
Se enlazan a `~/.config/zed/snippets/`, así que aparecen en el autocompletado
al escribir su prefijo (por ejemplo `rfce` o `useState`).

Diferencias con VS Code: Zed no tiene la variable `${TM_FILENAME_BASE}`, así
que el nombre del componente es el placeholder `ComponentName`; y `useState` no
pone en mayúscula el nombre del setter (`set${2:First}`).

## Cambiar algo

- Desde la interfaz: `Ctrl+,` abre el editor de ajustes; lo que se cambie se
  escribe en este `settings.json`.
- A mano: paleta → `zed: open settings file`. El autocompletado del archivo
  muestra todas las opciones con su descripción.
- Valores por defecto: paleta → `zed: open default settings`.
- Ajustes solo para un proyecto: `.zed/settings.json` en la raíz del proyecto.

Ejemplos rápidos:

| Quiero…                         | Ajuste                                          |
| ------------------------------- | ----------------------------------------------- |
| Letra más grande                | `Ctrl+=` / `Ctrl+-` (o `buffer_font_size`)      |
| Ver el minimapa                 | `"minimap": { "show": "always" }`               |
| Ruta del archivo arriba         | `"toolbar": { "breadcrumbs": true }`            |
| Tipos en línea (inlay hints)    | `"inlay_hints": { "enabled": true }`            |
| Números de línea relativos      | `"relative_line_numbers": "enabled"`            |
| Desactivar el guardado auto.    | `"autosave": "off"`                             |

## Bordes del tema

Aura Dark trae bordes violetas y paneles de otro tono. En `theme_overrides`
se pintan bordes y fondos de paneles, pestañas, barra de título y barra de
estado con el color del editor (`#15141b`). Para recuperar algún borde, borrar
su línea. Si se cambia de tema, el bloque `"Aura Dark"` deja de aplicarse.

## Ideas tomadas de Igor Babko

De su configuración quedaron: el borde tenue del panel con foco y el cursor
lavanda, la barra de título sin menú de usuario ni avisos (mantiene proyecto y
rama), `Ctrl+P` más ancho, el modo centrado y el guardado automático. El resto
(Vim siempre activo, sin pestañas, sin autocompletado ni formato al guardar,
archivos a la derecha) choca con esta forma de trabajar y se dejó fuera.

- **Modo centrado**: paleta → `workspace: toggle centered layout`. Deja el
  código en el centro con un 15 % de margen a cada lado; se vuelve igual.
- **Guardado automático**: guarda un segundo después de dejar de escribir y,
  como `format_on_save` está activo, formatea en ese momento. Si molesta que el
  código se mueva mientras se escribe, cambiar a
  `"autosave": "on_focus_change"` (guarda al cambiar de pestaña o ventana).
- **Rama actual**: visible en la barra de título y en el panel de git
  (`Ctrl+Shift+G`).

## Problemas comunes

- **Una fuente no se ve**: comprobar el nombre exacto con
  `fc-list : family | grep -i jetbrains`.
- **Un lenguaje no autocompleta**: paleta → `dev: open language server logs`.
- **Errores en general**: paleta → `zed: open log`
  (`~/.local/share/zed/logs/Zed.log`).
- **Aviso de "deprecated style property" de Aura**: viene de la extensión del
  tema, no de esta configuración; se puede ignorar.
