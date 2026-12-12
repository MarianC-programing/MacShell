# AGENTS.md — MacShell (fork)

MacShell es un shell de escritorio tipo macOS para Hyprland: QML sobre Quickshell, instalador en
Bash y scripts auxiliares en Lua/Bash. Este repositorio es el fork de
`MarianC-programing/MacShell`; upstream es `0-ss/MacShell` (0.5.3). El fork es la referencia de
trabajo; upstream queda fuera de alcance.

## Antes de empezar

Lee `docs/fork/` en este orden:

| Archivo | Qué aporta |
| --- | --- |
| `docs/fork/CONTEXT.md` | Estado verificado del fork, upstream y entorno (fecha en el archivo). |
| `docs/fork/PLAN.md` | Fases F0–F6, tareas y criterios de aceptación. |
| `docs/fork/DECISIONS.md` | Decisiones tomadas y pendientes (D7, D9). |
| `docs/fork/PATCHES.md` | Diferencias con upstream y qué conservar al sincronizar. |
| `docs/fork/WORKFLOW.md` | Ramas, PR, CI, autorizaciones y sincronización con upstream. |

`CONTEXT.md` es una foto con fecha: comprueba `git`/`gh` antes de confiar en ella y actualízala si
algo cambió. Las decisiones pendientes bloquean la fase que indican; no las des por tomadas.

## Reglas no negociables

1. Nunca se trabaja directamente sobre `main`: exige PR con los 6 checks.
2. Todo `push` de commits nuevos va acompañado de su pull request en el mismo paso.
3. Nada se mergea sin autorización explícita posterior a la revisión y con el CI en verde.
4. Nunca `git push --force`, `git reset --hard` ni `--no-verify` sin autorización explícita.
5. No se escriben secretos en el repositorio; gitleaks escanea todo el historial.
6. Lo que no se ha ejecutado no se afirma como probado. Cada PR declara sus limitaciones.
7. Las acciones remotas sobre el repositorio (settings, borrar ramas, issues) requieren
   autorización explícita.

Fórmulas de autorización: `Autorizo push y PR de la rama <rama>` y
`Autorizo merge de la PR #N`.

## Entorno

- Debian 13 (trixie) con Hyprland. `gh` autenticado como `MarianC-programing`.
- `git push` por SSH falla (clave con passphrase). Publicar por HTTPS:

  ```bash
  git -c credential.helper='!gh auth git-credential' push \
    https://github.com/MarianC-programing/MacShell.git <rama>
  ```

- El token de `gh` no lista el scope `workflow`, pero el push de
  `.github/workflows/upstream-watch.yml` se aceptó el 2026-12-09. Si otro push a workflows se
  rechaza, ampliarlo con `gh auth refresh -s workflow`.
- `gh` resuelve el repositorio desde `origin`, que apunta al upstream `0-ss/MacShell`. Para ver o
  crear PR del fork hay que pasar `--repo MarianC-programing/MacShell`; el remoto `fork` es el del
  fork.
- `shellcheck`, `qmllint` y `qmlformat` no están instalados: se usan por Docker.
- Docker disponible. `gh`, Python 3.13 y Node están instalados.
- La copia instalada en `~/.config/quickshell/MacShell` tiene cambios manuales y archivos `.bak`.
  No editarla como si fuera el repositorio; respaldarla antes de actualizar.

## Verificación

No hay build system ni tests unitarios. El CI tiene 6 jobs (`.github/workflows/ci.yml`, scripts en
`.github/ci/`): `shell`, `data`, `qml`, `apt-packages`, `secrets`, `workflows`. El job
`apt-packages` verifica los 12 paquetes Qt en trixie y ya corre también en `main`.

Reproducir el CI en local, desde la raíz:

```bash
cat > /tmp/run-ci.sh <<'EOF'
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq >/dev/null 2>&1
apt-get install -y -qq --no-install-recommends shellcheck lua5.4 python3 python3-pyflakes \
  nodejs qt6-declarative-dev-tools git ca-certificates >/dev/null 2>&1
cd /w
for s in shell data qml apt; do echo "######## check-$s"; bash .github/ci/check-$s.sh; echo "-> exit $?"; done
EOF
docker run --rm -v "$PWD:/w" -v /tmp/run-ci.sh:/run-ci.sh debian:trixie bash /run-ci.sh
```

Validar workflows:

```bash
docker run --rm -v "$PWD:/repo" -w /repo rhysd/actionlint@sha256:b1934ee5f1c509618f2508e6eb47ee0d3520686341fec936f3b79331f9315667
```

Los cambios de comportamiento (QML, Hyprland, instalador) no los cubre el CI: se prueban a mano
según la lista F4 de `PLAN.md` y el resultado se anota en la PR.

## Arquitectura

| Ruta | Qué es |
| --- | --- |
| `MacShell/` | Shell Quickshell. Entrada `shell.qml`; barra/Control Center/Spotlight en `MacBar.qml`; dock y ajustes en `MacDock.qml`; widgets en `MacWidgets.qml`; shaders `.frag` con `.qsb` precompilados; atajos en `macshell.lua`. |
| `MacLock/` | Pantalla de bloqueo (config Quickshell separada). Valida contraseñas con PAM (`/etc/pam.d/hyprlock`). |
| `MacGreeter/` | Pantalla de login (greetd) basada en MacLock. |
| `MacInstaller/` | Instalador gráfico. |
| `hypr-macshell/` | Scripts (Game Mode, fondos, sonidos) y configuración de sesión Hyprland. |
| `compat/` | Shims del fork; `qt-6.8/RectangularShadow.qml` está en `main` desde F1.1. |
| `install.sh` | Instalador/actualizador (~2.200 líneas, Bash; pacman/dnf/apt). |
| `.github/` | Workflow y scripts del CI. |
| `docs/fork/` | Planificación del fork. |

Instalación: `~/.config/quickshell/MacShell`, `~/.config/quickshell/MacLock`,
`~/.config/hypr-macshell` (el `custom/` de la usuaria no se sobrescribe). Los ajustes viven en
`~/.config/macbar`, `macdock`, `macwidgets`; el instalador no los toca.

## Convenciones

- Ramas: `<tipo>/<descripcion-corta>`, tipos `feat`, `fix`, `ci`, `docs`, `chore`, `sync`; siempre
  desde `main` actualizado.
- Commits pequeños y atómicos, mensaje en inglés e imperativo.
- Autor: `Marian Barba <marianbarba1208@gmail.com>`.
- Archivos ejecutables conservan el modo `100755`; revisar `git diff --summary` antes de commitear.
- Cada PR usa `.github/pull_request_template.md`: qué cambia, por qué, cómo se verificó y
  limitaciones. `CODEOWNERS` es informativo; el merge necesita la autorización explícita.
- El `.gitignore` excluye `__pycache__/` y `*.pyc`; no versionar bytecode (F3.3).

## Estado del fork (verificado 2026-12-12)

- `main` contiene upstream 0.5.3 + CI + soporte Debian 13 + planificación + F3 + lista de F4
  (tip `26643bc` al escribir esto). Protegida: 6 checks, rama al día, solo por PR, sin force-push ni
  borrado, `enforce_admins` activo (D10). El historial lineal ya no se exige (D2), así que los merge
  commits están permitidos.
- Upstream sin commits nuevos (`main..origin/main` = 0).
- **F0 completo:** ramas viejas borradas (D6), `delete_branch_on_merge` activo (F0.4) e issues
  activos con etiquetas de tipo, área, prioridad y riesgo (F0.5).
- **F2 y F3 completos:** sincronización ensayada con una rama local (merge commit, ancestro de
  upstream y CI local en verde); `upstream-watch.yml` avisa a diario de commits nuevos en upstream
  (solo `issues: write`, sin checkout); shellcheck y pyflakes a 0, `qmllint` con tope 2, shaders
  huérfanos y `.pyc` fuera.
- **D4 tomada y F6.1 hecha:** versiones `<upstream>-debian.<n>`; `0.5.3-debian.1` etiquetada y
  publicada el 2026-12-09 sobre `741342f`.
- `feature/debian-13-compat` mergeada en `main` como `ed9c420` (squash, PR #3); la rama sigue en el
  fork. F1.1 hecha.
- Rama por defecto del fork: `main` (D1, 2026-12-09).
- PR #1–#16 mergeadas. PR upstream #63 abierto, fuera de alcance.
- Sin verificar: sesión completa en Hyprland real (F4), `MacInstaller`/`MacGreeter` con Qt 6.8,
  aspecto visual del shim, Ubuntu. El instalador sí pasó F1.2 en contenedor `debian:trixie`.

## Trampas conocidas

- `install.sh` cambia mucho en upstream: el parche de Debian debe quedar acotado (F1.3).
- Sincronizar con upstream necesita merge commit; el historial lineal ya no se exige (D2), pero no
  se rebasa `main` ni se hace force-push.
- `APT_QT_PKGS` y `compat/` están en `main` desde F1.1; `check-apt.sh` ya no se salta.
- Los shaders huérfanos se eliminaron en F3.2; si una sincronización los trae de vuelta, comprobar
  las referencias en el QML antes de volver a borrarlos.
- El modo de redimensionar `SUPER + R` vive solo en el `hyprland.lua` de la usuaria, sin probar en
  sesión ni versionar (F5.1).
- El arreglo de Bluetooth (`rfkill unblock` antes de `bluetoothctl power on`) ya está en upstream.

## Documentación

- Cambio de estado verificado → actualizar `docs/fork/CONTEXT.md` con la fecha.
- Cambio de plan o decisión → `docs/fork/PLAN.md` o `docs/fork/DECISIONS.md`.
- Diferencias con upstream → `docs/fork/PATCHES.md`.
