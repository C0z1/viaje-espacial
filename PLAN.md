# Viaje Espacial — prototipo (demo 2026-12-04)

App para iPad/iPhone (SwiftUI, App Playground `.swiftpm`) para niños de 5 a 10 años.
Sin assets externos ni dependencias: todo se dibuja con SwiftUI. Swift 5.9, iOS 17.

## Qué hace (alcance de la demo)
1. **Inicio**: dos botones gigantes con ícono: *Explorar* y *Ordena los planetas*.
2. **Explorar**: Sol al centro, 8 planetas orbitando (animado). Tocas uno → crece, dice su nombre
   y un dato en voz alta (AVSpeechSynthesizer, es-MX). No se necesita leer.
3. **Ordena los planetas** (idea elegida con DeepSeek): los 8 planetas revueltos en una bandeja;
   a partir del Sol hay 8 huecos. Tocar planeta → tocar hueco (nada de arrastres finos).
   Correcto: encaja + dice el nombre. Incorrecto: regresa suave, sin vidas ni castigo; tras 2 fallos
   el hueco correcto pulsa como pista. Al terminar: celebración + "¡Otra vez!".

## Reglas para niños
- Áreas táctiles ≥ 64 pt. Íconos y voz antes que texto. Nada de cronómetros ni puntos negativos.
- Animaciones suaves; fondo tranquilo.

## Contrato entre agentes (no cambiar nombres sin avisar)
`Models/Planet.swift` — compartido, ya existe.

**Diseño → `Theme/`**
- `enum Theme` — paleta (`Theme.night`, `Theme.gold`, `Theme.explore`, `Theme.game`) y `Theme.title(_ size: CGFloat) -> Font`
- `struct StarfieldBackground: View` — `init()`; fondo de estrellas, ocupa toda la pantalla
- `struct SunView: View` — `init(size: CGFloat)`
- `struct PlanetView: View` — `init(planet: Planet, size: CGFloat)`; Saturno con anillos; carita amable opcional
- `struct BigButtonStyle: ButtonStyle` — `init(color: Color)`
- `struct CelebrationView: View` — `init()`; estrellas/confeti al aparecer, no bloquea toques (`allowsHitTesting(false)`)
- `struct HomeButton: View` — `init(action: @escaping () -> Void)`; botón de casa de 72 pt, se activa manteniendo 0.6 s (o con la acción de accesibilidad); id `boton-casa`
- `struct GhostHand: View` — `init(from: CGPoint, to: CGPoint)`; mano que demuestra tocar `from` y luego `to` (2 veces); ocupa su contenedor, no bloquea toques

**Funcionalidad → `App/`, `Views/`, `Services/`**
- `App/SistemaSolarApp.swift` (`@main`), `Views/HomeView.swift`, `Views/ExploreView.swift`,
  `Views/OrderGameView.swift`, `Services/Speaker.swift`

## Cómo se prueba sin Mac
Push a GitHub → Actions (`macos-15`) compila, abre en un iPad simulado, sube capturas y genera `ViajeEspacial.ipa`.
Para la demo: abrir `SistemaSolar.swiftpm` en Swift Playgrounds (iPad) o Xcode (Mac), o instalar el .ipa con Sideloadly.
