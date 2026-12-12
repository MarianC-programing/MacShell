# Contexto del fork (estado verificado)

Fecha de verificación: 2026-12-12. Actualizado el 2026-12-12: la PR #16 está mergeada, upstream
sigue sin commits nuevos y el aviso programado (F2.2) ya ha corrido. El resto del estado se verificó
el 2026-12-09 (D1, D2, D4, D6, D10, F1.1, F1.2, F2, F3 y F6). Todo lo de esta página se comprobó en
la máquina o en GitHub, salvo lo marcado como "no verificado".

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
| `main` | fork | Upstream 0.5.3 + CI + Debian 13 + planificación + F3 + lista de F4. Tip `26643bc` (PR #16). Protegida y rama por defecto. |
| `feature/debian-13-compat` | fork y local | Soporte Debian 13, mergeado en `main` como `ed9c420`. La rama sigue en el fork. Base del PR #63. |
| `debian-support` | solo local | Borrada del fork el 2026-12-09 (D6); salía de 0.2.0 y su parche Debian está superado. |
| `debian-13-support` | solo local | Borrada del fork el 2026-12-09 (D6); mismo caso. La copia local tiene un commit más que el remoto. |
| `backup/debian-wip-2026-12-06` | solo local | Respaldo del trabajo sin commitear de antes del rebase (`f2b2a89`). |
| `docs/fork-plan` | fork y local | Planificación del fork y `AGENTS.md`. Mergeada en `main` como `2aefab7` (PR #2). |

## Sincronización con upstream

Procedimiento en [WORKFLOW.md](WORKFLOW.md). Ensayado el 2026-12-09 (F2.1) con una rama local sin
publicar: merge commit de dos padres, `origin/main` sigue siendo ancestro, los archivos del fork se
conservan y el CI local pasa. Upstream sigue en 0.5.3 sin commits nuevos, así que la primera
sincronización real aún no ha ocurrido.

## Versiones

Esquema decidido (D4): `<upstream>-debian.<n>`, sin `v` (upstream tampoco la usa). Etiqueta
`0.5.3-debian.1` creada el 2026-12-09 sobre `741342f`, con su
[release](https://github.com/MarianC-programing/MacShell/releases/tag/0.5.3-debian.1). El changelog
está en [CHANGELOG.md](CHANGELOG.md).

## Pull requests

- Upstream #9: cerrado, reemplazado por #63.
- Upstream #63: abierto, `MERGEABLE`, sin comentarios ni revisiones. Fuera de alcance por ahora.
- Fork #1: CI. Mergeado.
- Fork #2: planificación y `AGENTS.md`. Mergeado con squash como `2aefab7`.
- Fork #3: soporte Debian 13 (F1.1). Mergeado con squash como `ed9c420`.
- Fork #4: cierre de F0, D6 y D10.
- Fork #5: `PATCHES.md` (F2.3).
- Fork #6: quitar `.pyc` y añadir `.gitignore` (F3.3).
- Fork #7: plantilla de PR y CODEOWNERS (F3.6).
- Fork #8: avisos de shellcheck (F3.1).
- Fork #9: shaders sin referencias (F3.2).
- Fork #10: pyflakes real en CI y sus avisos (F3.5).
- Fork #11: tope de `qmllint` (F3.4).
- Fork #12: ensayo del procedimiento de sincronización (F2.1).
- Fork #13: D4, changelog del fork y sección del README (F6.2/F6.3).
- Fork #14: documentar la etiqueta y release `0.5.3-debian.1` (F6.1).
- Fork #15: aviso diario de commits nuevos en upstream (F2.2).
- Fork #16: lista de comprobación manual de F4. Mergeada el 2026-12-09.

## CI del fork

Workflow `.github/workflows/ci.yml`, scripts en `.github/ci/`. Corre en cada PR y en cada push a
`main`, dentro de `debian:trixie` (Qt 6.8). Los 6 jobs pasaron en el runner de GitHub.

| Job | Bloquea | Línea base actual |
| --- | --- | --- |
| shell | `bash -n` y shellcheck (error) | 28 scripts, 0 avisos de shellcheck (F3.1) |
| data | Lua, Python, idiomas (sintaxis y claves duplicadas) | 0 avisos de pyflakes (F3.5; antes faltaba el binario y se saltaba); sin shaders huérfanos (F3.2) |
| qml | `qmlformat` parsea todos los `.qml` | 72 archivos; `qmllint` con tope de 2 errores (F3.4; falsos positivos de ids en componentes inline) |
| apt-packages | Los paquetes de `APT_QT_PKGS` existen en Debian 13 | 12 paquetes; corre en `main` desde F1.1 |
| secrets | gitleaks sobre todo el historial | Sin hallazgos |
| workflows | actionlint | Limpio |

Hallazgos informativos del CI en `main`:

- Shaders huérfanos: `MacLock/ripple.frag` (sin referencias) y
  `MacShell/liquidglass-fixed.frag.qsb` (sin fuente ni referencias) se eliminaron en F3.2.
- `.pyc` versionado: eliminado en F3.3; `.gitignore` excluye `__pycache__/` y `*.pyc`.

## Aviso de cambios en upstream (F2.2)

Workflow `.github/workflows/upstream-watch.yml`: programado a las 06:00 UTC y con
`workflow_dispatch`. Consulta la API pública de GitHub (`main` del fork contra `0-ss:main`); si
upstream tiene commits que el fork no tiene y no hay un issue abierto con el título «Upstream has new
commits», lo crea con el recuento, un enlace de comparación y los últimos commits. Permisos: solo
`issues: write`. No hace checkout, no ejecuta código del repositorio y no usa acciones.

Ejecución manual el 2026-12-09 sobre `d3630b6`: `success`, «upstream is ahead by 0 commit(s)» y sin
issue (no había commits nuevos). Las ejecuciones programadas del 2026-12-10 y 2026-12-11 también
terminaron en `success`, sin commits nuevos y sin abrir issue. La ruta que crea el issue se probó
con dobles locales, no contra GitHub.

## Protección de `main` (fork)

Checks obligatorios: los 6 jobs, con la rama al día. Solo por PR (0 aprobaciones requeridas),
conversaciones resueltas, sin force-push ni borrado. **El historial lineal ya no se exige**
(D2, 2026-12-09), así que los merge commits están permitidos. **`enforce_admins` está activo**
(D10, 2026-12-09): la protección también aplica a la cuenta dueña.

Ajustes de merge del fork: merge commit, squash y rebase permitidos. `delete_branch_on_merge`
**activado** el 2026-12-09 (F0.4); las ramas mergeadas se borran solas.

Issues **activados** el 2026-12-09 (F0.5), con 18 etiquetas propias: tipo (`type:`), área (`area:`),
prioridad (`priority:`) y riesgo (`risk:`).

## Soporte Debian 13 (en `main` desde `ed9c420`)

- Instala los módulos QML y plugins de Qt que Debian reparte en paquetes aparte (12 paquetes).
  Verificado: los 12 existen en trixie (Qt 6.8.2).
- Instala el shim `compat/qt-6.8/RectangularShadow.qml` si Qt es menor que 6.9. El tipo lo usan
  `MacDock`, `SPopUp` y `MacLock`.
- Alias de la fuente `Inter Variable` a `Inter` con fontconfig.
- Traduce nombres de paquete que Debian cambia: `mesa` → `libgl1-mesa-dri`, `polkit` → `pkexec`
  (arrastra `polkitd`) y `python-numpy` → `python3-numpy`, que necesita `macshell-make-sounds.py`.
- Guía en `docs/DEBIAN.md` y una línea en el README.
- **F1.2 ejecutada el 2026-12-09** en un contenedor `debian:trixie` limpio, como usuario no root
  con sudo: `install.sh --from-dir <árbol> --yes --no-services --no-autostart --no-start
  --no-gui --no-verify` termina con exit 0. Verificados los 12 paquetes Qt, el shim en MacShell y
  MacLock, el alias de fuente, los sonidos, `libgl1-mesa-dri`, `pkexec` y `python3-numpy`; sin
  autostart ni timer. No prueba Quickshell/Hyprland de backports, PAM, `MacInstaller`/`MacGreeter`
  ni la sesión real: eso sigue en F4.
- **F1.1 mergeada el 2026-12-09** con squash en `main` (`ed9c420`); la PR #3 tenía los 6 checks en
  verde y el job `apt-packages` ya corre también en `main`.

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
- El token de `gh` tiene scopes `repo`, `gist`, `read:org` y `admin:public_key`, pero **no
  `workflow`**. Un push que modifique `.github/workflows/` puede rechazarse hasta ampliarlo con
  `gh auth refresh -s workflow` (F2.2).

## Configuración local fuera del repositorio

- Copia instalada: `~/.config/quickshell/MacShell`. Contiene cambios manuales y archivos `.bak`.
  Actualizarla con `macshell-update` sobrescribe esos cambios; conviene respaldarla antes.
- Modo de redimensionar ventanas (`SUPER + R`, flechas de 20 px, `SHIFT` de 80 px, `Enter` o
  `Escape` para salir): está en `hyprland.lua` de la usuaria, con respaldo
  `hyprland.lua.bak-antes-ventanas`. **La sintaxis se tomó de la documentación y no se probó en
  una sesión de Hyprland.** No está en el repositorio.

## No verificado

- Que el instalador y la sesión completa funcionen en Hyprland real (F4); el contenedor solo
  cubre la mecánica del instalador.
- Que `MacInstaller` y `MacGreeter` funcionen con Qt 6.8.
- Comportamiento visual del shim de `RectangularShadow` frente a la implementación nativa.
- Ubuntu como destino.
- Que los issues estén habilitados en el fork.
