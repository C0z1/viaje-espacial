import SwiftUI

/// Paleta y tipografía. Colores inspirados en la paleta "caramelo" (ver DESIGN.md).
enum Theme {
    static let night = Color(red: 0.10, green: 0.10, blue: 0.24)    // #1A1A3E
    static let gold = Color(red: 1.00, green: 0.82, blue: 0.40)     // #FFD166
    static let explore = Color(red: 0.07, green: 0.54, blue: 0.70)  // #118AB2
    static let game = Color(red: 1.00, green: 0.42, blue: 0.42)     // #FF6B6B

    // un color por minijuego en Inicio
    static let quiz = Color(red: 0.61, green: 0.36, blue: 0.90)     // #9B5DE5
    static let memory = Color(red: 0.02, green: 0.65, blue: 0.49)   // #06A77D
    static let jump = Color(red: 0.94, green: 0.28, blue: 0.44)     // #EF476F
    static let jupiter = Color(red: 0.97, green: 0.50, blue: 0.00)  // #F77F00

    static let nightLight = Color(red: 0.18, green: 0.17, blue: 0.33) // #2D2B55
    static let mint = Color(red: 0.02, green: 0.84, blue: 0.63)       // #06D6A0
    static let blush = Color(red: 1.00, green: 0.56, blue: 0.67)      // #FF8FAB

    static func title(_ size: CGFloat) -> Font {
        .system(size: size, weight: .heavy, design: .rounded)
    }

    /// Ruido determinista 0..<1 (mismas estrellas/confeti en cada arranque).
    static func noise(_ n: Int) -> Double {
        let x = sin(Double(n) * 12.9898 + 78.233) * 43758.5453
        return x - floor(x)
    }
}

// MARK: - Fondo de estrellas

struct StarfieldBackground: View {
    init() {}

    fileprivate struct Star {
        let x: Double
        let y: Double
        let radius: Double
        let phase: Double
        let speed: Double
    }

    private static func drawStars(in context: inout GraphicsContext, size: CGSize, time t: Double) {
        let w = Double(size.width)
        let h = Double(size.height)
        for star in stars {
            let alpha = 0.3 + 0.7 * (0.5 + 0.5 * sin(t * star.speed + star.phase))
            let r = star.radius
            let rect = CGRect(x: star.x * w - r, y: star.y * h - r, width: r * 2, height: r * 2)
            context.fill(Path(ellipseIn: rect), with: .color(Color.white.opacity(alpha)))
        }
    }

    private static let stars: [Star] = (0..<90).map { i in
        Star(
            x: Theme.noise(i * 5),
            y: Theme.noise(i * 5 + 1),
            radius: 0.8 + Theme.noise(i * 5 + 2) * 1.8,
            phase: Theme.noise(i * 5 + 3) * 6.28,
            speed: 0.5 + Theme.noise(i * 5 + 4) * 1.2
        )
    }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            LinearGradient(colors: [Theme.night, Theme.nightLight], startPoint: .top, endPoint: .bottom)
            if reduceMotion {
                // estrellas quietas: se dibujan una vez
                Canvas { context, size in
                    StarfieldBackground.drawStars(in: &context, size: size, time: 0)
                }
            } else {
                // 10 fps basta para un titilar lento y ahorra batería
                TimelineView(.animation(minimumInterval: 0.1)) { timeline in
                    Canvas { context, size in
                        StarfieldBackground.drawStars(in: &context, size: size,
                                                      time: timeline.date.timeIntervalSinceReferenceDate)
                    }
                }
            }
        }
        .ignoresSafeArea()
    }
}

// MARK: - Botón caramelo

struct BigButtonStyle: ButtonStyle {
    let color: Color

    init(color: Color) {
        self.color = color
    }

    func makeBody(configuration: Configuration) -> some View {
        let shape = RoundedRectangle(cornerRadius: 28, style: .continuous)
        return configuration.label
            .font(Theme.title(28))
            .foregroundStyle(Color.white)
            .padding(.horizontal, 32)
            .padding(.vertical, 18)
            .frame(minWidth: 64, minHeight: 72)
            .background(shape.fill(color))
            .overlay(alignment: .top) {
                // brillo de caramelo
                Capsule()
                    .fill(Color.white.opacity(0.3))
                    .frame(height: 10)
                    .padding(.horizontal, 22)
                    .padding(.top, 7)
            }
            .overlay(shape.stroke(Color.white.opacity(0.85), lineWidth: 3))
            .contentShape(shape)
            .shadow(color: Color.black.opacity(0.35),
                    radius: configuration.isPressed ? 3 : 10,
                    x: 0,
                    y: configuration.isPressed ? 2 : 7)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

// MARK: - Carita compartida (Sol y planetas)

struct CuteFace: View {
    let size: CGFloat

    var body: some View {
        let eye = max(3, size * 0.11)
        ZStack {
            CuteEye(diameter: eye).offset(x: -size * 0.15, y: -size * 0.04)
            CuteEye(diameter: eye).offset(x: size * 0.15, y: -size * 0.04)
            Ellipse()
                .fill(Theme.blush.opacity(0.65))
                .frame(width: size * 0.13, height: size * 0.07)
                .offset(x: -size * 0.27, y: size * 0.08)
            Ellipse()
                .fill(Theme.blush.opacity(0.65))
                .frame(width: size * 0.13, height: size * 0.07)
                .offset(x: size * 0.27, y: size * 0.08)
            SmileShape()
                .stroke(Color.black.opacity(0.7),
                        style: StrokeStyle(lineWidth: max(1.5, size * 0.04), lineCap: .round))
                .frame(width: size * 0.26, height: size * 0.07)
                .offset(y: size * 0.09)
        }
        .allowsHitTesting(false)
    }
}

private struct CuteEye: View {
    let diameter: CGFloat

    var body: some View {
        Circle()
            .fill(Color.black.opacity(0.8))
            .frame(width: diameter, height: diameter)
            .overlay(
                Circle()
                    .fill(Color.white)
                    .frame(width: diameter * 0.38, height: diameter * 0.38)
                    .offset(x: -diameter * 0.15, y: -diameter * 0.15)
            )
    }
}

struct SmileShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY))
        // control a 2x de alto: la curva toca el borde inferior del rect
        p.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY),
                       control: CGPoint(x: rect.midX, y: rect.minY + rect.height * 2))
        return p
    }
}
