# F4 — Verificación en una sesión Hyprland real

Lista manual para Debian 13. El CI y el contenedor no cubren Quickshell/Hyprland de backports, PAM,
`MacInstaller` ni el aspecto visual, así que esta es la única prueba que puede cerrar F4.

Estado: **lista preparada el 2026-12-09; ejecución pendiente.** No dar F4 por hecha hasta rellenar
las tablas y trasladar el resultado a [DEBIAN.md](../../DEBIAN.md) y a [PLAN.md](PLAN.md).

## Antes de empezar

1. Respaldo. La copia instalada tiene cambios manuales; no se edita como si fuera el repositorio.

   ```bash
   stamp=$(date +%F-%H%M)
   for d in ~/.config/quickshell/MacShell ~/.config/quickshell/MacLock ~/.config/hypr-macshell \
            ~/.config/macbar ~/.config/macdock ~/.config/macwidgets ~/.config/macshell; do
       [ -e "$d" ] && cp -a "$d" "$d.bak-$stamp"
   done
   cp -a ~/.config/hypr/hyprland.lua ~/.config/hypr/hyprland.lua.bak-$stamp
   ```

2. Anotar versiones (hacen falta para comparar con Qt 6.9):

   ```bash
   hyprctl version | head -n1
   qs --version
   dpkg -l | grep -E '^ii +(quickshell|qt6-declarative)' | head
   ```

3. Instalar el `main` del fork desde el clon y reiniciar la sesión (cerrar sesión y volver a entrar):

   ```bash
   cd ~/src/MacShell        # el clon del fork, no la copia instalada
   git fetch fork
   git switch main
   git merge --ff-only fork/main
   ./install.sh --local
   ```

4. Tener a mano la salida de emergencia: una TTY, `qs -c MacShell` para ver el arranque en directo,
   `~/.local/state/macshell/MacShell.log` para el registro y `bash install.sh --doctor` para el
   diagnóstico.

## Cómo anotar

Cada fila se marca `OK`, `FALLA` o `N/A`, con una nota corta. Si algo falla, copiar el paso exacto,
las últimas líneas del log (`tail -n 50 ~/.local/state/macshell/MacShell.log`) y una captura si es
visual. No cambiar la configuración instalada para «hacer pasar» una prueba: se anota y se decide
después.

## Arranque y barra

| # | Prueba | Cómo | Esperado | Resultado |
| --- | --- | --- | --- | --- |
| 1 | Arranque limpio | Iniciar sesión y mirar el log | Barra visible; sin errores QML repetidos | Pendiente |
| 2 | Barra superior | Reloj, workspaces, bandeja y estado | Todo visible y actualizado | Pendiente |
| 3 | Aspecto de la barra | Abrir menús y pasar el ratón | Sin recuadros negros ni texto cortado | Pendiente |

## Dock y ventanas

| # | Prueba | Cómo | Esperado | Resultado |
| --- | --- | --- | --- | --- |
| 4 | Dock | Clic en iconos; abrir y cerrar apps | Abre apps y marca las abiertas | Pendiente |
| 5 | Magnificación | Pasar el ratón por el dock (si está activada) | Animación fluida, sin saltos | Pendiente |
| 6 | Sombras del shim | Abrir menús y ventanas; comparar con Qt 6.9 | Sombra aproximada, sin bordes duros | Pendiente |
| 7 | Alt+Tab | Con dos o más ventanas, alternar | Cambia de ventana sin quedarse colgado | Pendiente |

## Ajustes, widgets y atajos

| # | Prueba | Cómo | Esperado | Resultado |
| --- | --- | --- | --- | --- |
| 8 | Ajustes | `SUPER + Z`; cambiar un ajuste y repetir tras reiniciar el shell | El cambio persiste | Pendiente |
| 9 | Centro de control | Toggles y sliders de Wi-Fi, Bluetooth, volumen y brillo | Cambian el estado real del sistema | Pendiente |
| 10 | Selector de idioma | Cambiar de idioma y volver | Los textos cambian sin reiniciar | Pendiente |
| 11 | Spotlight | `SUPER + Space`; buscar y abrir una app | Abre el resultado elegido | Pendiente |
| 12 | Portapapeles y emoji | `SUPER + V` y `SUPER + period` | Abren y pegan/copian | Pendiente |

## Fondos, captura y bloqueo

| # | Prueba | Cómo | Esperado | Resultado |
| --- | --- | --- | --- | --- |
| 13 | Fondos | `CTRL + ALT + W`; aplicar uno y reiniciar el shell | Se aplica y persiste | Pendiente |
| 14 | Fondos dinámicos | Ajuste de fondos o `macshell-dynwall.sh` | Transición sin errores; vídeo N/A en Debian | Pendiente |
| 15 | Captura | `PRINT`; seleccionar una región | Guarda o copia la captura | Pendiente |
| 16 | Bloqueo | `SUPER + L`; probar contraseña mala y buena | Rechaza la mala y desbloquea con PAM | Pendiente |
| 17 | Teclas bloqueado | Volumen y brillo con la pantalla bloqueada | OSD y efecto mientras está bloqueado | Pendiente |

## Hardware

| # | Prueba | Cómo | Esperado | Resultado |
| --- | --- | --- | --- | --- |
| 18 | Volumen y brillo | Teclas de hardware y mute | OSD, sin doble cambio | Pendiente |
| 19 | Bluetooth tras `rfkill` | `sudo rfkill block bluetooth`; encender desde la barra; `rfkill list bluetooth` y `bluetoothctl show` | El adaptador queda desbloqueado y encendido | Pendiente |
| 20 | Modo avión | Alternar el modo avión | Wi-Fi y Bluetooth quedan coherentes con el toggle | Pendiente |

Si `rfkill unblock` pide root en tu sistema, anótalo: es una limitación del entorno, no del shell.

## Instaladores

| # | Prueba | Cómo | Esperado | Resultado |
| --- | --- | --- | --- | --- |
| 21 | `MacInstaller` | `./install.sh --gui`; recorrer una pantalla sin instalar | Ventana con Qt 6.8, sin errores QML | Pendiente |
| 22 | `MacGreeter` | En Debian `--login-screen` es solo Arch; si se prueba, `MACGREETER_PREVIEW=1 qs -p ...` | N/A o resultado manual | Pendiente |
| 23 | Doctor | `bash install.sh --doctor` | Sin fallos | Pendiente |

## Cierre

| # | Prueba | Cómo | Esperado | Resultado |
| --- | --- | --- | --- | --- |
| 24 | Log tras 10 minutos | `grep -iE 'error|warning' ~/.local/state/macshell/MacShell.log \| tail -n 20` | Sin errores nuevos | Pendiente |
| 25 | Comparación visual | Barra, dock, bloqueo, blur y esquinas frente a Qt 6.9 | Diferencias anotadas | Pendiente |

## Después de la prueba

1. Pasar el resumen a [DEBIAN.md](../../DEBIAN.md): qué se probó, versiones y diferencias visuales.
2. Si todo pasa, marcar F4 como hecha en [PLAN.md](PLAN.md) y actualizar [CONTEXT.md](CONTEXT.md)
   con la fecha.
3. Si algo falla, abrir un issue con la tabla rellenada, el log y el paso que falla; no se afirma que
   funciona hasta corregirlo y repetir la prueba.
