import SwiftUI

/// Pasaporte del niño: estampas por juego, planetas visitados, edad y color del traje.
/// Todo vive en UserDefaults de este iPad (sin cuentas ni internet). Las vistas leen las mismas claves con @AppStorage.
enum Passport {
    /// Juegos que dan estampa, en el orden de Inicio. La clave también es el nombre del juego en `CelebrationView(game:)`.
    static let games: [(key: String, name: String)] = [
        ("ordenar", "Ordena"), ("quiz", "¿Quién soy?"), ("memorama", "Memorama"),
        ("saltar", "¡A saltar!"), ("jupiter", "Tierras en Júpiter"), ("grande", "¿Quién es más grande?"), ("dianoche", "Día y noche"),
    ]

    static func stampKey(_ game: String) -> String { "estampa-\(game)" }

    static func stamp(_ game: String) {
        let key = stampKey(game)
        UserDefaults.standard.set(UserDefaults.standard.integer(forKey: key) + 1, forKey: key)
    }

    static func stamps(_ game: String) -> Int {
        UserDefaults.standard.integer(forKey: stampKey(game))
    }

    // MARK: Planetas visitados en Explorar

    static let visitedKey = "planetasVisitados"

    static func visit(_ planet: Planet) {
        var ids = Set(UserDefaults.standard.array(forKey: visitedKey) as? [Int] ?? [])
        guard ids.insert(planet.id).inserted else { return }
        UserDefaults.standard.set(Array(ids).sorted(), forKey: visitedKey)
    }

    static var visited: [Int] {
        UserDefaults.standard.array(forKey: visitedKey) as? [Int] ?? []
    }

    // MARK: Edad (área de adultos) y traje (lo elige el niño)

    /// 0 = 5–6 años, 1 = 7–8, 2 = 9–10. Sin elegir: 7–8.
    static let ageKey = "edad"
    static let ageNames = ["5–6 años", "7–8 años", "9–10 años"]

    static var age: Int {
        guard UserDefaults.standard.object(forKey: ageKey) != nil else { return 1 }
        return min(2, max(0, UserDefaults.standard.integer(forKey: ageKey)))
    }

    static let suitKey = "traje"
    static let suits: [Color] = [Theme.game, Theme.explore, Theme.quiz, Theme.memory, Theme.jupiter, Theme.blush, Color.white]

    static func suit(_ index: Int) -> Color {
        suits[((index % suits.count) + suits.count) % suits.count]
    }

    /// Borrar progreso: estampas y planetas. La edad y el traje se quedan.
    static func reset() {
        for game in games {
            UserDefaults.standard.removeObject(forKey: stampKey(game.key))
        }
        UserDefaults.standard.removeObject(forKey: visitedKey)
    }
}
