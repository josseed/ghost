# Ghost avanzado: Terminal, Atajos y automatizaciones

## Comando `ghost` en la Terminal

Los comandos y las URL que cambian el estado requieren confirmación en Ghost.
El estado que imprime la Terminal puede preceder a tu respuesta. Compruébalo de
nuevo con `ghost status`. Las automatizaciones que cambian el estado requieren
interacción. La lectura del estado no necesita confirmación.

La app trae el comando dentro. Para usarlo como `ghost`, enlázalo una vez:

```bash
mkdir -p ~/.local/bin
ln -sf /Applications/Ghost.app/Contents/Resources/ghost ~/.local/bin/ghost
```

(Asegúrate de que `~/.local/bin` esté en tu `PATH`.)

```bash
ghost on              # despierto sin límite
ghost on 2h           # durante 2 horas (también: 30, 45m, 1h30m)
ghost sleep           # Modo Ghost: apaga la pantalla ya
ghost curtain         # Modo Ghost con cortina negra
ghost wake            # enciende la pantalla
ghost sonambulo on|off  # mantener también la pantalla encendida
ghost lid on|off      # seguir despierto con la tapa cerrada
ghost off             # vuelve al reposo normal
ghost status          # estado (añade --json para scripts)
ghost login on|off    # abrir Ghost al iniciar sesión
ghost settings        # abrir ajustes
ghost quit            # cerrar Ghost
```

Ejecuta `ghost on 3h`, confirma en Ghost y luego ejecuta `ghost sleep` y confirma de nuevo.

## URLs `ghost://` (Atajos, Raycast, Alfred, Stream Deck)

Todo está disponible como URL. En la app **Atajos** usa la acción «Abrir URLs»:

```
ghost://on            ghost://on?minutes=90     ghost://on?hours=2
ghost://off           ghost://toggle            ghost://sleep
ghost://wake          ghost://curtain           ghost://toggle-ghost
ghost://sonambulo-on  ghost://sonambulo-off     ghost://toggle-sonambulo
ghost://lid-on        ghost://lid-off           ghost://toggle-lid
ghost://settings      ghost://quit
```

Las duraciones (`minutes`, `hours` y `ghost on <duración>`) van de 1 minuto a 30 días; una
duración no válida se ignora. Para más tiempo usa `ghost on` sin duración.

## Cómo funciona por dentro

macOS decide cuándo dormir según *aserciones de energía*. Ghost crea
`PreventUserIdleSystemSleep` (el sistema no duerme por inactividad) y, solo en Modo Sonámbulo,
`PreventUserIdleDisplaySleep`. Apaga la pantalla con `pmset displaysleepnow` y la enciende con
`IOPMAssertionDeclareUserActivity`, sin enviar teclas a ninguna app. Compruébalo:

```bash
pmset -g assertions | grep Ghost
```

Si Ghost se cierra o falla, macOS libera las aserciones automáticamente.

**Tapa cerrada.** La versión firmada utiliza un servicio de macOS. Apruébalo en
Ítems de inicio y vuelve a activar el modo. Si actualizas desde una versión anterior,
usa «Retirar el permiso antiguo de tapa cerrada» en Ajustes. Consulta los
[detalles del servicio, la recuperación y la migración](../SECURITY.md).

**Atajo global:** `RegisterEventHotKey` (Carbon), la API de Spotlight y Raycast; no puede leer
otras teclas. **Activadores:** `NSWorkspace` (apps abiertas), `host_statistics` (CPU) y
`getifaddrs` (bytes totales de red). **Actualizaciones:** Sparkle, que verifica la firma EdDSA
de Ghost y la firma de Apple antes de instalar.

**Datos locales:** ajustes en `~/Library/Preferences/com.kutamma.ghost.plist` y el estado que
lee el comando en `~/Library/Application Support/Ghost/status`. Para borrar también tus ajustes
al desinstalar: `defaults delete com.kutamma.ghost`.
