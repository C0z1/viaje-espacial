import SwiftUI

@MainActor
struct HomeView: View {
    @State private var greeted = false
    @State private var showAdults = false

    var body: some View {
        NavigationStack {
            ZStack {
                StarfieldBackground()
                GeometryReader { geo in
                    HomeContent(area: geo.size)
                }
                FloatingAstronaut()
                AdultsGear { showAdults = true }
            }
            .sheet(isPresented: $showAdults) { AdultGate() }
            .onAppear {
                guard !greeted else { return }
                greeted = true
                Speaker.shared.say("¡Hola, astronauta! ¿A dónde vamos hoy?")
                if UserDefaults.standard.object(forKey: Passport.suitKey) == nil {
                    Speaker.shared.queue("Toca a tu astronauta para cambiarle el traje.")
                }
            }
        }
    }
}

/// Los 8 destinos de Inicio. Sin voz en el botón: cada pantalla dice su nombre al entrar.
private enum HomeGame: Int, CaseIterable, Identifiable {
    case explore, order, quiz, memory, jump, jupiter, bigger, dayNight

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .explore: return "Explorar"
        case .order: return "Ordena"
        case .quiz: return "¿Quién soy?"
        case .memory: return "Memorama"
        case .jump: return "¡A saltar!"
        case .jupiter: return "Tierras en Júpiter"
        case .bigger: return "¿Quién es más grande?"
        case .dayNight: return "Día y noche"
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
        case .bigger: return "boton-grande"
        case .dayNight: return "boton-dianoche"
        }
    }

    /// Clave de estampa en `Passport` (Explorar no da estampa: no tiene final).
    var stampKey: String? {
        switch self {
        case .explore: return nil
        case .order: return "ordenar"
        case .quiz: return "quiz"
        case .memory: return "memorama"
        case .jump: return "saltar"
        case .jupiter: return "jupiter"
        case .bigger: return "grande"
        case .dayNight: return "dianoche"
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
        case .bigger: return Theme.mint
        case .dayNight: return Theme.blush
        }
    }
}

private struct HomeContent: View {
    let area: CGSize

    private let spacing: CGFloat = 24
    private let headerHeight: CGFloat = 110

    var body: some View {
        let columns = area.width > area.height ? 3 : 2
        let rows = (HomeGame.allCases.count + columns - 1) / columns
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
    @AppStorage private var stamps: Int

    init(game: HomeGame, tile: CGFloat) {
        self.game = game
        self.tile = tile
        _stamps = AppStorage(wrappedValue: 0, Passport.stampKey(game.stampKey ?? "ninguno"))
    }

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
        .overlay(alignment: .topTrailing) {
            if stamps > 0 { StampBadge(count: stamps).offset(x: 10, y: -10) }
        }
        .accessibilityIdentifier(game.identifier)
    }
}

/// Estampa ganada: estrella dorada con cuántas veces terminó el juego.
private struct StampBadge: View {
    let count: Int

    var body: some View {
        ZStack {
            Image(systemName: "star.fill")
                .font(.system(size: 54))
                .foregroundStyle(Theme.gold)
                .shadow(color: Color.black.opacity(0.35), radius: 3, x: 0, y: 2)
            Text("\(min(count, 99))")
                .font(Theme.title(18))
                .foregroundStyle(Theme.night)
                .offset(y: 2)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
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
        case .bigger: BiggerView()
        case .dayNight: DayNightView()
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
            case .bigger: BiggerIcon(s: size)
            case .dayNight: DayNightIcon(s: size)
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

private struct BiggerIcon: View {
    let s: CGFloat

    var body: some View {
        HStack(alignment: .bottom, spacing: s * 0.04) {
            PlanetView(planet: Planet.all[3], size: s * 0.22)
            PlanetView(planet: Planet.all[4], size: s * 0.72)
        }
        .overlay(alignment: .topTrailing) {
            Image(systemName: "crown.fill")
                .font(.system(size: s * 0.24, weight: .bold))
                .foregroundStyle(Theme.gold)
                .shadow(color: Color.black.opacity(0.4), radius: 3)
                .offset(x: -s * 0.18, y: -s * 0.12)
        }
    }
}

private struct DayNightIcon: View {
    let s: CGFloat

    var body: some View {
        ZStack {
            PlanetView(planet: Planet.all[2], size: s * 0.7)
            // mitad de noche
            Circle()
                .fill(LinearGradient(colors: [Color.clear, Color.black.opacity(0.7)],
                                     startPoint: UnitPoint(x: 0.45, y: 0.5), endPoint: UnitPoint(x: 0.75, y: 0.5)))
                .frame(width: s * 0.7, height: s * 0.7)
            Image(systemName: "sun.max.fill")
                .font(.system(size: s * 0.3, weight: .bold))
                .foregroundStyle(Theme.gold)
                .offset(x: -s * 0.36, y: -s * 0.3)
            Image(systemName: "moon.stars.fill")
                .font(.system(size: s * 0.26, weight: .bold))
                .foregroundStyle(Color.white)
                .offset(x: s * 0.36, y: s * 0.3)
        }
    }
}

// MARK: - Astronauta del niño (tocarlo cambia el color del traje)

private struct FloatingAstronaut: View {
    @State private var up = false
    @State private var changes = 0
    @AppStorage(Passport.suitKey) private var suit = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let phrases = ["¡Traje nuevo!", "¡Qué bonito color!", "¡Me encanta!", "¡Listo para despegar!"]

    var body: some View {
        // arriba a la derecha: junto al título hay espacio libre y no tapa los botones
        AstronautView(size: 100, suit: Passport.suit(suit))
            .rotationEffect(.degrees(reduceMotion ? 8 : (up ? 4 : 12)))
            .offset(y: reduceMotion ? 0 : (up ? -8 : 8))
            .animation(reduceMotion ? nil : .easeInOut(duration: 3).repeatForever(autoreverses: true), value: up)
            .contentShape(Rectangle())
            .onTapGesture {
                suit = (suit + 1) % Passport.suits.count
                changes += 1
                Sounds.play(.pop)
                Speaker.shared.say(Self.phrases.randomElement() ?? "¡Traje nuevo!")
            }
            .sensoryFeedback(.impact, trigger: changes)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Tu astronauta")
            .accessibilityHint("Toca para cambiar el color del traje")
            .accessibilityAddTraits(.isButton)
            .accessibilityIdentifier("astronauta")
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
            .padding(16)
            .onAppear {
                guard !reduceMotion else { return }
                up = true
            }
    }
}

// MARK: - Engrane para adultos (mantener 2 s; un niño no lo abre por accidente)

private struct AdultsGear: View {
    let action: () -> Void

    var body: some View {
        Image(systemName: "gearshape.fill")
            .font(.system(size: 26))
            .foregroundStyle(Color.white.opacity(0.35))
            .frame(width: 56, height: 56)
            .contentShape(Rectangle())
            .onLongPressGesture(minimumDuration: 2, perform: action)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Adultos")
            .accessibilityHint("Mantén presionado dos segundos")
            .accessibilityAddTraits(.isButton)
            .accessibilityIdentifier("boton-adultos")
            .accessibilityAction { action() }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
            .padding(12)
    }
}
