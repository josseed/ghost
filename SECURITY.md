# Seguridad

## Qué hace Ghost en tu Mac

- **Red mínima:** Ghost solo se conecta a GitHub para buscar versiones nuevas (una vez al día) y para descargarlas cuando tú lo eliges. No tiene telemetría ni envía datos tuyos. Cada actualización se verifica con una firma propia y con la firma de Apple antes de instalarse.
- **Sin permisos especiales:** no pide Accesibilidad, Monitorización de entrada, Grabación
  de pantalla ni ningún otro permiso de privacidad. El atajo global usa la API
  `RegisterEventHotKey`, que no puede leer otras teclas.
- **Sin privilegios de administrador por defecto:** se ejecuta como tu usuario. Usa
  `/usr/bin/pmset displaysleepnow` y `/usr/bin/caffeinate -u`, que no requieren `sudo`.
- **Tapa cerrada, opcional.** La versión firmada registra un servicio de sistema con
  `SMAppService`. macOS requiere aprobación en Ítems de inicio. El servicio se ejecuta
  como root mientras está habilitado. La app y el servicio verifican el identificador
  y el certificado Developer ID del otro extremo de XPC (equipo `JFZAS6L24A`).
  Solo el usuario de consola puede iniciar una sesión. El servicio admite una sesión
  a la vez y ejecuta `/usr/bin/pmset` con argumentos fijos.
- **Recuperación.** Ghost renueva la sesión cada cinco segundos. El servicio intenta
  restaurar el reposo al desconectarse el cliente o después de 30 segundos sin renovar,
  con comprobaciones cada cinco segundos. Antes de cambiar el reposo deja una marca
  en `/private/var/db/com.kutamma.ghost.lid.active`. Si se reinicia, vuelve a intentar
  la restauración. Esto requiere que el servicio siga instalado y autorizado.
  Desactiva este modo antes de transportar el Mac o retirar el servicio.
- **Migración.** En instalaciones antiguas, Ghost puede usar el permiso existente
  una última vez para restaurar el reposo pendiente. En Ajustes, elige «Retirar el
  permiso antiguo de tapa cerrada» y autoriza el servicio. También se migra al
  activar el modo. Solo se retira `/etc/sudoers.d/ghost` si el archivo es regular,
  pertenece a root, tiene modo 0440, contiene exactamente la regla original para
  el usuario de consola y el reposo está habilitado. Una regla diferente requiere
  revisión manual. La instalación por sí sola no revoca el permiso anterior.
- **Solicitudes externas.** Los cambios por URL, Terminal o Atajos requieren
  confirmación. Cancelar es la opción predeterminada. Las solicitudes desconocidas
  o con parámetros ambiguos se descartan sin registrar su contenido.
- **Bloqueo.** La opción de bloquear al activar Ghost está desactivada de fábrica.
  Usa la función privada de macOS `SACLockScreenImmediate`, que podría cambiar.
  Si no está disponible o devuelve error, Ghost cancela la activación y avisa.
  Para bloquear directamente usa ⌃⌘Q. La cortina por sí sola no bloquea la sesión.
- **Energía reversible:** crea una aserción `PreventUserIdleSystemSleep` (y, solo en Modo
  Sonámbulo, `PreventUserIdleDisplaySleep`), que macOS libera automáticamente si Ghost se
  cierra o falla.
- **Datos locales:** preferencias en `~/Library/Preferences/com.kutamma.ghost.plist` y un
  archivo de estado (modo 0600, directorio 0700) en `~/Library/Application Support/Ghost/status` (lo lee el comando `ghost`).

## Instalación

El `.dmg` de cada release está firmado con el Developer ID de Kutamma SpA (equipo
`JFZAS6L24A`), notarizado por Apple y acompañado de su SHA-256 y una attestation de
procedencia de GitHub (`gh attestation verify Ghost-X.Y.Z.dmg --repo josseed/ghost`).

`install.sh` compila desde el código fuente con las herramientas de Apple y firma la app
de forma **ad-hoc**. SwiftPM obtiene Sparkle según `Package.resolved`. La versión local
no incluye el servicio privilegiado. El instalador puede solicitar permiso para enlazar
el comando en `/usr/local/bin`. Usa `--no-cli` para omitirlo.

## Validación antes de publicar

Ejecuta `scripts/test-security.sh` con las Command Line Tools o `swift test` con Xcode.
En un Mac de prueba con la versión firmada, comprueba la aprobación en Ítems de inicio,
la migración de una regla original, el rechazo de una modificada, la desconexión de la
app y el reinicio del servicio. Verifica el reposo con `pmset -g` tras cada salida.
Prueba también el bloqueo real con ambas opciones de pantalla, la cancelación de
solicitudes externas y la retirada del servicio con `./uninstall.sh`.

## Reportar una vulnerabilidad

Abre un aviso privado en
[GitHub Security Advisories](https://github.com/josseed/ghost/security/advisories/new)
en lugar de un issue público.
