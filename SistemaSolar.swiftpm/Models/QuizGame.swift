import Foundation

/// "¿Quién soy?": un planeta da una pista sin decir su nombre y el niño elige entre 2 o 3 planetas.
/// Ronda de 5 preguntas; empieza con 2 opciones (3 si el niño es grande) y sube a 3 tras 3 aciertos seguidos.
/// Con 2 opciones: pista visual y planetas de colores distintos. Tras un error, la pista se vuelve visual.
struct QuizGame {
    static let roundLength = 5
    static let streakToLevelUp = 3

    private(set) var target: Planet = Planet.all[0]
    private(set) var options: [Planet] = []
    private(set) var clue: String = ""
    private(set) var solved = 0
    private(set) var streak = 0
    private(set) var optionCount = 2
    private var used: Set<Int> = []
    private let startOptions: Int

    /// `startOptions`: 2 para 5–8 años, 3 para 9–10 (ver `Passport.age`).
    init(startOptions: Int = 2) {
        self.startOptions = min(3, max(2, startOptions))
        reset()
    }

    var isComplete: Bool { solved >= Self.roundLength }

    /// true = acertó. Un fallo no cuenta contra nada: solo reinicia la racha para subir de nivel.
    mutating func choose(_ planet: Planet) -> Bool {
        guard !isComplete else { return false }
        guard planet.id == target.id else {
            streak = 0
            clue = target.visualClue  // pista más fácil: se resuelve mirando
            return false
        }
        solved += 1
        streak += 1
        if streak >= Self.streakToLevelUp {
            optionCount = 3
        }
        return true
    }

    /// Siguiente pregunta, sin repetir planeta dentro de la ronda.
    mutating func nextQuestion() {
        guard !isComplete else { return }
        let candidates = Planet.all.filter { !used.contains($0.id) }
        target = candidates.randomElement() ?? Planet.all[0]
        used.insert(target.id)
        let easy = optionCount == 2
        let goal = target
        let others = Planet.all
            .filter { $0.id != goal.id && (!easy || $0.colorFamily != goal.colorFamily) }
            .shuffled()
            .prefix(optionCount - 1)
        options = ([target] + others).shuffled()
        clue = easy ? goal.visualClue : ((goal.clues + [goal.visualClue]).randomElement() ?? goal.fact)
    }

    mutating func reset() {
        solved = 0
        streak = 0
        optionCount = startOptions
        used = []
        nextQuestion()
    }

    /// Autoprueba con asserts (solo DEBUG, se llama al arrancar la app).
    static func selfCheck() {
        var game = QuizGame()
        assert(game.options.count == 2 && game.options.contains(game.target))
        assert(game.clue == game.target.visualClue)
        assert(Set(game.options.map(\.colorFamily)).count == 2)  // fácil: colores distintos
        assert(!game.clue.isEmpty && !game.clue.contains(game.target.name))
        let wrong = game.options.first { $0.id != game.target.id }!
        assert(game.choose(wrong) == false && game.solved == 0 && game.streak == 0)
        assert(game.clue == game.target.visualClue)
        var seen: Set<Int> = []
        for _ in 0..<roundLength {
            seen.insert(game.target.id)
            assert(game.choose(game.target))
            game.nextQuestion()
        }
        assert(seen.count == roundLength)          // sin planetas repetidos en la ronda
        assert(game.isComplete && game.optionCount == 3)
        assert(game.choose(game.target) == false)  // terminado: ya no cuenta
        game.reset()
        assert(!game.isComplete && game.optionCount == 2 && game.solved == 0)
        let big = QuizGame(startOptions: 3)
        assert(big.optionCount == 3 && big.options.count == 3)
        for planet in Planet.all {
            assert(planet.clues.count >= 2)
            assert(planet.clues.allSatisfy { !$0.contains(planet.name) })
            assert(!planet.visualClue.contains(planet.name))
        }
    }
}
