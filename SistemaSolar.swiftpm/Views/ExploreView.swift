import Combine
import SwiftUI

@MainActor
struct ExploreView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selected: Planet?
    @State private var currentFact = ""
    @State private var factQueues: [Int: [String]] = [:]
    @State private var lastTappedID: Int?
    @State private var tapStreak = 0
    @State private var spins = 0
    @State private var popCount = 0
    @State private var idle = IdleGuide()
    @State private var handID = 0
    @State private var showHand = false
    @State private var clock = OrbitClock()

    private let ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            StarfieldBackground()
            GeometryReader { geo in
                OrbitSystem(
                    size: geo.size,
                    clock: clock,
                    paused: selected != nil,
                    handID: showHand ? handID : nil,
                    onTouch: { noteTouch() },
                    onSun: { sunTapped() },
                    onPlanet: { planetTapped($0) }
                )
            }
            if let planet = selected {
                PlanetCard(
                    planet: planet,
                    fact: currentFact,
                    spins: spins,
                    onPlanet: { planetTapped(planet) },
                    onClose: { close() }
                )
                .transition(.scale(scale: 0.6).combined(with: .opacity))
                .zIndex(1)
            }
        }
        .overlay(alignment: .topLeading) {
            HomeButton { dismiss() }
                .padding(16)
        }
        .navigationTitle("Explorar")
        .toolbar(.hidden, for: .navigationBar)
        .sensoryFeedback(.impact, trigger: popCount)
        .onAppear {
            idle.touched()
            Speaker.shared.say("¡A explorar! Toca un planeta o el Sol para conocerlo.")
        }
        .onDisappear { Speaker.shared.stop() }
        .onReceive(ticker) { now in tick(now) }
    }

    // MARK: Acciones

    private func noteTouch() {
        idle.touched()
        showHand = false
    }

    private func tick(_ now: Date) {
        if selected != nil {
            idle.touched(at: now)  // con la tarjeta abierta no hay recordatorios
            return
        }
        guard idle.shouldRemind(at: now) else { return }
        handID += 1  // id nuevo = la mano vuelve a empezar su demostración
        showHand = true
        Speaker.shared.say("Toca un planeta para conocerlo. ¡Mira, así!")
    }

    private func sunTapped() {
        noteTouch()
        lastTappedID = nil
        Sounds.play(.pop)
        popCount += 1
        Speaker.shared.say("¡Soy el Sol! Soy una estrella, la más cerquita de ti, y les doy luz y calorcito a todos los planetas.")
    }

    private func planetTapped(_ planet: Planet) {
        noteTouch()
        Sounds.play(.pop)
        popCount += 1
        Passport.visit(planet)
        if lastTappedID == planet.id {
            tapStreak += 1
        } else {
            lastTappedID = planet.id
            tapStreak = 1
        }
        if selected?.id != planet.id {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.7)) {
                selected = planet
            }
        }
        if tapStreak >= 3 {
            tapStreak = 0
            withAnimation(.spring(response: 0.8, dampingFraction: 0.6)) {
                spins += 1
            }
            Speaker.shared.say("¡Jijiji, me haces cosquillas!", as: planet)
            return
        }
        currentFact = nextFact(for: planet)
        Speaker.shared.say(currentFact, as: planet)
    }

    /// Rota los datos del planeta sin repetir hasta agotarlos.
    private func nextFact(for planet: Planet) -> String {
        var queue = factQueues[planet.id] ?? []
        if queue.isEmpty {
            queue = planet.facts.shuffled()
            if queue.count > 1 && queue.first == currentFact {
                queue.append(queue.removeFirst())  // que el nuevo ciclo no empiece con el que acaba de oír
            }
        }
        let fact = queue.removeFirst()
        factQueues[planet.id] = queue
        return fact
    }

    private func close() {
        noteTouch()
        withAnimation(.easeOut(duration: 0.25)) {
            selected = nil
        }
    }
}

/// "Tiempo de órbita" acumulado: al cambiar la velocidad (dedo en pantalla, pausa) no hay saltos.
/// Es una clase sin observar a propósito: se actualiza al dibujar sin provocar otro dibujo.
private final class OrbitClock {
    private(set) var orbitTime: Double = 0
    private var last: Date?

    func advance(to date: Date, speed: Double) -> Double {
        if let last {
            // tope de 0.1 s: tras una pausa se reanuda donde se quedó
            orbitTime += min(max(date.timeIntervalSince(last), 0), 0.1) * speed
        }
        last = date
        return orbitTime
    }
}

/// Más lejos = más lento: Mercurio da la vuelta en ~10 s, Neptuno en ~66 s (a velocidad normal).
private func orbitAngle(_ planet: Planet, time: Double) -> Double {
    let period = 2.0 + 8.0 * Double(planet.id)
    let phase = Double(planet.id) * 0.9
    return time * 2 * Double.pi / period + phase
}

/// Sol al centro y 8 órbitas elípticas que aprovechan el ancho en iPad horizontal.
private struct OrbitSystem: View {
    let size: CGSize
    let clock: OrbitClock
    let paused: Bool
    let handID: Int?
    let onTouch: () -> Void
    let onSun: () -> Void
    let onPlanet: (Planet) -> Void

    @GestureState private var isTouching = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var center: CGPoint { CGPoint(x: size.width / 2, y: size.height / 2) }
    private var scale: CGFloat { max(0.6, min(size.width, size.height) / 700) }
    private var sunSize: CGFloat { 90 * scale }
    private var speed: Double { (reduceMotion ? 0.25 : 1.0) * (isTouching ? 0.2 : 1.0) }

    var body: some View {
        ZStack {
            ForEach(Planet.all) { planet in
                Ellipse()
                    .stroke(Color.white.opacity(0.15), lineWidth: 1.5)
                    .frame(width: radiusX(planet) * 2, height: radiusY(planet) * 2)
                    .position(center)
            }
            SunView(size: sunSize)
                .frame(width: max(64, sunSize), height: max(64, sunSize))
                .contentShape(Circle())
                .onTapGesture(perform: onSun)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Sol")
                .accessibilityAddTraits(.isButton)
                .accessibilityIdentifier("sol")
                .position(center)
            TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: paused)) { timeline in
                MovingPlanets(
                    time: clock.advance(to: timeline.date, speed: speed),
                    center: center,
                    scale: scale,
                    radiusX: radiusX,
                    radiusY: radiusY,
                    onPlanet: onPlanet
                )
            }
            if let handID {
                GhostHand(from: center, to: position(of: Planet.all[7], time: clock.orbitTime))
                    .id(handID)
            }
        }
        .frame(width: size.width, height: size.height)
        .contentShape(Rectangle())  // también cuenta el dedo en el espacio vacío
        // Mientras el dedo está en pantalla las órbitas frenan a 20 % (no bloquea los toques de los planetas).
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .updating($isTouching) { _, state, _ in state = true }
                .onChanged { _ in onTouch() }
        )
    }

    private func position(of planet: Planet, time: Double) -> CGPoint {
        let a = orbitAngle(planet, time: time)
        return CGPoint(
            x: center.x + radiusX(planet) * CGFloat(cos(a)),
            y: center.y + radiusY(planet) * CGFloat(sin(a))
        )
    }

    private func step(_ planet: Planet) -> CGFloat {
        CGFloat(planet.id - 1) / 7
    }

    private func radiusX(_ planet: Planet) -> CGFloat {
        let minR = sunSize / 2 + 34 * scale
        let maxR = size.width / 2 - 36
        return minR + (maxR - minR) * step(planet)
    }

    private func radiusY(_ planet: Planet) -> CGFloat {
        let minR = sunSize / 2 + 30 * scale
        let maxR = size.height / 2 - 36
        return minR + (max(maxR, minR) - minR) * step(planet)
    }
}

private struct MovingPlanets: View {
    let time: Double
    let center: CGPoint
    let scale: CGFloat
    let radiusX: (Planet) -> CGFloat
    let radiusY: (Planet) -> CGFloat
    let onPlanet: (Planet) -> Void

    var body: some View {
        ZStack {
            // Interiores al final = encima: sus áreas de 88 pt no quedan tapadas por las exteriores.
            ForEach(Planet.all.reversed()) { planet in
                let drawn = (22 + 26 * planet.relativeSize) * scale
                let hit = max(88, drawn)
                let a = orbitAngle(planet, time: time)
                PlanetView(planet: planet, size: drawn)
                    .frame(width: hit, height: hit)
                    .contentShape(Circle())
                    .onTapGesture { onPlanet(planet) }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(planet.name)
                    .accessibilityAddTraits(.isButton)
                    .accessibilityIdentifier("planeta-\(planet.id)")
                    .position(
                        x: center.x + radiusX(planet) * CGFloat(cos(a)),
                        y: center.y + radiusY(planet) * CGFloat(sin(a))
                    )
            }
        }
    }
}

@MainActor
private struct PlanetCard: View {
    let planet: Planet
    let fact: String
    let spins: Int
    let onPlanet: () -> Void
    let onClose: () -> Void
    @Environment(\.verticalSizeClass) private var verticalSizeClass

    private var isCompact: Bool { verticalSizeClass == .compact }

    var body: some View {
        ZStack {
            Color.black.opacity(0.55)
                .ignoresSafeArea()
                .onTapGesture(perform: onClose)
            // Si no cabe (iPhone horizontal), la tarjeta se desplaza y la X queda fija arriba.
            ViewThatFits(in: .vertical) {
                card.padding(24)
                ScrollView {
                    card.padding(24)
                }
            }
            .overlay(alignment: .topTrailing) {
                closeButton
            }
        }
    }

    private var closeButton: some View {
        Button(action: onClose) {
            Image(systemName: "xmark.circle.fill")
                .font(.system(size: 48))
                .foregroundStyle(.white)
                .frame(width: 72, height: 72)
                .contentShape(Rectangle())
        }
        .accessibilityLabel("Cerrar")
        .accessibilityIdentifier("cerrar-tarjeta")
        .padding(24)
    }

    private var card: some View {
        VStack(spacing: isCompact ? 10 : 18) {
            // Tocar el planeta grande = otro dato; 3 veces seguidas = cosquillas.
            PlanetView(planet: planet, size: isCompact ? 120 : 200)
                .rotationEffect(.degrees(Double(spins) * 360))
                .frame(width: isCompact ? 150 : 240, height: isCompact ? 130 : 220)
                .contentShape(Circle())
                .onTapGesture(perform: onPlanet)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(planet.name)
                .accessibilityAddTraits(.isButton)
            Text(planet.name)
                .font(Theme.title(isCompact ? 36 : 48))
                .foregroundStyle(Theme.gold)
            Text(fact)
                .font(.title2)
                .multilineTextAlignment(.center)
                .foregroundStyle(.white)
                .fixedSize(horizontal: false, vertical: true)
            Button {
                Speaker.shared.say(fact, as: planet)
            } label: {
                Image(systemName: "speaker.wave.2.fill")
                    .font(.system(size: 32))
                    .frame(width: 72, height: 72)
            }
            .buttonStyle(BigButtonStyle(color: Theme.explore))
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("tarjeta-planeta")
        .padding(isCompact ? 20 : 32)
        .padding(.horizontal, isCompact ? 40 : 0)
        .frame(maxWidth: 560)
        .background(
            RoundedRectangle(cornerRadius: 36)
                .fill(Theme.night)
                .shadow(color: planet.color.opacity(0.6), radius: 30)
        )
    }
}
