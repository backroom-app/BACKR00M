import UIKit
import QuartzCore
import LNPopupController

/// THE SHARED GLASS — one live UIVisualEffectView(UIGlassEffect) at window
/// level that physically morphs between the bar capsule and the fullscreen
/// popover (owner spec, round 14: "liquid glass: shared element"). NOT a
/// snapshot: the same view instance is the glass for the whole flight, its
/// CAShapeLayer mask morphing capsule → rounded-rect on BOTH axes (the
/// strip's collapse was vertical-only — this surface owns the horizontal
/// contraction). The bar's capsule and the strip's pane step aside during
/// flight; this view is the only glass visible.
@MainActor
final class SharedGlassController {
    static let shared = SharedGlassController()

    /// The glass CONTAINER — `UIVisualEffectView(effect: UIGlassContainerEffect())`.
    /// Liquid Glass is meant to live inside one: the container owns the shared
    /// sampling region and blends the glass shapes inside it (per WWDC25
    /// "Build a UIKit app with the new design": configure a UIVisualEffectView
    /// with a UIGlassContainerEffect and add your glass views as subviews).
    var container: UIView?
    /// The ONE glass surface. Its own frame and corner radius ARE the morph.
    var effectView: UIVisualEffectView?
    /// Read-only views for NativeMorphDriver (spike): the driver declares the
    /// animator end-states from the same geometry the tick path uses.
    var glassViewForNative: UIView? { effectView }
    // ROUND 42 (owner 129: the cutoff box never reads). 1pt rim light pinned
    // to the glass's bottom edge — the clip edge reads as light, like real
    // Liquid Glass. Lives in the container's contentView above the glass so it
    // dies with the container; alpha follows the box formation.
    var cutoffRim: UIView?
    var capsuleFrame: CGRect = .zero
    /// Read-only view for NativeMorphDriver (spike): window-space dock frame.
    var capsuleFrameForNative: CGRect { capsuleFrame }

    /// Last capsule measured at TRUE closed rest (thumb visible, chrome
    /// restored, no flight) — the only trustworthy target for tail
    /// convergence. Live reads mid-flight/restore flicker (~330 hidden vs
    /// ~348 shown) as the content-sized capsule changes with its content.
    private var restCapsule: CGRect = .zero

    /// Snapshot the capsule at closed-rest quiescence. Called from the tick
    /// rest block; guarded to sane shapes so a bad read can never poison
    /// future handoffs.
    func captureRestCapsule() {
        let c = currentCapsuleFrame()
        guard !c.isNull, c.width > 100, c.height > 20,
              c.width <= UIScreen.main.bounds.width else { return }
        restCapsule = c
    }

    /// ROUND 30: the MUSIC BAR's own height, captured at `begin()`.
    ///
    /// The dismissal box is 2 x the music bar — measured off the owner's reference-app
    /// frame: box y 1797 -> 2079 = 282px = 94.0pt = 1.96 x a 48pt bar. It
    /// must NOT be 2 x `capsuleFrame.height`: that is the measured CAPSULE GLASS
    /// frame, which `currentCapsuleFrame()` accepts up to 16pt SHORTER than the
    /// bar (`abs(measured.height - barFrame.height) <= 16`), and whose fallback
    /// is the bar frame inset by ZERO vertically. Multiplying the capsule would
    /// silently produce a box as small as 64pt where the reference shows 96pt.
    /// The thing the owner is measuring against is the bar, padding included.
    var barHeight: CGFloat = .zero

    /// ROUND 37: the horizontal collapse is LATCHED per dismissal (see
    /// `apply`). The box's width is keyed to its top edge reaching 7/8 of the
    /// screen height, but the top comes back UP into the bar after the throw, and
    /// the width must not re-expand on the way back. Reset at `begin()`.
    var widthLatch: CGFloat = 0

    /// ROUND 37/51: the VERTICAL DELTA this driver has added to the bar's
    /// `sublayerTransform.m42`.
    ///
    /// The framework owns that property on iOS 26: it copies the floating tab
    /// bar container's transform onto the popup bar as the tab bar collapses.
    /// Caching the whole transform and restoring it later therefore handed
    /// back a stale copy, while the tab bar had already moved on — the bar
    /// then travelled twice as far (or not at all). Track only our own delta
    /// and add/subtract it from whatever the framework currently has.
    var barAppliedThrow: CGFloat = 0

    /// The bar's own `zPosition` before `liftBar` raised it (round 38), and the
    /// value it is raised to — high enough to clear the tab-bar container, low
    /// enough not to fight the album art's overlay window (a different window
    /// entirely, so nothing here can reach it).
    var barBaseZPosition: CGFloat?
    // ROUND 44 (jank): same reorder throttle as the tick driver.
    var lastHostReorderAt: CFTimeInterval = 0
    static let barLiftedZPosition: CGFloat = 1000

    /// The WINDOW rect the shape is expressed in.
    var screenRect: CGRect = .zero
    /// Read-only view for NativeMorphDriver (spike).
    var screenRectForNative: CGRect {
        screenRect.isEmpty ? (container?.bounds ?? UIScreen.main.bounds) : screenRect
    }

    private init() {}

    /// Capsule geometry = the live bar frame inset to the floating margin.
    /// Round 18 (trace-proven): at a DISMISS announce the bar is PARKED at
    /// y=0, and the old park-substitute invented a fake dock (y=780 — 75pt
    /// below the real 705). Use the REAL dock bar frame captured at closed
    /// rest instead; only fall back to a computed band if never captured.
    func currentCapsuleFrame() -> CGRect {
        guard let bar = PopupTransitionProgress.shared.barViewProvider?(), bar.window != nil else {
            return capsuleFrame
        }
        // The bar's REAL capsule glass, measured — never its layout frame inset
        // by a guessed margin. The pane morphs INTO this exact rect, so a guess
        // that is even a few points wide shows up as the glass flashing to the
        // right position on the last frame, when it hands over to the bar's own
        // capsule (owner: "it assumes the bar is wider than it really is,
        // meaning at the end it flashes to the right position").
        let measured = bar.ln_amrCapsuleGlassFrameInWindow()
        let barFrame = bar.convert(bar.bounds, to: nil)
        // Guarded so this can only ever make the pane NARROWER than the bar's
        // frame (the bug it fixes): a measurement that is missing, absurdly
        // small, or as wide as the whole bar falls back to the floating margin.
        let usable = !measured.isNull
            && measured.width > 10
            && measured.width <= barFrame.width - 18
            && abs(measured.height - barFrame.height) <= 16
        var capsule = usable ? measured : barFrame.insetBy(dx: 9, dy: 0)
        if capsule.midY < UIScreen.main.bounds.height * 0.5 {
            if let dock = PopupTransitionProgress.shared.lastDockBarFrame {
                capsule = dock.insetBy(dx: 9, dy: 0)
            } else {
                capsule.origin.y = UIScreen.main.bounds.height
                    - capsule.height - 16
            }
        }
        return capsule
    }

    /// DEBUG: why the last `begin()` bailed (nil = it succeeded).
    private(set) var lastBeginFailure: String?
    // DIAG 134 retired in 136 (overlay never visible; logs carry it).
    var lastDiag = ""

    func begin(progress: CGFloat) {
        guard #available(iOS 26.0, *) else {
            lastBeginFailure = "old-os"
            PopupTransitionProgress.flog("GLASS begin BAIL old-os")
            return
        }
        // ROUND 43 (owner 132: bar slam + rim + width ALL dark while art lives —
        // the whole glass controller was dead, not the envelopes). Root cause:
        // a skipped flight never runs end(), the only place the container is
        // removed, so container stayed non-nil and every future begin bailed
        // "already-active" while writes went to a detached view. Self-heal:
        // drop the stale flight and start fresh. Redundant end() is safe
        // (nil-guarded restores), a dead controller is not.
        if container != nil {
            container?.removeFromSuperview()
            container = nil
            effectView = nil
            cutoffRim = nil
        }
        let window = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene }).first?.keyWindow
        guard let window else {
            lastBeginFailure = "no-key-window"
            PopupTransitionProgress.flog("GLASS begin BAIL no-key-window")
            return
        }

        capsuleFrame = currentCapsuleFrame()
        // ROUND 50: never take a parked/hidden live read as the flight's
        // target. At flight begin the bar is hidden (mid-restore state reads
        // ~330: the dock capsule double-inset), while the thumb-visible rest
        // reads ~348 — and the overlay converging to 330 snaps to 348 at the
        // handoff. Prefer the last quiescent rest capture (see tick rest
        // block); fall back to live only before any rest was ever observed.
        if !restCapsule.isEmpty { capsuleFrame = restCapsule }
        barHeight = PopupTransitionProgress.shared.barViewProvider?()
            .map { $0.convert($0.bounds, to: nil).height } ?? capsuleFrame.height
        if barHeight <= 0 {
            barHeight = capsuleFrame.height
        }
        widthLatch = 1
        barAppliedThrow = 0
        barBaseZPosition = nil
        guard capsuleFrame.width > 10 else {
            lastBeginFailure = "capsule-width=\(capsuleFrame.width)"
            PopupTransitionProgress.flog("GLASS begin BAIL capsule-width=\(capsuleFrame.width)")
            return
        }
        lastBeginFailure = nil
        PopupTransitionProgress.flog("GLASS begin OK")
        // Start from a clean slate: never inherit a mask from a flight that
        // was skipped or interrupted.
        clearMasks()

        screenRect = window.bounds

        // WINDOW LEVEL, IMMEDIATELY BELOW THE POPUP CONTENT VIEW. That position
        // is the whole point:
        //   • below the strip, so the backdrop blur and the NP UI (which live
        //     inside it) paint OVER the glass — the glass can never cover them;
        //   • OUTSIDE the strip, so the strip's own geometry can never clip it.
        //
        // Living INSIDE the strip meant the pane also obeyed the framework's
        // strip corner radius and its closing-commit frame, which snaps to the
        // capsule footprint (−2×9 wide, capsule tall): the pane was cropped by a
        // SECOND radius and then clipped away for a stretch — owner: "the glass
        // has a set corner radius and then the glass is cropped by another
        // corner radius, which at one point abruptly crops the glass to match
        // the music bar", and "the glass disappears for a bit right before the
        // music bar contents appear". Outside the strip neither can happen; the
        // glass's own corner radius is the only radius it has.
        // ROUND 35 — A SKIPPED FLIGHT'S CONTAINER MUST NOT SURVIVE IT. The
        // driver's snap filter can skip a flight entirely on a fast swipe, so
        // `end()` (the only place the container is removed) never runs and its
        // glass stays on screen for the rest of the session. The container is
        // tagged so a leftover can be recognised and removed. Cheap: two
        // shallow sweeps, once per flight.
        Self.sweepStaleGlass(in: window)
        if let strip = PopupTransitionProgress.shared.liveContentView {
            Self.sweepStaleGlass(in: strip)
        }

        let containerEffect = UIVisualEffectView(effect: {
            let c = UIGlassContainerEffect()
            c.spacing = 40
            return c
        }())
        containerEffect.tag = Self.glassContainerTag
        containerEffect.frame = window.bounds
        containerEffect.isUserInteractionEnabled = false

        let glass = UIVisualEffectView(effect: {
            let g = UIGlassEffect()
            g.isInteractive = true
            return g
        }())
        glass.isUserInteractionEnabled = false
        glass.clipsToBounds = true
        glass.layer.cornerCurve = .continuous
        containerEffect.contentView.addSubview(glass)
        // ROUND 42 rim (owner 129: the cutoff box never reads) + 132: white
        // was invisible on bright glass, so DARK edge. 1pt pinned to the
        // glass's bottom edge. Alpha follows the box formation.
        let rim = UIView()
        rim.backgroundColor = UIColor.black.withAlphaComponent(0.35)
        rim.isUserInteractionEnabled = false
        rim.alpha = 0
        containerEffect.contentView.addSubview(rim)
        cutoffRim = rim

        container = containerEffect
        effectView = glass
        // ROUND 36 — THE GLASS BELONGS TO THE STRIP, NOT TO THE HOST.
        //
        // Rounds 33–35 tried to hold the spec's stack by ordering the glass
        // against its SIBLINGS in the popup's host (below the strip, below the
        // bar, never above the tab-bar container), and the device says that
        // cannot be held at all: build 116 caught the glass container LAST in
        // the host — above the strip, the tab bar and the bar — and build 120
        // caught it there again (`host[4] <==GLASS`) after the placement code
        // had been written to produce index 1, an index no branch of that code
        // can compute. Whatever the framework does between our last tick and the
        // transition's completion, it can walk over a sibling ordering.
        //
        // The strip's OWN children cannot be reordered by anyone but us. It is
        // built as `[_effectView, _contentView]` (LNPopupContentView.mm), and
        // everything that must paint over the glass — the backdrop blur and the
        // entire NP UI — lives inside `_contentView`. Inserted at index 1, or
        // directly below the blur's own host when that exists, the glass is
        // above the strip's background and below the blur and the NP UI by
        // POSITION IN THE TREE, every frame, with nothing to re-assert.
        //
        // The crop moves off the strip and onto that same host (see
        // `applyShapeClip`), so the glass is no longer clipped by it: the blur
        // keeps its own square-on-the-way-up crop while the glass keeps its own
        // rounded corners — the two no longer have to agree about corners, only
        // about the numbers they are both given.
        if let strip = PopupTransitionProgress.shared.liveContentView {
            if let anchor = backdropAnchor(), anchor.superview === strip {
                strip.insertSubview(containerEffect, belowSubview: anchor)
            } else {
                strip.insertSubview(containerEffect, at: min(1, strip.subviews.count))
            }
            containerEffect.frame = strip.bounds
            containerEffect.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        } else {
            // NEVER on top of the window. The popup's content view is not in the
            // hierarchy yet, so there is no correct parent at all; the glass
            // waits at the very BACK of the window, where it covers nothing, and
            // `enforceGlassZOrder()` re-parents it into the strip the moment the
            // strip exists (every tick).
            window.insertSubview(containerEffect, at: 0)
        }
        enforceGlassZOrder()
        apply(progress: progress,
              dismissing: PopupTransitionProgress.shared.isDismissing,
              sheetTop: currentSheetTop())
        if PopupTransitionProgress.shared.debugLogging {
            PopupTransitionProgress.flog("GLASS shared begin capsule=\(capsuleFrame) below-strip")
        }
    }

    /// Tag handed to the glass container so a container left behind by a
    /// skipped flight can be recognised (see `begin()`).
    static let glassContainerTag = 0x414D5201

    /// The backdrop blur (a Metal MTKView) living inside the popup content
    /// view. Found by walking the subtree (class-name check keeps MetalKit
    /// out of this file's imports).
    weak var blurView: UIView?
    var contentMask: CAShapeLayer?

    /// Timestamp of the previous BOX sample (see `debugBoxMeasure`).
    var lastBoxTime: CFTimeInterval = 0

    func end() {
        backdropAnchor()?.layer.mask = nil
        if let cv = PopupTransitionProgress.shared.liveContentView {
            cv.layer.mask = nil
        }
        contentMask = nil
        // ROUND 37: hand the bar's own transform and zPosition back exactly
        // as the framework left them (see `applyBarThrow`).
        restoreBarThrow()
        // DEBUG (amrGlassOnlyDebug): put back exactly what this flight hid.
        for v in glassOnlyHidden { v.isHidden = false }
        glassOnlyHidden = []
        container?.removeFromSuperview()
        container = nil
        effectView = nil
        cutoffRim = nil
        PopupTransitionProgress.flog("GLASS end")
    }

    /// DEBUG (amrGlassOnlyDebug): the glass container, so the driver can hide
    /// every OTHER subview of the popup content view for a flight.
    var glassContainerView: UIView? { container }

    /// DEBUG (amrGlassOnlyDebug): the content-view subviews this hid, so each
    /// one is restored to the visibility it had before the flight.
    var glassOnlyHidden: [UIView] = []

    var isActive: Bool { container != nil }
}

extension UIView {
    var musicBarCapsuleInWindow: CGRect? {
        (self as? LNPopupBar)?.ln_amrCapsuleGlassFrameInWindow()
    }

    var musicBarCapsule: UIView? {
        (self as? LNPopupBar)?.ln_amrCapsuleGlassView()
    }
}
