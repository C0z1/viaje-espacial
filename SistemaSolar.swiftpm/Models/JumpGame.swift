import SwiftUI

// MARK: - Mundos del juego "¡Salta en otros mundos!"

struct JumpWorld: Identifiable, Hashable {
    let id: String          // tierra, luna, marte, jupiter (también va en los identificadores de UI)
    let name: String
    let gravity: Double     // relativa a la Tierra (gravedad real en la superficie)
    let planetID: Int?      // nil = la Luna (no está en Planet.all)
    let ground: Color
    let sky: Color
    let hasGround: Bool     // Júpiter no tiene piso: se dibujan nubes
    let arrival: String     // al llegar al mundo
    let landing: String     // al aterrizar: la comparación con la Tierra

    var planet: Planet? {
        guard let planetID else { return nil }
        return Planet.all.first { $0.id == planetID }
    }

    static let all: [JumpWorld] = [
        JumpWorld(id: "tierra", name: "Tierra", gravity: 1.0, planetID: 3,
                  ground: Color(red: 0.35, green: 0.70, blue: 0.35),
                  sky: Color(red: 0.45, green: 0.70, blue: 1.0), hasGround: true,
                  arrival: "¡Estás en la Tierra, tu casa! Toca la pantalla para saltar.",
                  landing: "¡Así saltas en tu casa, como una ranita! La línea de puntitos marca tu salto en la Tierra."),
        JumpWorld(id: "luna", name: "Luna", gravity: 0.17, planetID: nil,
                  ground: Color(red: 0.62, green: 0.62, blue: 0.66),
                  sky: Color.clear, hasGround: true,
                  arrival: "¡Llegaste a la Luna! Aquí pesas poquito, como una pluma. Toca la pantalla para saltar.",
                  landing: "¡En la Luna saltaste 6 veces más alto que en la Tierra! ¡Como un canguro!"),
        JumpWorld(id: "marte", name: "Marte", gravity: 0.38, planetID: 4,
                  ground: Color(red: 0.80, green: 0.36, blue: 0.20),
                  sky: Color(red: 0.90, green: 0.60, blue: 0.45), hasGround: true,
                  arrival: "¡Soy Marte, el planeta rojo! Toca la pantalla para saltar.",
                  landing: "¡En Marte saltaste casi 3 veces más alto que en la Tierra! ¡Como un conejo!"),
        JumpWorld(id: "jupiter", name: "Júpiter", gravity: 2.53, planetID: 5,
                  ground: Color(red: 0.90, green: 0.78, blue: 0.62),
                  sky: Color(red: 0.80, green: 0.62, blue: 0.45), hasGround: false,
                  arrival: "¡Soy Júpiter! No tengo piso, solo nubes. Imagina que puedes pararte y toca para saltar.",
                  landing: "¡En Júpiter casi no puedes despegar! Te sientes pesadísimo, como con una mochila llena de piedras. Júpiter no tiene piso, ¡flotarías entre nubes! Este salto es como si pudieras pararte."),
    ]
}

// MARK: - Modelo del juego (sin UI, testeable)

/// Misma velocidad inicial v0 en todos los mundos: h = v0²/(2·g) y t = 2·v0/g,
/// así que altura y tiempo en el aire van como 1/gravedad relativa.
struct JumpGame {
    /// En la Tierra el salto sube 1/6 de la pantalla.
    static let earthLift = 1.0 / 6.0
    /// Tiempo en el aire en la Tierra (cámara lenta para que se vea; la proporción entre mundos es la real).
    static let earthAirTime = 0.8

    private(set) var visited: Set<String> = []

    var isComplete: Bool { JumpWorld.all.allSatisfy { visited.contains($0.id) } }

    /// Fracción de la pantalla que subiría (sin límite).
    static func liftFraction(for world: JumpWorld) -> Double {
        earthLift / world.gravity
    }

    static func airTime(for world: JumpWorld) -> Double {
        earthAirTime / world.gravity
    }

    /// Altura en puntos, limitada a `maxHeight`; clamped = se saldría de la pantalla.
    static func jumpHeight(for world: JumpWorld, screenHeight: Double, maxHeight: Double) -> (height: Double, clamped: Bool) {
        let wanted = liftFraction(for: world) * screenHeight
        return wanted > maxHeight ? (max(0, maxHeight), true) : (wanted, false)
    }

    /// Cuántas veces más alto que en la Tierra, redondeado (lo que dice la voz).
    static func timesEarth(for world: JumpWorld) -> Int {
        Int((1 / world.gravity).rounded())
    }

    mutating func land(on world: JumpWorld) {
        visited.insert(world.id)
    }

    mutating func reset() {
        visited = []
    }

    /// Autoprueba con asserts (solo DEBUG, se llama al arrancar la app).
    static func selfCheck() {
        let worlds = Dictionary(uniqueKeysWithValues: JumpWorld.all.map { ($0.id, $0) })
        guard let earth = worlds["tierra"], let moon = worlds["luna"],
              let mars = worlds["marte"], let jupiter = worlds["jupiter"] else {
            assertionFailure("Faltan mundos")
            return
        }
        assert(JumpWorld.all.count == 4)
        assert(earth.planet?.name == "Tierra" && mars.planet?.name == "Marte" && jupiter.planet?.name == "Júpiter")
        assert(moon.planet == nil && !jupiter.hasGround)
        // lo que dice la voz cuadra con la física
        assert(timesEarth(for: moon) == 6 && timesEarth(for: mars) == 3 && timesEarth(for: earth) == 1)
        assert(abs(liftFraction(for: earth) - 1.0 / 6.0) < 1e-9)
        assert(liftFraction(for: moon) > liftFraction(for: mars))
        assert(liftFraction(for: mars) > liftFraction(for: earth))
        assert(liftFraction(for: earth) > liftFraction(for: jupiter))
        assert(airTime(for: moon) > airTime(for: earth) && airTime(for: jupiter) < airTime(for: earth))
        // la Luna se sale de una pantalla de 1000 pt con techo de 600: se limita
        let moonJump = jumpHeight(for: moon, screenHeight: 1000, maxHeight: 600)
        assert(moonJump.clamped && moonJump.height == 600)
        let earthJump = jumpHeight(for: earth, screenHeight: 1000, maxHeight: 600)
        assert(!earthJump.clamped && abs(earthJump.height - 1000.0 / 6.0) < 1e-9)

        var game = JumpGame()
        assert(!game.isComplete)
        game.land(on: earth)
        game.land(on: earth)
        game.land(on: moon)
        game.land(on: mars)
        assert(!game.isComplete && game.visited.count == 3)
        game.land(on: jupiter)
        assert(game.isComplete)
        game.reset()
        assert(game.visited.isEmpty && !game.isComplete)
    }
}
