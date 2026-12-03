import Foundation

/// Cuándo repetir la instrucción si el niño no toca nada: a los 8 s, máximo 2 veces seguidas.
struct IdleGuide {
    static let delay: TimeInterval = 8
    static let maxReminders = 2

    private(set) var lastTouch = Date()
    private(set) var reminders = 0

    mutating func touched(at date: Date = Date()) {
        lastTouch = date
        reminders = 0
    }

    /// true = toca recordar ahora (y cuenta el recordatorio).
    mutating func shouldRemind(at date: Date) -> Bool {
        guard reminders < Self.maxReminders,
              date.timeIntervalSince(lastTouch) >= Self.delay else { return false }
        reminders += 1
        lastTouch = date
        return true
    }

    /// Autoprueba con asserts (solo DEBUG, se llama al arrancar la app).
    static func selfCheck() {
        let start = Date()
        var guide = IdleGuide()
        guide.touched(at: start)
        assert(!guide.shouldRemind(at: start.addingTimeInterval(7)))
        assert(guide.shouldRemind(at: start.addingTimeInterval(8)))
        assert(!guide.shouldRemind(at: start.addingTimeInterval(12)))
        assert(guide.shouldRemind(at: start.addingTimeInterval(16)))
        assert(!guide.shouldRemind(at: start.addingTimeInterval(60)))  // máximo 2 seguidos
        guide.touched(at: start.addingTimeInterval(61))
        assert(guide.shouldRemind(at: start.addingTimeInterval(69)))
    }
}
