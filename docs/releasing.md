# Publicar una versión

Cada etiqueta `vX.Y.Z` dispara `.github/workflows/release.yml`, que compila Ghost.app
universal, la firma con el **Developer ID Application de Kutamma SpA (JFZAS6L24A)**, la
notariza, arma `Ghost-X.Y.Z.dmg` y lo adjunta al release con su `.sha256`, su attestation y el `appcast.xml` firmado de Sparkle.

```bash
git tag v1.1.0 && git push origin v1.1.0
```

El job espera la aprobación del environment `macos-release` (Settings → Environments).

## Configuración (una vez)

Environment `macos-release`, con revisor obligatorio y limitado a etiquetas `v*`. Secrets:

| Secret | Qué es |
|---|---|
| `MACOS_CERT_P12` | El certificado Developer ID **con su clave privada**, exportado como `.p12` desde Acceso a Llaveros, en base64 |
| `MACOS_CERT_PASSWORD` | La contraseña de ese `.p12` |
| `APPLE_API_KEY_P8` | Clave de API de App Store Connect (Usuarios y acceso → Integraciones → Claves de equipo, rol *Developer*) |
| `APPLE_API_KEY_ID` | El ID de esa clave |
| `APPLE_API_ISSUER` | El Issuer ID |
| `SPARKLE_ED_PRIVATE_KEY` | Clave privada EdDSA de Sparkle (la pública está en `Assets/sparkle-public-key.txt`). Firma el DMG y el `appcast.xml` |

```bash
base64 -i DeveloperID.p12 | gh secret set MACOS_CERT_P12 --env macos-release
gh secret set MACOS_CERT_PASSWORD --env macos-release
gh secret set APPLE_API_KEY_P8 --env macos-release < AuthKey_XXXXXXXXXX.p8
gh secret set APPLE_API_KEY_ID --env macos-release
gh secret set APPLE_API_ISSUER --env macos-release
gh secret set SPARKLE_ED_PRIVATE_KEY --env macos-release
```

La copia de respaldo de la clave privada de Sparkle está en el llavero del mantenedor (cuenta
`ghost`) y en su gestor de contraseñas. **Si se pierde, las apps ya instaladas no podrán
actualizarse** (habría que pedir a la gente que descargue la versión nueva a mano).

Cada release adjunta además `appcast.xml`, el feed que Ghost consulta una vez al día en
`releases/latest/download/appcast.xml`.

Son los mismos valores que usa selfguard: el certificado y la clave son de la cuenta de Kutamma.

## Release local

Con el certificado en tu llavero y un perfil de `notarytool`:

```bash
xcrun notarytool store-credentials kutamma --key AuthKey_XXXXXXXXXX.p8 --key-id XXXXXXXXXX --issuer <issuer>
GHOST_SIGN_IDENTITY="Developer ID Application: Kutamma SpA (JFZAS6L24A)" \
GHOST_NOTARY_PROFILE=kutamma scripts/build-release.sh 1.1.0
```
