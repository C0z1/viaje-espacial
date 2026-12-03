import Combine
import SwiftUI

/// "¿Quién soy?": el planeta da una pista con su propia voz y el niño toca quién cree que es.
@MainActor
struct QuizView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var game = QuizGame(startOptions: Passport.age == 2 ? 3 : 2)
    @State private var revealed = false
    @State private var wrongID: Int?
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
                QuizFinish(onAgain: { playAgain() })
                    .transition(.opacity)
            }
        }
        .ghostHand(from: "quiz-misterio", to: "quiz-repetir", id: handID, visible: showHand)
        .overlay(alignment: .topLeading) {
            HomeButton { dismiss() }
                .padding(16)
        }
        .navigationTitle("¿Quién soy?")
        .toolbar(.hidden, for: .navigationBar)
        .sensoryFeedback(.impact, trigger: popCount)
        .sensoryFeedback(.success, trigger: successCount)
        .sensoryFeedback(.warning, trigger: missCount)
        .onReceive(ticker) { now in tick(now) }
        .onAppear {
            idle.touched()
            Speaker.shared.say("¡Adivina quién soy! Escucha mi pista y toca el planeta.")
            Speaker.shared.queue("\(game.clue) ¿Quién soy?", as: game.target)
        }
        .onDisappear { Speaker.shared.stop() }
    }

    // MARK: Vistas

    private func content(size: CGSize) -> some View {
        let isWide = size.width > size.height
        let mystery = min(220, min(size.width, size.height) * 0.32)
        let option = min(200, (size.width - 80) / CGFloat(max(game.options.count, 1)) - 24)
        return VStack(spacing: isWide ? 16 : 32) {
            progress
            HStack(spacing: 24) {
                mysteryPlanet(size: mystery)
                repeatButton
            }
            Spacer(minLength: 8)
            HStack(spacing: 24) {
                ForEach(game.options) { planet in
                    optionButton(planet, size: option)
                }
            }
            Spacer(minLength: 8)
        }
        .padding(.top, 24)
        .padding(20)
        .frame(width: size.width, height: size.height)
    }

    /// 5 estrellitas: cuántas adivinanzas lleva.
    private var progress: some View {
        HStack(spacing: 10) {
            ForEach(0..<QuizGame.roundLength, id: \.self) { index in
                Image(systemName: index < game.solved ? "star.fill" : "star")
                    .font(.system(size: 30))
                    .foregroundStyle(Theme.gold)
            }
        }
        .accessibilityHidden(true)
    }

    private func mysteryPlanet(size: CGFloat) -> some View {
        ZStack {
            if revealed {
                PlanetView(planet: game.target, size: size)
                    .transition(.scale.combined(with: .opacity))
            } else {
                Circle()
                    .fill(Color.white.opacity(0.12))
                    .overlay(Circle().strokeBorder(Color.white.opacity(0.5), style: StrokeStyle(lineWidth: 4, dash: [12, 8])))
                    .overlay(
                        Image(systemName: "questionmark")
                            .font(.system(size: size * 0.45, weight: .heavy))
                            .foregroundStyle(Theme.gold)
                    )
                    .frame(width: size, height: size)
            }
        }
        .frame(width: size, height: size)
        .guideTarget("quiz-misterio")
        .accessibilityHidden(true)
    }

    private var repeatButton: some View {
        Button {
            repeatClue()
        } label: {
            Image(systemName: "ear.fill")
                .font(.system(size: 40))
                .frame(width: 88, height: 88)
        }
        .buttonStyle(BigButtonStyle(color: Theme.explore))
        .accessibilityLabel("Otra vez la pista")
        .accessibilityIdentifier("quiz-repetir")
        .guideTarget("quiz-repetir")
    }

    private func optionButton(_ planet: Planet, size: CGFloat) -> some View {
        let isWrong = wrongID == planet.id
        return PlanetView(planet: planet, size: size * 0.85)
            .frame(width: size, height: size)
            .contentShape(Circle())
            .opacity(isWrong ? 0.5 : 1)
            .scaleEffect(isWrong ? 0.9 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.5), value: isWrong)
            .onTapGesture { choose(planet) }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(planet.name)
            .accessibilityAddTraits(.isButton)
            .accessibilityIdentifier("quiz-opcion-\(planet.id)")
    }

    /// Solo para las pruebas de UI: expone la respuesta correcta (no se ve ni se toca).
    private var answerProbe: some View {
        Color.clear
            .frame(width: 1, height: 1)
            .accessibilityElement()
            .accessibilityLabel("respuesta")
            .accessibilityValue("\(game.target.id)")
            .accessibilityIdentifier("quiz-respuesta")
            .allowsHitTesting(false)
    }

    // MARK: Acciones

    private func noteTouch() {
        idle.touched()
        showHand = false
    }

    private func tick(_ now: Date) {
        guard !game.isComplete, !revealed, idle.shouldRemind(at: now) else { return }
        handID += 1
        showHand = true
        Speaker.shared.say("Toca la orejita para oír la pista otra vez.")
    }

    private func repeatClue() {
        noteTouch()
        popCount += 1
        Speaker.shared.say("\(game.clue) ¿Quién soy?", as: game.target)
    }

    private func choose(_ planet: Planet) {
        noteTouch()
        guard !revealed, !game.isComplete else { return }
        let target = game.target
        if game.choose(planet) {
            successCount += 1
            wrongID = nil
            withAnimation(reduceMotion ? nil : Animation.spring(response: 0.5, dampingFraction: 0.6)) {
                revealed = true
            }
            if game.isComplete {
                Sounds.play(.fanfare)
                Speaker.shared.say("¡Sí! Soy \(target.spokenName).", as: target)
                Speaker.shared.queue("¡Lo lograste! Adivinaste \(QuizGame.roundLength) planetas.")
            } else {
                Sounds.play(.success)
                Speaker.shared.say("¡Sí! Soy \(target.spokenName).", as: target)
                // al acertar aprende algo nuevo del planeta
                Speaker.shared.queue(target.facts.dropFirst().randomElement() ?? target.fact, as: target)
                let solved = game.solved
                DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
                    nextQuestion(after: solved)
                }
            }
        } else {
            Sounds.play(.boing)
            missCount += 1
            wrongID = planet.id
            Speaker.shared.say("¡Ese es \(planet.spokenName)! Escucha otra vez.")
            Speaker.shared.queue("\(game.clue) ¿Quién soy?", as: target)
        }
    }

    /// `solved` evita avanzar dos veces si el niño sale y vuelve, o si ya se reinició.
    private func nextQuestion(after solved: Int) {
        guard game.solved == solved, revealed, !game.isComplete else { return }
        revealed = false
        wrongID = nil
        let oldCount = game.options.count
        game.nextQuestion()
        if game.options.count > oldCount {
            Speaker.shared.say("¡Ahora con tres planetas!")
            Speaker.shared.queue("\(game.clue) ¿Quién soy?", as: game.target)
        } else {
            Speaker.shared.say("\(game.clue) ¿Quién soy?", as: game.target)
        }
    }

    private func playAgain() {
        noteTouch()
        withAnimation(.easeInOut) {
            game.reset()
            revealed = false
            wrongID = nil
        }
        Speaker.shared.say("¡Vamos otra vez!")
        Speaker.shared.queue("\(game.clue) ¿Quién soy?", as: game.target)
    }
}

private struct QuizFinish: View {
    let onAgain: () -> Void

    var body: some View {
        ZStack {
            CelebrationView(game: "quiz")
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
