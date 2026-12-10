# Fork de MacShell: plan de trabajo

Carpeta de planificación del fork `MarianC-programing/MacShell`. El objetivo es que el fork sea
el repositorio de trabajo principal: actualizado, con CI y con soporte para Debian 13 integrado.
El repositorio original (`0-ss/MacShell`) queda fuera de alcance por ahora.

Ruta local: `/home/marian01/src/MacShell/docs/fork/`

## Índice

| Archivo | Para qué sirve |
| --- | --- |
| [CONTEXT.md](CONTEXT.md) | Estado verificado del fork, del upstream y del entorno. Se lee antes de seguir. |
| [PLAN.md](PLAN.md) | Fases, tareas con criterios de aceptación, riesgos y orden. |
| [WORKFLOW.md](WORKFLOW.md) | Reglas de trabajo: ramas, PR, CI, autorizaciones y cómo traer cambios de upstream. |
| [DECISIONS.md](DECISIONS.md) | Decisiones tomadas y decisiones que esperan respuesta. |
| [PATCHES.md](PATCHES.md) | Cada diferencia con upstream, su motivo y qué conservar al sincronizar. |
| [CHANGELOG.md](CHANGELOG.md) | Diferencias del fork por versión de upstream. |
| [F4-CHECKLIST.md](F4-CHECKLIST.md) | Lista manual para la sesión Hyprland real y tabla de resultados. |

## Resumen en cinco líneas

1. `main` = upstream 0.5.3 + CI + soporte Debian 13 + planificación + F3, protegido con 6 checks.
2. F0 está completo: rama por defecto `main`, sin historial lineal, ramas viejas borradas, issues y
   `delete_branch_on_merge` activos, `enforce_admins` activo.
3. F1 está completo: el soporte Debian 13 está en `main` y el job `apt-packages` corre en cada PR.
4. F1.2 se probó en contenedor `debian:trixie`; la prueba en sesión real sigue pendiente (F4).
5. F2, F3 y F6 están hechos (etiqueta `0.5.3-debian.1` incluida); faltan F4 (sesión real) y F5.

## Reglas permanentes

- Usar siempre filesystem para leer y escribir archivos del proyecto.
- Todo `push` de commits nuevos va acompañado de su pull request.
- Nada se mergea sin autorización explícita posterior a la revisión.
- Lo que no se ha ejecutado no se afirma como probado.
