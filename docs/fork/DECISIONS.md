# Decisiones

Estado: **tomada** o **pendiente**. Las pendientes bloquean la fase indicada. Cada una lleva mi
recomendación y su coste.

## Tomadas

### D1. Rama por defecto del fork
Tomada y aplicada el 2026-12-09: **`main`**, con `gh repo edit --default-branch main`. Los PR nuevos
apuntan a `main` sin indicarlo.

### D2. Historial lineal frente a sincronizar con upstream
Tomada y aplicada el 2026-12-09: **opción A**, quitar la exigencia de historial lineal. La
protección de `main` mantiene los 6 checks, la rama al día, sin force-push ni borrado y
`enforce_admins` desactivado; los merge commits ya están permitidos. Los PR propios se siguen
mergeando con squash por convención, no por regla técnica.

### D3. `enforce_admins` desactivado en `main`
La protección aplica a los PR, pero la cuenta dueña puede saltársela. Motivo: poder sincronizar
`main` con upstream por avance rápido sin pasar por un PR. Coste: nada impide técnicamente un push
directo del dueño, así que depende de seguir [WORKFLOW.md](WORKFLOW.md). La revisión que pedía esta
decisión llegó con D2 (2026-12-09); ver D10.

### D5. El PR #63 de upstream queda abierto y sin tocar
No se invierte más trabajo en upstream por ahora. El fork es la referencia. No se cierra para no
perder la propuesta si el mantenedor responde.

### D8. `qmllint` no bloquea
No resuelve los imports de Quickshell y estaría en rojo desde el primer día. `qmlformat` sí bloquea,
y garantiza solo que los archivos se parsean. En F3.4 se fija un tope para que no empeore.

## Pendientes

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

### D10. Revisar `enforce_admins`
D2 se resolvió con merge commits (2026-12-09), así que la excepción de D3 ya no es necesaria para
sincronizar. Recomendación: **volver a activar `enforce_admins`** para que la protección también
aplique a la cuenta dueña. Coste: una sincronización de emergencia tendría que pasar por PR, como
cualquier otro cambio.
