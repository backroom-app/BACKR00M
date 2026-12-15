import UIKit
import QuartzCore
import LNPopupController

extension SharedGlassController {
    /// Holds the spec's stack — liquid glass (bottom) → background blur → NP UI
    /// and the music bar's content (top) — against the framework's own layout
    /// passes. The glass is anchored to the STRIP (the popup content view), so
    /// it is immediately under the backdrop blur and the NP UI.
    ///
    /// The strip is the right anchor rather than the bar: in the live hierarchy
    /// the tab-bar container sits BETWEEN the bar and the strip (device dump:
    /// app content, BAR, tab-bar container, content view), so anchoring below
    /// the bar would park the glass under the tab bar too — and the glass's
    /// bottom edge crosses that band for most of a dismissal, which is exactly
    /// the edge the dismissal's overreach is meant to be seen on. The bar needs
    /// no help from here: the chrome rule already brings it to the front of its
    /// own superview while its contents are visible, which puts it above both
    /// the strip and the glass. A no-op whenever the glass is already below the
    /// strip.
    /// The popup content view (the strip) — the glass's parent, and the view the
    /// crop's host hangs off.
    ///
    /// Resolved fresh from the live hierarchy, and deliberately not taken from
    /// `liveContentView` alone: the framework attaches the content view during
    /// the transition's setup, so at the instant `begin()` runs the driver can
    /// already know it while it is not yet on screen. `begin()` then has no
    /// correct parent at all and parks the glass at the back of the window, and
    /// this is what finds the real one a frame later (same class-name technique
    /// as `backdropBlurView`).
    private func resolvePopupContent() -> UIView? {
        if let cv = PopupTransitionProgress.shared.liveContentView { return cv }
        guard let root = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first?.keyWindow else { return nil }
        func find(_ v: UIView) -> UIView? {
            if String(describing: type(of: v)) == "LNPopupContentView" { return v }
            for s in v.subviews { if let f = find(s) { return f } }
            return nil
        }
        return find(root)
    }

    /// The bar's own UI rides the same throw as the glass (round 37). Owner:
    /// "the music bar ui isnt moving with the glass, it ends up settling at the
    /// final positon with no bounce back."
    ///
    /// A `sublayerTransform` is the only lever that does not fight the framework:
    /// the bar and its content view are framed by the framework on every layout
    /// pass, and a `transform` on either of those makes the framework's next
    /// `setFrame:` compensate for it — which CANCELS the offset instead of
    /// carrying it. A sublayer transform moves the bar's whole content as one
    /// rigid body without touching the bar's own geometry, it does not disturb
    /// hit testing, and the framework's own value (copied from the tab-bar
    /// container) is preserved by composing on top of it and handed back
    /// untouched in `end()`.
    func applyBarThrow(_ dy: CGFloat) {
        guard let bar = PopupTransitionProgress.shared.barViewProvider?() else { return }
        var t = bar.layer.sublayerTransform
        t.m42 -= barAppliedThrow
        t.m42 += dy
        bar.layer.sublayerTransform = t
        barAppliedThrow = dy
        liftBar(bar)
    }

    /// Remove only the delta this driver added, leaving the framework's
    /// current tab-bar transform untouched.
    ///
    /// A cancelled dismissal never reaches `end()` (the native glass owns the
    /// flight), so without this the bar kept the throw's `m42`. On iOS 26 the
    /// floating tab bar then collapses/expands the bar while our stale
    /// vertical offset rides along — the bar appears not to move or to move
    /// twice as far. Subtracting just the delta hands vertical motion back to
    /// the framework without handing back a stale full transform.
    func restoreBarThrow() {
        if barAppliedThrow != 0,
           let bar = PopupTransitionProgress.shared.barViewProvider?() {
            var t = bar.layer.sublayerTransform
            t.m42 -= barAppliedThrow
            bar.layer.sublayerTransform = t
        }
        barAppliedThrow = 0
        if let z = barBaseZPosition,
           let bar = PopupTransitionProgress.shared.barViewProvider?() {
            bar.layer.zPosition = z
        }
        barBaseZPosition = nil
    }

    /// ROUND 38 — the bar goes over the tab bar by `zPosition`, not by view
    /// order.
    ///
    /// Round 34 re-ordered the bar with `host.bringSubviewToFront(bar)` every
    /// frame, and the device dump on build 124 shows it never worked: at
    /// `end-dismiss` the bar is still `host[1]`, BELOW the tab-bar container.
    /// The reason is that the framework re-inserts its furniture in its own
    /// `layoutSubviews`, which runs AFTER our tick — so any order we impose is
    /// undone before the frame is drawn.
    ///
    /// `zPosition` is immune to that: it orders sibling LAYERS at draw time,
    /// re-inserting a view does not reset it, and the framework does not touch
    /// it. It matters most exactly when the owner says it does — the bar now
    /// rides the throw (up to 96pt down), so its row travels INTO the tab bar's
    /// band (761…844) and would otherwise be painted behind the tab bar there.
    /// Restored in `end()` along with the sublayer transform.
    private func liftBar(_ bar: UIView) {
        if barBaseZPosition == nil { barBaseZPosition = bar.layer.zPosition }
        if bar.layer.zPosition != Self.barLiftedZPosition {
            bar.layer.zPosition = Self.barLiftedZPosition
        }
    }

    func enforceGlassZOrder() {
        guard let c = container else { return }
        guard let strip = resolvePopupContent() else {
            // The popup's content view is not on screen yet, so the glass has no
            // correct parent at all — and it must never sit ON TOP of the window
            // while it waits. Park it at the very back, where it covers nothing.
            if let win = c.window, win.subviews.first !== c {
                win.insertSubview(c, at: 0)
            }
            return
        }
        // Inside the strip, below the blur's host — see `begin()` (round 36).
        // Being a child of the STRIP (not of its superview) is what makes this
        // robust: the framework re-inserts the popup's furniture in the host on
        // every layout pass, but it never reorders the strip's own children.
        if c.superview !== strip {
            if let anchor = backdropAnchor(), anchor.superview === strip, anchor !== c {
                strip.insertSubview(c, belowSubview: anchor)
            } else {
                strip.insertSubview(c, at: min(1, strip.subviews.filter { $0 !== c }.count))
            }
            c.frame = strip.bounds
        }
        // ROUND 34 (owner): "the music bar shouldnt be below the tab bar". The
        // framework deliberately parks the popup bar BELOW the tab-bar container
        // in the liquid-glass layout — UIViewController+LNPopupSupportPrivate.mm
        // inserts the bar, then the tab-bar container, then the content view — so
        // at the bottom of a dismissal the bar's own row is painted under the
        // tab bar and reads as cut. While our surface is alive the bar is lifted
        // to the FRONT of the strip's superview: above the tab-bar container,
        // above the strip and above the glass, which is also the order the spec
        // asks for (blur, then the NP UI and the bar's content).
        //
        // This one is a sibling in the HOST and so is still exposed to the
        // framework's re-inserts; unlike the glass it cannot be moved into the
        // strip, because the strip clips and travels with the surface the bar
        // must remain legible over. ROUND 44 (jank): was re-asserted every
        // frame (layout storm); zPosition holds it, reorder at 4Hz.
        if let bar = PopupTransitionProgress.shared.barViewProvider?(),
           let host = strip.superview,
           bar.superview === host,
           host.subviews.last !== bar,
           CACurrentMediaTime() - lastHostReorderAt > 0.25 {
            lastHostReorderAt = CACurrentMediaTime()
            host.bringSubviewToFront(bar)
        }
    }

    /// Remove any glass container a skipped flight left in `parent`'s direct
    /// children. Shallow on purpose: the container is always a direct child of
    /// the window or of the host.
    static func sweepStaleGlass(in parent: UIView) {
        for v in parent.subviews where v.tag == glassContainerTag {
            v.removeFromSuperview()
        }
    }
}
