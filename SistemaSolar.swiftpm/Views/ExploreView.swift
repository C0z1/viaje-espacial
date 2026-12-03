import SwiftUI

@MainActor
struct ExploreView: View {
    @State private var selected: Planet?

    var body: some View {
        ZStack {
            StarfieldBackground()
            GeometryReader { geo in
                OrbitSystem(
                    size: geo.size,
                    onSun: { sunTapped() },
                    onPlanet: { planetTapped($0) }
                )
            }
            if let planet = selected {
                PlanetCard(planet: planet, onClose: { close() })
                    .transition(.scale(scale: 0.6).combined(with: .opacity))
                    .zIndex(1)
            }
        }
        .navigationTitle("Explorar")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { Speaker.shared.say("¡A explorar! Toca un planeta o el Sol para conocerlo.") }
        .onDisappear { Speaker.shared.stop() }
    }

    private func sunTapped() {
        Speaker.shared.say("¡Soy el Sol! Soy una estrella, la más cerquita de ti, y les doy luz y calorcito a todos los planetas.")
    }

    private func planetTapped(_ planet: Planet) {
        withAnimation(.spring(response: 0.45, dampingFraction: 0.7)) {
            selected = planet
        }
        Speaker.shared.say(planet.fact)
    }

    private func close() {
        withAnimation(.easeOut(duration: 0.25)) {
            selected = nil
        }
    }
}

/// Sol al centro y 8 órbitas elípticas que aprovechan el ancho en iPad horizontal.
private struct OrbitSystem: View {
    let size: CGSize
    let onSun: () -> Void
    let onPlanet: (Planet) -> Void

    private var center: CGPoint { CGPoint(x: size.width / 2, y: size.height / 2) }
    private var scale: CGFloat { max(0.6, min(size.width, size.height) / 700) }
    private var sunSize: CGFloat { 90 * scale }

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
            TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
                MovingPlanets(
                    time: timeline.date.timeIntervalSinceReferenceDate,
                    center: center,
                    scale: scale,
                    radiusX: radiusX,
                    radiusY: radiusY,
                    onPlanet: onPlanet
                )
            }
        }
        .frame(width: size.width, height: size.height)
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
            // Interiores al final = encima: sus áreas de 64 pt no quedan tapadas por las exteriores.
            ForEach(Planet.all.reversed()) { planet in
                let drawn = (22 + 26 * planet.relativeSize) * scale
                let hit = max(64, drawn)
                let a = angle(planet)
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

    /// Más lejos = más lento: Mercurio da la vuelta en ~10 s, Neptuno en ~66 s.
    private func angle(_ planet: Planet) -> Double {
        let period = 2.0 + 8.0 * Double(planet.id)
        let phase = Double(planet.id) * 0.9
        return time * 2 * Double.pi / period + phase
    }
}

@MainActor
private struct PlanetCard: View {
    let planet: Planet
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
            PlanetView(planet: planet, size: isCompact ? 120 : 200)
                .frame(width: isCompact ? 150 : 240, height: isCompact ? 130 : 220)
            Text(planet.name)
                .font(Theme.title(isCompact ? 36 : 48))
                .foregroundStyle(Theme.gold)
            Text(planet.fact)
                .font(.title2)
                .multilineTextAlignment(.center)
                .foregroundStyle(.white)
                .fixedSize(horizontal: false, vertical: true)
            Button {
                Speaker.shared.say(planet.fact)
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
