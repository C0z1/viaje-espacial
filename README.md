<p align="center">
  <img src="docs/banner.svg" alt="Viaje Espacial: un Sol con carita y planetas girando a su alrededor" width="100%">
</p>

<p align="center">
  <b>Viaje Espacial</b> es una app para iPad con la que niños de 5 a 10 años conocen el sistema solar: tocan, escuchan y juegan.
</p>

<p align="center">
  <img src="docs/demo.gif" alt="La app jugando sola: inicio, Explorar, Ordena los planetas y celebración" width="360">
</p>

## Cómo se juega

**Explorar.** El Sol está en el centro y los ocho planetas giran a su alrededor. Cuando el niño toca un planeta, este crece, dice su nombre y cuenta un dato curioso en voz alta.

**Ordena los planetas.** Los planetas aparecen revueltos en una bandeja y, a partir del Sol, hay ocho huecos. El niño toca un planeta y después toca el hueco donde cree que va. Si acierta, el planeta encaja y dice su nombre. Si no, regresa con suavidad a la bandeja. Al completar el orden hay una celebración con confeti y un botón para jugar otra vez.

### Pensada para niños que aún no leen

- **Voz en lugar de texto:** cada planeta habla en español de México, así que no hace falta leer nada.
- **Tocar y tocar:** solo se toca, sin arrastres finos, y las áreas táctiles miden al menos 64 pt.
- **Sin castigos:** no hay vidas, cronómetro ni puntos negativos.
- **Pista:** después de dos intentos fallidos, el hueco correcto pulsa para guiar al niño.
- **Ritmo tranquilo:** el fondo es tranquilo, las animaciones son suaves y los colores son de caramelo.

## Capturas

<table>
  <tr>
    <th>Inicio</th>
    <th>Explorar</th>
    <th>Ordena los planetas</th>
  </tr>
  <tr>
    <td><img src="docs/inicio.png" alt="Pantalla de inicio con dos botones grandes" width="260"></td>
    <td><img src="docs/explorar.png" alt="El Sol con los planetas orbitando" width="260"></td>
    <td><img src="docs/ordenar.png" alt="Juego de ordenar los planetas desde el Sol" width="260"></td>
  </tr>
</table>

## Pruébalo

1. **En el navegador, sin instalar nada:** la app corre en un iPad simulado en Appetize. Enlace: próximamente. Mientras tanto, la build de simulador (`ViajeEspacial-simulador.zip`) está en [Actions](https://github.com/C0z1/viaje-espacial/actions) y se puede subir a [appetize.io](https://appetize.io/upload).
2. **En un iPad con Swift Playgrounds:** instala Swift Playgrounds (es gratis), pasa la carpeta `SistemaSolar.swiftpm` al iPad por AirDrop, iCloud o Archivos, ábrela y presiona Ejecutar.
3. **Instalarla como app (.ipa):** cada compilación en [GitHub Actions](https://github.com/C0z1/viaje-espacial/actions) genera `ViajeEspacial.ipa` sin firmar. Instálala con [Sideloadly](https://sideloadly.io) y tu Apple ID.
4. **En una Mac con Xcode:** abre `SistemaSolar.swiftpm` con Xcode 15 o posterior, elige tu Team en Signing y ejecútala en un simulador de iPad o en tu dispositivo.

## Cómo está hecho

Está escrita en SwiftUI puro (Swift 5.9, iOS 17), sin imágenes, sonidos grabados ni dependencias externas. El Sol, los planetas con carita, las estrellas y el confeti se dibujan con código, y la voz es la síntesis del propio sistema (`AVSpeechSynthesizer`).

```
SistemaSolar.swiftpm/
  App/        punto de entrada
  Models/     los 8 planetas: color, tamaño y dato curioso
  Theme/      paleta, fondo de estrellas, Sol, planetas, botones y celebración
  Views/      Inicio, Explorar y Ordena los planetas
  Services/   voz en español
```

En cada push, GitHub Actions compila la app en macOS, corre las pruebas de UI en un iPad simulado, graba un video de la app jugando sola y sube las capturas y el `.ipa` como artefactos.

Más detalle en [PLAN.md](PLAN.md) (alcance y reglas) y [DESIGN.md](DESIGN.md) (paleta, tipografía y reglas táctiles).

## Créditos

La app se hizo con un equipo de agentes de IA: uno de diseño (todo lo visual), uno de funcionalidad (pantallas, juego y voz) y uno de revisión. DeepSeek actuó como asesor de ideas, por ejemplo con el juego de ordenar los planetas y la paleta de colores.
