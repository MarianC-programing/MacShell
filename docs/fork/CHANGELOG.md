# Changelog del fork

Base upstream actual: `0.5.3`. Esquema de versiones: `<versión de upstream>-debian.<n>` (D4); las
etiquetas no llevan `v`, igual que las de upstream. Solo se anotan las diferencias con esa base; el
detalle de cada parche está en [PATCHES.md](PATCHES.md).

## 0.5.3-debian.1 — 2026-12-09

Primera versión del fork sobre 0.5.3, etiquetada sobre `741342f` y publicada como
[release](https://github.com/MarianC-programing/MacShell/releases/tag/0.5.3-debian.1).

- Soporte Debian 13 (trixie): paquetes Qt partidos, `trixie-backports` para Hyprland y Quickshell,
  mapeos apt (`libgl1-mesa-dri`, `pkexec`, `python3-numpy`) y guía en [DEBIAN.md](../DEBIAN.md).
- Compatibilidad con Qt 6.8: shim `RectangularShadow` para MacShell y MacLock, y alias de «Inter
  Variable».
- CI de 6 checks en `debian:trixie` (shell, datos, QML, paquetes apt, secretos y workflows), con
  shellcheck y pyflakes a 0 y un tope de 2 errores de `qmllint`.
- Planificación en `docs/fork/` y `AGENTS.md`; plantilla de PR y CODEOWNERS.
- Limpieza: sin `.pyc` versionados ni shaders huérfanos.

## Sin publicar (después de 0.5.3-debian.1)

- Workflow `upstream-watch.yml`: aviso diario de commits nuevos en upstream (F2.2). No cambia el
  shell ni la instalación.
