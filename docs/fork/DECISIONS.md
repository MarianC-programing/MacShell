# Decisiones

Estado: **tomada** o **pendiente**. Las pendientes bloquean la fase indicada. Cada una lleva mi
recomendación y su coste.

## Tomadas

### D1. Rama por defecto del fork
Tomada y aplicada el 2026-12-09: **`main`**, con `gh repo edit --default-branch main`. Los PR nuevos
apuntan a `main` sin indicarlo.

### D2. Historial lineal frente a sincronizar con upstream
Tomada y aplicada el 2026-12-09: **opción A**, quitar la exigencia de historial lineal. La
protección de `main` mantiene los 6 checks, la rama al día, sin force-push ni borrado; D10 reactivó
después `enforce_admins`. Los merge commits ya están permitidos. Los PR propios se siguen mergeando
con squash por convención, no por regla técnica.

### D3. `enforce_admins` desactivado en `main`
La protección aplica a los PR, pero la cuenta dueña puede saltársela. Motivo: poder sincronizar
`main` con upstream por avance rápido sin pasar por un PR. Coste: nada impide técnicamente un push
directo del dueño, así que depende de seguir [WORKFLOW.md](WORKFLOW.md). La revisión que pedía esta
decisión llegó con D2 (2026-12-09). **Revertida por D10 el 2026-12-09.**

### D5. El PR #63 de upstream queda abierto y sin tocar
No se invierte más trabajo en upstream por ahora. El fork es la referencia. No se cierra para no
perder la propuesta si el mantenedor responde.

### D6. Ramas viejas del fork
Tomada y aplicada el 2026-12-09: **borradas** `debian-support` y `debian-13-support` del fork. Antes
se compararon con `main`: las dos salen de la versión 0.2.0 y solo aportan el parche Debian antiguo,
superado por el soporte de 0.5.3 que entró con F1.1. Las copias locales se conservan; el respaldo del
trabajo sin commitear sigue en `backup/debian-wip-2026-12-06`.

### D8. `qmllint` no bloquea
No resuelve los imports de Quickshell y estaría en rojo desde el primer día. `qmlformat` sí bloquea,
y garantiza solo que los archivos se parsean. En F3.4 se fija un tope para que no empeore.

### D10. `enforce_admins` en `main`
Tomada y aplicada el 2026-12-09: **reactivado**. D2 se resolvió con merge commits, así que la
excepción de D3 ya no hace falta para sincronizar. La protección también aplica a la cuenta dueña;
una sincronización de emergencia tendría que pasar por PR, como cualquier otro cambio. Los 6 checks,
la rama al día, la conversación resuelta y el bloqueo de force-push y borrado se conservaron.

### D4. Esquema de versiones del fork
Tomada el 2026-12-09: **`<versión de upstream>-debian.<n>`**, por ejemplo `0.5.3-debian.1`. Sin `v`,
igual que las etiquetas de upstream; `n` cuenta los releases del fork sobre esa base y vuelve a 1 al
subir de versión de upstream. La etiqueta `0.5.3-debian.1` se creó el 2026-12-09 sobre `741342f`,
con autorización previa; futuras etiquetas y releases requieren la misma autorización.

## Pendientes

### D7. Modo de redimensionar (`SUPER + R`)
Hoy es configuración personal y no se probó en sesión. Opciones: dejarlo personal, o llevarlo al
repositorio como módulo opcional (F5.1). Recomendación: probarlo primero en la máquina y decidir
después con el resultado.

### D9. Ubuntu como destino
El soporte actual solo se probó en Debian 13. Recomendación: **no declarar soporte para Ubuntu** hasta
tener un job de CI o una prueba real en esa distribución. No hay ninguna hoy.
