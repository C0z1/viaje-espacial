import SwiftUI

@main
struct SistemaSolarApp: App {
    init() {
        #if DEBUG
        OrderGame.selfCheck()
        IdleGuide.selfCheck()
        QuizGame.selfCheck()
        MemoryGame.selfCheck()
        JumpGame.selfCheck()
        FillJupiterGame.selfCheck()
        BiggerGame.selfCheck()
        DayNightGame.selfCheck()
        #endif
    }

    var body: some Scene {
        WindowGroup {
            Group {
                // Solo para capturas en CI: `simctl launch ... -pantalla explorar|ordenar|quiz|memorama|saltar|jupiter|grande|dianoche|adultos`.
                switch UserDefaults.standard.string(forKey: "pantalla") {
                case "explorar": NavigationStack { ExploreView() }
                case "ordenar": NavigationStack { OrderGameView() }
                case "quiz": NavigationStack { QuizView() }
                case "memorama": NavigationStack { MemoryView() }
                case "saltar": NavigationStack { JumpView() }
                case "jupiter": NavigationStack { FillJupiterView() }
                case "grande": NavigationStack { BiggerView() }
                case "dianoche": NavigationStack { DayNightView() }
                case "adultos": NavigationStack { AdultArea() }
                default: HomeView()
                }
            }
            .preferredColorScheme(.dark)
        }
    }
}

/// Solo en pruebas de UI (`-uitest 1`): las respuestas se exponen en accesibilidad.
/// Fuera de pruebas no, porque VoiceOver se las diría al niño.
enum UITest {
    static let isOn = UserDefaults.standard.bool(forKey: "uitest")
}
