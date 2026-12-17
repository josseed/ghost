<p align="center">
  <img src="Assets/AppIcon.png" width="160" alt="Icono de Ghost: un fantasma con los ojos cerrados">
</p>

<h1 align="center">Ghost</h1>

<p align="center"><strong>Tu Mac sigue trabajando. La pantalla, no.</strong></p>

<p align="center">
  <a href="https://josseed.github.io/ghost/"><strong>Descargar Ghost para Mac</strong></a>
</p>

Ghost es una app gratuita para la barra de menú de macOS. Mantiene el Mac despierto mientras
descarga, compila, respalda o deja trabajar a un agente de IA, y apaga la pantalla al instante
con un atajo. Ahorras energía y cuidas tu pantalla cuando el Mac trabaja solo.

## Descargar

1. Entra a **[josseed.github.io/ghost](https://josseed.github.io/ghost/)** y pulsa
   **Descargar para Mac**.
2. Abre el archivo descargado y arrastra Ghost a **Aplicaciones**.
3. Abre Ghost y busca el **fantasma** en la barra de menú, arriba a la derecha.

Funciona en macOS 14 Sonoma o posterior, en Mac con Apple Silicon o Intel. Ghost está firmada y
revisada por Apple, así que se abre sin avisos. Cuando hay una versión nueva, te avisa en su
panel y se actualiza con un clic.

## Cómo se usa

- **Clic en el fantasma**: abre el panel para mantener el Mac despierto, elegir cuánto tiempo y
  ver el estado.
- **`⇧⌘G`** (Mayúsculas + Comando + G): apaga la pantalla y el Mac sigue trabajando. Púlsalo de
  nuevo para encenderla. Puedes cambiar el atajo en Ajustes.
- **Clic derecho**: activa o desactiva «Mantener despierto».

El fantasma cambia según el estado:

| Fantasma | Qué significa |
|---|---|
| Contorno con ojos abiertos (atenuado) | Inactivo: el Mac duerme con normalidad |
| Relleno con ojos abiertos | Mac despierto (la pantalla puede apagarse) |
| Relleno con ojos abiertos y una «z» | Modo Sonámbulo: despierto y con la pantalla encendida |
| Relleno con ojos cerrados | Modo Ghost: despierto y con la pantalla apagada |

## Qué puede hacer

- **Mantener despierto**: el Mac no se duerme mientras trabaja. Puedes elegir 15 min, 30 min,
  1 h, 2 h, 4 h o sin límite.
- **Modo Ghost**: el Mac sigue despierto y la pantalla se apaga al instante.
- **Modo Sonámbulo**: el Mac sigue despierto y la pantalla también, para leer, presentar o mirar
  un video sin tocar nada.
- **Con la tapa cerrada**: sigue trabajando con la tapa cerrada, por ejemplo para usarlo a
  distancia. Déjalo sobre una mesa, nunca en una mochila o funda, porque se calienta.
- **Activadores automáticos**: despierto mientras una app esté abierta (Docker, Xcode, tu
  gestor de descargas…) o mientras el uso de CPU o de red sea alto.
- **Protección de batería**: si el MacBook está desenchufado y la batería baja del 20 %, Ghost
  se desactiva solo y el Mac vuelve a dormir con normalidad.
- **Cortina negra**: cubre las pantallas de negro, útil si compartes pantalla o con monitores
  que no se apagan. Sales con el atajo, `Esc` o doble clic.

## Permisos y qué usa de tu Mac

Ghost funciona solo con herramientas que ya trae macOS: no instala nada extra, no lee lo que
escribes ni lo que hay en tu pantalla, y no tiene publicidad ni recopila datos.

**Lo que macOS puede pedirte:**

- **Aprobación de un servicio de energía** en Ítems de inicio si activas «Funcionar
  con la tapa cerrada». Requiere la versión firmada. Si usabas una versión anterior,
  puedes retirar el permiso antiguo en Ajustes sin activar este modo.
- **Confirmación en Ghost** cuando una app, un enlace o un comando de Terminal
  solicita cambios. Puedes cancelar sin aplicar la acción.
- **Un aviso de «ítem de inicio de sesión»**, si activas «Abrir Ghost al iniciar sesión». Es
  el aviso normal de macOS. Lo puedes quitar en Ajustes del Sistema › General › Ítems de inicio.
- **La ventana de actualización**, cuando hay una versión nueva. Se instala solo si tú lo
  eliges.

Ghost **no** pide Accesibilidad, Grabación de pantalla, Monitorización de entrada, Ubicación ni
acceso a tus archivos.

**Qué usa para cada cosa:**

| Para… | Ghost usa… |
|---|---|
| Mantener el Mac despierto | La misma función de macOS que usa el comando `caffeinate`. Si cierras Ghost, macOS la retira sola: tu Mac nunca queda «pegado» sin dormir. |
| Apagar y encender la pantalla | Los ajustes de energía de macOS, como si dejaras de usar el Mac o movieras el ratón. No escribe en ninguna app. |
| El atajo `⇧⌘G` | El sistema de atajos de macOS, el mismo de Spotlight. Solo recibe tu atajo, no las demás teclas. |
| Los activadores automáticos | La lista de apps abiertas, el uso total de CPU y la cantidad total de datos de red. No ve qué sitios visitas ni qué contenido descargas. |
| La protección de batería | El nivel de batería y si el Mac está enchufado. |
| Buscar versiones nuevas | Una consulta a GitHub, una vez al día. Es lo único que sale de tu Mac. |

## Ten en cuenta

- Para bloquear la sesión al activar Ghost, habilita la opción en Ajustes. La cortina
  negra sola no bloquea el Mac. [Detalles del bloqueo y la recuperación](SECURITY.md).

- Si tienes activado «Solicitar contraseña al apagar la pantalla», verás la pantalla de
  bloqueo al volver. Tus descargas y procesos siguen funcionando igual.
- Mientras escribes una contraseña, macOS bloquea los atajos de todas las apps, también el de
  Ghost.

## Desinstalar

Desactiva la tapa cerrada. Si tienes un permiso antiguo, retíralo en Ajustes.
Para retirar también el servicio y el inicio automático, ejecuta `./uninstall.sh`
desde el repositorio y confirma en Ghost.

## Para quien quiera ir más allá

- Usar Ghost desde la Terminal, la app Atajos, Raycast o Alfred: [docs/avanzado.md](docs/avanzado.md).
- Ghost es de código abierto: cualquiera puede reportar un problema o proponer una idea en los
  [issues](https://github.com/josseed/ghost/issues), o mejorar el código siguiendo
  [CONTRIBUTING.md](CONTRIBUTING.md).

## Licencia

MIT — ver [LICENSE](LICENSE).
