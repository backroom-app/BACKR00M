import SwiftUI

/// The Now Playing backdrop — the "background blur" of the spec. It rides
/// INSIDE the popup content view, so it moves exactly with the connected NP UI
/// (Q7/Q11/Q14) and its square edges are clipped by the shared surface
/// geometry (SQUARE — owner round 25); at fullscreen it covers the whole screen
/// and STAYS as the background (Q12/Q34).
///
/// OPEN (owner round 25): "when clicking/swiping up to enter, the background
/// blur should go 0% opacity to 100% opacity starting at 50% up" — the blur is
/// absent for the first half of the open and ramps in over the second half.
struct ChoreographedBackdrop: View {
    let artworkURL: URL?
    let fallbackName: String
    let audioFileURL: URL?
    let isPlaying: Bool
    let isOpen: Bool

    @ObservedObject private var transition = PopupTransitionProgress.shared

    var body: some View {
        GeometryReader { proxy in
            AnimatedArtworkBackground(
                artworkURL: artworkURL,
                fallbackName: fallbackName,
                audioFileURL: audioFileURL,
                isPlaying: isPlaying,
                // The renderer is built on the first frame the popup is NOT
                // shut: the backdrop is invisible below half-open anyway, so
                // nothing is lost, and a cold launch no longer pays ~5s of
                // Metal shader compilation before the Library responds.
                isActive: amrFrameworkTransition || transition.progress > 0 || transition.transitioning,
                isShown: isOpen || transition.progress > 0 || transition.transitioning)
                // Round 7: +2pt framing contained the blur INSIDE the glass pane
                // (the glass mask clipped its edges). The blur must sit behind the
                // glass, not inside it (owner spec: "not masked inside the glass")
                // — frame the full screen with margin to spare.
                //
                // ROTATION FIX: this used to be UIScreen.main.bounds, which does
                // not change when the window rotates. The Metal view kept its
                // portrait size in landscape, so the field stopped covering the
                // screen and Now Playing went transparent. Read the live content
                // size instead; MTKView resizes its drawable, and the renderer
                // picks up the new aspect in drawableSizeWillChange.
                .frame(width: proxy.size.width + 80,
                       height: proxy.size.height + 80)
                .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
        }
        .ignoresSafeArea()
            // OPEN (round 25): 0% until half way up, then one continuous ramp
            // to 100% at fullscreen (see openBlurOpacity). DISMISS is 100→75%
            // over the first half, 75→0% over the second — one continuous
            // piecewise easing that hits 0 exactly when dismissal finishes.
            // The old single p² collapsed in the first third of a dismissal
            // and then held 0 — it read as "the blur never fades, it just
            // leaves".
            // TEST 1f: blur opacity = open progress. The framework portal also fades the
            // content in with progress, so the visible fill is ~u^2 — fitted to the reference
            // recording (fill/final 0.13 @u.34, 0.22 @u.46, 0.40 @u.67; NP-OPEN-HANDOFF §8).
            // TEST 1j: the fade moved into LNPopup's animator (content portal alpha = u^2 keyframes);
            // driving it from SwiftUI lagged the fast open and showed extra black.
            .opacity(amrFrameworkTransition ? 1 : amrGlassOnlyDebug
                     ? 0.0001
                     : max(0.0001,
                           transition.isDismissing
                               ? Self.dismissBlurOpacity(transition.progress)
                               : Self.openBlurOpacity(transition.progress)))
            // SPEC Q8 (audit fix): the blur is ALWAYS SQUARE while visibly
            // transitioning — the round-12 shared-radius clip rounded it at
            // every progress, which is exactly the "blur rounded as if masked
            // to the glass" artifact the owner flagged. It becomes its final
            // rounded fullscreen state INVISIBLY (Q34): at open rest the
            // rounding matches the screen-concentric corners and cannot be
            // seen. Square (0) during flight, 40 at fullscreen rest.
            // NO crop here any more (round 24): the crop is the GLASS.
            // SharedGlassController masks the popup content view — which holds
            // this backdrop AND every UI element — to the one glass
            // silhouette, so the blur can never disagree with the glass about
            // size or radius. Clipping here as well was a second, independently
            // interpolated shape approximating the glass.
    }

    /// Owner spec (round 25): "when clicking/swiping up to enter, the
    /// background blur should go 0% opacity to 100% opacity starting at 50%
    /// up". The blur is OFF for the first half of the open and ramps in over
    /// the second half — 0 at exactly the halfway point, 100% at fullscreen.
    /// (The old p² was already ≈25% opaque half way up, so the blur washed over
    /// the glass almost from the start instead of arriving with it.)
    static func openBlurOpacity(_ p: CGFloat) -> CGFloat {
        guard p > 0.5 else { return 0 }
        return min((p - 0.5) / 0.5, 1)
    }

    /// ROUND 33 (owner): "the background blur is fading out to fast. it should
    /// be 100% opacity to 0% from 1/2 to 4/4 (top of app to bottom)".
    ///
    /// So: FULL through the first half, then ONE continuous 100→0 ramp across
    /// the whole second half, reaching 0 exactly as the dismissal lands. p
    /// counts DOWN during a dismissal, so:
    ///   p 1.00 → 0.50  full (1.0)
    ///   p 0.50 → 0.00  fades 1.0 → 0
    /// The round-23 curve finished the fade at p = 0.25 and then held at 0 for
    /// the last quarter of the flight ("starts decreasing at 1/2 down", read as
    /// reaching 0 at 3/4) — which is the "too fast" the owner is reporting: the
    /// blur was gone well before the glass had finished arriving, so the last
    /// part of the dismissal had nothing to travel with.
    /// ROUND 40 (owner 127: at blur-top-3/4-down the blur reads 60-70% but
    /// should read 50%): alpha blends perceptually light, so the linear lower
    /// half is darkened with a 1.35 gamma — same endpoints, same full-until-
    /// halfway rule, reads to the eye as specified.
    static func dismissBlurOpacity(_ p: CGFloat) -> CGFloat {
        guard p > 0 else { return 0 }
        guard p < 0.5 else { return 1 }
        let t = p / 0.5
        return pow(t, 1.35)
    }
}
