import Combine
import SwiftUI

@MainActor
struct FillJupiterView: View {
    @State private var game = FillJupiterGame()
    @State private var raining = false
    /// Al llenarse, el contador sigue subiendo de 100 a 1,300+: el número que se queda es el real.
    @State private var bonus = 0
    @State private var popCount = 0
    @State private var successCount = 0
    @State private var idle = IdleGuide()
    @State private var handID = 0
    @State private var showHand = false
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    private let jupiter = Planet.all.first { $0.id == 5 } ?? Planet.all[4]
    private let earth = Planet.all.first { $0.id == 3 } ?? Planet.all[2]

    var body: some View {
        ZStack {
            StarfieldBackground()
            GeometryReader { geo in
                board(size: geo.size)
            }
            if game.isFull {
                finishOverlay
                    .transition(.opacity)
            }
        }
        .overlayPreferenceValue(FillTargetsKey.self) { anchors in
            GeometryReader { proxy in
                ghostHand(anchors, in: proxy)
            }
            .allowsHitTesting(false)
        }
        .overlay(alignment: .topLeading) {
            HomeButton { dismiss() }
                .padding(16)
        }
        .navigationTitle("¿Cuántas Tierras caben?")
        .toolbar(.hidden, for: .navigationBar)
        .sensoryFeedback(.impact, trigger: popCount)
        .sensoryFeedback(.success, trigger: successCount)
        .onReceive(ticker) { now in tick(now) }
        .task(id: raining) { await rain() }
        .task(id: game.isFull) { await countUp() }
        .onAppear {
            idle.touched()
            Speaker.shared.say("¿Cuántas Tierras caben dentro de Júpiter? ¡Toca a Júpiter para que caiga una Tierra!")
        }
        .onDisappear { Speaker.shared.stop() }
    }

    // MARK: Tablero

    private func board(size: CGSize) -> some View {
        let diameter = max(120, min(size.width - 48, size.height - 300))
        return VStack(spacing: 20) {
            counter
                .frame(height: 80)
            jupiterArea(diameter: diameter, fallFrom: size.height * 0.6)
            ZStack {
                if game.canFill && !raining {
                    fillButton
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .frame(height: 110)
        }
        .padding(.top, 24)
        .frame(width: size.width, height: size.height)
    }

    private var shownCount: String {
        let total = game.count + bonus
        return total >= FillJupiterGame.realCount ? "1,300+" : total.formatted()
    }

    private var counter: some View {
        VStack(spacing: 2) {
            HStack(spacing: 12) {
                PlanetView(planet: earth, size: 56)
                Text(shownCount)
                    .font(Theme.title(60))
                    .foregroundStyle(Color.white)
                    .contentTransition(.numericText())
                    .monospacedDigit()
            }
            if game.isFull {
                Text("¡Y muchas más por dentro!")
                    .font(Theme.title(26))
                    .foregroundStyle(Theme.gold)
                    .transition(.opacity)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(shownCount) Tierras")
        .accessibilityIdentifier("jupiter-contador")
    }

    private func jupiterArea(diameter: CGFloat, fallFrom: CGFloat) -> some View {
        let (centers, radius) = FillJupiterGame.packing
        let half = diameter / 2
        let earthSize = radius * diameter  // radio unitario * radio de Júpiter * 2
        let drop: AnyTransition = reduceMotion
            ? .opacity
            : .asymmetric(insertion: .offset(y: -fallFrom).combined(with: .opacity), removal: .opacity)
        return ZStack {
            PlanetView(planet: jupiter, size: diameter)
                .opacity(0.5)
            Circle()
                .stroke(jupiter.color, style: StrokeStyle(lineWidth: 5, dash: [14, 10]))
                .frame(width: diameter, height: diameter)
            ForEach(0..<game.count, id: \.self) { index in
                PlanetView(planet: earth, size: earthSize)
                    .position(x: half + centers[index].x * half, y: half + centers[index].y * half)
                    .transition(drop)
            }
        }
        .frame(width: diameter, height: diameter)
        .contentShape(Circle())
        .onTapGesture { tapJupiter() }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Júpiter")
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier("jupiter-area")
        .anchorPreference(key: FillTargetsKey.self, value: .bounds) { ["jupiter": $0] }
    }

    private var fillButton: some View {
        Button {
            startRain()
        } label: {
            Label("¡Llénalo!", systemImage: "cloud.rain.fill")
                .font(Theme.title(40))
                .padding(.horizontal, 24)
                .frame(minHeight: 88)
        }
        .buttonStyle(BigButtonStyle(color: Theme.game))
        .accessibilityIdentifier("jupiter-llenar")
        .anchorPreference(key: FillTargetsKey.self, value: .bounds) { ["llenar": $0] }
    }

    private var finishOverlay: some View {
        ZStack {
            CelebrationView(game: "jupiter")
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

    /// Mano fantasma: toca a Júpiter, o el botón "¡Llénalo!" cuando ya está.
    @ViewBuilder
    private func ghostHand(_ anchors: [String: Anchor<CGRect>], in proxy: GeometryProxy) -> some View {
        if showHand, !game.isFull, !raining, let anchor = anchors[game.canFill ? "llenar" : "jupiter"] {
            let rect = proxy[anchor]
            let point = CGPoint(x: rect.midX, y: rect.midY)
            GhostHand(from: point, to: point)
                .id(handID)
        }
    }

    // MARK: Acciones

    private func noteTouch() {
        idle.touched()
        showHand = false
    }

    private func tick(_ now: Date) {
        guard !game.isFull, !raining, idle.shouldRemind(at: now) else { return }
        handID += 1
        showHand = true
        Speaker.shared.say(game.canFill
            ? "¡Toca el botón para llenar a Júpiter!"
            : "Toca a Júpiter para que caiga una Tierra.")
    }

    private func tapJupiter() {
        noteTouch()
        guard !raining, !game.isFull else { return }
        let wasCanFill = game.canFill
        withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
            _ = game.drop()
        }
        popCount += 1
        if game.isFull {
            finish()
            return
        }
        Sounds.play(.pop)
        if game.canFill && !wasCanFill {
            Speaker.shared.say("¡\(game.count) Tierras! ¿Y si lo llenamos? ¡Toca el botón!")
        } else {
            Speaker.shared.say(FillJupiterGame.spokenCount(game.count))
        }
    }

    private func startRain() {
        noteTouch()
        guard game.canFill else { return }
        Sounds.play(.success)
        Speaker.shared.say("¡Que lluevan Tierras!")
        raining = true  // arranca rain()
    }

    /// Lluvia rápida hasta llenar; se cancela sola si se sale de la pantalla.
    private func rain() async {
        guard raining else { return }
        while !game.isFull {
            do {
                try await Task.sleep(nanoseconds: 60_000_000)
            } catch {
                return
            }
            withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
                _ = game.drop()
            }
            if game.count % 6 == 0 {
                Sounds.play(.pop)
            }
        }
        raining = false
        finish()
    }

    private func finish() {
        Sounds.play(.fanfare)
        successCount += 1
        Speaker.shared.say("¡Júpiter está lleno! Pero Júpiter es una pelota, no un plato.")
        Speaker.shared.queue("¡Atrás de estas Tierras caben muchas más! En total, más de mil trescientas.")
        Speaker.shared.queue("Y las Tierritas son de su tamaño de verdad. ¡Dentro del Sol cabrían más de un millón!")
    }

    /// Sube el contador de 100 a 1,300+ en ~2 s, después de la lluvia.
    private func countUp() async {
        guard game.isFull else { return }
        while game.count + bonus < FillJupiterGame.realCount {
            do {
                try await Task.sleep(nanoseconds: 50_000_000)
            } catch {
                return
            }
            withAnimation(.easeOut(duration: 0.05)) {
                bonus = min(bonus + 50, FillJupiterGame.realCount - game.count)
            }
        }
    }

    private func playAgain() {
        noteTouch()
        raining = false
        withAnimation(.easeInOut) {
            game.reset()
            bonus = 0
        }
        Speaker.shared.say("¡Vamos otra vez! Toca a Júpiter.")
    }
}

private struct FillTargetsKey: PreferenceKey {
    static var defaultValue: [String: Anchor<CGRect>] { [:] }

    static func reduce(value: inout [String: Anchor<CGRect>], nextValue: () -> [String: Anchor<CGRect>]) {
        value.merge(nextValue()) { _, new in new }
    }
}
