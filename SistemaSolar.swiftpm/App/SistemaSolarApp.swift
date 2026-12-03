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
        #endif
    }

    var body: some Scene {
        WindowGroup {
            Group {
                // Solo para capturas en CI: `simctl launch ... -pantalla explorar|ordenar|quiz|memorama|saltar|jupiter`.
                switch UserDefaults.standard.string(forKey: "pantalla") {
                case "explorar": NavigationStack { ExploreView() }
                case "ordenar": NavigationStack { OrderGameView() }
                case "quiz": NavigationStack { QuizView() }
                case "memorama": NavigationStack { MemoryView() }
                case "saltar": NavigationStack { JumpView() }
                case "jupiter": NavigationStack { FillJupiterView() }
                default: HomeView()
                }
            }
            .preferredColorScheme(.dark)
        }
    }
}
