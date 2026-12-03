import Foundation

/// "Día y noche": la Tierra gira frente al Sol (que no se mueve ni se apaga). Hay una casita sobre la Tierra;
/// cada misión pide que en la casita sea de día o de noche. Ronda de 4 misiones; sin errores ni tiempo.
struct DayNightGame {
    struct Mission: Equatable {
        let wantsDay: Bool
        let ask: String      // lo que pide la voz
        let done: String     // al cumplirla
    }

    static let missions: [Mission] = [
        Mission(wantsDay: false, ask: "¡Es hora de dormir! Gira la Tierra para que sea de noche en tu casa.",
                done: "¡Buenas noches! Tu casa ya no ve al Sol. ¡A dormir!"),
        Mission(wantsDay: true, ask: "¡Hora de desayunar! Gira la Tierra para que sea de día en tu casa.",
                done: "¡Buenos días! Tu casa mira al Sol. ¡A desayunar!"),
        Mission(wantsDay: false, ask: "¿Quieres ver las estrellas? Gira la Tierra hasta que sea de noche.",
                done: "¡Mira cuántas estrellas! De noche tu casa mira al espacio."),
        Mission(wantsDay: true, ask: "¡Vamos a jugar al parque! Gira la Tierra para que sea de día.",
                done: "¡Sol para jugar! El Sol nunca se apaga: la Tierra es la que gira."),
    ]

    /// Ángulo de la casita en grados: 0 = mira al Sol (mediodía), 180 = del lado oscuro (medianoche).
    private(set) var angle: Double = 0
    private(set) var solved = 0

    var isComplete: Bool { solved >= Self.missions.count }
    var mission: Mission { Self.missions[min(solved, Self.missions.count - 1)] }

    /// Día claro si la casita mira al Sol (±60°); noche si mira al lado contrario. En medio: amanecer o atardecer.
    static func isDay(_ angle: Double) -> Bool { cos(angle * .pi / 180) > 0.5 }
    static func isNight(_ angle: Double) -> Bool { cos(angle * .pi / 180) < -0.5 }

    var isDay: Bool { Self.isDay(angle) }
    var isNight: Bool { Self.isNight(angle) }

    /// Gira la Tierra (con el dedo o con el botón). true = con este giro se cumplió la misión.
    mutating func rotate(by degrees: Double) -> Bool {
        guard !isComplete else { return false }
        angle += degrees
        let met = mission.wantsDay ? isDay : isNight
        if met { solved += 1 }
        return met
    }

    mutating func reset() {
        angle = 0
        solved = 0
    }

    /// Autoprueba con asserts (solo DEBUG, se llama al arrancar la app).
    static func selfCheck() {
        assert(isDay(0) && isDay(-40) && isDay(400) && !isNight(0))
        assert(isNight(180) && isNight(-170) && !isDay(180))
        assert(!isDay(90) && !isNight(90))  // atardecer: ni día ni noche
        var game = DayNightGame()
        assert(game.isDay && !game.mission.wantsDay)
        assert(game.rotate(by: 90) == false && game.solved == 0)   // atardecer no basta
        assert(game.rotate(by: 90) && game.solved == 1)            // medianoche
        assert(game.mission.wantsDay)
        assert(game.rotate(by: 90) == false)
        assert(game.rotate(by: 90) && game.solved == 2)            // vuelta completa: mediodía
        assert(game.rotate(by: 180) && game.rotate(by: 180))
        assert(game.isComplete && game.rotate(by: 180) == false)
        game.reset()
        assert(game.solved == 0 && game.angle == 0 && !game.isComplete)
    }
}
