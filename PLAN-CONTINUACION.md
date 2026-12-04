# Plan de continuación — minijuegos y funcionalidad (después del reset de las 6:00)

Fecha: 2026-12-03 (noche). Retomar: 2026-12-04, 6:00. Demo: 2026-12-04.
Complementa a `PLAN-MEJORAS.md` (el plan largo) y a `PLAN.md` (contrato entre agentes). Este documento es el **orden de trabajo para terminar los videojuegos**.

## 0. Cómo retomar (primeros 10 minutos)

1. `cd C:\Users\felix\sistema-solar-kids` y `git status`. Rama de trabajo: `v0.3-minijuegos`.
2. Si hay archivos sin commit de los agentes (Quiz, Memory, Jump, FillJupiter, Home galaxia): hacer commit tal cual en `v0.3-minijuegos` y `git push`. **CI es el único compilador** (no hay Mac): `gh run list -b v0.3-minijuegos`.
3. Leer los errores con `gh run view <id> --log-failed | grep error:` y corregir. Patrón de corrección que ya funcionó: errores → al agente dueño del archivo → push → CI.
4. Respuestas del usuario por el asesor: `C:\Users\felix\mi-asistente\viaje-espacial\respuestas.md` (confirmar autor `cozirl.` en Discord antes de actuar).

## 1. Estado al cierre de la noche

| Rama | Contenido | CI |
|---|---|---|
| `main` | v0.1 + Fase 0 (datos corregidos, frases de entrada) | Verde. Es lo que se presenta si no hay tiempo de probar lo demás |
| `v0.2-juguete` | Fase 1: ícono, sonidos propios, vibración, botón de casa, 3 datos y voz por planeta, órbitas que frenan, mano guía, Reducir movimiento | Verde (compila + pruebas de UI + .ipa) |
| `v0.3-minijuegos` | Inicio galaxia + astronauta, ¿Quién soy?, Memorama, Ordenar con niveles, ¡Salta en otros mundos!, ¿Cuántas Tierras caben? | Verde: compila y las 6 pruebas de UI juegan cada juego completo (2026-12-03 noche) |

Decisiones del usuario ya tomadas: sí a sonidos; perfil adulto + niño; enfocarse en **más minijuegos**; Appetize pendiente de cuenta (el usuario elige: autorizar login con GitHub o pasar token).

## 1b. Avance 2026-12-03 (tarde) — rama `v0.4-perfiles` (sale de `v0.3-minijuegos`)

Hecho (lista de trabajo: `mi-asistenteiaje-espacialeview-2026-12-03.md`):
- **P0 de la review:** ¡Salta! con alturas en proporción real (la Luna ya no se recorta; línea por mundo visitado, frases cortas); Júpiter termina en **1,300+** con "¡Y muchas más por dentro!"; capturas horizontales de Inicio y minijuegos.
- **P1 de la review:** sondas de respuesta solo con `-uitest` (B1/B2); Memorama crece hasta 6 parejas (B3); Ordenar sube de nivel desde la celebración (B4); voz al tocar la casita sin mantener (B5); ¿Quién soy? con pistas visuales en la fase fácil, colores distintos y un dato al acertar.
- **Bloque B:** estampas por juego (`Services/Passport.swift`, `CelebrationView(game:)`), estrella con número en Inicio; edad 5–6 / 7–8 / 9–10 (9–10 empieza con 3 opciones y 4 parejas; afecta también al juego nuevo).
- **Bloque C:** el niño toca a su astronauta para cambiar el color del traje (sale en Inicio, celebraciones y ¡Salta!); engrane abajo a la derecha (mantener 2 s) + suma → área de adultos (progreso, edad, sonido, preguntas para platicar, borrar progreso, promesa).
- **Minijuegos nuevos:** ¿Quién es más grande? (tamaños reales de NASA; crecen a escala al responder) y Día y noche (girar la Tierra frente al Sol).

2026-12-04: ¡Salta! con estrella-meta (3 alturas: solo Luna / Marte y Luna / todos menos Júpiter; cambia en cada "¡Otra vez!"); Memorama "parejas que enseñan" (7+ años, desde la 2.ª ronda: planeta ↔ pista dibujada que se dice en voz alta).

Pendiente: temporizador de juego en el área de adultos; Explorar "¡A escala!"; Júpiter "¿y en el Sol?"; P2 de la review; probar en iPad real; GIF del README; unir a `main` solo con permiso.

## 2. Orden de trabajo (por prioridad)

### Bloque A — Dejar los 5 minijuegos jugables de principio a fin (lo primero)

**Estado:** los 5 ya se juegan completos en CI. Falta: revisión con el agente de revisión, probar en iPad real (sonido, voz, rendimiento de 100 Tierritas), GIF nuevo del README y comprobar que los 6 botones de Inicio quepan en iPad horizontal.

Criterio de "terminado" para **cada** juego, igual que Ordenar:
- Se entra desde Inicio, dice su nombre e instrucción al entrar, se juega solo con toques (sin leer), hay sonido + voz + vibración en cada acción.
- Sin vidas ni cronómetro; el error se corrige con una pista amable.
- Termina con `CelebrationView` + "¡Otra vez!" que reinicia todo.
- Botón de casa (mantener presionado) para salir; la voz se calla al salir.
- Mano guía a los 8 s sin toques; respeta Reducir movimiento.
- Modelo sin UI con `selfCheck()` y una prueba de UI que juega una ronda completa y vuelve a Inicio.
- Captura en CI (`-pantalla <juego>`).

| # | Juego | Qué falta comprobar o terminar |
|---|---|---|
| A1 | **¿Quién soy?** | Pistas sin el nombre del planeta (`clues`), sube de 2 a 3 opciones tras 3 aciertos, botón "escuchar otra vez" |
| A2 | **Memorama** | Volteo 3D, pares de 3 y 4, que no se puedan voltear 3 cartas a la vez, bloqueo de toques durante el segundo de espera |
| A3 | **Ordenar con niveles** | Selector de 1/2/3 estrellas; fácil con 4 planetas y siluetas; difícil sin números; pista con dato |
| A4 | **¡Salta en otros mundos!** | Gravedad real (Tierra 1, Luna 0.17, Marte 0.38, Júpiter 2.53); línea del récord de la Tierra; comparación por voz; terminar al saltar en los 4 mundos |
| A5 | **¿Cuántas Tierras caben?** | Conteo por voz, botón "¡Llénalo!", frase final "más de mil trescientas" |
| A6 | **Inicio galaxia** | Los 6 botones caben sin scroll en iPad (vertical y horizontal); identificadores `boton-*` |

Al terminar el bloque A: video de CI con los 5 juegos → GIF nuevo para el README → aviso al usuario por el asesor con el video.

### Bloque B — Pulir lo que más se nota en una prueba con niños

1. **Recompensas que se ven:** estrella o estampa al terminar cada juego (base del pasaporte de la Fase 2). Guardar en `UserDefaults`, solo en el iPad.
2. **Dificultad por edad:** un solo ajuste (5–6 / 7–8 / 9–10) que elige el nivel inicial de Ordenar, ¿Quién soy? y Memorama.
3. **Revisión de voz:** frases cortas, sin palabras difíciles, sin repetirse cada vez (2–3 variantes por evento).
4. **Rendimiento:** pausar fondos animados detrás de tarjetas; revisar que el iPad no se caliente con 10 minutos de juego.

### Bloque C — Perfil adulto + niño (decisión del usuario)

1. **Perfil del niño:** elegir color de traje del astronauta (sin escribir); su astronauta aparece en Inicio y en las celebraciones.
2. **Puerta para adultos:** mantener presionado un engrane 2 s y resolver una suma escrita.
3. **Área de adultos:** qué descubrió (planetas visitados, juegos terminados), preguntas para platicar, temporizador de juego con cierre suave, sonido sí/no, edad, borrar progreso, promesa "sin anuncios, sin compras, sin internet, sin datos".

### Bloque D — Antes de cerrar la versión

- Revisión completa con el agente de revisión (como en v0.1): bugs, toques, tamaño de pantalla, rendimiento.
- Actualizar README (GIF, capturas, lista de juegos), `DESIGN.md`, `PLAN.md`.
- Unir ramas: `v0.2-juguete` → `main`, luego `v0.3-minijuegos` → `main`, **solo con CI verde y con permiso del usuario**.

## 3. Equipo y forma de trabajo (la que ya funcionó)

- **Diseño:** `Theme/` y `HomeView`. **Funcionalidad A:** Quiz, Memorama, Ordenar, App, Services. **Funcionalidad B:** Saltar, Júpiter. **Revisión:** solo lee y reporta. Cada agente es dueño de sus archivos; nadie toca los del otro.
- **DeepSeek:** una consulta por agente por ronda (ideas, segunda opinión), sin mandar archivos completos ni secretos.
- **Avisos al usuario:** por Discord #asesor, con video o capturas en cada hito.
- **No romper:** identificadores de accesibilidad de las pruebas, el arranque `-pantalla`, el contrato de `PLAN.md`; toda carpeta nueva de fuentes va también en `project.yml`.

## 4. Riesgos conocidos

| Riesgo | Mitigación |
|---|---|
| Errores de compilación por varios agentes a la vez sin Mac | Push frecuente; corregir por dueño; si un juego bloquea, se saca del Inicio y se sigue con los demás |
| Pruebas de UI lentas por animaciones continuas | Si pasan de 10 min, arrancar con un argumento que congele órbitas solo en pruebas |
| Sonido o voz que no suenan en el dispositivo | Probar en el iPad real; la voz y los .wav usan la sesión de audio `.playback` |
| Appetize exige cuenta | Decide el usuario (GitHub login o token) |
