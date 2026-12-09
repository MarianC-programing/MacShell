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

## Resumen en cinco líneas

1. El fork ya tiene `main` igual a upstream (0.5.3) más un CI de 6 checks, protegido.
2. El soporte Debian 13 existe en una rama del fork, pero todavía no está en `main`.
3. La rama por defecto del fork sigue siendo una rama vieja (`debian-support`).
4. La protección actual (historial lineal) choca con la forma natural de traer upstream.
5. La primera fase ordena eso antes de añadir nada nuevo.

## Reglas permanentes

- Usar siempre filesystem para leer y escribir archivos del proyecto.
- Todo `push` de commits nuevos va acompañado de su pull request.
- Nada se mergea sin autorización explícita posterior a la revisión.
- Lo que no se ha ejecutado no se afirma como probado.
