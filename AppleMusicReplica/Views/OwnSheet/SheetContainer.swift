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
/// Non-generic on purpose: concrete AnyView members keep every call-site
/// check independent (the generic version timed out the body solver under
/// the tab + sheet closures). Callers wrap once.
struct SheetContainer: View {
    @ObservedObject var state: SheetState
    let tabs: AnyView
    let mini: AnyView
    let sheet: AnyView
    /// Progress when the current drag landed (nil = no active drag).
    @State private var dragStart: CGFloat?
    /// Shared morph namespace for mini art <-> fullscreen art.
    @Namespace private var morphNS

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let bottomPad: CGFloat = geo.safeAreaInsets.bottom + 49 + 8
            let dockTop = h - bottomPad - 48
            // Full tail choreography (rounds 32-44), evaluated live from the
            // spring-driven progress — no sampling, so the tail always gets
            // its frames. Dismissal bounces; opening morphs symmetric.
            let p = state.progress
            // Direction of travel only — never derive from open/dock rest
            // state (that misclassified open-drags as dismissals).
            let dismissing = state.isDismissing
            let box = GlassLayout.box(p: p, dismissing: dismissing, W: w, H: h,
                                      dockTop: dockTop,
                                      capsule: CGRect(x: 9, y: dockTop, width: 372, height: 48))
            let gx = box.rect.minX
            let gy = box.rect.minY
            let gw = box.rect.width
            let gh = box.rect.height
            let gr = box.radius
            // Sheet travel: fully below screen at rest, edge-to-edge at open.
            let sheetY = (1 - state.progress) * h

            ZStack {
                tabs

                // Docked mini bar: gone once the sheet takes over.
                mini
                    .frame(width: 372, height: 48)
                    .opacity(state.progress < 0.4 ? 1.0 - min(max(state.progress * 2.5, 0), 1) : 0)
                    .allowsHitTesting(state.progress < 0.1)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                    .padding(.bottom, bottomPad)
                    // The bar rides the glass: same envelope, same phase.
                    .offset(y: box.barOffsetY)

                // The sheet: one glass + content clipped to it.
                // Content slides full-bleed (the old strip); only the glass
                // patch morphs. Clipping content to the patch was the 140
                // regression (capsule window into fullscreen layout).
                ZStack {
                    sheet
                        .frame(width: w, height: h)
                    GlassMorphView(cornerRadius: gr)
                        .frame(width: gw, height: gh)
                        .position(x: gx + gw / 2, y: gy + gh / 2)
                        .opacity(p > 0.98 ? 0 : 1)
                    // Cutoff rim: the clip edge reads as a dark line while the
                    // box is formed, like real Liquid Glass edges.
                    Rectangle()
                        .fill(.black.opacity(0.35))
                        .frame(width: max(gw - gr * 1.4, 0), height: 1)
                        .position(x: gx + gw / 2, y: gy + gh - 0.5)
                        .opacity(box.rimAlpha * (dismissing ? 1 : 0))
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
            .environment(\.morphNamespace, morphNS)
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
