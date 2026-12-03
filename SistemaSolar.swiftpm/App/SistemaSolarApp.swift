import SwiftUI

@main
struct SistemaSolarApp: App {
    init() {
        #if DEBUG
        OrderGame.selfCheck()
        #endif
    }

    var body: some Scene {
        WindowGroup {
            HomeView()
                .preferredColorScheme(.dark)
        }
    }
}
