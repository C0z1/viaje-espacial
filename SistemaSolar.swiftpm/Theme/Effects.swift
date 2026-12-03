import SwiftUI

// MARK: - Sol

struct SunView: View {
    let size: CGFloat
    @State private var pulse = false
    @State private var spin = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(size: CGFloat) {
        self.size = size
    }

    var body: some View {
        ZStack {
            // halo pulsante (se sale del frame a propósito)
            Circle()
                .fill(RadialGradient(colors: [Theme.gold.opacity(0.55), Theme.gold.opacity(0)],
                                     center: .center,
                                     startRadius: size * 0.3,
                                     endRadius: size * 0.8))
                .frame(width: size * 1.6, height: size * 1.6)
                .scaleEffect(reduceMotion ? 1.0 : (pulse ? 1.08 : 0.92))
                .animation(reduceMotion ? nil : .easeInOut(duration: 2).repeatForever(autoreverses: true), value: pulse)
            SunRays(size: size)
                .rotationEffect(.degrees(spin && !reduceMotion ? 360 : 0))
                .animation(reduceMotion ? nil : .linear(duration: 40).repeatForever(autoreverses: false), value: spin)
            Circle()
                .fill(RadialGradient(colors: [Color(red: 1.0, green: 0.93, blue: 0.6), Theme.gold, Color(red: 1.0, green: 0.6, blue: 0.2)],
                                     center: UnitPoint(x: 0.4, y: 0.35),
                                     startRadius: 0,
                                     endRadius: size * 0.6))
                .frame(width: size * 0.8, height: size * 0.8)
            CuteFace(size: size * 0.8)
        }
        .frame(width: size, height: size)
        .onAppear {
            // animación acotada a cada modificador: withAnimation aquí arrastraba el push de NavigationStack
            guard !reduceMotion else { return }
            pulse = true
            spin = true
        }
    }
}

private struct SunRays: View {
    let size: CGFloat

    var body: some View {
        ZStack {
            ForEach(0..<12, id: \.self) { i in
                Capsule()
                    .fill(Theme.gold)
                    .frame(width: size * 0.07, height: size * 0.14)
                    .offset(y: -size * 0.47)
                    .rotationEffect(.degrees(Double(i) * 30))
            }
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Celebración

struct CelebrationView: View {
    /// Clave del juego en `Passport.games`: al aparecer, el niño gana una estampa.
    let game: String?
    @State private var burst = false
    @State private var fall = false
    @State private var stamped = false
    @AppStorage(Passport.suitKey) private var suit = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(game: String? = nil) {
        self.game = game
    }

    private static let pieces: [ConfettiPiece] = (0..<70).map { ConfettiPiece(index: $0) }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(CelebrationView.pieces, id: \.id) { piece in
                    ConfettiPieceView(piece: piece, burst: burst, fall: fall, still: reduceMotion, area: geo.size)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .ignoresSafeArea()
        .overlay {
            // el astronauta del niño festeja con su estampa
            ZStack(alignment: .topTrailing) {
                AstronautView(size: 170, suit: Passport.suit(suit))
                    .rotationEffect(.degrees(burst && !reduceMotion ? -8 : 0))
                if game != nil {
                    Image(systemName: "star.circle.fill")
                        .font(.system(size: 64))
                        .foregroundStyle(Theme.gold, Theme.night)
                        .scaleEffect(burst ? 1 : 0.2)
                        .offset(x: 20, y: -10)
                }
            }
            .offset(y: -60)
            .accessibilityHidden(true)
        }
        .allowsHitTesting(false)
        .onAppear {
            if let game, !stamped {
                stamped = true
                Passport.stamp(game)
            }
            if reduceMotion {
                // sin vuelo: las piezas aparecen en su lugar y se desvanecen
                withAnimation(.easeIn(duration: 0.3)) {
                    burst = true
                }
                withAnimation(.easeOut(duration: 1.0).delay(1.5)) {
                    fall = true
                }
            } else {
                withAnimation(.spring(response: 0.7, dampingFraction: 0.7)) {
                    burst = true
                }
                withAnimation(.easeIn(duration: 2.4).delay(0.8)) {
                    fall = true
                }
            }
        }
    }
}

fileprivate struct ConfettiPiece {
    static let colors: [Color] = [Theme.game, Theme.gold, Theme.mint, Theme.explore, Theme.blush, Color.white]

    let id: Int
    let angle: Double      // radianes
    let distance: CGFloat  // fracción del lado corto de la pantalla
    let size: CGFloat
    let spin: Double       // grados
    let kind: Int          // 0 círculo, 1 tira, 2 estrella
    let color: Color

    init(index: Int) {
        let n = index * 7 + 1000
        id = index
        angle = Theme.noise(n) * 2 * Double.pi
        distance = CGFloat(0.15 + Theme.noise(n + 1) * 0.45)
        size = CGFloat(10 + Theme.noise(n + 2) * 16)
        spin = (Theme.noise(n + 3) - 0.5) * 720
        kind = index % 3
        color = ConfettiPiece.colors[Int(Theme.noise(n + 4) * 6) % 6]
    }
}

fileprivate struct ConfettiPieceView: View {
    let piece: ConfettiPiece
    let burst: Bool
    let fall: Bool
    let still: Bool   // Reducir movimiento: posición fija, solo cambia la opacidad
    let area: CGSize

    var body: some View {
        let reach = min(area.width, area.height) * piece.distance
        let out = burst || still
        let dx = out ? CGFloat(cos(piece.angle)) * reach : 0
        let dy = out ? CGFloat(sin(piece.angle)) * reach : 0
        let dropping = fall && !still
        let shown = still ? (burst && !fall) : !fall
        shape
            .frame(width: piece.size, height: piece.kind == 1 ? piece.size * 0.5 : piece.size)
            .rotationEffect(.degrees(out ? piece.spin : 0))
            .rotationEffect(.degrees(dropping ? piece.spin : 0))
            .scaleEffect(out ? 1.0 : 0.1)
            .offset(x: dx, y: dy)
            .offset(y: dropping ? area.height * 0.5 : 0)
            .opacity(shown ? 1 : 0)
    }

    @ViewBuilder
    private var shape: some View {
        switch piece.kind {
        case 0:
            Circle().fill(piece.color)
        case 1:
            RoundedRectangle(cornerRadius: 3).fill(piece.color)
        default:
            CandyStar().fill(piece.color)
        }
    }
}

struct CandyStar: Shape {
    func path(in rect: CGRect) -> Path {
        let c = CGPoint(x: rect.midX, y: rect.midY)
        let outer = min(rect.width, rect.height) / 2
        let inner = outer * 0.45
        var p = Path()
        for i in 0..<10 {
            let r: CGFloat = i % 2 == 0 ? outer : inner
            let a = Double(i) * Double.pi / 5 - Double.pi / 2
            let pt = CGPoint(x: c.x + r * CGFloat(cos(a)), y: c.y + r * CGFloat(sin(a)))
            if i == 0 {
                p.move(to: pt)
            } else {
                p.addLine(to: pt)
            }
        }
        p.closeSubpath()
        return p
    }
}
