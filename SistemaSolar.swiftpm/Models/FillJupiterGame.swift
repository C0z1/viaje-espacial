import CoreGraphics
import Foundation

// MARK: - Modelo del juego "¿Cuántas Tierras caben?" (sin UI, testeable)

struct FillJupiterGame {
    /// Tierritas dibujadas cuando Júpiter está lleno (en la realidad caben más de 1300).
    static let capacity = 100
    /// (radio de Júpiter / radio de la Tierra)³ = (69,911 / 6,371)³ ≈ 1,321: lo que se muestra al final.
    static let realCount = 1300
    /// Tras estas Tierras a mano aparece el botón "¡Llénalo!".
    static let manualGoal = 10

    /// Centros (unidades: radio de Júpiter = 1, y crece hacia abajo) y radio de cada Tierrita.
    /// Empaque hexagonal dentro del círculo, ordenado de abajo hacia arriba: se llena como un frasco.
    static let packing: (centers: [CGPoint], radius: CGFloat) = makePacking(count: capacity)

    private(set) var count = 0

    var isFull: Bool { count >= Self.capacity }
    var canFill: Bool { count >= Self.manualGoal && !isFull }

    /// Cae una Tierra más; false si ya está lleno.
    @discardableResult
    mutating func drop() -> Bool {
        guard !isFull else { return false }
        count += 1
        return true
    }

    mutating func reset() {
        count = 0
    }

    /// Lo que dice la voz al caer la Tierra número `n`.
    static func spokenCount(_ n: Int) -> String {
        if n == 1 { return "¡Una Tierra!" }
        if n % 10 == 0 { return "¡\(n) Tierras!" }
        return "\(n)"
    }

    /// El radio más grande (en pasos de 0.002) con el que caben `count` círculos.
    static func makePacking(count: Int) -> (centers: [CGPoint], radius: CGFloat) {
        var radius: CGFloat = 0.2
        while radius > 0.01 {
            let points = hexPoints(radius: radius)
            if points.count >= count {
                let sorted = points.sorted { a, b in
                    abs(a.y - b.y) > 0.001 ? a.y > b.y : abs(a.x) < abs(b.x)
                }
                return (Array(sorted.prefix(count)), radius)
            }
            radius -= 0.002
        }
        return ([], 0)
    }

    private static func hexPoints(radius r: CGFloat) -> [CGPoint] {
        let rowStep = r * CGFloat(3).squareRoot()
        let limit = 1 - r
        var points: [CGPoint] = []
        var row = 0
        var y = -limit
        while y <= limit + 1e-9 {
            let shift: CGFloat = row % 2 == 0 ? 0 : r
            var x = -1 + shift
            while x <= 1 {
                if (x * x + y * y).squareRoot() <= limit + 1e-9 {
                    points.append(CGPoint(x: x, y: y))
                }
                x += 2 * r
            }
            y += rowStep
            row += 1
        }
        return points
    }

    /// Autoprueba con asserts (solo DEBUG, se llama al arrancar la app).
    static func selfCheck() {
        let (centers, r) = packing
        assert(centers.count == capacity && r > 0.05)
        for (i, a) in centers.enumerated() {
            assert((a.x * a.x + a.y * a.y).squareRoot() + r <= 1 + 1e-6)  // dentro de Júpiter
            for b in centers[(i + 1)...] {
                let d = ((a.x - b.x) * (a.x - b.x) + (a.y - b.y) * (a.y - b.y)).squareRoot()
                assert(d >= 2 * r - 1e-6)  // sin encimarse
            }
        }
        assert(centers[0].y >= centers[capacity - 1].y)  // primero abajo

        assert(spokenCount(1) == "¡Una Tierra!" && spokenCount(3) == "3" && spokenCount(20) == "¡20 Tierras!")

        var game = FillJupiterGame()
        assert(!game.canFill && !game.isFull)
        for _ in 1..<manualGoal { game.drop() }
        assert(!game.canFill)
        game.drop()
        assert(game.canFill)
        while game.drop() {}
        assert(game.isFull && !game.canFill && game.count == capacity)
        assert(game.drop() == false)
        game.reset()
        assert(game.count == 0)
    }
}
