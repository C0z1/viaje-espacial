import SwiftUI

/// Posición de los objetivos de la mano fantasma, por nombre (normalmente el accessibilityIdentifier).
struct GuideTargetsKey: PreferenceKey {
    static var defaultValue: [String: Anchor<CGRect>] { [:] }

    static func reduce(value: inout [String: Anchor<CGRect>], nextValue: () -> [String: Anchor<CGRect>]) {
        value.merge(nextValue()) { _, new in new }
    }
}

extension View {
    /// Marca esta vista como posible origen/destino de la mano fantasma.
    func guideTarget(_ name: String) -> some View {
        anchorPreference(key: GuideTargetsKey.self, value: .bounds) { [name: $0] }
    }

    /// Dibuja `GhostHand` de un objetivo a otro (si ambos existen). Cambiar `id` repite la demostración.
    @MainActor
    func ghostHand(from: String?, to: String?, id: Int, visible: Bool) -> some View {
        overlayPreferenceValue(GuideTargetsKey.self) { anchors in
            GeometryReader { proxy in
                if visible, let from, let to, let a = anchors[from], let b = anchors[to] {
                    GhostHand(
                        from: CGPoint(x: proxy[a].midX, y: proxy[a].midY),
                        to: CGPoint(x: proxy[b].midX, y: proxy[b].midY)
                    )
                    .id(id)
                }
            }
            .allowsHitTesting(false)
        }
    }
}
