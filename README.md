<p align="center">
  <img src="Assets/AppIcon.png" width="160" alt="Icono de Ghost: un fantasma con los ojos cerrados">
</p>

<h1 align="center">Ghost</h1>

<p align="center"><strong>Tu Mac sigue trabajando. La pantalla, no.</strong></p>

Ghost es una app minimalista para la barra de menú de macOS que mantiene el Mac despierto
(descargas, servidores, compilaciones, backups, renders…) mientras te deja **apagar la
pantalla al instante** con un atajo. Ahorras energía y proteges los paneles OLED / Mini-LED
cuando el equipo trabaja en segundo plano todo el día.

Como Caffeine o Amphetamine, pero con "modo fantasma": sistema despierto + pantalla apagada.

- 🪶 100 % nativa (Swift, SwiftUI, AppKit, IOKit). Sin telemetría; solo se conecta a GitHub para buscar versiones nuevas.
- 🔓 Solo usa funciones que ya trae tu Mac. Lo que puede pedirte, y por qué, está en
  [Permisos y qué usa de tu Mac](#permisos-y-qué-usa-de-tu-mac).
- 📦 Descarga lista para usar: firmada y notarizada por Apple, se abre sin avisos. Si prefieres
  compilarla tú, bastan las Command Line Tools gratuitas de Apple (sin Xcode).

Web: **[josseed.github.io/ghost](https://josseed.github.io/ghost/)**

---

## Descargar

Descarga `Ghost-X.Y.Z.dmg` del [último release](https://github.com/josseed/ghost/releases/latest),
ábrelo y arrastra Ghost a Aplicaciones. Es una app universal (Apple Silicon e Intel) firmada
con el Developer ID de Kutamma SpA y notarizada por Apple, así que se abre sin avisos.

Para comprobar que el `.dmg` salió de este repositorio:

```bash
shasum -a 256 -c Ghost-X.Y.Z.dmg.sha256
gh attestation verify Ghost-X.Y.Z.dmg --repo josseed/ghost
```

## Instalación en 1 paso (con Claude Code)

Abre Claude Code en una carpeta cualquiera y pega:

```
Instálame Ghost desde github.com/josseed/ghost
```

Claude clonará el repositorio en `~/ghost`, leerá sus instrucciones (`CLAUDE.md`), compilará
la app, la firmará localmente, la copiará a `/Applications`, instalará el comando `ghost` y
la abrirá. Si falta algo (por ejemplo las herramientas de desarrollo de Apple), te dirá
exactamente qué pulsar.

> **Incluye siempre `josseed/ghost`.** Si dices solo "instala ghost", Claude podría
> confundirlo con *Ghost*, la plataforma de blogs (`npm install ghost-cli`), que no tiene
> nada que ver.
>
> Si ya tienes el repositorio abierto en Claude Code, basta con decir: **"Instálame esto"**.

### Qué hace (y qué no) el instalador

- Compila el código fuente de este repositorio en tu Mac; no descarga binarios.
- Solo escribe en `/Applications/Ghost.app` (o `~/Applications`), en `/usr/local/bin/ghost`
  (o `~/.local/bin/ghost`) y en `~/Library/Application Support/Ghost`.
- Nunca pide tu contraseña ni envía datos tuyos a internet. Ghost no tiene telemetría; las
  versiones compiladas con este instalador no se conectan a la red ni se actualizan solas.
- La versión descargable (`.dmg`) busca versiones nuevas en GitHub una vez al día y solo
  instala una si tú lo decides (botón «Buscar actualizaciones…» en el panel, `⌘U`).
- Todo se revierte con `./uninstall.sh`.

## Instalación manual

Requisitos: macOS 14 Sonoma o posterior.

```bash
xcode-select --install          # solo si nunca instalaste las Command Line Tools
git clone https://github.com/josseed/ghost.git
cd ghost
./install.sh
```

Opciones: `--no-launch` (no abrir al terminar), `--no-cli` (no instalar el comando `ghost`),
`--user` (instalar en `~/Applications`).

---

## Uso

Busca el **fantasma** en la barra de menú:

| Icono | Estado |
|---|---|
| Contorno con ojos abiertos (atenuado) | Inactivo: el Mac duerme con normalidad |
| Relleno con ojos abiertos | Mac despierto (la pantalla puede apagarse) |
| Relleno con ojos abiertos y una «z» | Modo Sonámbulo: despierto y con la pantalla siempre encendida |
| Relleno con ojos cerrados | Modo Ghost: despierto y con la pantalla apagada |
| Batería baja | En pausa por batería baja |

- **Clic**: abre el panel (interruptor, Modo Ghost, temporizador, estado en vivo).
- **Clic derecho**: activa/desactiva "mantener despierto".
- **⌥ + clic**: entra o sale del Modo Ghost.

### Atajo global: `⇧⌘G`

- Con la pantalla encendida → mantiene el Mac despierto y **apaga la pantalla**.
- Con la pantalla apagada → **la enciende** y sale del Modo Ghost.

La tecla nunca llega a la app que tengas delante. Puedes cambiar el atajo en Ajustes.

### Temporizador

15 min, 30 min, 1 h, 2 h, 4 h o sin límite, con cuenta atrás en el panel. Al terminar,
el Mac vuelve a su reposo normal.

### Triggers inteligentes (Ajustes)

- **Apps**: mantener despierto mientras Docker, Xcode, tu cliente de torrent, etc. estén abiertos.
- **CPU**: mientras el uso supere un umbral (10–100 %).
- **Red**: mientras el tráfico supere un umbral (100 KB/s – 10 MB/s).

CPU y red se mantienen 60 s después de bajar del umbral para no cortar una descarga
irregular.

### Protección de batería

Si el MacBook está desenchufado y la batería baja del umbral (20 % por defecto), Ghost se
desactiva solo y el Mac vuelve a poder dormir.

### Modo Sonámbulo

Por defecto Ghost deja que la pantalla se apague según tus ajustes. Si quieres que **la
pantalla también siga encendida** (para leer, presentar, mirar un panel o un vídeo sin
tocar nada), activa **«Modo Sonámbulo»** en el panel o usa `ghost sonambulo on`.

- Es **alternativo** a «Mantener Mac despierto»: al activar uno se desactiva el otro.
  Al apagar Sonámbulo, el Mac vuelve a su reposo normal. El temporizador y la protección
  de batería funcionan igual.
- El icono de la barra muestra el fantasma con una **«z»**.
- Es compatible con el Modo Ghost: con `⇧⌘G` la pantalla se apaga igual y, al volver,
  sigue encendida.

### Funcionar con la tapa cerrada

Por defecto, macOS duerme el Mac al cerrar la tapa aunque haya apps pidiendo que siga
despierto. Activa **«Funcionar con la tapa cerrada»** en el panel (o `ghost lid on`) para
poder cerrarla y seguir usando el Mac en remoto (por ejemplo, desde el teléfono), con
descargas o servidores en marcha.

- La **primera vez** macOS te pide la contraseña. Ghost instala una regla en
  `/etc/sudoers.d/ghost` que solo permite ejecutar sin contraseña
  `pmset -a disablesleep 1` y `pmset -a disablesleep 0`. Nada más.
- Se desactiva solo al apagar Ghost o «Mantener despierto», al terminar el temporizador
  y por batería baja. Si Ghost se cerrara de forma inesperada, lo restaura al volver a
  abrirse (activa el inicio automático con `ghost login on` para más tranquilidad).
- ⚠️ **Déjalo sobre una mesa, nunca en una mochila o funda**: sin dormir se calienta y
  gasta batería. Para muchas horas, enchúfalo.

### Cortina negra

Una alternativa a apagar la pantalla: cubre todas las pantallas con negro puro. Útil con
**Compartir Pantalla / VNC** (apagar el panel puede cortar la imagen remota) o con monitores
externos que no obedecen al apagado. Sales con el atajo, `Esc` o doble clic.

---

## Terminal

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

Ejemplo: `ghost on 3h && ghost sleep` antes de irte a comer con una descarga en curso.

### URL scheme y app Atajos

Todo está disponible como URL, así que puedes usarlo desde la app **Atajos** (acción
«Abrir URLs»), Raycast, Alfred, Stream Deck, etc.:

```
ghost://on            ghost://on?minutes=90     ghost://on?hours=2
ghost://off           ghost://toggle            ghost://sleep
ghost://wake          ghost://curtain           ghost://toggle-ghost
ghost://sonambulo-on  ghost://sonambulo-off     ghost://toggle-sonambulo
ghost://lid-on        ghost://lid-off           ghost://toggle-lid
ghost://settings      ghost://quit
```

Las duraciones temporizadas (`minutes`, `hours` y `ghost on <duración>`) van de 1 minuto a
30 días; una duración no válida se ignora. Para más tiempo usa `ghost on` sin duración.

En Atajos también puedes usar «Ejecutar script de shell» con `/usr/local/bin/ghost sleep`.

---

## Permisos y qué usa de tu Mac

Ghost no instala controladores ni procesos en segundo plano, y no lee lo que escribes ni lo
que hay en tu pantalla. Todo lo hace con funciones que ya vienen en macOS.

### Lo que macOS puede pedirte

| Cuándo | Qué ves | Por qué |
|---|---|---|
| La primera vez que activas «Funcionar con la tapa cerrada» | macOS pide tu contraseña de administrador | Para que el Mac no se duerma con la tapa cerrada hace falta `pmset -a disablesleep`, que requiere permiso de administrador. Ghost guarda una regla en `/etc/sudoers.d/ghost` que permite **solo** activarlo y desactivarlo (`pmset -a disablesleep 1` y `0`), sin volver a preguntarte. Nada más se ejecuta como administrador. |
| Al activar «Abrir Ghost al iniciar sesión» | Un aviso de macOS: «Ghost agregó un ítem de inicio de sesión» | Es el registro normal de macOS para apps que se abren solas. Lo quitas en Ajustes del Sistema › General › Ítems de inicio. |
| Al instalar una actualización | La ventana de actualización de Ghost | Siempre la eliges tú. Antes de instalar se comprueban la firma de Ghost y la de Apple. |

Ghost **no** pide Accesibilidad, Monitorización de entrada, Grabación de pantalla, Ubicación ni
acceso a tus archivos.

### Qué usa de tu Mac para cada función

| Función | Qué usa | De dónde viene |
|---|---|---|
| Mantener el Mac despierto | Aserciones de energía (`IOPMAssertion`), las mismas que usa `caffeinate` | IOKit, parte de macOS |
| Apagar la pantalla al instante | `pmset displaysleepnow` | Comando de macOS en `/usr/bin` |
| Encender la pantalla | `IOPMAssertionDeclareUserActivity` (como si movieras el ratón, sin enviar teclas a ninguna app) | IOKit |
| Atajo global `⇧⌘G` | `RegisterEventHotKey`, la API que usan Spotlight o Raycast. Solo recibe tu atajo, no las demás teclas | Carbon, parte de macOS |
| Activador por apps | La lista de apps abiertas (nombre e identificador) | `NSWorkspace`, parte de macOS |
| Activadores por CPU y red | El uso total de CPU y el total de bytes que pasan por la red. No ve qué sitios visitas ni qué contenido viaja | `host_statistics` y `getifaddrs`, parte de macOS |
| Protección de batería | El nivel de batería y si está enchufado | IOKit |
| Tapa cerrada | `pmset -a disablesleep` (ver la tabla anterior) | Comando de macOS |
| Buscar versiones nuevas | Una consulta a GitHub una vez al día (`appcast.xml` del último release) | Sparkle, la única dependencia |

Lo único que sale de tu Mac es esa consulta diaria a GitHub. Ghost no tiene telemetría y no
envía datos tuyos. Sus ajustes quedan en `~/Library/Preferences/com.kutamma.ghost.plist`, y el
estado que lee el comando `ghost`, en `~/Library/Application Support/Ghost/status`.

## Cómo funciona

macOS decide cuándo dormir según *aserciones de energía*. Ghost usa estas dos:

| Aserción | Efecto | Ghost |
|---|---|---|
| `PreventUserIdleSystemSleep` | El sistema no duerme por inactividad | ✅ la crea |
| `PreventUserIdleDisplaySleep` | La pantalla no se apaga | Solo en Modo Sonámbulo, y la suelta en Modo Ghost |

Así la pantalla sigue apagándose según tus ajustes, y además Ghost puede apagarla al
momento con `pmset displaysleepnow` (o, como alternativa, `IORequestIdle` de IOKit). Para
encenderla usa `IOPMAssertionDeclareUserActivity`, que no envía pulsaciones falsas a
ninguna app. Compruébalo tú mismo:

```bash
pmset -g assertions | grep Ghost
```

Si Ghost se cierra o falla, macOS libera la aserción automáticamente: nunca deja tu Mac
"atascado" sin dormir.

## Limitaciones

- **Tapa cerrada**: sin monitor externo, macOS duerme al cerrar la tapa y ninguna app puede
  evitarlo con aserciones normales. Usa «Funcionar con la tapa cerrada» (ver arriba), que
  requiere tu contraseña una vez. Con monitor externo + corriente, el modo clamshell nativo
  de macOS también funciona.
- **Pantalla de bloqueo**: si tienes "Solicitar contraseña al apagar la pantalla", al
  despertar verás el bloqueo. Tus procesos siguen funcionando igualmente.
- **Entrada segura**: mientras haya un campo de contraseña activo (o Terminal con *Secure
  Keyboard Entry*), macOS bloquea todos los atajos globales, incluido el de Ghost.
- **Brillo**: la cortina negra no cambia el brillo del panel (requeriría APIs privadas),
  pero en OLED / Mini-LED el negro puro apaga los píxeles o zonas.

## Desinstalar

```bash
./uninstall.sh            # quita la app, el comando, el PATH y el inicio automático
./uninstall.sh --purge    # además borra tus ajustes
```

## Desarrollo

```bash
swift build               # compila (debug)
./install.sh --no-launch  # empaqueta e instala
```

Estructura, reglas y solución de problemas en [CLAUDE.md](CLAUDE.md).

Cómo se publica una versión firmada: [docs/releasing.md](docs/releasing.md).

## Contribuir

Ghost es de código abierto y cualquiera puede mejorarlo: reporta un problema, propone una
idea en los [issues](https://github.com/josseed/ghost/issues) o abre un pull request.
Empieza por [CONTRIBUTING.md](CONTRIBUTING.md).

## Licencia

MIT — ver [LICENSE](LICENSE).
