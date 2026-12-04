import Combine
import SwiftUI

@MainActor
struct JumpView: View {
    @State private var game = JumpGame()
    @State private var world: JumpWorld?
    @State private var lift: CGFloat = 0
    @State private var isJumping = false
    @State private var peak: CGFloat = 0
    @State private var peakClamped = false
    @State private var jumpCount = 0
    @State private var landCount = 0
    @State private var popCount = 0
    @State private var starCount = 0
    @State private var caughtThisJump = false
    @State private var idle = IdleGuide()
    @State private var handID = 0
    @State private var showHand = false
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            StarfieldBackground()
            GeometryReader { geo in
                if let world {
                    scene(world, size: geo.size)
                } else {
                    picker(size: geo.size)
                }
            }
            if game.isComplete {
                finishOverlay
                    .transition(.opacity)
            }
        }
        .overlayPreferenceValue(JumpTargetsKey.self) { anchors in
            GeometryReader { proxy in
                ghostHand(anchors, in: proxy)
            }
            .allowsHitTesting(false)
        }
        .overlay(alignment: .topLeading) {
            HomeButton { dismiss() }
                .padding(16)
        }
        .overlay(alignment: .topTrailing) {
            if world != nil && !game.isComplete {
                changeWorldButton
                    .padding(16)
            }
        }
        .navigationTitle("Salta en otros mundos")
        .toolbar(.hidden, for: .navigationBar)
        .sensoryFeedback(.impact, trigger: jumpCount)
        .sensoryFeedback(.impact(weight: .light), trigger: popCount)
        .sensoryFeedback(.success, trigger: landCount)
        .sensoryFeedback(.success, trigger: starCount)
        .onReceive(ticker) { now in tick(now) }
        .task(id: jumpCount) { await runJump() }
        .onAppear {
            idle.touched()
            Speaker.shared.say("¡Vamos a saltar en otros mundos! ¿En cuál alcanzas la estrella?")
        }
        .onDisappear { Speaker.shared.stop() }
    }

    // MARK: Elegir mundo

    private func picker(size: CGSize) -> some View {
        let isWide = size.width > size.height
        let columns = isWide ? 4 : 2
        let item = min(180, (size.width - 64) / CGFloat(columns) - 36)
        return VStack(spacing: 32) {
            HStack(spacing: 16) {
                goalStar(size: 56)
                Text(game.caughtStar ? "¡Atrapaste la estrella!" : "¿Dónde alcanzas la estrella?")
                    .font(Theme.title(40))
                    .foregroundStyle(Color.white)
                    .multilineTextAlignment(.center)
            }
            .accessibilityElement(children: .combine)
            LazyVGrid(columns: Array(repeating: GridItem(.fixed(item + 24), spacing: 24), count: columns), spacing: 28) {
                ForEach(JumpWorld.all) { option in
                    worldButton(option, size: item)
                }
            }
        }
        .padding(.top, 72)
        .frame(width: size.width, height: size.height)
    }

    private func worldButton(_ option: JumpWorld, size: CGFloat) -> some View {
        Button {
            choose(option)
        } label: {
            VStack(spacing: 8) {
                ZStack(alignment: .topTrailing) {
                    worldIcon(option, size: size)
                    if game.visited.contains(option.id) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 40, weight: .bold))
                            .foregroundStyle(Theme.mint)
                            .background(Circle().fill(Color.white))
                    }
                }
                Text(option.name)
                    .font(Theme.title(30))
                    .foregroundStyle(Color.white)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(option.name)
        .accessibilityIdentifier("saltar-mundo-\(option.id)")
        .anchorPreference(key: JumpTargetsKey.self, value: .bounds) { ["mundo-\(option.id)": $0] }
    }

    @ViewBuilder
    private func worldIcon(_ option: JumpWorld, size: CGFloat) -> some View {
        if let planet = option.planet {
            PlanetView(planet: planet, size: size)
        } else {
            JumpMoonView(size: size)
        }
    }

    // MARK: Escena del salto

    private func scene(_ world: JumpWorld, size: CGSize) -> some View {
        let groundHeight = size.height * 0.22
        let groundTop = size.height - groundHeight
        let astronaut = min(size.height * 0.2, 170)
        let ceiling = groundTop - astronaut - 110
        let markY = groundTop - astronaut - CGFloat(JumpGame.jumpHeight(for: JumpWorld.all[0], ceiling: Double(ceiling)))
        // en Júpiter el astronauta se hunde un poquito en las nubes
        let standY = groundTop - astronaut / 2 + (world.hasGround ? 0 : astronaut * 0.12)
        return ZStack {
            LinearGradient(colors: [Color.clear, world.sky.opacity(0.55)], startPoint: .top, endPoint: .bottom)
            if world.hasGround {
                JumpGround(world: world, width: size.width, height: groundHeight)
                    .position(x: size.width / 2, y: groundTop + groundHeight / 2)
            }
            // marca del salto en la Tierra, para comparar
            Path { path in
                path.move(to: CGPoint(x: 24, y: markY))
                path.addLine(to: CGPoint(x: size.width - 24, y: markY))
            }
            .stroke(Color.white.opacity(0.75), style: StrokeStyle(lineWidth: 3, dash: [12, 10]))
            if let earth = Planet.all.first(where: { $0.id == 3 }) {
                HStack(spacing: 6) {
                    PlanetView(planet: earth, size: 34)
                    Text("Tierra")
                        .font(Theme.title(22))
                        .foregroundStyle(Color.white)
                }
                .fixedSize()
                .position(x: 90, y: markY - 26)
            }
            // una línea por cada mundo ya visitado: las alturas se comparan con la vista, no solo con la voz
            ForEach(JumpWorld.all.filter { $0.id != "tierra" && game.visited.contains($0.id) }) { other in
                let y = groundTop - astronaut - CGFloat(JumpGame.jumpHeight(for: other, ceiling: Double(ceiling)))
                Path { path in
                    path.move(to: CGPoint(x: 24, y: y))
                    path.addLine(to: CGPoint(x: size.width - 24, y: y))
                }
                .stroke(other.ground.opacity(0.9), style: StrokeStyle(lineWidth: 3, dash: [12, 10]))
                Text(other.name)
                    .font(Theme.title(22))
                    .foregroundStyle(Color.white)
                    .shadow(color: Color.black.opacity(0.6), radius: 2)
                    .fixedSize()
                    .position(x: size.width - 80, y: y - 18)
            }
            // estrella-meta: el niño predice en qué mundo la alcanza y lo prueba
            if !game.caughtStar {
                goalStar(size: 64)
                    .position(x: size.width / 2, y: groundTop - astronaut - CGFloat(game.starLevel) * ceiling)
                    .transition(.scale(scale: 2.5).combined(with: .opacity))
                    .accessibilityHidden(true)
            }
            AstronautView(size: astronaut, suit: Passport.suit(UserDefaults.standard.integer(forKey: Passport.suitKey)))
                .position(x: size.width / 2, y: standY - lift)
            if !world.hasGround {
                JumpClouds(color: world.ground, width: size.width, height: groundHeight)
                    .position(x: size.width / 2, y: groundTop + groundHeight / 2)
            }
        }
        .frame(width: size.width, height: size.height)
        .contentShape(Rectangle())
        .onTapGesture { tapScene(world, ceiling: ceiling) }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Saltar en \(world.name)")
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier("saltar-escena")
        .anchorPreference(key: JumpTargetsKey.self, value: .bounds) { ["escena": $0] }
    }

    private var changeWorldButton: some View {
        Button {
            backToPicker()
        } label: {
            Image(systemName: "globe.americas.fill")
                .font(.system(size: 34, weight: .heavy))
                .foregroundStyle(Color.white)
                .frame(width: 72, height: 72)
                .background(Circle().fill(Theme.game))
                .overlay(Circle().stroke(Color.white.opacity(0.85), lineWidth: 3))
                .shadow(color: Color.black.opacity(0.35), radius: 8, x: 0, y: 5)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Cambiar de mundo")
        .accessibilityIdentifier("saltar-cambiar-mundo")
        .anchorPreference(key: JumpTargetsKey.self, value: .bounds) { ["cambiar": $0] }
    }

    private var finishOverlay: some View {
        ZStack {
            CelebrationView(game: "saltar")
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

    /// Mano fantasma: elige un mundo nuevo, salta, o cambia de mundo si ya saltó aquí.
    @ViewBuilder
    private func ghostHand(_ anchors: [String: Anchor<CGRect>], in proxy: GeometryProxy) -> some View {
        if showHand, !game.isComplete, let key = handTarget, let anchor = anchors[key] {
            let rect = proxy[anchor]
            let point = CGPoint(x: rect.midX, y: rect.midY)
            GhostHand(from: point, to: point)
                .id(handID)
        }
    }

    private var handTarget: String? {
        guard let world else {
            return JumpWorld.all.first { !game.visited.contains($0.id) }.map { "mundo-\($0.id)" }
        }
        return game.visited.contains(world.id) ? "cambiar" : "escena"
    }

    // MARK: Acciones

    private func noteTouch() {
        idle.touched()
        showHand = false
    }

    private func tick(_ now: Date) {
        guard !game.isComplete, !isJumping, idle.shouldRemind(at: now) else { return }
        handID += 1
        showHand = true
        switch handTarget {
        case "escena": Speaker.shared.say("¡Toca la pantalla para saltar!")
        case "cambiar": Speaker.shared.say("Toca el globo para ir a otro mundo.")
        default: Speaker.shared.say("Toca un mundo para viajar ahí.")
        }
    }

    private func choose(_ option: JumpWorld) {
        noteTouch()
        Sounds.play(.pop)
        popCount += 1
        lift = 0
        withAnimation(.easeInOut(duration: 0.4)) { world = option }
        if let planet = option.planet {
            Speaker.shared.say(option.arrival, as: planet)
        } else {
            Speaker.shared.say(option.arrival, pitch: 1.3, rate: 0.85)
        }
    }

    private func backToPicker() {
        noteTouch()
        Sounds.play(.pop)
        popCount += 1
        isJumping = false
        jumpCount += 1  // id nuevo de .task: cancela el salto que iba en el aire
        caughtThisJump = false
        lift = 0
        withAnimation(.easeInOut(duration: 0.4)) { world = nil }
        Speaker.shared.say("¿A qué mundo quieres ir?")
    }

    private func tapScene(_ world: JumpWorld, ceiling: CGFloat) {
        noteTouch()
        guard !isJumping, !game.isComplete else { return }
        peak = CGFloat(JumpGame.jumpHeight(for: world, ceiling: Double(ceiling)))
        peakClamped = peak > ceiling * 0.8  // solo la Luna llega tan alto
        isJumping = true
        Sounds.play(.boing)
        jumpCount += 1  // arranca runJump()
    }

    /// Subida y bajada con la curva de una parábola real (cuadrática), con el tiempo en el aire de cada mundo.
    private func runJump() async {
        guard isJumping, let world else { return }
        let half = JumpGame.airTime(for: world) / 2
        withAnimation(reduceMotion ? nil : .timingCurve(0.33, 0.67, 0.67, 1, duration: half)) { lift = peak }
        guard await pause(half) else { return }
        if withAnimation(.spring(duration: 0.5), { game.reachPeak(in: world) }) {
            Sounds.play(.success)
            starCount += 1
            caughtThisJump = true  // la voz lo dice al aterrizar, para no cortarla
        } else if peakClamped {
            Speaker.shared.say("¡Casi tocas las estrellas!")
        }
        withAnimation(reduceMotion ? nil : .timingCurve(0.33, 0, 0.67, 0.33, duration: half)) { lift = 0 }
        guard await pause(half) else { return }
        land(on: world)
    }

    private func land(on world: JumpWorld) {
        isJumping = false
        defer { caughtThisJump = false }
        let isFirstTime = !game.visited.contains(world.id)
        withAnimation(.easeInOut) { game.land(on: world) }
        if game.isComplete && isFirstTime {
            Sounds.play(.fanfare)
            landCount += 1
            Speaker.shared.say(world.landing + " ¡Ya saltaste en los cuatro mundos, astronauta!")
        } else {
            if isFirstTime {
                Sounds.play(.success)
                landCount += 1
            }
            Speaker.shared.say(world.landing)
        }
        if caughtThisJump {
            Speaker.shared.queue("¡Y atrapaste la estrella en \(world.name)!")
        } else if !game.caughtStar {
            Speaker.shared.queue("No alcanzaste la estrella. ¿Dónde saltas más alto?")
        }
    }

    private func pause(_ seconds: Double) async -> Bool {
        do {
            try await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
            return true
        } catch {
            return false
        }
    }

    private func playAgain() {
        noteTouch()
        isJumping = false
        lift = 0
        withAnimation(.easeInOut) {
            game.reset()
            world = nil
        }
        Speaker.shared.say("¡La estrella se movió! ¿Dónde la alcanzas ahora?")
    }
}

// MARK: - Subvistas

extension JumpView {
    func goalStar(size: CGFloat) -> some View {
        Image(systemName: "star.fill")
            .font(.system(size: size, weight: .heavy))
            .foregroundStyle(Theme.gold)
            .shadow(color: Theme.gold.opacity(0.8), radius: size * 0.25)
    }
}

private struct JumpTargetsKey: PreferenceKey {
    static var defaultValue: [String: Anchor<CGRect>] { [:] }

    static func reduce(value: inout [String: Anchor<CGRect>], nextValue: () -> [String: Anchor<CGRect>]) {
        value.merge(nextValue()) { _, new in new }
    }
}

/// La Luna no está en Planet.all: círculo gris con cráteres y carita.
private struct JumpMoonView: View {
    let size: CGFloat

    private static let craters: [(x: CGFloat, y: CGFloat, r: CGFloat)] = [
        (-0.22, -0.20, 0.13), (0.25, -0.05, 0.10), (-0.05, 0.28, 0.09), (0.20, 0.30, 0.06), (-0.30, 0.12, 0.06),
    ]

    var body: some View {
        ZStack {
            Circle()
                .fill(RadialGradient(colors: [Color(red: 0.85, green: 0.85, blue: 0.88), Color(red: 0.55, green: 0.55, blue: 0.60)],
                                     center: UnitPoint(x: 0.35, y: 0.3),
                                     startRadius: 0,
                                     endRadius: size * 0.8))
            ForEach(0..<JumpMoonView.craters.count, id: \.self) { index in
                let crater = JumpMoonView.craters[index]
                Circle()
                    .fill(Color(red: 0.45, green: 0.45, blue: 0.50).opacity(0.55))
                    .frame(width: size * crater.r * 2, height: size * crater.r * 2)
                    .offset(x: size * crater.x, y: size * crater.y)
            }
            CuteFace(size: size)
        }
        .frame(width: size, height: size)
        .shadow(color: Color.white.opacity(0.3), radius: size * 0.08)
    }
}

/// Suelo del mundo con algunas piedras/cráteres.
private struct JumpGround: View {
    let world: JumpWorld
    let width: CGFloat
    let height: CGFloat

    var body: some View {
        ZStack {
            Rectangle()
                .fill(LinearGradient(colors: [world.ground, world.ground.opacity(0.65)], startPoint: .top, endPoint: .bottom))
            ForEach(0..<6, id: \.self) { index in
                let x = width * (CGFloat(index) + 0.5) / 6 - width / 2
                let y = height * (index % 2 == 0 ? 0.15 : 0.32)
                Ellipse()
                    .fill(Color.black.opacity(0.15))
                    .frame(width: width * 0.07, height: height * 0.12)
                    .offset(x: x, y: y)
            }
        }
        .frame(width: width, height: height)
    }
}

/// Júpiter no tiene piso: una franja de nubes esponjosas.
private struct JumpClouds: View {
    let color: Color
    let width: CGFloat
    let height: CGFloat

    var body: some View {
        let puff = width / 6
        ZStack(alignment: .top) {
            Rectangle()
                .fill(LinearGradient(colors: [color, Color(red: 0.70, green: 0.45, blue: 0.30)], startPoint: .top, endPoint: .bottom))
                .padding(.top, puff * 0.35)
            HStack(spacing: -puff * 0.3) {
                ForEach(0..<9, id: \.self) { _ in
                    Circle()
                        .fill(color)
                        .frame(width: puff, height: puff)
                }
            }
            .offset(y: -puff * 0.3)
        }
        .frame(width: width, height: height)
    }
}
