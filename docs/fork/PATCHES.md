# Parches del fork frente a upstream

Base upstream: `0.5.3` (`a4144b3`). Última merge en `main` al escribir esto: `880a7c0` (2026-12-09).
Este archivo sirve para decidir qué conservar cuando una sincronización con upstream toque los
mismos archivos. El procedimiento está en [WORKFLOW.md](WORKFLOW.md).

Comprobar las diferencias actuales:

```bash
git fetch origin
git diff --stat origin/main..fork/main
git log --oneline origin/main..fork/main
```

## Resumen

| Área | Archivos | Motivo | Riesgo de conflicto |
| --- | --- | --- | --- |
| CI y proceso | `.github/ci/`, `.github/workflows/ci.yml`, `.github/workflows/upstream-watch.yml`, `.github/dependabot.yml`, `.github/pull_request_template.md`, `.github/CODEOWNERS` | Proteger `main`, detectar roturas, avisar de cambios en upstream y declarar pruebas y limitaciones en cada PR | Bajo, salvo que upstream añada su propio CI |
| Soporte Debian 13 | `install.sh`, `compat/qt-6.8/RectangularShadow.qml`, `docs/DEBIAN.md`, sección del fork en `README.md` | Que MacShell arranque y se instale en Debian 13 (Qt 6.8, paquetes partidos, sin `Inter Variable`) | Alto en `install.sh`; bajo en el resto |
| Planificación | `docs/fork/`, `AGENTS.md` | Estado, decisiones, flujo de trabajo e instrucciones para agentes | Ninguno, salvo que upstream cree los mismos archivos |
| Limpieza | `.gitignore`, una línea de `install.sh`, `MacLock/ripple.frag`, `MacShell/liquidglass-fixed.frag.qsb` | No versionar bytecode, no copiar archivos de desarrollo a la configuración instalada y quitar shaders sin referencias | Bajo |
| Avisos de shellcheck y pyflakes | `install.sh`, `MacShell/assets/open-path.sh`, `hypr-macshell/scripts/macshell-gaming.sh`, `macshell-setwall.sh`, `macshell-wallpaper.sh`, `MacLock/genius-lyrics.py`, `MacShell/genius-lyrics.py`, `MacShell/fixfont.py` | Dejar shellcheck y pyflakes a 0 sin cambiar el comportamiento | Bajo |

## 1. CI del fork

Todo `.github/` es nuevo respecto a upstream:

- `ci.yml`: 6 jobs (`shell`, `data`, `qml`, `apt-packages`, `secrets`, `workflows`) sobre
  `debian:trixie`; acciones fijadas por SHA; permisos de solo lectura.
- `ci/*.sh`: comprobaciones y resumen para GitHub Actions.
- `dependabot.yml`: actualizaciones de las acciones fijadas.
- `upstream-watch.yml`: aviso diario de commits nuevos en upstream; solo `issues: write`, sin
  checkout ni acciones, y deduplica por issue abierto.
- `pull_request_template.md` y `CODEOWNERS`: plantilla de PR y responsable informativo.
- `check-qml.sh`: `qmllint` no bloquea por warnings, pero el número de líneas `^Error:` no puede
  pasar de 2 (F3.4). Los dos errores actuales son ids repetidos en componentes inline distintos (un
  `Loader.sourceComponent` y dos `Repeater.delegate`), que qmllint no separa.

**Motivo:** `main` solo se toca por PR; el CI demuestra que los scripts parsean, que los QML se
parsean con Qt 6.8, que los paquetes apt existen en trixie, que no hay secretos en el historial y
que los workflows son válidos.

`check-data.sh` invoca pyflakes como `pyflakes3` o, si falta el binario, como
`python3 -m pyflakes`: Debian instala el módulo con `python3-pyflakes` pero el ejecutable viene en
el paquete recomendado `pyflakes3`, que `--no-install-recommends` no instala.

**Al sincronizar:** si upstream añade su propio CI, no se mezclan sin decisión. Se conserva el del
fork salvo que el de upstream cubra lo mismo. `check-apt.sh` extrae los paquetes con
`sed -n '/^APT_QT_PKGS=(/,/^)/p' install.sh`; si upstream renombra o mueve ese array, el check se
salta con un `NOTICE` en vez de fallar. Actualizar el patrón o el array en el mismo cambio.

## 2. Soporte Debian 13

### `install.sh`

Los cambios están acotados a bloques de compatibilidad (F1.3):

| Bloque | Qué hace |
| --- | --- |
| `LIBS` | Añade `python-numpy`, que necesita `macshell-make-sounds.py`. |
| `APT_QT_PKGS` + `check_deps` | Instala los 12 paquetes Qt/QML que Debian reparte por separado (`qt6-wayland`, `qt6-svg-plugins`, `qml6-module-qtquick*`, `qml6-module-qtqml*`, `qml6-module-qtcore`, `qml6-module-qtmultimedia`). |
| `pkg_for` (dnf) | `python-numpy` → `python3-numpy`; `mesa` → `mesa-dri-drivers`. |
| `pkg_for` (apt) | `python-numpy` → `python3-numpy`; `mesa` → `libgl1-mesa-dri`; `polkit` → `pkexec` (arrastra `polkitd`). |
| `install_extra_sources` | En Debian 13 remite a `trixie-backports` para Hyprland, Quickshell y los helpers Hypr*; en el resto, a compilar desde fuente. |
| `EXCLUDES` | Excluye `compat/` de la copia a `~/.config/quickshell/MacShell`. |
| `qt_version`, `version_lt`, `apply_compat` | Detecta Qt; si es menor que 6.9 instala el shim `RectangularShadow.qml` en MacShell y MacLock; si falta «Inter Variable», crea el alias de fontconfig a «Inter». |
| Llamada a `apply_compat` | Se ejecuta tras copiar los archivos y antes de compilar shaders. |

**Motivo:** Qt 6.8 no tiene `RectangularShadow` (existe desde 6.9), Debian parte Qt en muchos
paquetes y no trae «Inter Variable». Sin esto, MacShell y MacLock no cargan o pierden la fuente.

**Riesgo:** alto. Upstream reescribe `install.sh` a menudo. Al resolver un conflicto, conservar
estos bloques y volver a ejecutar la prueba de contenedor F1.2 y el CI. Si upstream cambia la
estructura de dependencias, adaptar `APT_QT_PKGS` y `pkg_for` antes de dar el merge por bueno.

### `compat/qt-6.8/RectangularShadow.qml`

Implementación de respaldo del tipo de Qt 6.9 para Qt 6.8. Se copia junto a la configuración
instalada, no se carga desde el repositorio. Con Qt desconocido también se instala: es inofensivo en
versiones nuevas. **Riesgo:** bajo; solo cambia si Qt cambia la API del tipo.

### `docs/DEBIAN.md` y `README.md`

Guía de instalación en Debian 13 y una sección breve al principio del README que identifica el fork,
remite a la guía y da el comando de instalación. **Riesgo:** bajo. Mantener ambos al día si cambian
los paquetes o el procedimiento.

## 3. Planificación y AGENTS

`docs/fork/` (contexto, plan, decisiones, workflow, changelog y este archivo) y `AGENTS.md` son
propios del fork. No afectan a la ejecución de MacShell. **Al sincronizar:** no se reemplazan por archivos de
upstream; si upstream crea un `AGENTS.md`, se fusiona el contenido útil y se conserva el flujo del
fork.

## 4. Limpieza del repositorio

- `.gitignore` (nuevo): excluye `__pycache__/` y `*.pyc`.
- `install.sh`: añade `.gitignore` a `EXCLUDES`, para que no acabe en
  `~/.config/quickshell/MacShell`.
- `MacLock/ripple.frag`: eliminado. Ninguna QML lo carga (tampoco en la copia instalada) y el
  instalador lo compilaba en cada ejecución.
- `MacShell/liquidglass-fixed.frag.qsb`: eliminado. No tiene fuente ni referencias y no coincide con
  el `liquidglass.frag.qsb` actual; era una compilación vieja de una variante descartada.

**Motivo:** el repositorio tenía un `.pyc` versionado, copiaba cualquier archivo de desarrollo que
no estuviera en `EXCLUDES` y arrastraba dos shaders muertos que el CI marcaba en cada ejecución.
**Riesgo:** bajo. Si upstream modifica o empieza a usar esos shaders, el merge dará un conflicto de
modificación/borrado: decidir entonces si se restauran desde el historial (`git show <commit>:ruta`).

## 5. Avisos de shellcheck y pyflakes

Informados por el CI, corregidos sin cambiar el comportamiento.

Shellcheck (F3.1), cinco avisos:

- `MacShell/assets/open-path.sh`: el `cd` al directorio del AppImage lleva `|| true` explícito.
- `hypr-macshell/scripts/macshell-gaming.sh`: directiva `# shellcheck source=/dev/null` sobre el
  `source` del archivo de estado.
- `install.sh`, `macshell-setwall.sh` y `macshell-wallpaper.sh`: las variables `i` de bucles que no
  se usaban pasan a `_`; en `install.sh` también sale de la declaración `local`. Al corregir una,
  shellcheck destapó el mismo patrón en otra línea de `macshell-setwall.sh`.

Pyflakes (F3.5), tres avisos:

- `MacLock/genius-lyrics.py` y `MacShell/genius-lyrics.py` (copias idénticas): `except Exception as e`
  pasa a `except Exception`, porque `e` no se usaba.
- `MacShell/fixfont.py`: `import shutil` en lugar de `import os,shutil`; `os` no se usaba.

**Motivo:** el CI los informaba sin bloquear. **Riesgo:** bajo; son líneas sueltas con el mismo
significado. Si upstream las reescribe, comprobar el recuento con
`bash .github/ci/check-shell.sh` y `bash .github/ci/check-data.sh`, y reaplicarlas solo si vuelven a
aparecer.

## 6. Reglas al reaplicar

1. La sincronización se hace en una rama `sync/upstream-<versión>` y se mergea con **merge commit**,
   no con squash, para conservar el ancestro común.
2. Los conflictos se resuelven a favor de upstream salvo en los bloques de las tablas anteriores.
3. Después de resolver: `bash -n install.sh`, CI local (`shell`, `data`, `qml`, `apt`) y GitHub.
4. Si el cambio toca el instalador, repetir F1.2 en un contenedor `debian:trixie` limpio.
5. Actualizar [CONTEXT.md](CONTEXT.md) con la nueva base y este archivo si cambia algún parche.
