import Combine
import SwiftUI

// MARK: - Modelo del juego (sin UI, testeable)

struct OrderGame {
    /// hueco (1...8) -> planeta colocado
    private(set) var placed: [Int: Planet] = [:]
    /// planetas que faltan, revueltos
    private(set) var tray: [Planet] = []
    /// planet.id -> fallos
    private(set) var mistakes: [Int: Int] = [:]

    init() {
        reset()
    }

    var isComplete: Bool { placed.count == Planet.all.count }

    /// Tras 2 fallos con un planeta que sigue en la bandeja, su hueco correcto da pista.
    func needsHint(_ planet: Planet) -> Bool {
        isInTray(planet) && mistakes[planet.id, default: 0] >= 2
    }

    func isInTray(_ planet: Planet) -> Bool {
        tray.contains(where: { $0.id == planet.id })
    }

    mutating func place(_ planet: Planet, in slot: Int) -> Bool {
        guard isInTray(planet), placed[slot] == nil else { return false }
        guard planet.id == slot else {
            mistakes[planet.id, default: 0] += 1
            return false
        }
        placed[slot] = planet
        tray.removeAll { $0.id == planet.id }
        return true
    }

    mutating func reset() {
        placed = [:]
        mistakes = [:]
        tray = Planet.all.shuffled()
        if tray.map(\.id) == Planet.all.map(\.id) {
            tray.reverse()  // que nunca salga ya ordenado
        }
    }

    /// Autoprueba con asserts (solo DEBUG, se llama al arrancar la app).
    static func selfCheck() {
        var game = OrderGame()
        assert(game.tray.count == 8 && game.placed.isEmpty && !game.isComplete)
        assert(game.tray.map(\.id) != Planet.all.map(\.id))
        let mercury = Planet.all[0]
        assert(game.place(mercury, in: 2) == false)
        assert(game.place(mercury, in: 3) == false)
        assert(game.needsHint(mercury))
        assert(game.place(mercury, in: 1))
        assert(!game.needsHint(mercury) && game.place(mercury, in: 1) == false)
        for planet in Planet.all.dropFirst() {
            assert(game.place(planet, in: planet.id))
        }
        assert(game.isComplete && game.tray.isEmpty)
        game.reset()
        assert(game.tray.count == 8 && game.mistakes.isEmpty && !game.isComplete)
    }
}

// MARK: - Vista

@MainActor
struct OrderGameView: View {
    @State private var game = OrderGame()
    @State private var selected: Planet?
    @State private var pendingSlot: Int?
    @State private var shakes: [Int: Int] = [:]
    @State private var popCount = 0
    @State private var successCount = 0
    @State private var missCount = 0
    @State private var idle = IdleGuide()
    @State private var handID = 0
    @State private var showHand = false
    @Namespace private var flight
    @Environment(\.dismiss) private var dismiss

    private let ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private let cheers = ["¡Muy bien!", "¡Órale!", "¡Eso!", "¡Excelente!"]
    private let tryAgain = [
        "Mmm, intenta otro lugar",
        "¡Casi! Prueba otro huequito",
        "¡Uy! Ese va en otro lugar, intenta otra vez",
    ]

    var body: some View {
        ZStack {
            StarfieldBackground()
            GeometryReader { geo in
                board(size: geo.size)
            }
            if game.isComplete {
                finishOverlay
                    .transition(.opacity)
            }
        }
        .overlayPreferenceValue(TargetsKey.self) { anchors in
            GeometryReader { proxy in
                ghostHand(anchors, in: proxy)
            }
            .allowsHitTesting(false)
        }
        .overlay(alignment: .topLeading) {
            HomeButton { dismiss() }
                .padding(16)
        }
        .navigationTitle("Ordena los planetas")
        .toolbar(.hidden, for: .navigationBar)
        .sensoryFeedback(.impact, trigger: popCount)
        .sensoryFeedback(.success, trigger: successCount)
        .sensoryFeedback(.warning, trigger: missCount)
        .onReceive(ticker) { now in tick(now) }
        .onAppear {
            idle.touched()
            Speaker.shared.say("¡A ordenar los planetas! Toca un planeta y luego su lugar, empezando por el Sol.")
        }
        .onDisappear { Speaker.shared.stop() }
    }

    // MARK: Tablero

    private func board(size: CGSize) -> some View {
        let isWide = size.width > size.height
        let columns = isWide ? 8 : 4
        let slot = min(130, (size.width - 48) / (isWide ? 9.6 : 4.8))
        let layout = isWide
            ? AnyLayout(HStackLayout(spacing: 16))
            : AnyLayout(VStackLayout(spacing: 12))
        return VStack(spacing: 24) {
            layout {
                SunView(size: slot * 1.1)
                slotsGrid(columns: columns, slot: slot)
            }
            Spacer(minLength: 8)
            trayGrid(columns: columns, slot: slot)
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 28)
                        .fill(Color.white.opacity(0.08))
                )
        }
        .padding(20)
        .frame(width: size.width, height: size.height)
    }

    private func slotsGrid(columns: Int, slot: CGFloat) -> some View {
        VStack(spacing: 12) {
            ForEach(chunks(Array(1...8), columns), id: \.self) { row in
                HStack(spacing: 10) {
                    ForEach(row, id: \.self) { number in
                        slotView(number, slot: slot)
                    }
                }
            }
        }
    }

    private func slotView(_ number: Int, slot: CGFloat) -> some View {
        SlotView(
            number: number,
            planet: game.placed[number],
            size: slot,
            isPending: pendingSlot == number,
            showsHint: selected.map { $0.id == number && game.needsHint($0) } ?? false,
            flight: flight
        )
        .modifier(Shake(animatableData: CGFloat(shakes[number, default: 0])))
        .onTapGesture { tapSlot(number) }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(game.placed[number]?.name ?? "Hueco \(number)")
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier("hueco-\(number)")
        .anchorPreference(key: TargetsKey.self, value: .bounds) { ["hueco-\(number)": $0] }
    }

    private func trayGrid(columns: Int, slot: CGFloat) -> some View {
        VStack(spacing: 12) {
            ForEach(Array(chunks(game.tray, columns).enumerated()), id: \.offset) { _, row in
                HStack(spacing: 10) {
                    ForEach(row) { planet in
                        trayPlanet(planet, slot: slot)
                    }
                }
            }
        }
        .frame(minHeight: slot)
    }

    private func trayPlanet(_ planet: Planet, slot: CGFloat) -> some View {
        let isSelected = selected?.id == planet.id
        return PlanetView(planet: planet, size: slot * 0.8)
            .matchedGeometryEffect(id: planet.id, in: flight)
            .frame(width: slot, height: slot)
            .contentShape(Circle())
            .scaleEffect(isSelected ? 1.25 : 1)
            .shadow(color: isSelected ? Theme.gold : .clear, radius: isSelected ? 18 : 0)
            .animation(.spring(response: 0.35, dampingFraction: 0.6), value: isSelected)
            .onTapGesture { tapPlanet(planet) }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(planet.name)
            .accessibilityAddTraits(.isButton)
            .accessibilityIdentifier("bandeja-\(planet.id)")
            .anchorPreference(key: TargetsKey.self, value: .bounds) { ["bandeja-\(planet.id)": $0] }
    }

    private var finishOverlay: some View {
        ZStack {
            CelebrationView()
            VStack {
                Spacer()
                Button {
                    playAgain()
                } label: {
                    Label("¡Otra vez!", systemImage: "arrow.counterclockwise")
                        .font(Theme.title(40))
                        .padding(.horizontal, 24)
                        .frame(minHeight: 88)
                }
                .buttonStyle(BigButtonStyle(color: Theme.game))
                .accessibilityIdentifier("boton-otra-vez")
                .padding(.bottom, 40)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("juego-terminado")
    }

    /// Mano fantasma: del planeta elegido (o el siguiente desde el Sol) a su hueco.
    @ViewBuilder
    private func ghostHand(_ anchors: [String: Anchor<CGRect>], in proxy: GeometryProxy) -> some View {
        if showHand, !game.isComplete,
           let planet = selected ?? game.tray.min(by: { $0.id < $1.id }),
           let from = anchors["bandeja-\(planet.id)"],
           let to = anchors["hueco-\(planet.id)"] {
            GhostHand(from: midpoint(proxy[from]), to: midpoint(proxy[to]))
                .id(handID)
        }
    }

    private func midpoint(_ rect: CGRect) -> CGPoint {
        CGPoint(x: rect.midX, y: rect.midY)
    }

    // MARK: Acciones

    private func noteTouch() {
        idle.touched()
        showHand = false
    }

    private func tick(_ now: Date) {
        guard !game.isComplete, idle.shouldRemind(at: now) else { return }
        handID += 1  // id nuevo = la mano vuelve a empezar su demostración
        showHand = true
        Speaker.shared.say("Toca un planeta y luego su lugar. ¡Mira, así!")
    }

    private func tapPlanet(_ planet: Planet) {
        noteTouch()
        if let slot = pendingSlot {
            pendingSlot = nil
            tryPlace(planet, in: slot)
            return
        }
        selected = planet
        Sounds.play(.pop)
        popCount += 1
        Speaker.shared.say(planet.name, as: planet)
    }

    private func tapSlot(_ number: Int) {
        noteTouch()
        guard game.placed[number] == nil else { return }
        if let planet = selected {
            tryPlace(planet, in: number)
        } else {
            pendingSlot = (pendingSlot == number) ? nil : number
            if pendingSlot != nil {
                Sounds.play(.pop)
                popCount += 1
                Speaker.shared.say("¿Qué planeta va aquí?")
            }
        }
    }

    private func tryPlace(_ planet: Planet, in slot: Int) {
        let ok = withAnimation(.spring(response: 0.5, dampingFraction: 0.65)) {
            game.place(planet, in: slot)
        }
        if ok {
            selected = nil
            successCount += 1
            if game.isComplete {
                Sounds.play(.fanfare)
                Speaker.shared.say("¡Lo lograste! Ordenaste todo el sistema solar")
            } else {
                Sounds.play(.success)
                let cheer = cheers.randomElement() ?? "¡Muy bien!"
                Speaker.shared.say("\(cheer) \(planet.name) es el planeta \(slot)")
            }
        } else {
            selected = planet
            Sounds.play(.boing)
            missCount += 1
            withAnimation(.linear(duration: 0.4)) {
                shakes[slot, default: 0] += 1
            }
            Speaker.shared.say(tryAgain.randomElement() ?? "Mmm, intenta otro lugar")
        }
    }

    private func playAgain() {
        noteTouch()
        shakes = [:]  // fuera de withAnimation: si no, los huecos vibran al reiniciar
        withAnimation(.easeInOut) {
            game.reset()
            selected = nil
            pendingSlot = nil
        }
        Speaker.shared.say("¡Vamos otra vez!")
    }
}

private func chunks<T>(_ items: [T], _ size: Int) -> [[T]] {
    stride(from: 0, to: items.count, by: size).map {
        Array(items[$0..<min($0 + size, items.count)])
    }
}

// MARK: - Subvistas

/// Posición de cada hueco y planeta de la bandeja, para la mano fantasma.
private struct TargetsKey: PreferenceKey {
    static var defaultValue: [String: Anchor<CGRect>] { [:] }

    static func reduce(value: inout [String: Anchor<CGRect>], nextValue: () -> [String: Anchor<CGRect>]) {
        value.merge(nextValue()) { _, new in new }
    }
}

private struct SlotView: View {
    let number: Int
    let planet: Planet?
    let size: CGFloat
    let isPending: Bool
    let showsHint: Bool
    let flight: Namespace.ID

    var body: some View {
        ZStack {
            Circle()
                .strokeBorder(
                    isPending ? Theme.gold : Color.white.opacity(0.6),
                    style: StrokeStyle(lineWidth: isPending ? 6 : 4, dash: [10, 8])
                )
            if let planet {
                PlanetView(planet: planet, size: size * 0.8)
                    .matchedGeometryEffect(id: planet.id, in: flight)
            } else {
                Text("\(number)")
                    .font(Theme.title(size * 0.4))
                    .foregroundStyle(Color.white.opacity(0.75))
            }
            if showsHint {
                PulsingRing()
            }
        }
        .frame(width: size, height: size)
        .contentShape(Circle())
    }
}

private struct PulsingRing: View {
    var body: some View {
        Circle()
            .stroke(Theme.gold, lineWidth: 6)
            .phaseAnimator([CGFloat(1.0), CGFloat(1.18)]) { content, scale in
                content
                    .scaleEffect(scale)
                    .opacity(scale > 1.05 ? 0.4 : 1)
            } animation: { _ in
                .easeInOut(duration: 0.6)
            }
            .allowsHitTesting(false)
    }
}

/// Sacudida suave horizontal; cada incremento de animatableData = una sacudida.
private struct Shake: GeometryEffect {
    var animatableData: CGFloat

    func effectValue(size: CGSize) -> ProjectionTransform {
        let dx = 10 * sin(Double(animatableData) * Double.pi * 4)
        return ProjectionTransform(CGAffineTransform(translationX: CGFloat(dx), y: 0))
    }
}
