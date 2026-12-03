# Diseño: Viaje Espacial

Todo se dibuja con SwiftUI en `SistemaSolar.swiftpm/Theme/`, sin imágenes.

## Paleta
| Token | Hex | Uso |
|---|---|---|
| `Theme.night` | #1A1A3E | fondo (degradado hacia #2D2B55, `Theme.nightLight`) |
| `Theme.gold` | #FFD166 | Sol, estrellas, acentos |
| `Theme.explore` | #118AB2 | botón Explorar |
| `Theme.game` | #FF6B6B | botón Ordena los planetas |
| `Theme.mint` | #06D6A0 | confeti |
| `Theme.blush` | #FF8FAB | mejillas de las caritas, confeti |

Planetas: usan `planet.color` y `planet.accent` del modelo.

## Tipografía
`Theme.title(size)`: `.system(size:, weight: .heavy, design: .rounded)`. Solo para lo poco que haya de texto; la app se guía con íconos y voz.

## Reglas táctiles y de movimiento
- `BigButtonStyle`: alto mínimo 72 pt (≥ 64), esquinas de 28 pt, borde blanco, brillo de caramelo; al presionar se hunde (escala 0.95, resorte).
- `PlanetView` ocupa siempre `size × size`. Saturno achica su esfera para que el anillo quepa en ese marco.
- Animaciones lentas: las estrellas titilan con TimelineView a 20 fps, el halo del Sol pulsa cada 2 s y los rayos tardan 40 s en dar una vuelta. El confeti sale disparado, cae y desaparece en unos 3 s.
- `CelebrationView` no bloquea los toques (`allowsHitTesting(false)`).

## Qué aportó DeepSeek (una consulta)
Paleta en hex (fondo #1A1A3E→#2D2B55, sol #FFD166, mejillas #FF8FAB, confeti #FF6B6B/#FFD166/#06D6A0/#118AB2), caritas tipo kawaii con mejillas, botones caramelo con borde blanco de 3 pt y resorte, y confeti con círculos, tiras y estrellas. Se descartaron los degradados de dos colores en los botones (cada botón usa un solo color) y la carita que guiña al tocar (queda fuera del alcance de la demo).
