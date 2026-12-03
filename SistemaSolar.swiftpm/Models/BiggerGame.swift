import Foundation

/// "¿Quién es más grande?": dos planetas dibujados del mismo tamaño; el niño toca el que es más grande de verdad
/// y luego ambos crecen o se encogen a su tamaño real. Ronda de 5 parejas sin repetir.
/// La edad elige qué tan parecidos son: 5–6 solo diferencias enormes, 9–10 incluye Venus contra la Tierra.
struct BiggerGame {
    static let roundLength = 5

    /// Diámetro real comparado con el de la Tierra (NASA, redondeado). `Planet.relativeSize` no es a escala.
    static let realSize: [Int: Double] = [1: 0.38, 2: 0.95, 3: 1.0, 4: 0.53, 5: 11.2, 6: 9.45, 7: 4.0, 8: 3.88]

    /// Cuántas veces más ancho debe ser el grande, por edad (0 = 5–6, 1 = 7–8, 2 = 9–10).
    static let minRatio: [Double] = [3, 1.5, 1.01]

    private(set) var pair: [Planet] = []
    private(set) var solved = 0
    private var used: Set<[Int]> = []
    private let ratio: Double

    init(age: Int) {
        ratio = Self.minRatio[min(2, max(0, age))]
        reset()
    }

    var isComplete: Bool { solved >= Self.roundLength }

    var bigger: Planet {
        pair.max { Self.size($0) < Self.size($1) } ?? Planet.all[0]
    }

    var smaller: Planet {
        pair.min { Self.size($0) < Self.size($1) } ?? Planet.all[0]
    }

    /// Cuántas veces más ancho es el grande que el chico.
    var timesWider: Double { Self.size(bigger) / Self.size(smaller) }

    static func size(_ planet: Planet) -> Double { realSize[planet.id] ?? 1 }

    /// true = acertó. Un fallo no cuenta contra nada.
    mutating func choose(_ planet: Planet) -> Bool {
        guard !isComplete, planet.id == bigger.id else { return false }
        solved += 1
        return true
    }

    /// Siguiente pareja: distinta de las anteriores de la ronda y con la diferencia que pide la edad.
    mutating func nextPair() {
        guard !isComplete else { return }
        var candidates: [[Int]] = []
        for a in Planet.all {
            for b in Planet.all where a.id < b.id {
                let wide = max(Self.size(a), Self.size(b)) / min(Self.size(a), Self.size(b))
                if wide >= ratio && !used.contains([a.id, b.id]) {
                    candidates.append([a.id, b.id])
                }
            }
        }
        let ids = candidates.randomElement() ?? [1, 5]
        used.insert(ids)
        pair = ids.map { Planet.all[$0 - 1] }.shuffled()
    }

    mutating func reset() {
        solved = 0
        used = []
        nextPair()
    }

    /// Autoprueba con asserts (solo DEBUG, se llama al arrancar la app).
    static func selfCheck() {
        for age in 0...2 {
            var game = BiggerGame(age: age)
            var seen: Set<Set<Int>> = []
            for _ in 0..<roundLength {
                assert(game.pair.count == 2 && game.pair[0].id != game.pair[1].id)
                assert(game.timesWider >= minRatio[age])
                seen.insert(Set(game.pair.map(\.id)))
                assert(game.choose(game.smaller) == false && game.solved < roundLength)
                assert(game.choose(game.bigger))
                game.nextPair()
            }
            assert(seen.count == roundLength)          // sin parejas repetidas
            assert(game.isComplete && !game.choose(game.bigger))
            game.reset()
            assert(!game.isComplete && game.solved == 0)
        }
        // datos reales: Júpiter > Saturno > Urano > Neptuno > Tierra > Venus > Marte > Mercurio
        let order = [5, 6, 7, 8, 3, 2, 4, 1].map { realSize[$0]! }
        assert(order == order.sorted(by: >))
    }
}
