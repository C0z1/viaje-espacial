import Combine
import SwiftUI

/// Memorama: empieza con 3 parejas (4 para 9–10 años); cada "¡Otra vez!" suma una pareja hasta 6.
@MainActor
struct MemoryView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var game = MemoryGame(pairs: Passport.age == 2 ? MemoryGame.normalPairs : MemoryGame.easyPairs)
    @State private var popCount = 0
    @State private var successCount = 0
    @State private var idle = IdleGuide()
    @State private var handID = 0
    @State private var showHand = false

    private let ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            StarfieldBackground()
            GeometryReader { geo in
                board(size: geo.size)
            }
            if game.isComplete {
                MemoryFinish(onAgain: { playAgain() })
                    .transition(.opacity)
            }
        }
        .ghostHand(from: handTargets.from, to: handTargets.to, id: handID, visible: showHand)
        .overlay(alignment: .topLeading) {
            HomeButton { dismiss() }
                .padding(16)
        }
        .navigationTitle("Memorama")
        .toolbar(.hidden, for: .navigationBar)
        .sensoryFeedback(.impact, trigger: popCount)
        .sensoryFeedback(.success, trigger: successCount)
        .onReceive(ticker) { now in tick(now) }
        .onAppear {
            idle.touched()
            Speaker.shared.say("¡Memorama! Toca dos cartas y encuentra los planetas iguales.")
        }
        .onDisappear { Speaker.shared.stop() }
    }

    // MARK: Tablero

    /// Siempre 2 filas: de 3 a 6 columnas según las parejas.
    private func board(size: CGSize) -> some View {
        let columns = max(1, game.cards.count / 2)
        let byWidth = (size.width - 40 - CGFloat(columns - 1) * 16) / CGFloat(columns)
        let byHeight = (size.height - 140) / 2 / 1.25
        let width = max(64, min(220, byWidth, byHeight))
        return VStack(spacing: 16) {
            ForEach(0..<2, id: \.self) { row in
                HStack(spacing: 16) {
                    ForEach(rowIndices(row, columns: columns), id: \.self) { index in
                        cardView(index, width: width)
                    }
                }
            }
        }
        .frame(width: size.width, height: size.height)
    }

    private func rowIndices(_ row: Int, columns: Int) -> [Int] {
        let start = row * columns
        let end = min(start + columns, game.cards.count)
        return start < end ? Array(start..<end) : []
    }

    private func cardView(_ index: Int, width: CGFloat) -> some View {
        let card = game.cards[index]
        return MemoryCardView(card: card, width: width, flat: reduceMotion)
            .onTapGesture { flip(index) }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(!(card.isFaceUp || card.isMatched) ? "Carta"
                                : card.isClue ? MemoryGame.clues[card.planet.id]?.text ?? card.planet.name : card.planet.name)
            .accessibilityValue(UITest.isOn ? "\(card.planet.id)" : "")
            .accessibilityAddTraits(.isButton)
            .accessibilityIdentifier("memo-carta-\(index)")
            .guideTarget("memo-carta-\(index)")
    }

    /// Mano fantasma: de una carta boca abajo a otra.
    private var handTargets: (from: String?, to: String?) {
        let hidden = game.cards.filter { !$0.isFaceUp && !$0.isMatched }.map(\.id)
        guard hidden.count >= 2 else { return (nil, nil) }
        return ("memo-carta-\(hidden[0])", "memo-carta-\(hidden[1])")
    }

    // MARK: Acciones

    private func noteTouch() {
        idle.touched()
        showHand = false
    }

    private func tick(_ now: Date) {
        guard !game.isComplete, idle.shouldRemind(at: now) else { return }
        handID += 1
        showHand = true
        Speaker.shared.say("Toca dos cartas para voltearlas. ¡Mira, así!")
    }

    private func flip(_ index: Int) {
        noteTouch()
        let planet = game.cards[index].planet
        let spoken = game.cards[index].isClue ? MemoryGame.clues[planet.id]?.text ?? planet.name : planet.name
        var result = MemoryGame.FlipResult.ignored
        withAnimation(.easeInOut(duration: 0.4)) {
            result = game.flip(index)
        }
        switch result {
        case .ignored:
            return
        case .first, .mismatch:
            Sounds.play(.pop)
            popCount += 1
            Speaker.shared.say(spoken, as: planet)
            if result == .mismatch {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    withAnimation(.easeInOut(duration: 0.4)) {
                        game.hideMismatch()
                    }
                }
            }
        case .match:
            successCount += 1
            if game.isComplete {
                Sounds.play(.fanfare)
                Speaker.shared.say("¡Encontraste a \(planet.spokenName)!", as: planet)
                Speaker.shared.queue("¡Lo lograste! Encontraste todas las parejas.")
            } else {
                Sounds.play(.success)
                Speaker.shared.say("¡Pareja! Encontraste a \(planet.spokenName).", as: planet)
            }
        }
    }

    private func playAgain() {
        noteTouch()
        let more = game.pairs < MemoryGame.maxPairs
        let startsTeaching = Passport.age >= 1 && !game.isTeaching  // 7+ años: desde la 2.ª ronda, planeta ↔ pista
        withAnimation(.easeInOut) {
            game.reset(pairs: min(game.pairs + 1, MemoryGame.maxPairs), teaching: Passport.age >= 1)
        }
        if startsTeaching {
            Speaker.shared.say("¡Ahora junta cada planeta con su pista!")
        } else {
            Speaker.shared.say(more ? "¡Ahora con más cartas!" : "¡Vamos otra vez!")
        }
    }
}

/// Carta que se voltea en 3D (o solo cambia, con Reducir movimiento).
private struct MemoryCardView: View {
    let card: MemoryGame.Card
    let width: CGFloat
    let flat: Bool

    private var showsFront: Bool { card.isFaceUp || card.isMatched }

    var body: some View {
        ZStack {
            back.opacity(showsFront ? 0 : 1)
            front
                .opacity(showsFront ? 1 : 0)
                .rotation3DEffect(.degrees(flat ? 0 : 180), axis: (x: 0, y: 1, z: 0))
        }
        .frame(width: width, height: width * 1.25)
        .rotation3DEffect(.degrees(showsFront && !flat ? 180 : 0), axis: (x: 0, y: 1, z: 0))
        .scaleEffect(card.isMatched ? 0.94 : 1)
        .contentShape(Rectangle())
    }

    private var back: some View {
        RoundedRectangle(cornerRadius: 20)
            .fill(Theme.explore)
            .overlay(
                Image(systemName: "sparkles")
                    .font(.system(size: width * 0.35))
                    .foregroundStyle(Color.white.opacity(0.9))
            )
            .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(Color.white.opacity(0.7), lineWidth: 3))
    }

    private var front: some View {
        RoundedRectangle(cornerRadius: 20)
            .fill(card.isClue ? Theme.game : Theme.night)
            .overlay(card.isClue ? AnyView(clue) : AnyView(PlanetView(planet: card.planet, size: width * 0.7)))
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .strokeBorder(card.isMatched ? Theme.gold : Color.white.opacity(0.7), lineWidth: card.isMatched ? 5 : 3)
            )
    }
}

extension MemoryCardView {
    @ViewBuilder
    var clue: some View {
        if let symbol = MemoryGame.clues[card.planet.id]?.symbol {
            Image(systemName: symbol)
                .font(.system(size: width * 0.42, weight: .bold))
                .foregroundStyle(Color.white)
        } else {
            // Saturno: anillos dibujados, sin planeta en medio
            ZStack {
                ForEach(0..<3, id: \.self) { ring in
                    Ellipse()
                        .stroke(Theme.gold.opacity(1 - Double(ring) * 0.25), lineWidth: width * 0.035)
                        .frame(width: width * (0.75 - CGFloat(ring) * 0.13), height: width * (0.26 - CGFloat(ring) * 0.04))
                }
            }
            .rotationEffect(.degrees(-15))
        }
    }
}

private struct MemoryFinish: View {
    let onAgain: () -> Void

    var body: some View {
        ZStack {
            CelebrationView(game: "memorama")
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
