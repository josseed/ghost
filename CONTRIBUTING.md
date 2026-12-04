# Contribuir a Ghost

Gracias por querer mejorar Ghost. Es un proyecto pequeño y de código abierto (MIT).

## Antes de empezar

- Para cambios grandes, abre primero un issue para conversarlo.
- Ghost no tiene telemetría, solo usa Sparkle (actualizaciones) como dependencia, y no pide permisos de privacidad.
  Los cambios deben mantenerlo así.
- Los textos de la app y la documentación van en español neutro (tú).

## Compilar y probar

Solo necesitas las Command Line Tools de Apple (`xcode-select --install`) y macOS 14+.

```bash
swift build                          # compila (debug)
./install.sh --no-launch             # empaqueta e instala en /Applications
scripts/build-release.sh 0.0.0       # .dmg universal con firma ad-hoc, como en CI
```

Más detalles de la estructura en [CLAUDE.md](CLAUDE.md).

## Pull requests

- Una rama por cambio, contra `main`.
- CI compila la app universal en cada PR: tiene que quedar en verde.
- Describe qué cambia para quien usa Ghost y cómo lo probaste.

## Seguridad

Las vulnerabilidades se reportan en privado, no en issues: ver [SECURITY.md](SECURITY.md).
