import SwiftUI
import UIKit

/// Own sheet container, no LNPopup. Hosts tabs + docked mini bar +
/// fullscreen sheet on a single SheetState clock.
///
/// progress p: 0 = docked capsule, 1 = fullscreen.
/// - Sheet slides up with p and is clipped to the glass rect, so content and
///   glass always agree by construction (the desync class of bugs is gone).
/// - ONE glass view morphs capsule <-> fullscreen behind the content. No
///   begin/end lifecycle, no handoff, no z-fighting.
/// - Drag on the sheet scrubs progress 1:1 (finger owns the clock, including
///   debug); release continues with a spring. Inner scrolls (queue list) win
///   touches where they handle them.
struct SheetContainer<Tabs: View, Mini: View, Sheet: View>: View {
    @ObservedObject var state: SheetState
    let tabs: () -> Tabs
    let mini: () -> Mini
    let sheet: () -> Sheet
    /// Progress when the current drag landed (nil = no active drag).
    @State private var dragStart: CGFloat?

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let bottomPad = geo.safeAreaInsets.bottom + 49 + 8
            let dockTop = h - bottomPad - 48
            // Shaped morph: fullscreen late, capsule at rest (same feel as the
            // measured flight; GlassMorph is the shared math).
            let s = GlassMorph.shaped(state.progress, dismissing: false)
            let gx = 9 * (1 - s)
            let gy = dockTop * (1 - s)
            let gw = 372 + (w - 372) * s
            let gh = 48 + (h - 48) * s
            let gr = GlassMorph.radius(state.progress, dismissing: false)
            // Sheet travel: fully below screen at rest, edge-to-edge at open.
            let sheetY = (1 - state.progress) * h

            ZStack {
                tabs()

                // Docked mini bar: gone once the sheet takes over.
                mini()
                    .frame(width: 372, height: 48)
                    .opacity(state.progress < 0.4 ? 1 - min(max(state.progress * 2.5, 0), 1) : 0)
                    .allowsHitTesting(state.progress < 0.1)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                    .padding(.bottom, bottomPad)

                // The sheet: one glass + content clipped to it.
                ZStack {
                    GlassMorphView(cornerRadius: gr)
                        .frame(width: gw, height: gh)
                        .position(x: gx + gw / 2, y: gy + gh / 2)
                        .opacity(state.progress > 0.98 ? 0 : 1)
                    sheet()
                        .frame(width: w, height: h)
                        .clipShape(RoundedRectangle(cornerRadius: gr, style: .continuous))
                        .frame(width: gw, height: gh)
                        .position(x: gx + gw / 2, y: gy + gh / 2)
                }
                .offset(y: sheetY)
                .allowsHitTesting(state.progress > 0.02)
                .gesture(
                    DragGesture(minimumDistance: 8)
                        .onChanged { g in
                            // Anchor on landing: mid-flight grabs continue
                            // from here instead of jumping.
                            if dragStart == nil { dragStart = state.progress }
                            state.scrub(from: dragStart ?? state.progress,
                                        translation: g.translation.height, travel: h)
                        }
                        .onEnded { g in
                            dragStart = nil
                            state.release(dragVelocity: g.predictedEndTranslation.height > g.translation.height ? 800 : -800, travel: h)
                        }
                )
            }
            .frame(width: w, height: h)
        }
        .ignoresSafeArea()
    }
}

/// One interactive liquid-glass view. Plain UIKit: a single UIGlassEffect
/// needs no container (containers only merge MULTIPLE elements).
private struct GlassMorphView: UIViewRepresentable {
    var cornerRadius: CGFloat

    func makeUIView(context: Context) -> UIVisualEffectView {
        let v: UIVisualEffectView
        if #available(iOS 26.0, *) {
            let g = UIGlassEffect()
            g.isInteractive = true
            v = UIVisualEffectView(effect: g)
        } else {
            v = UIVisualEffectView(effect: UIBlurEffect(style: .systemMaterial))
        }
        v.clipsToBounds = true
        v.layer.cornerCurve = .continuous
        v.isUserInteractionEnabled = false
        return v
    }

    func updateUIView(_ v: UIVisualEffectView, context: Context) {
        v.layer.cornerRadius = cornerRadius
    }
}
