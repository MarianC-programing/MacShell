<!-- Responde en español o inglés; sé concreto y no marques lo que no se haya ejecutado. -->

## Qué cambia

<!-- Archivos, comportamiento y alcance. Enlaza la tarea de docs/fork/PLAN.md si existe. -->

## Por qué

<!-- El problema que resuelve o la decisión que aplica. -->

## Cómo se verificó

Marca solo lo que se haya ejecutado de verdad. Lo que falte va en Limitaciones.

- [ ] CI de GitHub: los 6 jobs en verde.
- [ ] CI local en `debian:trixie` (`shell`, `data`, `qml`, `apt`).
- [ ] Prueba manual en Hyprland / contenedor (descríbela abajo).
- [ ] Solo documentación o metadatos: no hay comportamiento que probar.
- [ ] Sin cambios de comportamiento en QML, Hyprland o el instalador.

Detalle de la prueba (comandos, contenedor, resultado):

## Limitaciones

<!-- Qué no se ha probado, qué queda para F4, qué podría romperse. -->

## Checklist

- [ ] La rama sale de `main` y el PR apunta a `main`.
- [ ] No hay secretos ni credenciales; gitleaks pasa.
- [ ] `docs/fork/CONTEXT.md` o `PLAN.md` actualizados si cambió el estado o el plan.
- [ ] `docs/fork/PATCHES.md` actualizado si cambia una diferencia con upstream.
- [ ] Los archivos ejecutables conservan el modo `100755` (`git diff --summary`).
