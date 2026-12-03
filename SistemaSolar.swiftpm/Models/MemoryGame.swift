import Foundation

/// Memorama de planetas: parejas boca abajo; se voltean de dos en dos.
struct MemoryGame {
    struct Card: Identifiable, Equatable {
        let id: Int          // índice en la mesa
        let planet: Planet
        var isFaceUp = false
        var isMatched = false
    }

    enum FlipResult: Equatable {
        case ignored, first, match, mismatch
    }

    static let easyPairs = 3
    static let normalPairs = 4
    static let maxPairs = 6

    private(set) var cards: [Card] = []
    private(set) var firstPick: Int?
    /// Dos cartas que no hacen pareja y esperan voltearse de regreso (la vista llama `hideMismatch` tras 1 s).
    private(set) var pendingMismatch: [Int] = []

    init(pairs: Int = MemoryGame.easyPairs) {
        reset(pairs: pairs)
    }

    var pairs: Int { cards.count / 2 }
    var isComplete: Bool { !cards.isEmpty && cards.allSatisfy(\.isMatched) }

    mutating func flip(_ index: Int) -> FlipResult {
        guard cards.indices.contains(index), pendingMismatch.isEmpty,
              !cards[index].isFaceUp, !cards[index].isMatched else { return .ignored }
        cards[index].isFaceUp = true
        guard let first = firstPick else {
            firstPick = index
            return .first
        }
        firstPick = nil
        if cards[first].planet.id == cards[index].planet.id {
            cards[first].isMatched = true
            cards[index].isMatched = true
            return .match
        }
        pendingMismatch = [first, index]
        return .mismatch
    }

    mutating func hideMismatch() {
        for index in pendingMismatch {
            cards[index].isFaceUp = false
        }
        pendingMismatch = []
    }

    mutating func reset(pairs: Int) {
        let chosen = Array(Planet.all.shuffled().prefix(max(1, min(pairs, Planet.all.count))))
        cards = (chosen + chosen).shuffled().enumerated().map { Card(id: $0.offset, planet: $0.element) }
        firstPick = nil
        pendingMismatch = []
    }

    /// Autoprueba con asserts (solo DEBUG, se llama al arrancar la app).
    static func selfCheck() {
        var game = MemoryGame(pairs: easyPairs)
        assert(game.cards.count == 6 && game.pairs == 3 && !game.isComplete)
        assert(Set(game.cards.map(\.planet.id)).count == 3)
        let a = game.cards[0]
        let other = game.cards.firstIndex { $0.planet.id != a.planet.id }!
        let twin = game.cards.lastIndex { $0.planet.id == a.planet.id }!
        assert(game.flip(0) == .first)
        assert(game.flip(0) == .ignored)                 // la misma carta no cuenta dos veces
        assert(game.flip(other) == .mismatch)
        assert(game.flip(twin) == .ignored)              // espera a que se volteen de regreso
        game.hideMismatch()
        assert(!game.cards[0].isFaceUp && !game.cards[other].isFaceUp)
        for index in game.cards.indices where !game.cards[index].isMatched {
            let planetID = game.cards[index].planet.id
            guard let pair = game.cards.indices.first(where: {
                $0 != index && game.cards[$0].planet.id == planetID
            }) else { continue }
            assert(game.flip(index) == .first)
            assert(game.flip(pair) == .match)
        }
        assert(game.isComplete)
        game.reset(pairs: normalPairs)
        assert(game.cards.count == 8 && !game.isComplete)
    }
}
