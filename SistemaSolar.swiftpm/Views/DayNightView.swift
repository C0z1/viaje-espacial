import Combine
import SwiftUI

/// "Día y noche": el Sol a la izquierda no se mueve; el niño gira la Tierra (con el dedo o con el botón)
/// y la ventanita de su casa muestra si es de día, atardecer o noche.
@MainActor
struct DayNightView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var game = DayNightGame()
    /// Giro en curso con el dedo (todavía no se cuenta en el modelo).
    @State private var dragDelta: Double = 0
    @State private var popCount = 0
    @State private var successCount = 0
    @State private var idle = IdleGuide()
    @State private var handID = 0
    @State private var showHand = false

    private let ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    private let earth = Planet.all.first { $0.id == 3 } ?? Planet.all[2]

    private var shownAngle: Double { game.angle + dragDelta }

    var body: some View {
        ZStack {
            StarfieldBackground()
            GeometryReader { geo in
                content(size: geo.size)
            }
            if game.isComplete {
                DayNightFinish(onAgain: { playAgain() })
                    .transition(.opacity)
            }
        }
        .ghostHand(from: "dianoche-tierra", to: "dianoche-girar", id: handID, visible: showHand)
        .overlay(alignment: .topLeading) {
            HomeButton { dismiss() }
                .padding(16)
        }
        .navigationTitle("Día y noche")
        .toolbar(.hidden, for: .navigationBar)
        .sensoryFeedback(.impact, trigger: popCount)
        .sensoryFeedback(.success, trigger: successCount)
        .onReceive(ticker) { now in tick(now) }
        .onAppear {
            idle.touched()
            Speaker.shared.say("¡Día y noche! El Sol nunca se apaga: la Tierra gira.")
            Speaker.shared.queue(game.mission.ask)
        }
        .onDisappear { Speaker.shared.stop() }
    }

    // MARK: Vistas

    private func content(size: CGSize) -> some View {
        let isWide = size.width > size.height
        let earthSize = min(isWide ? size.height * 0.5 : size.width * 0.5, 380)
        let sunSize = earthSize * 0.75
        return VStack(spacing: isWide ? 12 : 28) {
            progress
            HouseWindow(angle: shownAngle, size: isWide ? 120 : 170)
            Spacer(minLength: 4)
            HStack(spacing: isWide ? 80 : 40) {
                SunView(size: sunSize)
                    .accessibilityHidden(true)
                earthView(size: earthSize)
            }
            Spacer(minLength: 4)
            spinButton
        }
        .padding(.top, 24)
        .padding(20)
        .frame(width: size.width, height: size.height)
    }

    private var progress: some View {
        HStack(spacing: 10) {
            ForEach(0..<DayNightGame.missions.count, id: \.self) { index in
                Image(systemName: index < game.solved ? "star.fill" : "star")
                    .font(.system(size: 30))
                    .foregroundStyle(Theme.gold)
            }
        }
        .accessibilityHidden(true)
    }

    /// La Tierra con la casita gira; la sombra (lado sin Sol, a la derecha) se queda quieta.
    private func earthView(size: CGFloat) -> some View {
        ZStack {
            ZStack {
                PlanetView(planet: earth, size: size)
                Image(systemName: "house.fill")
                    .font(.system(size: size * 0.13, weight: .bold))
                    .foregroundStyle(Theme.game)
                    .padding(size * 0.03)
                    .background(Circle().fill(Color.white))
                    .rotationEffect(.degrees(-90))  // el techo apunta hacia afuera de la Tierra
                    .offset(x: -size * 0.5)
            }
            .rotationEffect(.degrees(shownAngle))
            Circle()
                .fill(LinearGradient(colors: [Color.clear, Color.black.opacity(0.75)],
                                     startPoint: UnitPoint(x: 0.45, y: 0.5), endPoint: UnitPoint(x: 0.75, y: 0.5)))
                .frame(width: size, height: size)
                .allowsHitTesting(false)
        }
        .frame(width: size, height: size)
        .contentShape(Circle())
        .gesture(spinDrag(size: size))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(game.isDay ? "La Tierra: en tu casa es de día" : (game.isNight ? "La Tierra: en tu casa es de noche" : "La Tierra: en tu casa atardece"))
        .accessibilityIdentifier("dianoche-tierra")
        .guideTarget("dianoche-tierra")
    }

    private var spinButton: some View {
        Button {
            spin(by: 90, animated: true)
        } label: {
            Label("¡Gira!", systemImage: "arrow.clockwise")
                .font(Theme.title(36))
                .padding(.horizontal, 20)
                .frame(minHeight: 88)
        }
        .buttonStyle(BigButtonStyle(color: Theme.explore))
        .accessibilityIdentifier("dianoche-girar")
        .guideTarget("dianoche-girar")
    }

    /// Girar con el dedo alrededor del centro de la Tierra.
    private func spinDrag(size: CGFloat) -> some Gesture {
        let center = CGPoint(x: size / 2, y: size / 2)
        return DragGesture(minimumDistance: 4)
            .onChanged { value in
                noteTouch()
                let start = atan2(value.startLocation.y - center.y, value.startLocation.x - center.x)
                let now = atan2(value.location.y - center.y, value.location.x - center.x)
                var delta = (now - start) * 180 / .pi
                if delta > 180 { delta -= 360 }
                if delta < -180 { delta += 360 }
                dragDelta = delta
            }
            .onEnded { _ in
                let delta = dragDelta
                dragDelta = 0
                spin(by: delta, animated: false)
            }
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
        Speaker.shared.say(game.mission.ask)
    }

    private func spin(by degrees: Double, animated: Bool) {
        noteTouch()
        guard !game.isComplete, abs(degrees) > 1 else { return }
        let mission = game.mission
        let met = withAnimation(animated && !reduceMotion ? .easeInOut(duration: 0.8) : nil) {
            game.rotate(by: degrees)
        }
        popCount += 1
        guard met else {
            Sounds.play(.pop)
            return
        }
        successCount += 1
        if game.isComplete {
            Sounds.play(.fanfare)
            Speaker.shared.say(mission.done)
            Speaker.shared.queue("¡Lo lograste! Ya sabes por qué hay día y noche.")
        } else {
            Sounds.play(.success)
            Speaker.shared.say(mission.done)
            Speaker.shared.queue(game.mission.ask)
        }
    }

    private func playAgain() {
        noteTouch()
        withAnimation(.easeInOut) {
            game.reset()
        }
        Speaker.shared.say("¡Vamos otra vez!")
        Speaker.shared.queue(game.mission.ask)
    }
}

/// Ventanita de la casa: qué se ve desde ahí (Sol y cielo azul, atardecer naranja o Luna y estrellas).
private struct HouseWindow: View {
    let angle: Double
    let size: CGFloat

    var body: some View {
        let day = DayNightGame.isDay(angle)
        let night = DayNightGame.isNight(angle)
        let sky: Color = day ? Color(red: 0.45, green: 0.75, blue: 1.0)
            : (night ? Color(red: 0.05, green: 0.06, blue: 0.2) : Color(red: 0.98, green: 0.55, blue: 0.3))
        return ZStack {
            RoundedRectangle(cornerRadius: size * 0.12, style: .continuous).fill(sky)
            if day {
                Image(systemName: "sun.max.fill")
                    .font(.system(size: size * 0.45))
                    .foregroundStyle(Theme.gold)
            } else if night {
                Image(systemName: "moon.stars.fill")
                    .font(.system(size: size * 0.45))
                    .foregroundStyle(Color.white)
            } else {
                Image(systemName: "sun.horizon.fill")
                    .font(.system(size: size * 0.45))
                    .foregroundStyle(Theme.gold)
            }
            // marco con cruz, como ventana
            RoundedRectangle(cornerRadius: size * 0.12, style: .continuous)
                .stroke(Color.white, lineWidth: size * 0.05)
            Rectangle().fill(Color.white).frame(width: size * 0.04)
            Rectangle().fill(Color.white).frame(height: size * 0.04)
        }
        .frame(width: size * 1.3, height: size)
        .animation(.easeInOut(duration: 0.4), value: day)
        .animation(.easeInOut(duration: 0.4), value: night)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(day ? "De día" : (night ? "De noche" : "Atardecer"))
        .accessibilityIdentifier("dianoche-ventana")
    }
}

private struct DayNightFinish: View {
    let onAgain: () -> Void

    var body: some View {
        ZStack {
            CelebrationView(game: "dianoche")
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
