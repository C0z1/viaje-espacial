import SwiftUI

@MainActor
struct HomeView: View {
    @State private var greeted = false

    var body: some View {
        NavigationStack {
            ZStack {
                StarfieldBackground()
                GeometryReader { geo in
                    HomeContent(isWide: geo.size.width > geo.size.height)
                        .frame(width: geo.size.width, height: geo.size.height)
                }
            }
            .onAppear {
                guard !greeted else { return }
                greeted = true
                Speaker.shared.say("¡Hola, astronauta! ¿A dónde vamos hoy?")
            }
        }
    }
}

private struct HomeContent: View {
    let isWide: Bool

    var body: some View {
        VStack(spacing: 32) {
            HStack(spacing: 16) {
                SunView(size: 90)
                Text("Viaje Espacial")
                    .font(Theme.title(56))
                    .foregroundStyle(Theme.gold)
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
            }
            let layout = isWide
                ? AnyLayout(HStackLayout(spacing: 40))
                : AnyLayout(VStackLayout(spacing: 32))
            layout {
                NavigationLink {
                    ExploreView()
                } label: {
                    HomeButtonLabel(title: "Explorar") {
                        Image(systemName: "binoculars.fill")
                            .font(.system(size: 80))
                    }
                }
                .buttonStyle(BigButtonStyle(color: Theme.explore))
                .accessibilityIdentifier("boton-explorar")

                NavigationLink {
                    OrderGameView()
                } label: {
                    HomeButtonLabel(title: "Ordena los planetas") {
                        HStack(spacing: -8) {
                            PlanetView(planet: Planet.all[2], size: 56)
                            PlanetView(planet: Planet.all[3], size: 48)
                            PlanetView(planet: Planet.all[4], size: 72)
                        }
                    }
                }
                .buttonStyle(BigButtonStyle(color: Theme.game))
                .accessibilityIdentifier("boton-ordenar")
            }
        }
        .padding(24)
    }
}

private struct HomeButtonLabel<Icon: View>: View {
    let title: String
    @ViewBuilder let icon: () -> Icon

    var body: some View {
        VStack(spacing: 16) {
            icon()
                .frame(height: 96)
            Text(title)
                .font(Theme.title(32))
                .multilineTextAlignment(.center)
        }
        .frame(minWidth: 260, minHeight: 200)
    }
}
