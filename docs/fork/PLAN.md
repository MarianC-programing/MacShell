# Plan

Objetivo: el fork es el repositorio principal de trabajo, está al día con upstream, incluye el
soporte Debian 13 y tiene un CI que protege `main`. Upstream queda fuera de alcance.

Cada tarea pasa por el flujo de [WORKFLOW.md](WORKFLOW.md): rama, PR, CI en verde y autorización
explícita antes del merge. Los números de tarea sirven como referencia; los issues aún no están creados.

## Orden

```text
F0 Ordenar el fork
  -> F1 Integrar Debian 13 en main
       -> F2 Mantener el fork al día con upstream
       -> F3 Calidad y CI (puede avanzar en paralelo con F2)
            -> F4 Verificación en Hyprland real
                 -> F5 Cambios propios (opcionales)
                      -> F6 Versiones y documentación
```

## F0. Ordenar el fork

Riesgo bajo. Decisiones D1, D2 y D6 tomadas y aplicadas.

| Tarea | Criterio de aceptación |
| --- | --- |
| F0.1 Cambiar la rama por defecto a `main` | `gh repo view` muestra `main` como default. Los PR nuevos apuntan a `main` sin indicarlo. |
| F0.2 Resolver la regla de historial lineal (D2) | La configuración elegida está aplicada y documentada, y se puede traer upstream sin romper la protección. |
| F0.3 Borrar ramas viejas `debian-support` y `debian-13-support` (D6) | Solo tras confirmar que su contenido está cubierto por `feature/debian-13-compat`. Se compara el diff antes de borrar. |
| F0.4 Activar `delete_branch_on_merge` | Las ramas mergeadas desaparecen solas. |
| F0.5 Comprobar si los issues están habilitados y crear etiquetas | Existen etiquetas de tipo, área, prioridad y riesgo. Si los issues están apagados, se activan. |

Estado 2026-12-09: **F0 completo.** F0.1 y F0.2 aplicados (rama por defecto `main`; historial lineal
ya no se exige). F0.3: ramas viejas comparadas y borradas (D6). F0.4 y F0.5: `delete_branch_on_merge`
activo e issues activados con 18 etiquetas de tipo, área, prioridad y riesgo.

## F1. Integrar Debian 13 en `main`

Riesgo medio: toca `install.sh`, que upstream reescribe con frecuencia.

| Tarea | Criterio de aceptación |
| --- | --- |
| F1.1 PR dentro del fork: `feature/debian-13-compat` hacia `main` | CI en verde. El job `apt-packages` deja de saltarse y verifica los 12 paquetes en trixie. |
| F1.2 Prueba del instalador en contenedor `debian:trixie` | `install.sh` corre hasta el final en una instalación limpia (sin servicios ni autoarranque, a definir tras leer los flags), o se documenta con precisión qué parte no se puede probar en un contenedor. |
| F1.3 Mantener el parche pequeño | Los cambios en `install.sh` quedan acotados a las funciones de compatibilidad, para que los conflictos futuros con upstream sean pocos. |

Estado 2026-12-09: F1.2 hecha. `install.sh` corrió hasta el final en un contenedor `debian:trixie`
limpio (usuario no root con sudo, `--yes --no-services --no-autostart --no-start --no-gui
--no-verify`, sin iniciar servicios): exit 0 y 26 comprobaciones en verde (12 paquetes Qt, shim,
alias de fuente, sonidos, `libgl1-mesa-dri`, `pkexec`, `python3-numpy`, sin autostart ni timer). La
prueba encontró y corrigió los mapeos apt de `mesa`, `polkit` y `python-numpy`. F1.1 mergeada con
squash en `main` (`ed9c420`, PR #3) con los 6 checks en verde; `apt-packages` ya corre en `main`.
No cubre Quickshell/Hyprland de backports, PAM ni la sesión real: quedan en F4. F1.3 se revisa en
cada sincronización con upstream; en esta PR el parche quedó en las funciones de compatibilidad.

## F2. Mantener el fork al día con upstream

Depende de D2. Detalle del procedimiento en [WORKFLOW.md](WORKFLOW.md).

| Tarea | Criterio de aceptación |
| --- | --- |
| F2.1 Procedimiento de sincronización documentado y probado una vez | Se trae un cambio real (o una rama de prueba) de upstream sin perder el ancestro común, sin force-push y con el CI en verde. |
| F2.2 Aviso automático de cambios nuevos en upstream | Un workflow programado abre un issue cuando upstream tiene commits que el fork no tiene. Solo permiso `issues: write`, sin acceso a código. Acciones fijadas por SHA. |
| F2.3 Lista de parches propios | `docs/fork/PATCHES.md` enumera cada diferencia con upstream y su motivo, para decidir qué reaplicar si hay conflicto. |

Estado 2026-12-09: **F2 completo.** F2.1 ensayada con una rama local: merge commit de dos padres,
`origin/main` como ancestro y CI local en verde; no hubo conflictos porque el cambio era sintético y
no se publicó nada. F2.3 revisada contra `origin/main` = 0.5.3. F2.2:
`.github/workflows/upstream-watch.yml` compara `main` con `0-ss:main` cada día a las 06:00 UTC (y a
mano con `workflow_dispatch`); si upstream va por delante y no hay un issue abierto, abre uno con el
recuento y los últimos commits. Solo tiene `issues: write`, no hace checkout ni usa acciones.

## F3. Calidad y CI

Riesgo bajo. Cada tarea es independiente.

| Tarea | Criterio de aceptación |
| --- | --- |
| F3.1 Reducir los 5 avisos de shellcheck | Se corrigen solo los que sean claros. Los demás se justifican en el PR. Ningún cambio de comportamiento. |
| F3.2 Revisar los dos shaders | Se confirma si `ripple.frag` necesita `.qsb` y si `liquidglass-fixed.frag.qsb` se usa. No se borra nada sin comprobar las referencias en el QML. |
| F3.3 `.pyc` versionado | Se quita del índice y se añade `__pycache__/` y `*.pyc` a `.gitignore`. |
| F3.4 `qmllint` con base de referencia | Se fija el número actual como tope: el CI falla si sube. Si hay stubs razonables de Quickshell, se evalúan para resolver los imports. |
| F3.5 Descartar los 3 avisos de pyflakes | Corregidos o justificados. |
| F3.6 Checks de PR: plantilla y CODEOWNERS | Plantilla de PR con declaración de pruebas y limitaciones. |

Estado 2026-12-09: **F3 completo** (F3.1–F3.6). Shellcheck y pyflakes dan 0 avisos, el CI falla si
`qmllint` pasa de 2 errores (los dos actuales son falsos positivos de ids en componentes inline),
los shaders huérfanos se eliminaron tras comprobar que ninguna QML los usa, el `.pyc` salió del
índice, `.gitignore` excluye `__pycache__/` y `*.pyc`, el instalador ya no copia `.gitignore` a la
configuración, y cada PR tiene plantilla con pruebas y limitaciones (CODEOWNERS es informativo).

## F4. Verificación en Hyprland real

Es manual y la hace la usuaria en su máquina Debian 13. Sin esto no se afirma que algo funciona
en pantalla. Lista detallada con comandos y tabla de resultados:
[F4-CHECKLIST.md](F4-CHECKLIST.md). Preparada el 2026-12-09; ejecución pendiente.

Lista a ejecutar tras integrar F1 y antes de cualquier release del fork:

1. Respaldar `~/.config/quickshell/MacShell` y `hyprland.lua`.
2. Actualizar con el instalador del fork.
3. Comprobar: barra, dock (sombras del shim), pantalla de bloqueo, centro de control, selector de
   idioma, fondos dinámicos, captura de pantalla, atajos.
4. Bluetooth: encender y apagar desde la barra con el adaptador bloqueado por `rfkill`.
5. Probar `MacInstaller` y `MacGreeter` con Qt 6.8, que hoy no están verificados.
6. Registrar el resultado y las diferencias visuales frente a Qt 6.9 en `docs/DEBIAN.md`.

## F5. Cambios propios (opcionales)

Cada uno solo entra si la usuaria lo confirma.

| Tarea | Notas |
| --- | --- |
| F5.1 Modo de redimensionar (`SUPER + R`) | Hoy vive solo en su `hyprland.lua` y su sintaxis no se probó en sesión. Primero probarlo en su máquina; después decidir si va al repositorio como módulo opcional (por ejemplo junto a `macshell.lua`) o se queda como configuración personal. |
| F5.2 Comprobar el arreglo de Bluetooth tras actualizar | Verificar que la versión de upstream reemplaza el parche manual sin regresiones. No requiere código. |

## F6. Versiones y documentación

| Tarea | Criterio de aceptación |
| --- | --- |
| F6.1 Esquema de versiones del fork (D4) | Etiquetas coherentes con upstream, por ejemplo `0.5.3-debian.1`. |
| F6.2 `CHANGELOG` del fork | Lista de las diferencias con cada versión de upstream. |
| F6.3 README del fork | Sección breve que dice qué añade el fork y cómo instalarlo en Debian 13. |

Estado 2026-12-09: **F6 completo.** F6.1: etiqueta anotada `0.5.3-debian.1` sobre `741342f` y
[release publicada](https://github.com/MarianC-programing/MacShell/releases/tag/0.5.3-debian.1).
F6.2 y F6.3: [CHANGELOG.md](CHANGELOG.md) y una sección del fork en el README raíz.

## Riesgos

| Riesgo | Mitigación |
| --- | --- |
| `install.sh` cambia mucho en upstream y los parches chocan | Parche acotado (F1.3), lista de parches (F2.3) y aviso de cambios (F2.2). |
| El CI da falsa seguridad | Está declarado qué cubre y qué no. Ninguna fase afirma comportamiento en pantalla sin F4. |
| Una sincronización sobrescribe cambios locales de la instalación | Respaldar `~/.config/quickshell/MacShell` antes de actualizar. |
| La protección de `main` bloquea el trabajo | El flujo por PR está probado y los checks tardan minutos; una urgencia sigue el mismo camino (D2 y D10). |
| Dependabot abre PR que rompen el CI | Cada uno pasa por los mismos checks y se mergea con autorización. |
