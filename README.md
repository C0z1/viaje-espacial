# Viaje Espacial

Prototipo para iPad/iPhone: un sistema solar interactivo para niños de 5 a 10 años.
Explorar los planetas (con voz) y el minijuego **Ordena los planetas**. Ver [PLAN.md](PLAN.md) y [DESIGN.md](DESIGN.md).

## Abrirlo
- **iPad sin Mac:** instala *Swift Playgrounds* (gratis), pasa la carpeta `SistemaSolar.swiftpm` al iPad (AirDrop/iCloud/Archivos), ábrela y presiona ▶︎.
- **Mac:** abre la carpeta `SistemaSolar.swiftpm` con Xcode 15+ y ejecuta en un simulador de iPad o en tu dispositivo (elige tu *Team* en Signing).
- **.ipa:** cada push genera `ViajeEspacial.ipa` (sin firmar) en GitHub Actions → instálalo con Sideloadly y tu Apple ID.

## Cómo se verifica
GitHub Actions (`macos-15`) compila, abre la app en un iPad simulado y sube una captura (artefacto `capturas`).
