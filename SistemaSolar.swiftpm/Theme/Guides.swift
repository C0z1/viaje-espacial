import SwiftUI

// MARK: - Botón de casa (mantener presionado)

/// Botón redondo de 72 pt para volver a Inicio. Hay que dejar el dedo 0.6 s
/// (un anillo dorado se llena); un toque corto solo rebota.
/// Con VoiceOver, la acción por defecto lo activa directo.
struct HomeButton: View {
    let action: () -> Void

    @State private var pressing = false
    @State private var pressStart = Date()
    @State private var fired = 0
    @State private var nudge = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let holdTime = 0.6
    @MainActor private static var lastHint = Date.distantPast

    init(action: @escaping () -> Void) {
        self.action = action
    }

    var body: some View {
        ZStack {
            Circle().fill(Theme.explore)
            Circle().stroke(Color.white.opacity(0.85), lineWidth: 3)
            Image(systemName: "house.fill")
                .font(.system(size: 30, weight: .heavy))
                .foregroundStyle(Color.white)
            Circle()
                .trim(from: 0, to: pressing ? 1 : 0)
                .stroke(Theme.gold, style: StrokeStyle(lineWidth: 7, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .padding(-5)
                .animation(pressing ? .linear(duration: HomeButton.holdTime) : .easeOut(duration: 0.2), value: pressing)
        }
        .frame(width: 72, height: 72)
        .shadow(color: Color.black.opacity(0.35), radius: pressing ? 3 : 8, x: 0, y: pressing ? 2 : 5)
        .scaleEffect(pressing ? 0.95 : 1.0)
        .offset(y: nudge ? -10 : 0)
        .contentShape(Circle())
        .onLongPressGesture(minimumDuration: HomeButton.holdTime,
                            maximumDistance: 30,
                            perform: {
                                fired += 1
                                action()
                            },
                            onPressingChanged: { isPressing in
                                pressingChanged(isPressing)
                            })
        .sensoryFeedback(.impact, trigger: fired)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Inicio")
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier("boton-casa")
        .accessibilityAction {
            action()
        }
    }

    private func pressingChanged(_ isPressing: Bool) {
        pressing = isPressing
        if isPressing {
            pressStart = Date()
            return
        }
        // soltó antes de tiempo: la voz explica (máximo cada 10 s) y rebota para que vea que hay que dejar el dedo
        guard Date().timeIntervalSince(pressStart) < HomeButton.holdTime - 0.05 else { return }
        if Date().timeIntervalSince(HomeButton.lastHint) > 10 {
            HomeButton.lastHint = Date()
            Speaker.shared.say("Deja tu dedito en la casita para volver.")
        }
        guard !reduceMotion else { return }
        withAnimation(.spring(response: 0.2, dampingFraction: 0.4)) {
            nudge = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                nudge = false
            }
        }
    }
}

// MARK: - Mano fantasma

/// Mano que enseña el gesto "tocar aquí, luego allá". Repite 2 veces y se queda invisible.
/// Ocupa todo su contenedor: from/to van en las coordenadas de ese contenedor
/// (ponla en un `.overlay` a pantalla completa).
struct GhostHand: View {
    let from: CGPoint
    let to: CGPoint

    @State private var atTarget = false
    @State private var pressed = false
    @State private var visible = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(from: CGPoint, to: CGPoint) {
        self.from = from
        self.to = to
    }

    var body: some View {
        Image(systemName: "hand.point.up.left.fill")
            .font(.system(size: 56))
            .foregroundStyle(Color.white.opacity(0.85))
            .shadow(color: Color.black.opacity(0.4), radius: 6)
            .scaleEffect(pressed ? 0.8 : 1.0)
            .opacity(visible ? 1 : 0)
            // la punta del dedo (esquina superior izquierda del símbolo) cae sobre el punto
            .offset(x: 22, y: 26)
            .position(atTarget ? to : from)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
            .task {
                await play()
            }
    }

    @MainActor
    private func play() async {
        for _ in 0..<2 {
            if Task.isCancelled { return }
            atTarget = false
            withAnimation(.easeIn(duration: 0.3)) { visible = true }
            await pause(0.5)
            await tap()
            if reduceMotion {
                // sin viaje: desaparece en from y aparece en to
                visible = false
                await pause(0.3)
                atTarget = true
                visible = true
                await pause(0.4)
            } else {
                withAnimation(.easeInOut(duration: 0.9)) { atTarget = true }
                await pause(1.0)
            }
            await tap()
            withAnimation(.easeOut(duration: 0.4)) { visible = false }
            await pause(0.8)
        }
    }

    @MainActor
    private func tap() async {
        withAnimation(.easeInOut(duration: 0.15)) { pressed = true }
        await pause(0.18)
        withAnimation(.easeInOut(duration: 0.15)) { pressed = false }
        await pause(0.25)
    }

    private func pause(_ seconds: Double) async {
        try? await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
    }
}

#Preview {
    ZStack {
        StarfieldBackground()
        GhostHand(from: CGPoint(x: 100, y: 500), to: CGPoint(x: 300, y: 200))
        HomeButton(action: {})
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .padding(24)
    }
}
