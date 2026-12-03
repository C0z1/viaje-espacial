import Combine
import SwiftUI

/// "¿Quién es más grande?": dos planetas del mismo tamaño; el niño toca el más grande de verdad
/// y los dos cambian a su tamaño real. Si se equivoca, igual ve el tamaño real y vuelve a intentar (sin castigo).
@MainActor
struct BiggerView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var game = BiggerGame(age: Passport.age)
    @State private var revealed = false
    @State private var answered = false
    @State private var successCount = 0
    @State private var missCount = 0
    @State private var popCount = 0
    @State private var idle = IdleGuide()
    @State private var handID = 0
    @State private var showHand = false

    private let ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            StarfieldBackground()
            GeometryReader { geo in
                content(size: geo.size)
            }
            if UITest.isOn { answerProbe }
            if game.isComplete {
                BiggerFinish(onAgain: { playAgain() })
                    .transition(.opacity)
            }
        }
        .ghostHand(from: "grande-0", to: "grande-1", id: handID, visible: showHand)
        .overlay(alignment: .topLeading) {
            HomeButton { dismiss() }
                .padding(16)
        }
        .navigationTitle("¿Quién es más grande?")
        .toolbar(.hidden, for: .navigationBar)
        .sensoryFeedback(.impact, trigger: popCount)
        .sensoryFeedback(.success, trigger: successCount)
        .sensoryFeedback(.warning, trigger: missCount)
        .onReceive(ticker) { now in tick(now) }
        .onAppear {
            idle.touched()
            Speaker.shared.say("¿Quién es más grande de verdad? Aquí se ven igualitos. ¡Toca el más grande!")
            Speaker.shared.queue(question)
        }
        .onDisappear { Speaker.shared.stop() }
    }

    private var question: String {
        "¿\(game.pair[0].name) o \(game.pair[1].name)?"
    }

    // MARK: Vistas

    private func content(size: CGSize) -> some View {
        let isWide = size.width > size.height
        let slot = min(isWide ? size.height * 0.55 : size.width * 0.42, 340)
        return VStack(spacing: isWide ? 12 : 28) {
            progress
            HStack(spacing: 20) {
                Text("¿Quién es más grande?")
                    .font(Theme.title(40))
                    .foregroundStyle(Theme.gold)
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                repeatButton
            }
            .padding(.leading, 80)  // no tapar el botón de casa
            Spacer(minLength: 4)
            HStack(alignment: .bottom, spacing: 24) {
                ForEach(Array(game.pair.enumerated()), id: \.element.id) { index, planet in
                    option(planet, index: index, slot: slot)
                }
            }
            Spacer(minLength: 4)
        }
        .padding(.top, 24)
        .padding(20)
        .frame(width: size.width, height: size.height)
    }

    private var progress: some View {
        HStack(spacing: 10) {
            ForEach(0..<BiggerGame.roundLength, id: \.self) { index in
                Image(systemName: index < game.solved ? "star.fill" : "star")
                    .font(.system(size: 30))
                    .foregroundStyle(Theme.gold)
            }
        }
        .accessibilityHidden(true)
    }

    private var repeatButton: some View {
        Button {
            noteTouch()
            popCount += 1
            Speaker.shared.say(question)
        } label: {
            Image(systemName: "ear.fill")
                .font(.system(size: 36))
                .frame(width: 76, height: 76)
        }
        .buttonStyle(BigButtonStyle(color: Theme.explore))
        .accessibilityLabel("Otra vez la pregunta")
        .accessibilityIdentifier("grande-repetir")
    }

    /// Antes de revelar: los dos igualitos. Después: a escala real (el grande llena el espacio).
    private func planetSize(_ planet: Planet, slot: CGFloat) -> CGFloat {
        guard revealed else { return slot * 0.7 }
        let scale = BiggerGame.size(planet) / BiggerGame.size(game.bigger)
        return max(8, slot * CGFloat(scale))
    }

    private func option(_ planet: Planet, index: Int, slot: CGFloat) -> some View {
        let isAnswer = answered && planet.id == game.bigger.id
        return VStack(spacing: 12) {
            PlanetView(planet: planet, size: planetSize(planet, slot: slot))
                .frame(width: slot, height: slot)
                .overlay(alignment: .top) {
                    if isAnswer {
                        Image(systemName: "crown.fill")
                            .font(.system(size: 44))
                            .foregroundStyle(Theme.gold)
                            .transition(.scale)
                    }
                }
            Text(planet.name)
                .font(Theme.title(34))
                .foregroundStyle(Color.white)
        }
        .contentShape(Rectangle())
        .onTapGesture { choose(planet) }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(planet.name)
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier("grande-opcion-\(planet.id)")
        .guideTarget("grande-\(index)")
    }

    /// Solo para las pruebas de UI: expone la respuesta correcta (no se ve ni se toca).
    private var answerProbe: some View {
        Color.clear
            .frame(width: 1, height: 1)
            .accessibilityElement()
            .accessibilityLabel("respuesta")
            .accessibilityValue("\(game.bigger.id)")
            .accessibilityIdentifier("grande-respuesta")
            .allowsHitTesting(false)
    }

    // MARK: Acciones

    private var grow: Animation? {
        reduceMotion ? nil : .spring(response: 0.9, dampingFraction: 0.7)
    }

    private func noteTouch() {
        idle.touched()
        showHand = false
    }

    private func tick(_ now: Date) {
        guard !game.isComplete, !answered, idle.shouldRemind(at: now) else { return }
        handID += 1
        showHand = true
        Speaker.shared.say("Toca el planeta que creas más grande. \(question)")
    }

    private func choose(_ planet: Planet) {
        noteTouch()
        guard !answered, !game.isComplete else { return }
        let big = game.bigger
        let small = game.smaller
        let times = Int(game.timesWider.rounded())
        if game.choose(planet) {
            answered = true
            successCount += 1
            withAnimation(grow) { revealed = true }
            Sounds.play(game.isComplete ? .fanfare : .success)
            Speaker.shared.say("¡Sí! \(big.name) es más grande que \(small.spokenName).", as: big)
            if times >= 2 {
                Speaker.shared.queue("¡Es como \(times) veces más ancho!")
            } else {
                Speaker.shared.queue("¡Pero solo un poquito!")
            }
            if game.isComplete {
                Speaker.shared.queue("¡Lo lograste! Ya sabes quién es más grande.")
            } else {
                let solved = game.solved
                DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
                    nextPair(after: solved)
                }
            }
        } else {
            // pista amable: se ve el tamaño real y el niño toca el grande
            Sounds.play(.boing)
            missCount += 1
            withAnimation(grow) { revealed = true }
            Speaker.shared.say("¡Uy! Mira su tamaño de verdad. ¿Quién es más grande ahora?")
        }
    }

    /// `solved` evita avanzar dos veces si el niño sale y vuelve, o si ya se reinició.
    private func nextPair(after solved: Int) {
        guard game.solved == solved, answered, !game.isComplete else { return }
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.4)) {
            answered = false
            revealed = false
            game.nextPair()
        }
        Speaker.shared.say(question)
    }

    private func playAgain() {
        noteTouch()
        withAnimation(.easeInOut) {
            game.reset()
            answered = false
            revealed = false
        }
        Speaker.shared.say("¡Vamos otra vez!")
        Speaker.shared.queue(question)
    }
}

private struct BiggerFinish: View {
    let onAgain: () -> Void

    var body: some View {
        ZStack {
            CelebrationView(game: "grande")
            VStack {
                Spacer()
                Button(action: onAgain) {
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
}
