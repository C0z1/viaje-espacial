# Discurso para la demo de Viaje Espacial

Duración: unos 4 minutos con la demo. Lo que va entre corchetes son indicaciones para ti, no se dice.

---

## 1. Apertura (30 s)

[Empieza con el iPad en la mano y la app ya abierta en Inicio, sin decir nada todavía. Toca la pantalla para que suene el saludo: "¡Hola, astronauta! ¿A dónde vamos hoy?"]

Así recibe la app a un niño de cinco años. Sin menús ni texto que leer: le habla.

Les presento **Viaje Espacial**, un sistema solar interactivo para niñas y niños de 5 a 10 años, hecho para iPad.

## 2. El problema (30 s)

A esa edad, muchos niños todavía no leen, y la mayoría de las apps "educativas" esperan que lo hagan. Las que no lo esperan suelen ser videos que el niño solo mira.

Queríamos lo contrario: que el niño **haga**, que **se equivoque sin miedo** y que **aprenda jugando**.

## 3. La demo (2 min)

[Toca "Explorar".]

Aquí está el sistema solar en movimiento. Cada planeta tiene carita y su propia voz.

[Toca Júpiter. Deja que hable.]

Júpiter habla grave y despacio; Mercurio, rápido y agudo. Cada planeta tiene varios datos, y si lo vuelven a tocar cuenta otro. Un detalle pensado para manos pequeñas: cuando el niño pone el dedo en la pantalla, las órbitas se frenan para que le atine al planeta.

[Mantén presionado el botón de la casita para regresar.]

Para salir hay que mantener presionada la casita. Así no se sale por accidente.

[Toca "Ordena los planetas". Coloca dos planetas bien y uno mal, a propósito.]

Este es el minijuego principal: ordenar los planetas desde el Sol. Se toca un planeta y luego su lugar; no hay que arrastrar con precisión. Si se equivoca, no hay vidas ni castigo: el juego le dice "¡Casi!" y, después de dos intentos, el lugar correcto brilla como pista.

[Si te da tiempo, termina el juego para que salga la celebración con confeti.]

Y si el niño se queda quieto unos segundos sin saber qué hacer, aparece una manita que le muestra el gesto.

## 4. Por qué funciona (30 s)

Lo diseñamos con lo que dice la investigación sobre niños pequeños:
- **Voz antes que texto**, porque muchos todavía no leen.
- **Botones grandes**, porque sus dedos todavía no son precisos.
- **Respuesta inmediata** a cada toque: voz, sonido y vibración.
- **Cero castigos**, porque la frustración hace que dejen de jugar.

Y algo que les importa a los papás: **sin anuncios, sin compras y sin internet**. Ningún dato sale del iPad.

## 5. Cómo lo construimos (30 s)

El prototipo se hizo en un día con un equipo de agentes de inteligencia artificial: uno de diseño, uno de funcionalidad y uno de revisión, con un segundo modelo, DeepSeek, como asesor de ideas. De ahí salió, por ejemplo, el juego de ordenar los planetas.

Está hecho en SwiftUI, sin imágenes externas: todo se dibuja con código. Cada cambio se compila automáticamente y una prueba juega la app sola en un iPad simulado y la graba en video. El video que vieron en el repositorio lo grabó esa prueba.

## 6. Lo que sigue (20 s)

Ya estamos construyendo la siguiente versión, con más minijuegos:
- **¿Quién soy?**: un planeta da pistas con su voz y el niño adivina.
- **Memorama de planetas.**
- **¡Salta en otros mundos!**: el niño salta con su astronauta en la Luna, Marte o Júpiter, con la gravedad real de cada uno.
- **¿Cuántas Tierras caben en Júpiter?**

Además, un perfil para el niño y un área para papás que les cuenta qué descubrió su hijo y les da preguntas para platicar en la cena.

## 7. Cierre (10 s)

Queremos que un niño de cinco años termine el día diciendo: **"¿Sabías que en la Luna saltarías seis veces más alto?"**

Gracias. ¿Quieren probarlo?

[Pásale el iPad a alguien del público.]

---

### Si algo falla en vivo
- **No suena la voz:** sube el volumen. La app suena aunque el iPad esté en silencio, pero el volumen tiene que estar arriba.
- **Algo se traba:** regresa a Inicio con la casita y entra otra vez. Si sigue igual, pon el video del repositorio y explica sobre el video.
- **Te preguntan si ya lo probaron con niños:** "Todavía no; es lo siguiente. Ya tenemos el guion de la prueba con familias: observar sin explicar y preguntarles qué les gustó."

### Qué versión presentar
- **`main`:** la versión estable, con Explorar y Ordenar.
- **`v0.2-juguete`:** agrega sonidos, ícono, botón de casita, voces por planeta y la manita guía. Pasó todas las pruebas automáticas. Úsala si alcanzas a probarla en el iPad antes de la demo.
- **Ojo con lo que dices:** el discurso de arriba describe la `v0.2`. Si presentas `main`, quita la casita, las voces distintas, el freno de las órbitas y la manita, o preséntalos como "lo que viene".
