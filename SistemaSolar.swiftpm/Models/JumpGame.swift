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
                  landing: "¡Así saltas en tu casa, como una ranita! Mira la línea de puntitos."),
        JumpWorld(id: "luna", name: "Luna", gravity: 0.17, planetID: nil,
                  ground: Color(red: 0.62, green: 0.62, blue: 0.66),
                  sky: Color.clear, hasGround: true,
                  arrival: "¡Llegaste a la Luna! Aquí pesas poquito, como una pluma. Toca la pantalla para saltar.",
                  landing: "¡En la Luna saltaste 6 veces más alto! ¡Como un canguro!"),
        JumpWorld(id: "marte", name: "Marte", gravity: 0.38, planetID: 4,
                  ground: Color(red: 0.80, green: 0.36, blue: 0.20),
                  sky: Color(red: 0.90, green: 0.60, blue: 0.45), hasGround: true,
                  arrival: "¡Soy Marte, el planeta rojo! Toca la pantalla para saltar.",
                  landing: "¡En Marte saltaste casi 3 veces más alto! ¡Como un conejo!"),
        JumpWorld(id: "jupiter", name: "Júpiter", gravity: 2.53, planetID: 5,
                  ground: Color(red: 0.90, green: 0.78, blue: 0.62),
                  sky: Color(red: 0.80, green: 0.62, blue: 0.45), hasGround: false,
                  arrival: "¡Soy Júpiter! No tengo piso, solo nubes. Imagina que puedes pararte y toca para saltar.",
                  landing: "¡En Júpiter saltas menos de la mitad! Te sientes pesadísimo, como con una mochila de piedras."),
    ]
}

// MARK: - Modelo del juego (sin UI, testeable)

/// Misma velocidad inicial v0 en todos los mundos: h = v0²/(2·g) y t = 2·v0/g,
/// así que altura y tiempo en el aire van como 1/gravedad relativa.
struct JumpGame {
    /// En la Tierra el salto sube esta fracción del techo disponible: así la Luna (×5.9) cabe sin recortarse
    /// y las 4 alturas se ven en su proporción real.
    static let earthShare = 1.0 / 6.3
    /// Tiempo en el aire en la Tierra (cámara lenta para que se vea; la proporción entre mundos es la real).
    static let earthAirTime = 0.8

    /// Alturas posibles de la estrella-meta (fracción del techo), entre los saltos de dos mundos:
    /// 0.12 la alcanzan Tierra, Marte y Luna; 0.30 solo Marte y Luna; 0.65 solo la Luna.
    static let starLevels = [0.12, 0.30, 0.65]

    private(set) var visited: Set<String> = []
    /// Dónde cuelga la estrella esta ronda; cambia con cada "¡Otra vez!".
    private(set) var starLevel = JumpGame.starLevels.randomElement()!
    private(set) var caughtStar = false

    var isComplete: Bool { JumpWorld.all.allSatisfy { visited.contains($0.id) } }

    /// Fracción del techo que sube en cada mundo.
    static func liftFraction(for world: JumpWorld) -> Double {
        earthShare / world.gravity
    }

    static func airTime(for world: JumpWorld) -> Double {
        earthAirTime / world.gravity
    }

    /// Altura en puntos para un techo de `ceiling` puntos (nunca lo pasa).
    static func jumpHeight(for world: JumpWorld, ceiling: Double) -> Double {
        max(0, min(ceiling, liftFraction(for: world) * ceiling))
    }

    /// Cuántas veces más alto que en la Tierra, redondeado (lo que dice la voz).
    static func timesEarth(for world: JumpWorld) -> Int {
        Int((1 / world.gravity).rounded())
    }

    static func reachesStar(_ world: JumpWorld, level: Double) -> Bool {
        liftFraction(for: world) >= level
    }

    mutating func land(on world: JumpWorld) {
        visited.insert(world.id)
    }

    /// Se llama en lo más alto del salto. Devuelve true si atrapó la estrella por primera vez.
    mutating func reachPeak(in world: JumpWorld) -> Bool {
        guard !caughtStar, JumpGame.reachesStar(world, level: starLevel) else { return false }
        caughtStar = true
        return true
    }

    mutating func reset() {
        visited = []
        caughtStar = false
        starLevel = JumpGame.starLevels.filter { $0 != starLevel }.randomElement()!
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
        assert(abs(liftFraction(for: earth) - 1.0 / 6.3) < 1e-9)
        assert(liftFraction(for: moon) > liftFraction(for: mars))
        assert(liftFraction(for: mars) > liftFraction(for: earth))
        assert(liftFraction(for: earth) > liftFraction(for: jupiter))
        assert(airTime(for: moon) > airTime(for: earth) && airTime(for: jupiter) < airTime(for: earth))
        // iPad horizontal (techo ~321 pt): la Luna cabe y se ve ~6 veces la Tierra, no igual que Marte
        let ceiling = 321.0
        let earthJump = jumpHeight(for: earth, ceiling: ceiling)
        let moonJump = jumpHeight(for: moon, ceiling: ceiling)
        let marsJump = jumpHeight(for: mars, ceiling: ceiling)
        assert(moonJump < ceiling && moonJump / earthJump > 5.8)
        assert(abs(marsJump / earthJump - 1 / 0.38) < 0.01 && moonJump / marsJump > 2)

        // la estrella: cada altura la alcanzan solo los mundos esperados; Júpiter nunca
        let reach = starLevels.map { level in Set(JumpWorld.all.filter { reachesStar($0, level: level) }.map(\.id)) }
        assert(reach == [Set(["tierra", "marte", "luna"]), Set(["marte", "luna"]), Set(["luna"])])
        assert(starLevels.allSatisfy { $0 < liftFraction(for: moon) })  // la estrella se dibuja bajo el techo

        var game = JumpGame()
        assert(!game.isComplete && !game.caughtStar)
        assert(game.reachPeak(in: jupiter) == false && !game.caughtStar)
        game.land(on: jupiter)
        assert(game.reachPeak(in: moon) == true && game.caughtStar)
        assert(game.reachPeak(in: moon) == false)                     // solo cuenta la primera vez
        game.land(on: moon)
        game.land(on: earth)
        assert(!game.isComplete && game.visited.count == 3)
        game.land(on: mars)
        assert(game.isComplete)
        let oldLevel = game.starLevel
        game.reset()
        assert(game.visited.isEmpty && !game.isComplete && !game.caughtStar && game.starLevel != oldLevel)
    }
}
