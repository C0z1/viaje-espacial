# Plan de mejoras — Viaje Espacial (para el constructor)

Fecha: 2026-12-03. Demo: 2026-12-04. Repo: C0z1/viaje-espacial (`SistemaSolar.swiftpm`, SwiftUI, iOS 17, sin Mac: se compila y prueba solo en GitHub Actions `macos-15`).

**Regla de oro para el constructor:** antes de la demo solo se hace la Fase 0. Todo lo demás va en ramas después de la demo. Cada fase termina con CI en verde (`pruebas.yml` + `ipa.yml`) y capturas nuevas.

**No romper:** los identificadores de accesibilidad que usan las pruebas de UI (`boton-explorar`, `boton-ordenar`, `sol`, `planeta-N`, `tarjeta-planeta`, `cerrar-tarjeta`, `bandeja-N`, `hueco-N`, `juego-terminado`, `boton-otra-vez`), el contrato Theme/ ↔ Views/ de `PLAN.md` y el arranque `-pantalla explorar|ordenar`. Si se agrega una carpeta de fuentes, también va en `project.yml` (XcodeGen compila las subcarpetas una por una).

---

## 1. Lo que dice la investigación (resumen que guía todo el plan)

| Hallazgo | Fuente | Qué implica aquí |
|---|---|---|
| Niños de 2–7 piensan en símbolos y tienen poca memoria de trabajo; sin instrucciones no saben qué hacer; no entienden "deshacer/rehacer" | NN/g, *kids cognition* | Guía por voz + demostración animada (mano fantasma) y recordatorio si no tocan nada en ~8 s |
| Objetivos táctiles de al menos 2 × 2 cm (≈ 4 veces lo de un adulto) | NN/g, *physical development* | 64 pt está bien en iPad; lo que falla son los **blancos que se mueven** (planetas orbitando) y el botón de regreso del sistema |
| Retroalimentación con sonido + imagen + texto después de cada acción | Google, *Designing engaging apps* | Hoy no hay efectos de sonido ni vibración: solo voz |
| Juego abierto tipo juguete (Sago/Toca), pero en pruebas los niños preguntaban "¿qué hago?"; se agregaron peticiones de personajes y listas dentro del mundo | Apple ADA Q&A *Sago Mini Jinja's Garden*; Cooney Center Q&A Sago | Mezcla: Explorar libre + pequeñas "misiones" que pide un personaje |
| Cuatro pilares de una app educativa: activa (mente, no solo tocar), comprometida (sin distracciones), significativa (conecta con su vida) y social (con otros) | Hirsh-Pasek et al. 2015, *Putting Education in "Educational" Apps* | Comparar con la Tierra ("aquí saltarías 3 veces más alto"), preguntas para platicar con papás |
| Lo que más piden los papás es **seguridad** (87.7 %), luego diversión (67 %) y aprendizaje (65 %); no quieren *scroll* infinito ni *autoplay*; 85 % siente culpa por el tiempo de pantalla | Lingokids 2026 (empresa del sector; tomar con cautela) | Promesa visible: sin anuncios, sin compras, sin internet, sin datos; cierre suave con temporizador |
| Los papás quieren enriquecimiento, no "evaluaciones" | Análisis citado por ABCmouse/industria | El área de papás muestra "qué descubrió" y "de qué platicar", no calificaciones |
| Quejas en reseñas de apps de sistema solar: poco contenido para el precio, se agota rápido | Common Sense Media (Solar Family) | Rejugabilidad: varios datos por planeta, álbum para coleccionar, varios minijuegos |
| Categoría Niños de Apple (1.3 y 5.1.4): puerta para papás antes de enlaces externos, compras o permisos; sin analítica ni anuncios de terceros | Apple Developer, *Kids* y *parental gates* | Puerta para papás desde el día uno; cero SDKs |

Fuentes: <https://www.nngroup.com/articles/kids-cognition/> · <https://www.nngroup.com/articles/children-ux-physical-development/> · <https://developers.google.com/building-for-kids/designing-engaging-apps> · <https://developer.apple.com/news/?id=3t6o5jec> · <https://joanganzcooneycenter.org/2014/11/14/qa-with-sago-sagos-jason-krogh/> · <https://www.psychologicalscience.org/publications/educational-apps.html> · <https://lingokids.com/research/kids-interactive-entertainment-report-2026> · <https://www.commonsensemedia.org/app-reviews/solar-family-planets-stars-games-solar-system-kids> · <https://developer.apple.com/kids/> · <https://developer.apple.com/app-store/parental-gates/>

Segunda opinión (DeepSeek): el mayor riesgo es el alcance; AVSpeech solo da tono/velocidad, no voces de personaje reales; si hay hermanos, el progreso se mezcla (definir un perfil local). Ideas que aportó y se incluyen: modo totalmente sin lectura y "noche tranquila" ligada al temporizador.

---

## 2. Diagnóstico del repo actual

Lo bueno (conservar): código chico y limpio (~1,100 líneas), todo dibujado con SwiftUI, planetas con carita y voz en primera persona (ya tienen personalidad), sin castigos, pista tras 2 fallos, `OrderGame` separado de la vista con autoprueba, CI que graba video.

Problemas encontrados, por prioridad:

| # | Problema | Dónde | Impacto en el niño |
|---|---|---|---|
| P1 | Botón de regreso del sistema: pequeño (44 pt), arriba a la izquierda y con texto "Back" en **inglés** (Home no tiene `navigationTitle` y la app no declara región `es`). Verificar en captura | `HomeView`, `ExploreView`, `OrderGameView`, `Package.swift` | Un niño de 5 no sabe salir, o sale sin querer |
| P2 | En Explorar los planetas **se mueven** mientras el niño intenta tocarlos; los exteriores tardan 66 s pero Mercurio da la vuelta en 10 s | `ExploreView.MovingPlanets` | Frustración en los más chicos |
| P3 | Solo voz como retroalimentación: no hay sonidos de acierto, vibración ni "pop" al tocar | todas las vistas | Se siente plano; menos "juguete" |
| P4 | Los botones de Inicio no dicen su nombre al tocarlos; quien no lee no sabe qué es "Explorar" vs "Ordena los planetas" antes de entrar | `HomeView` | Rompe la promesa de "no hace falta leer" |
| P5 | Un solo dato por planeta: al segundo toque repite lo mismo | `Planet.fact` | Se agota en minutos (la queja #1 de las reseñas) |
| P6 | No hay progreso ni nada que coleccionar; cerrar la app = empezar de cero | — | Nada que lo haga volver mañana |
| P7 | Sin recordatorio si el niño se queda quieto; la instrucción solo se dice al entrar | `OrderGameView`, `ExploreView` | NN/g: sin guía no sabe qué hacer |
| P8 | Ordenar es solo memoria: sin pista de "por qué" (no hay andamiaje para el de 5 años ni reto para el de 9) | `OrderGame` | Muy difícil para unos, muy fácil para otros |
| P9 | No respeta **Reducir movimiento** (órbitas, pulsos, confeti, rayos del Sol) | `Theme/Effects.swift`, `ExploreView` | Accesibilidad |
| P10 | Dato incorrecto: el Sol dice "Soy una estrella **gigante**"; el Sol es una estrella mediana (enana amarilla). Júpiter: "caben mil Tierras" → son ~1,300, mejor "¡más de mil Tierras!" | `ExploreView.sunTapped`, `Planet.all` | Los papás lo notan y baja la confianza |
| P11 | Nada para papás: ni puerta, ni qué aprendió, ni temporizador, ni promesa de privacidad visible | — | La compra la decide el papá |
| P12 | Ícono de app = estrella genérica (`.placeholder`) | `Package.swift` | Primera impresión |
| P13 | El nombre es "Viaje Espacial" pero no hay viaje: no hay cohete ni astronauta | concepto | Es la mayor oportunidad para diferenciarse |
| P14 | El fondo (Canvas a 20 fps) y las órbitas (30 fps) se redibujan siempre, también detrás de la tarjeta | `StarfieldBackground`, `ExploreView` | Batería del iPad; bajo impacto |

---

## 3. La idea diferenciadora (en una frase)

**"El niño es el astronauta: viaja en su cohete a cada planeta, los planetas son personajes que le piden ayuda, y cada visita le deja una estampa en su pasaporte espacial; a los papás les llega de qué platicar en la cena."**

Por qué funciona: personaje propio (pertenencia), misiones que pide un personaje (resuelve el "¿qué hago?" de Sago), colección (vuelve mañana), comparación con su cuerpo y su casa (pilar "significativo"), y la conversación con papás (pilar "social" y la culpa por el tiempo de pantalla).

---

## 4. Fases y tareas

Cada tarea: archivos que toca y criterio de aceptación. Hacer en este orden.

### Fase 0 — Antes de la demo (hoy, riesgo bajo, < 1 h)
Solo cambios pequeños que no tocan la estructura. Si algo pone en riesgo el CI, no se hace.

- **F0.1 Corregir datos.** Sol: "¡Soy el Sol! Soy una estrella, la más cerquita de ti, y les doy luz y calorcito a todos los planetas." Júpiter: "¡Dentro de mí caben más de mil Tierras!". *Acepta:* textos cambiados, CI verde.
- **F0.2 Botón de regreso en español.** Agregar `defaultLocalization: "es"` en `Package.swift` y `INFOPLIST_KEY_CFBundleDevelopmentRegion: es` en `project.yml`; si con eso sigue en inglés, poner `.navigationTitle("Inicio")` oculto en Home. *Acepta:* la captura de CI muestra "Inicio"/"Atrás", no "Back".
- **F0.3 Botones de Inicio que hablan.** Al tocar un botón de Inicio, decir su nombre ("¡A explorar!", "¡A ordenar los planetas!") antes de navegar (`.simultaneousGesture(TapGesture())` llamando a `Speaker.shared.say`). *Acepta:* se oye el nombre; las pruebas de UI siguen pasando.

### Fase 1 — Que se sienta como un juguete (v0.2)

- **F1.1 Sonido y vibración.** `Services/Sounds.swift`: 4 efectos cortos (pop al tocar, acierto, "boing" suave al fallar, fanfarria final). Opción sin assets: `AudioServicesPlaySystemSound` con IDs del sistema; opción mejor: 4 archivos CC0 (p. ej. Kenney.nl) en `Resources/` del `.swiftpm`. Vibración con `.sensoryFeedback(.success / .impact, trigger:)` (iOS 17). Botón de silencio en el área de papás. *Acepta:* cada toque tiene respuesta de sonido + imagen + voz.
- **F1.2 Botón de casa propio.** Ocultar la barra de navegación (`.toolbar(.hidden)`) y poner un botón redondo de 72 pt con ícono de casita (`house.fill`) arriba a la izquierda, en `Theme/` como `HomeButton`. Para evitar salidas accidentales: mantener presionado 0.6 s con un anillo que se llena. *Acepta:* un niño no puede salir por accidente y sí puede salir a propósito; agregar identificador `boton-casa` y actualizar las pruebas.
- **F1.3 Explorar más fácil de tocar.** Al poner el dedo en pantalla, las órbitas se frenan a 0 (o a 20 %) y se reanudan al soltar; o bien, el área de toque de cada planeta se agranda a 88 pt. Pausar la `TimelineView` mientras la tarjeta está abierta (arregla también P14). *Acepta:* en el simulador se toca Mercurio al primer intento.
- **F1.4 Planetas con personalidad.** En `Planet`: `facts: [String]` (3–4 datos por planeta, rotando, sin repetir hasta agotar) y `voicePitch: Float` (Mercurio agudo y rápido, Júpiter grave y lento). Tocar el mismo planeta 3 veces seguidas → se ríe ("¡jijiji, me haces cosquillas!") y da una vuelta. Avisar del cambio de contrato en `Planet` (`fact` → `facts`; dejar `fact` como `facts[0]` para no romper nada). *Acepta:* 8 × 3 datos revisados (verificados con NASA Space Place en español), rotan; las cosquillas funcionan.
- **F1.5 Guía cuando el niño se queda quieto.** Si no hay toques en 8 s, el Sol (ya tiene carita: es el guía natural) repite la instrucción y aparece una mano fantasma animada que muestra el gesto (tocar planeta → tocar hueco). Máximo 2 recordatorios seguidos. *Acepta:* sin tocar nada, a los 8 s se ve y se oye la ayuda.
- **F1.6 Reducir movimiento.** Leer `@Environment(\.accessibilityReduceMotion)`: órbitas lentas o quietas, sin pulso del halo, confeti que solo aparece y desaparece. *Acepta:* con el ajuste activado no hay movimiento continuo.
- **F1.7 Ícono de la app.** Un Sol con carita sobre fondo noche (exportar a 1024 px desde una vista SwiftUI con `ImageRenderer` en una prueba, o dibujarlo). *Acepta:* ícono propio en el iPad.

### Fase 2 — El viaje (lo que diferencia)

- **F2.1 Astronauta propio.** Primera vez: el niño elige el color de su traje y su cohete (3–4 opciones, tocar y listo; nada de escribir). Se guarda con `@AppStorage`. El astronauta aparece en Inicio y en las celebraciones. Nombre opcional, lo escribe el papá en su área; la voz lo usa ("¡Hola, Sofi!").
- **F2.2 Volar en cohete.** En Explorar, al tocar un planeta, el cohete del niño vuela del Sol al planeta (animación de 1 s con estela) y entonces se abre la tarjeta. Es lo que da sentido al nombre "Viaje Espacial".
- **F2.3 Pasaporte espacial (álbum).** `Views/PassportView.swift` + `Models/Progress.swift` (`@AppStorage` / `UserDefaults`, solo local). Estampas: visitar cada planeta, oír todos sus datos, terminar cada minijuego. Estampa nueva = animación de sello + sonido. Un solo perfil local (decisión de DeepSeek; varios perfiles solo si los papás lo piden en las pruebas). *Acepta:* el progreso sobrevive a cerrar la app; tercer botón en Inicio con ícono de libro.
- **F2.4 Misiones que pide un personaje.** Al abrir Explorar, un planeta "llama" al niño (brilla y dice "¡Ven a visitarme!"). Así siempre hay algo que hacer, sin quitar la libertad de tocar cualquier otro.

### Fase 3 — Minijuegos (uno por rama, en este orden)
Todos reutilizan `PlanetView`, `Speaker`, `CelebrationView`, el patrón "modelo sin UI + `selfCheck()`" de `OrderGame` y tocar-tocar (sin arrastres finos). Sin vidas, sin cronómetro.

1. **¿Quién soy? (adivinanza por voz)** — el más barato y de alto valor. Un planeta habla sin enseñarse ("Tengo anillos de hielo, ¿quién soy?"); aparecen 3 planetas y el niño toca uno. Usa los `facts`. Nivel fácil: 2 opciones; normal: 3; difícil: 4.
2. **¡Salta en Marte!** — el más diferenciador. El astronauta en la superficie de un planeta; el niño toca para saltar y la altura y duración del salto usan la gravedad real relativa (Luna 0.17, Marte 0.38, Tierra 1, Júpiter 2.5; en los gigantes de gas "no hay piso: ¡flotarías entre nubes!"). La voz compara con él: "¡En Marte saltarías casi 3 veces más alto que en tu casa!".
3. **¿Cuántas Tierras caben?** — el niño toca y van cayendo Tierritas dentro de Júpiter (y del Sol, en modo difícil) hasta llenarlo; la voz cuenta. Tamaños comparados de forma real.
4. **Memorama de planetas** — 6–8 cartas, al voltear cada una dice su nombre.
5. **Ordenar, con niveles** (mejora del actual, P8): fácil = solo 4 planetas y los huecos muestran la sombra del planeta; normal = el actual; difícil = sin números en los huecos. Si falla, la pista dice un dato ("Marte es el rojo, va después de la Tierra").

Pantalla de Inicio: con más de 3 juegos, pasar a una "galaxia" de botones grandes (planetas como botones) en vez de una lista; cada botón dice su nombre al tocarlo (F0.3).

### Fase 4 — Para los papás

- **F4.1 Puerta para papás.** Mantener presionado un ícono de engrane 2 s y luego resolver una suma de dos cifras escrita (las instrucciones en texto, no en voz, para que el de 5 años no la pase). En `Views/ParentGate.swift`. Requisito de la categoría Niños de Apple antes de cualquier enlace externo o ajuste.
- **F4.2 Área de papás** (`Views/ParentsView.swift`):
  - **Qué descubrió:** planetas visitados, datos escuchados, juegos terminados, días que jugó. Sin calificaciones ni porcentajes (los papás quieren enriquecimiento, no evaluación).
  - **Para platicar en la cena:** 2–3 preguntas según lo que vio hoy ("Pregúntale: ¿en qué planeta saltarías más alto?") y una actividad sin pantalla ("Esta noche busquen la Luna desde la ventana").
  - **Tiempo de juego:** temporizador opcional (10/15/20 min). Al terminar, el Sol bosteza, dice "¡Buen viaje, astronauta! Ya es hora de descansar" y la app se queda en una pantalla tranquila (modo "noche tranquila": brillo bajo, sin sonidos). Nunca se corta a la mitad de un juego.
  - **Ajustes:** nombre del niño, sonido sí/no, edad (5–6 / 7–8 / 9–10, ajusta la dificultad por defecto), borrar progreso.
  - **Promesa visible:** "Sin anuncios · Sin compras · Funciona sin internet · No sale ningún dato de este iPad".
  - **Danos tu opinión:** enlace `mailto:` o a un formulario externo, solo detrás de la puerta. Ni analítica ni SDKs dentro de la app.

### Fase 5 — Pulido técnico (cuando convenga)
- Bajar el fondo de estrellas a 10 fps o dibujarlo estático con Reducir movimiento; pausarlo detrás de las tarjetas.
- Voz: elegir la voz `es-MX` de mejor calidad disponible (`AVSpeechSynthesisVoice.speechVoices()` filtrando `.quality == .enhanced` / `.premium`) y caer a la normal si no está. Más adelante, grabar las frases clave con una voz humana.
- Pruebas: agregar un recorrido de UI por cada minijuego nuevo y una autoprueba de cada modelo de juego, igual que `OrderGame.selfCheck()`.
- Actualizar `PLAN.md`, `DESIGN.md` y las capturas del README al terminar cada fase. Sin emojis en la documentación pública.

---

## 5. Cómo entender qué quieren los niños y los papás (investigación con familias)

Sin esto el plan son suposiciones. Se hace en paralelo a la Fase 1 y otra vez al terminar la Fase 3.

**Prueba de juego (5–6 niños, de 5 a 10 años, 15 min cada uno, con un papá presente y con su permiso):**
1. Darle el iPad en Inicio y no explicar nada. Anotar: ¿qué toca primero?, ¿sabe salir?, ¿pregunta "qué hago"?, ¿cuándo se aburre?, ¿qué lo hace reír?
2. Al final, preguntarle al niño: "¿Qué fue lo que más te gustó?", "¿Qué le enseñarías a un amigo?", "Si pudieras viajar a un planeta, ¿a cuál irías?". Pedir que dibuje su planeta favorito (los niños dicen más dibujando que hablando).
3. Medir: minutos que juega sin que se lo pidan, número de "¿qué hago?", si pide jugar otra vez.

**Entrevista a papás (5 min, después de la prueba):**
- ¿Qué le enseñaría esta app que usted no podría enseñarle fácil?
- ¿Cuánto tiempo le deja usar el iPad y qué le preocupa de eso?
- ¿Qué le gustaría saber de lo que hizo su hijo en la app? ¿Cómo se lo diría la app sin que se sienta como una calificación?
- ¿Pagaría por ella? ¿Cuánto? ¿Qué la haría valer más?
- ¿Usaría las preguntas para platicar? ¿Cuándo (cena, coche, antes de dormir)?

Guardar las respuestas en `docs/investigacion/` (sin nombres de niños). Las decisiones abiertas de abajo se resuelven con estos resultados.

---

## 6. Decisiones abiertas (para el dueño del proyecto, no para el constructor)
- ¿Se rompe la regla "sin assets" para meter 4 sonidos CC0 y, más adelante, voz grabada? (Recomendación: sí para los sonidos.)
- ¿Un perfil o varios (hermanos)? (Recomendación: uno hasta que las pruebas digan otra cosa.)
- ¿Gratis o de pago? Si se publica en la categoría Niños: sin anuncios ni analítica de terceros en ningún caso.

## 7. Orden de trabajo resumido
1. Fase 0 (hoy, antes de la demo) → CI verde → nada más.
2. Rama `v0.2-juguete`: F1.1 a F1.7.
3. Rama `v0.3-viaje`: F2.1 a F2.4 + minijuego "¿Quién soy?".
4. Una rama por minijuego (Salta en Marte, Tierras en Júpiter, Memorama, Ordenar con niveles).
5. Rama `v0.4-papas`: F4.1 y F4.2.
6. Pruebas con familias después de v0.2 y después de v0.4; ajustar el plan con lo que salga.
