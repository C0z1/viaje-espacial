import SwiftUI

@main
struct SistemaSolarApp: App {
    init() {
        #if DEBUG
        OrderGame.selfCheck()
        IdleGuide.selfCheck()
        #endif
    }

    var body: some Scene {
        WindowGroup {
            Group {
                // Solo para capturas en CI: `simctl launch ... -pantalla explorar|ordenar`.
                switch UserDefaults.standard.string(forKey: "pantalla") {
                case "explorar": NavigationStack { ExploreView() }
                case "ordenar": NavigationStack { OrderGameView() }
                default: HomeView()
                }
            }
            .preferredColorScheme(.dark)
        }
    }
}
