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
- Animaciones lentas: las estrellas titilan con TimelineView a 10 fps, el halo del Sol pulsa cada 2 s y los rayos tardan 40 s en dar una vuelta. El confeti sale disparado, cae y desaparece en unos 3 s.
- `CelebrationView` no bloquea los toques (`allowsHitTesting(false)`).
- `HomeButton`: círculo de 72 pt con casita. Para evitar salidas sin querer hay que dejar el dedo 0.6 s; mientras, un anillo dorado se llena y al completarse vibra. Un toque corto solo rebota.
- `GhostHand`: mano blanca semitransparente que enseña el gesto tocar aquí y luego allá; lo repite 2 veces y desaparece.

## Reducir movimiento
Con el ajuste de accesibilidad activo: estrellas quietas (sin TimelineView), Sol sin pulso ni giro, el confeti aparece en su lugar y se desvanece, y la mano fantasma salta de un punto a otro sin viajar.

## Ícono
`docs/icono.svg` (1024 × 1024, sin esquinas redondeadas): Sol con carita grande sobre fondo noche, con la Tierra y Saturno. Tiene rasgos gruesos y pocos detalles para que se lea a 60 px.

## Qué aportó DeepSeek (una consulta)
Paleta en hex (fondo #1A1A3E→#2D2B55, sol #FFD166, mejillas #FF8FAB, confeti #FF6B6B/#FFD166/#06D6A0/#118AB2), caritas tipo kawaii con mejillas, botones caramelo con borde blanco de 3 pt y resorte, y confeti con círculos, tiras y estrellas. Se descartaron los degradados de dos colores en los botones (cada botón usa un solo color) y la carita que guiña al tocar (queda fuera del alcance de la demo).

## Inicio "galaxia" (v0.3)
- Seis botones caramelo (`BigButtonStyle`), cada uno con su color y un ícono dibujado que se entiende sin leer. El nombre corto va debajo, solo como apoyo.
  - **Explorar** (azul): Saturno con binoculares.
  - **Ordena** (coral): tres planetas en fila.
  - **¿Quién soy?** (morado): Urano con un signo de pregunta.
  - **Memorama** (verde): dos cartas con planetas.
  - **¡A saltar!** (rosa): astronauta sobre la Tierra.
  - **Tierras en Júpiter** (naranja): Júpiter con tres Tierritas.
- Cuadrícula de 2×3 en vertical y 3×2 en horizontal. El tamaño de cada botón se calcula para que en iPad todo quepa sin scroll (entre 130 y 280 pt); en iPhone se desplaza.
- Los botones no hablan: cada pantalla dice su nombre al entrar, y una voz en el botón se cortaría.
- `AstronautView(size:suit:)`: astronauta kawaii de cuerpo entero (casco con visor y carita, mochila, brazos y piernas cortitos). En Inicio flota arriba a la derecha y se queda quieto con Reducir movimiento.
- Colores nuevos en `Theme`: `quiz` #9B5DE5, `memory` #06A77D, `jump` #EF476F, `jupiter` #F77F00.
- DeepSeek (una consulta) propuso la cuadrícula 2×3 con un ícono central grande, el astronauta flotando y qué dibujar en cada botón (planeta con signo de pregunta, cartas, astronauta saltando, Júpiter con Tierritas). Las microanimaciones en bucle de cada ícono quedaron fuera: seis cosas moviéndose distraen y gastan batería.
