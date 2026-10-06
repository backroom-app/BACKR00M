import SwiftUI

/// Cutoff-box geometry as a pure function of progress. Ported from rounds
/// 32-44 (SharedGlassController.apply) into the own-sheet world: identical
/// envelopes, fed by the spring-driven SheetState progress instead of
/// display-link samples, so the tail can never starve again.
struct GlassBox {
    var rect: CGRect
    var radius: CGFloat
    var rimAlpha: CGFloat
    var barOffsetY: CGFloat
}

/// Local lerp (PopupTransition's is file-private).
private func glassLerp(_ a: CGFloat, _ b: CGFloat, _ t: CGFloat) -> CGFloat {
    a + (b - a) * t
}

enum GlassLayout {
    static func box(p: CGFloat, dismissing: Bool,
                    W: CGFloat, H: CGFloat, dockTop: CGFloat,
                    capsule: CGRect) -> GlassBox {
        if !dismissing {
            let s = GlassMorph.shaped(p, dismissing: false)
            let r = CGRect(x: capsule.minX * (1 - s),
                           y: dockTop * (1 - s),
                           width: capsule.width + (W - capsule.width) * s,
                           height: capsule.height + (H - capsule.height) * s)
            return GlassBox(rect: r,
                            radius: GlassMorph.radius(p, dismissing: false),
                            rimAlpha: 0, barOffsetY: 0)
        }
        // Dismissal: the sheet's top rides 1:1, the landing pulls top/bottom
        // to the capsule through the tail, the stretch elongates below.
        let landing = GlassMorph.landing(p)
        let stretch = GlassMorph.stretch(p)
        let sx = GlassMorph.settleX(p)
        let top = (1 - p) * H
        let topEdge = glassLerp(top, capsule.minY, landing)
        let bottom = glassLerp(H, capsule.maxY, landing) + stretch
        let height = max(bottom - topEdge, 0)
        // Cutoff box: 2x bar hanging from the blur top, converged via boxMix.
        let cutoffH = capsule.height * 2
        let targetH = cutoffH + stretch + (capsule.height - cutoffH) * (1 - sx)
        let bt = GlassMorph.boxMix(p)
        let glassH = max(height - (height - targetH) * bt, 0)
        // Width: full through the descent, late fast collapse (round 42 —
        // keyed to landing, never to a position the top can't reach).
        let inset0 = max((W - capsule.width) / 2, 0)
        let widthShaped = 1 - landing
        let kick = GlassMorph.widthKick(p) * (1 - widthShaped)
        let inset = glassLerp(inset0, 0, widthShaped) + kick
        let width = max(W - inset * 2, 0)
        let rect = CGRect(x: inset, y: topEdge, width: width, height: glassH)
        return GlassBox(rect: rect,
                        radius: GlassMorph.radius(p, dismissing: true),
                        rimAlpha: bt * 0.6,
                        barOffsetY: GlassMorph.barThrow(p))
    }
}

/// Shared morph namespace: the mini art and the fullscreen art are one
/// element (matchedGeometry). Threaded via environment so popupContent
/// needs no init change.
struct MorphNamespaceKey: EnvironmentKey {
    static let defaultValue: Namespace.ID? = nil
}

extension EnvironmentValues {
    var morphNamespace: Namespace.ID? {
        get { self[MorphNamespaceKey.self] }
        set { self[MorphNamespaceKey.self] = newValue }
    }
}
