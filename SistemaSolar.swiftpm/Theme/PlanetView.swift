import SwiftUI

/// Planeta dibujado con formas. El frame es siempre size x size.
struct PlanetView: View {
    let planet: Planet
    let size: CGFloat

    init(planet: Planet, size: CGFloat) {
        self.planet = planet
        self.size = size
    }

    /// Con anillos la esfera se achica para que el anillo quepa en el frame.
    private var diameter: CGFloat {
        planet.hasRings ? size * 0.62 : size
    }

    var body: some View {
        ZStack {
            if planet.hasRings {
                PlanetRing(planet: planet, size: size, front: false)
            }
            PlanetSphere(planet: planet, diameter: diameter)
            if planet.hasRings {
                PlanetRing(planet: planet, size: size, front: true)
            }
        }
        .frame(width: size, height: size)
    }
}

private struct PlanetSphere: View {
    let planet: Planet
    let diameter: CGFloat

    var body: some View {
        ZStack {
            PlanetSurface(planet: planet, diameter: diameter)
                .clipShape(Circle())
            CuteFace(size: diameter)
        }
        .frame(width: diameter, height: diameter)
        .shadow(color: planet.color.opacity(0.45), radius: diameter * 0.08)
    }
}

private struct PlanetSurface: View {
    let planet: Planet
    let diameter: CGFloat

    var body: some View {
        let d = diameter
        ZStack {
            Circle()
                .fill(RadialGradient(colors: [planet.color, planet.accent],
                                     center: UnitPoint(x: 0.35, y: 0.3),
                                     startRadius: 0,
                                     endRadius: d * 0.8))
            if planet.id == 5 || planet.id == 6 {
                PlanetBands(color: planet.accent, diameter: d)
            }
            if planet.id == 5 {
                // gran mancha roja
                Ellipse()
                    .fill(Color(red: 0.80, green: 0.35, blue: 0.25).opacity(0.8))
                    .frame(width: d * 0.2, height: d * 0.11)
                    .offset(x: d * 0.2, y: d * 0.24)
            }
            if planet.id == 3 {
                EarthContinents(color: planet.accent, diameter: d)
            }
            // brillo arriba a la izquierda
            Circle()
                .fill(RadialGradient(colors: [Color.white.opacity(0.55), Color.white.opacity(0)],
                                     center: .center,
                                     startRadius: 0,
                                     endRadius: d * 0.22))
                .frame(width: d * 0.45, height: d * 0.45)
                .offset(x: -d * 0.2, y: -d * 0.22)
        }
        .frame(width: d, height: d)
    }
}

private struct PlanetBands: View {
    let color: Color
    let diameter: CGFloat

    var body: some View {
        VStack(spacing: diameter * 0.09) {
            ForEach(0..<5, id: \.self) { i in
                Capsule()
                    .fill(color.opacity(i % 2 == 0 ? 0.55 : 0.35))
                    .frame(height: diameter * 0.07)
            }
        }
        .frame(width: diameter * 1.1)
        .rotationEffect(.degrees(-8))
    }
}

private struct EarthContinents: View {
    let color: Color
    let diameter: CGFloat

    var body: some View {
        let d = diameter
        ZStack {
            Ellipse()
                .fill(color)
                .frame(width: d * 0.38, height: d * 0.26)
                .rotationEffect(.degrees(-25))
                .offset(x: -d * 0.24, y: -d * 0.2)
            Ellipse()
                .fill(color)
                .frame(width: d * 0.3, height: d * 0.42)
                .rotationEffect(.degrees(15))
                .offset(x: d * 0.3, y: d * 0.18)
            Ellipse()
                .fill(color)
                .frame(width: d * 0.22, height: d * 0.14)
                .offset(x: -d * 0.12, y: d * 0.36)
            // casquete polar
            Ellipse()
                .fill(Color.white.opacity(0.85))
                .frame(width: d * 0.4, height: d * 0.12)
                .offset(y: -d * 0.48)
        }
    }
}

private struct PlanetRing: View {
    let planet: Planet
    let size: CGFloat
    let front: Bool

    var body: some View {
        let gradient = LinearGradient(colors: [planet.accent, planet.color, Color.white.opacity(0.9), planet.color, planet.accent],
                                      startPoint: .leading,
                                      endPoint: .trailing)
        // trim 0...0.5 = mitad inferior de la elipse (la que pasa por delante)
        Ellipse()
            .trim(from: front ? 0 : 0.5, to: front ? 0.5 : 1)
            .stroke(gradient, style: StrokeStyle(lineWidth: size * 0.07, lineCap: .round))
            .frame(width: size * 0.92, height: size * 0.3)
            .rotationEffect(.degrees(-15))
            .allowsHitTesting(false)
    }
}

#Preview {
    ZStack {
        StarfieldBackground()
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 24)], spacing: 24) {
            ForEach(Planet.all, id: \.id) { planet in
                PlanetView(planet: planet, size: 50 + 90 * planet.relativeSize)
            }
        }
        .padding()
    }
}
