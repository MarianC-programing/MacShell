# Decisiones

Estado: **tomada** o **pendiente**. Las pendientes bloquean la fase indicada. Cada una lleva mi
recomendación y su coste.

## Tomadas

### D3. `enforce_admins` desactivado en `main`
La protección aplica a los PR, pero la cuenta dueña puede saltársela. Motivo: poder sincronizar
`main` con upstream por avance rápido sin pasar por un PR. Coste: nada impide técnicamente un push
directo del dueño, así que depende de seguir [WORKFLOW.md](WORKFLOW.md). Se revisa si D2 se resuelve
con merge commits, porque entonces ya no hace falta la excepción.

### D5. El PR #63 de upstream queda abierto y sin tocar
No se invierte más trabajo en upstream por ahora. El fork es la referencia. No se cierra para no
perder la propuesta si el mantenedor responde.

### D8. `qmllint` no bloquea
No resuelve los imports de Quickshell y estaría en rojo desde el primer día. `qmlformat` sí bloquea,
y garantiza solo que los archivos se parsean. En F3.4 se fija un tope para que no empeore.

## Pendientes

### D1. Rama por defecto del fork
Hoy es `debian-support` (vieja). Recomendación: **cambiarla a `main`** (F0.1). Coste: ninguno
relevante; los PR nuevos dejan de apuntar a una rama obsoleta.

### D2. Historial lineal frente a sincronizar con upstream
La protección actual exige historial lineal, lo que prohíbe merge commits. Para traer upstream sin
perder el ancestro común se necesitan merge commits (ver [WORKFLOW.md](WORKFLOW.md)).

| Opción | Efecto |
| --- | --- |
| A. Quitar la exigencia de historial lineal (recomendada) | Permite el merge commit en las PR de sincronización. Los PR propios se siguen mergeando con squash por convención, no por regla técnica. El fork ya permite merge commit en sus ajustes. |
| B. Mantener historial lineal y sincronizar con squash | Cada sincronización pierde el ancestro y los conflictos se repiten. No recomendada. |
| C. Mantener historial lineal y rebasar parches | Exige force-push sobre `main`, que la protección prohíbe. Descartada. |

Bloquea F0.2 y F2.

### D4. Esquema de versiones del fork
Recomendación: `<versión de upstream>-debian.<n>`, por ejemplo `0.5.3-debian.1`, para saber qué base
usa cada release. Alternativa: no publicar releases y trabajar solo con commits de `main`. Bloquea F6.1.

### D6. Ramas viejas del fork
`debian-support` y `debian-13-support`. Recomendación: **borrarlas** después de comparar su diff con
`feature/debian-13-compat` y confirmar que no contienen nada propio. Es una acción remota, requiere
autorización explícita. La rama local `backup/debian-wip-2026-12-06` se conserva hasta que F1 esté
mergeado y verificado en la máquina.

### D7. Modo de redimensionar (`SUPER + R`)
Hoy es configuración personal y no se probó en sesión. Opciones: dejarlo personal, o llevarlo al
repositorio como módulo opcional (F5.1). Recomendación: probarlo primero en la máquina y decidir
después con el resultado.

### D9. Ubuntu como destino
El soporte actual solo se probó en Debian 13. Recomendación: **no declarar soporte para Ubuntu** hasta
tener un job de CI o una prueba real en esa distribución. No hay ninguna hoy.
