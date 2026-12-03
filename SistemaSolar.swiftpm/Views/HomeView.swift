import SwiftUI

@MainActor
struct HomeView: View {
    @State private var greeted = false

    var body: some View {
        NavigationStack {
            ZStack {
                StarfieldBackground()
                GeometryReader { geo in
                    HomeContent(area: geo.size)
                }
                FloatingAstronaut()
            }
            .onAppear {
                guard !greeted else { return }
                greeted = true
                Speaker.shared.say("¡Hola, astronauta! ¿A dónde vamos hoy?")
            }
        }
    }
}

/// Los 6 destinos de Inicio. Sin voz en el botón: cada pantalla dice su nombre al entrar.
private enum HomeGame: Int, CaseIterable, Identifiable {
    case explore, order, quiz, memory, jump, jupiter

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .explore: return "Explorar"
        case .order: return "Ordena"
        case .quiz: return "¿Quién soy?"
        case .memory: return "Memorama"
        case .jump: return "¡A saltar!"
        case .jupiter: return "Tierras en Júpiter"
        }
    }

    var identifier: String {
        switch self {
        case .explore: return "boton-explorar"
        case .order: return "boton-ordenar"
        case .quiz: return "boton-quiz"
        case .memory: return "boton-memorama"
        case .jump: return "boton-saltar"
        case .jupiter: return "boton-jupiter"
        }
    }

    var color: Color {
        switch self {
        case .explore: return Theme.explore
        case .order: return Theme.game
        case .quiz: return Theme.quiz
        case .memory: return Theme.memory
        case .jump: return Theme.jump
        case .jupiter: return Theme.jupiter
        }
    }
}

private struct HomeContent: View {
    let area: CGSize

    private let spacing: CGFloat = 24
    private let headerHeight: CGFloat = 110

    var body: some View {
        let columns = area.width > area.height ? 3 : 2
        let rows = HomeGame.allCases.count / columns
        let byWidth = (area.width - 48 - spacing * CGFloat(columns - 1)) / CGFloat(columns)
        let byHeight = (area.height - headerHeight - 80 - spacing * CGFloat(rows - 1)) / CGFloat(rows)
        // en iPad cabe sin scroll; en iPhone el mínimo de 130 obliga a desplazar
        let tile = max(130, min(byWidth, byHeight, 280))
        ScrollView {
            VStack(spacing: 32) {
                HomeHeader()
                LazyVGrid(columns: Array(repeating: GridItem(.fixed(tile), spacing: spacing), count: columns),
                          spacing: spacing) {
                    ForEach(HomeGame.allCases, id: \.id) { game in
                        GameLink(game: game, tile: tile)
                    }
                }
            }
            .padding(24)
            .frame(maxWidth: .infinity, minHeight: area.height)
        }
        .scrollBounceBehavior(.basedOnSize)
    }
}

private struct HomeHeader: View {
    var body: some View {
        HStack(spacing: 16) {
            SunView(size: 90)
            Text("Viaje Espacial")
                .font(Theme.title(56))
                .foregroundStyle(Theme.gold)
                .minimumScaleFactor(0.5)
                .lineLimit(1)
        }
    }
}

private struct GameLink: View {
    let game: HomeGame
    let tile: CGFloat

    var body: some View {
        NavigationLink {
            GameDestination(game: game)
        } label: {
            // BigButtonStyle agrega 32 pt de margen a los lados y 18 pt arriba y abajo
            VStack(spacing: tile * 0.04) {
                GameIcon(game: game, size: tile * 0.5)
                Text(game.title)
                    .font(Theme.title(tile * 0.1))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.6)
            }
            .frame(width: tile - 64, height: tile - 36)
        }
        .buttonStyle(BigButtonStyle(color: game.color))
        .accessibilityIdentifier(game.identifier)
    }
}

private struct GameDestination: View {
    let game: HomeGame

    var body: some View {
        switch game {
        case .explore: ExploreView()
        case .order: OrderGameView()
        case .quiz: QuizView()
        case .memory: MemoryView()
        case .jump: JumpView()
        case .jupiter: FillJupiterView()
        }
    }
}

// MARK: - Íconos (se entienden sin leer)

private struct GameIcon: View {
    let game: HomeGame
    let size: CGFloat

    var body: some View {
        Group {
            switch game {
            case .explore: ExploreIcon(s: size)
            case .order: OrderIcon(s: size)
            case .quiz: QuizIcon(s: size)
            case .memory: MemoryIcon(s: size)
            case .jump: JumpIcon(s: size)
            case .jupiter: JupiterIcon(s: size)
            }
        }
        .frame(width: size, height: size)
        .allowsHitTesting(false)
    }
}

private struct ExploreIcon: View {
    let s: CGFloat

    var body: some View {
        ZStack {
            PlanetView(planet: Planet.all[5], size: s * 0.85)
                .offset(x: s * 0.1, y: -s * 0.08)
            Image(systemName: "binoculars.fill")
                .font(.system(size: s * 0.36, weight: .bold))
                .foregroundStyle(Color.white)
                .shadow(color: Color.black.opacity(0.4), radius: 3)
                .offset(x: -s * 0.24, y: s * 0.28)
        }
    }
}

private struct OrderIcon: View {
    let s: CGFloat

    var body: some View {
        HStack(spacing: -s * 0.06) {
            PlanetView(planet: Planet.all[2], size: s * 0.36)
            PlanetView(planet: Planet.all[3], size: s * 0.3)
            PlanetView(planet: Planet.all[4], size: s * 0.46)
        }
    }
}

private struct QuizIcon: View {
    let s: CGFloat

    var body: some View {
        ZStack {
            PlanetView(planet: Planet.all[6], size: s * 0.78)
                .offset(x: -s * 0.08, y: s * 0.1)
            Image(systemName: "questionmark.circle.fill")
                .font(.system(size: s * 0.4, weight: .bold))
                .foregroundStyle(Color.white)
                .shadow(color: Color.black.opacity(0.4), radius: 3)
                .offset(x: s * 0.3, y: -s * 0.3)
        }
    }
}

private struct MemoryIcon: View {
    let s: CGFloat

    var body: some View {
        ZStack {
            MemoryCardIcon(planet: Planet.all[2], s: s)
                .rotationEffect(.degrees(-10))
                .offset(x: -s * 0.2)
            MemoryCardIcon(planet: Planet.all[5], s: s)
                .rotationEffect(.degrees(10))
                .offset(x: s * 0.2)
        }
    }
}

private struct MemoryCardIcon: View {
    let planet: Planet
    let s: CGFloat

    var body: some View {
        RoundedRectangle(cornerRadius: s * 0.08, style: .continuous)
            .fill(Color.white)
            .frame(width: s * 0.5, height: s * 0.68)
            .overlay(PlanetView(planet: planet, size: s * 0.38))
            .shadow(color: Color.black.opacity(0.3), radius: 3, x: 0, y: 2)
    }
}

private struct JumpIcon: View {
    let s: CGFloat

    var body: some View {
        ZStack {
            PlanetView(planet: Planet.all[3], size: s * 0.5)
                .offset(y: s * 0.28)
            // rayitas de salto
            Capsule().fill(Color.white.opacity(0.7))
                .frame(width: s * 0.04, height: s * 0.14)
                .offset(x: -s * 0.3, y: s * 0.02)
            Capsule().fill(Color.white.opacity(0.7))
                .frame(width: s * 0.04, height: s * 0.14)
                .offset(x: s * 0.3, y: s * 0.02)
            AstronautView(size: s * 0.62, suit: Theme.explore)
                .offset(y: -s * 0.18)
        }
    }
}

private struct JupiterIcon: View {
    let s: CGFloat

    var body: some View {
        ZStack {
            PlanetView(planet: Planet.all[4], size: s * 0.95)
            PlanetView(planet: Planet.all[2], size: s * 0.17).offset(x: -s * 0.22, y: s * 0.26)
            PlanetView(planet: Planet.all[2], size: s * 0.17).offset(x: s * 0.02, y: s * 0.33)
            PlanetView(planet: Planet.all[2], size: s * 0.17).offset(x: s * 0.26, y: s * 0.22)
        }
    }
}

// MARK: - Astronauta que flota en la esquina

private struct FloatingAstronaut: View {
    @State private var up = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        // arriba a la derecha: junto al título hay espacio libre y no tapa los botones
        AstronautView(size: 100, suit: Theme.game)
            .rotationEffect(.degrees(reduceMotion ? 8 : (up ? 4 : 12)))
            .offset(y: reduceMotion ? 0 : (up ? -8 : 8))
            .animation(reduceMotion ? nil : .easeInOut(duration: 3).repeatForever(autoreverses: true), value: up)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
            .padding(16)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
            .onAppear {
                guard !reduceMotion else { return }
                up = true
            }
    }
}
