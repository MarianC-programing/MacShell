# Contexto del fork (estado verificado)

Fecha de verificación: 2026-12-08. Todo lo de esta página se comprobó en la máquina o en GitHub
ese día, salvo lo marcado como "no verificado".

## Repositorios

| Qué | Dónde |
| --- | --- |
| Copia local | `/home/marian01/src/MacShell` |
| Upstream (`origin`) | `https://github.com/0-ss/MacShell`, versión 0.5.3, sin commits nuevos respecto al fork |
| Fork (`fork`) | `https://github.com/MarianC-programing/MacShell` |

Estructura del repositorio: `MacShell/` (shell de Quickshell), `MacLock/`, `MacGreeter/`,
`MacInstaller/`, `hypr-macshell/` (scripts y fuentes), `compat/` (shims del fork), `docs/`,
`install.sh`. Los atajos de Hyprland están en `MacShell/macshell.lua`.

## Ramas

| Rama | Dónde | Qué es |
| --- | --- | --- |
| `main` | fork | Igual que upstream 0.5.3 más el CI (`1d30c6c`). Protegida. |
| `feature/debian-13-compat` | fork y local | Soporte Debian 13 en un solo commit sobre upstream 0.5.3 (`dab01a0`). Es el contenido del PR #63. |
| `debian-support` | fork | Rama **por defecto** del fork. Vieja. |
| `debian-13-support` | fork | Rama vieja del PR #9, ya cerrado. |
| `backup/debian-wip-2026-12-06` | solo local | Respaldo del trabajo sin commitear de antes del rebase (`f2b2a89`). |
| `docs/fork-plan` | solo local | Esta carpeta de planificación. |

## Pull requests

- Upstream #9: cerrado, reemplazado por #63.
- Upstream #63: abierto, `MERGEABLE`, sin comentarios ni revisiones. Fuera de alcance por ahora.
- Fork #1: CI. Mergeado.

## CI del fork

Workflow `.github/workflows/ci.yml`, scripts en `.github/ci/`. Corre en cada PR y en cada push a
`main`, dentro de `debian:trixie` (Qt 6.8). Los 6 jobs pasaron en el runner de GitHub.

| Job | Bloquea | Línea base actual |
| --- | --- | --- |
| shell | `bash -n` y shellcheck (error) | 28 scripts, 5 avisos de shellcheck (no bloquean) |
| data | Lua, Python, idiomas (sintaxis y claves duplicadas) | pyflakes con 3 avisos (no bloquean) |
| qml | `qmlformat` parsea todos los `.qml` | 71 archivos; `qmllint` informa 3 líneas de error (no bloquea) |
| apt-packages | Los paquetes de `APT_QT_PKGS` existen en Debian 13 | Se salta en `main`: el array solo existe en `feature/debian-13-compat` |
| secrets | gitleaks sobre todo el historial | Sin hallazgos (127 commits) |
| workflows | actionlint | Limpio |

Hallazgos informativos del CI en `main`:

- Shader `MacLock/ripple.frag` sin `.qsb` compilado.
- `MacShell/liquidglass-fixed.frag.qsb` sin fuente.
- `.pyc` versionado: `MacLock/__pycache__/spotify-canvas.cpython-314.pyc`.

## Protección de `main` (fork)

Checks obligatorios: los 6 jobs, con la rama al día. Solo por PR (0 aprobaciones requeridas),
historial lineal, conversaciones resueltas, sin force-push ni borrado. `enforce_admins` está
desactivado.

Ajustes de merge del fork: merge commit, squash y rebase permitidos. `delete_branch_on_merge` desactivado.

## Soporte Debian 13 (rama `feature/debian-13-compat`)

- Instala los módulos QML y plugins de Qt que Debian reparte en paquetes aparte (12 paquetes).
  Verificado: los 12 existen en trixie (Qt 6.8.2).
- Instala el shim `compat/qt-6.8/RectangularShadow.qml` si Qt es menor que 6.9. El tipo lo usan
  `MacDock`, `SPopUp` y `MacLock`.
- Alias de la fuente `Inter Variable` a `Inter` con fontconfig.
- Guía en `docs/DEBIAN.md` y una línea en el README.
- Pasó `bash -n`. **No se volvió a ejecutar el instalador completo** tras el rebase sobre 0.5.3.

## Bluetooth

Upstream ya incluye el arreglo: `MacBar.qml` ejecuta `rfkill unblock bluetooth` antes de
`bluetoothctl power on` (línea 2676 al 2026-12-06). La copia instalada de la usuaria tenía ese
mismo cambio hecho a mano, con respaldo `MacBar.qml.bak-antes-bluetooth`.

## Entorno

- Debian 13 (trixie), escritorio Hyprland.
- Disponibles en la máquina: Docker, `gh` autenticado, Python 3.13.5.
- No instalados: `shellcheck`, `qmllint`, `qmlformat`. Se usan por Docker.
- `git push` por SSH falla desde el shell de trabajo (la clave tiene passphrase). Se publica por
  HTTPS con el token de `gh`, solo por comando:
  `git -c credential.helper='!gh auth git-credential' push https://github.com/MarianC-programing/MacShell.git <rama>`

## Configuración local fuera del repositorio

- Copia instalada: `~/.config/quickshell/MacShell`. Contiene cambios manuales y archivos `.bak`.
  Actualizarla con `macshell-update` sobrescribe esos cambios; conviene respaldarla antes.
- Modo de redimensionar ventanas (`SUPER + R`, flechas de 20 px, `SHIFT` de 80 px, `Enter` o
  `Escape` para salir): está en `hyprland.lua` de la usuaria, con respaldo
  `hyprland.lua.bak-antes-ventanas`. **La sintaxis se tomó de la documentación y no se probó en
  una sesión de Hyprland.** No está en el repositorio.

## No verificado

- Que el instalador completo funcione tras el rebase sobre 0.5.3.
- Que `MacInstaller` y `MacGreeter` funcionen con Qt 6.8.
- Comportamiento visual del shim de `RectangularShadow` frente a la implementación nativa.
- Ubuntu como destino.
- Que los issues estén habilitados en el fork.
