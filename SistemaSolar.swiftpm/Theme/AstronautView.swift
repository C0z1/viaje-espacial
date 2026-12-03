import SwiftUI

/// Astronauta kawaii de cuerpo entero. Frame size x size, sin animación propia.
struct AstronautView: View {
    let size: CGFloat
    let suit: Color

    init(size: CGFloat, suit: Color) {
        self.size = size
        self.suit = suit
    }

    var body: some View {
        ZStack {
            AstronautBackpack(size: size)
            AstronautLimbs(size: size, suit: suit)
            AstronautTorso(size: size, suit: suit)
            AstronautHelmet(size: size)
        }
        .frame(width: size, height: size)
    }
}

private struct AstronautBackpack: View {
    let size: CGFloat

    var body: some View {
        RoundedRectangle(cornerRadius: size * 0.06, style: .continuous)
            .fill(Color(white: 0.72))
            .frame(width: size * 0.46, height: size * 0.34)
            .offset(y: size * 0.12)
    }
}

private struct AstronautLimbs: View {
    let size: CGFloat
    let suit: Color

    var body: some View {
        let s = size
        ZStack {
            // piernas y botas
            Capsule().fill(suit).frame(width: s * 0.13, height: s * 0.2).offset(x: -s * 0.09, y: s * 0.35)
            Capsule().fill(suit).frame(width: s * 0.13, height: s * 0.2).offset(x: s * 0.09, y: s * 0.35)
            Capsule().fill(Color.white).frame(width: s * 0.17, height: s * 0.09).offset(x: -s * 0.1, y: s * 0.44)
            Capsule().fill(Color.white).frame(width: s * 0.17, height: s * 0.09).offset(x: s * 0.1, y: s * 0.44)
            // brazos y guantes
            Capsule().fill(suit).frame(width: s * 0.12, height: s * 0.24)
                .rotationEffect(.degrees(35)).offset(x: -s * 0.22, y: s * 0.14)
            Capsule().fill(suit).frame(width: s * 0.12, height: s * 0.24)
                .rotationEffect(.degrees(-35)).offset(x: s * 0.22, y: s * 0.14)
            Circle().fill(Color.white).frame(width: s * 0.11, height: s * 0.11).offset(x: -s * 0.29, y: s * 0.23)
            Circle().fill(Color.white).frame(width: s * 0.11, height: s * 0.11).offset(x: s * 0.29, y: s * 0.23)
        }
    }
}

private struct AstronautTorso: View {
    let size: CGFloat
    let suit: Color

    var body: some View {
        let s = size
        ZStack {
            RoundedRectangle(cornerRadius: s * 0.1, style: .continuous)
                .fill(suit)
                .frame(width: s * 0.36, height: s * 0.32)
            // panel del pecho con dos botoncitos
            RoundedRectangle(cornerRadius: s * 0.02)
                .fill(Color.white.opacity(0.9))
                .frame(width: s * 0.16, height: s * 0.08)
            HStack(spacing: s * 0.025) {
                Circle().fill(Theme.game).frame(width: s * 0.035, height: s * 0.035)
                Circle().fill(Theme.mint).frame(width: s * 0.035, height: s * 0.035)
            }
        }
        .offset(y: s * 0.18)
    }
}

private struct AstronautHelmet: View {
    let size: CGFloat

    var body: some View {
        let s = size
        ZStack {
            Circle()
                .fill(Color.white)
                .frame(width: s * 0.54, height: s * 0.54)
                .overlay(Circle().stroke(Color(white: 0.8), lineWidth: max(1, s * 0.015)))
            // visor con la cara (piel cálida para que se vea la carita)
            Ellipse()
                .fill(Color(red: 1.0, green: 0.86, blue: 0.72))
                .frame(width: s * 0.42, height: s * 0.34)
                .overlay(Ellipse().stroke(Theme.explore, lineWidth: max(1.5, s * 0.025)))
                .offset(y: s * 0.01)
            CuteFace(size: s * 0.36)
                .offset(y: s * 0.02)
            // reflejo del vidrio
            Capsule()
                .fill(Color.white.opacity(0.6))
                .frame(width: s * 0.1, height: s * 0.04)
                .rotationEffect(.degrees(-30))
                .offset(x: -s * 0.12, y: -s * 0.1)
        }
        .offset(y: -s * 0.17)
    }
}

#Preview {
    ZStack {
        StarfieldBackground()
        HStack(spacing: 24) {
            AstronautView(size: 200, suit: Theme.game)
            AstronautView(size: 120, suit: Theme.explore)
            AstronautView(size: 60, suit: Theme.mint)
        }
    }
}
