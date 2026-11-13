import UIKit
import SwiftUI
import Combine
import LNPopupController

// Now Playing open/dismiss choreography — implements now-playing-animation.md.
//
// REWRITE (v2) after instrumented device runs (harness logs) proved v1 unsafe:
//   • The framework's open does a SNAP (model frame jumps bar→fullscreen in
//     one tick) and THEN runs the real presentation-layer sweep. Any logic
//     chained to progress crossings misread that as dismiss+open within
//     milliseconds, churning morph begin/end before a single visible frame.
//   • v1's morph overlay was never driven (nothing called apply(progress:)),
//     so it rendered once at its start frame and was removed — invisible.
//   • v1 captured the bar-thumb frame mid-relayout (y = -20 — garbage).
//
// v2 rules:
//   • p is read every tick from the PRESENTATION layer (on-screen truth for
//     both tap and swipe).
//   • A snap (|Δp| > 0.45 in one tick) is a silent resync — never an event;
//     if a transition was in flight it is cleaned up.
//   • Transitions begin when p enters (0.015, 0.985) with a small per-tick
//     delta, direction from the delta's sign; they end when p leaves the
//     band. Exactly one begin/end pair per real transition.
//   • The bar-thumb frame is captured only while QUIESCENT (at rest), never
//     mid-flight.

/// Frame-math helpers for the morph trajectory.
private func lerp(_ a: CGFloat, _ b: CGFloat, _ t: CGFloat) -> CGFloat {
    a + (b - a) * t
}

/// Finite-and-nondegenerate rect check. A live frame read can glitch for a
/// frame or two mid-flight (device-proven: overlay minY printed `inf` for
/// two ticks near landing); an infinite endpoint would poison every later
/// interpolation/contain computation, so bearing rects are rejected up front
/// and the overlay keeps its last good frame instead of vanishing.
private func saneRect(_ r: CGRect) -> Bool {
    r.origin.x.isFinite && r.origin.y.isFinite &&
    r.width.isFinite && r.height.isFinite && r.width >= 0 && r.height >= 0
}

import Foundation
import QuartzCore

/// Watchdog heartbeat (see amrInstallStallWatchdog). Written from the main
/// thread each driver tick, read from the watchdog thread.
nonisolated(unsafe) var amrLastTickTime: CFTimeInterval = 0
nonisolated(unsafe) var amrFlightActive = false

/// DEBUG (owner: "what if we just get glass animated perfectly and then do
/// everything else? … do a build with everything but glass hidden when the
/// animation starts").
///
/// While true, a flight shows ONLY the liquid glass: the background blur, the
/// whole Now Playing UI, the music bar's chrome and the album art are all
/// hidden for its duration, so the glass's shape, corner radius and motion can
/// be judged on their own against the app underneath. Set to false to bring the
/// rest of the choreography back.
///
/// ROUND 31 — OFF. The glass-only pass has served its purpose (it is how the
/// two-music-bars duplicate and the dismissal box were found and fixed), so the
/// background blur, the Now Playing UI, the bar chrome and the art morph are all
/// back on. Flip this to true temporarily if a future regression needs the glass
/// judged in isolation again.
nonisolated(unsafe) var amrGlassOnlyDebug = false

/// TEST 1 (NP-OPEN-HANDOFF.md, 2026-11-02): run LNPopup's built-in iOS 26 content
/// transition and stand ALL of our flight machinery down (progress driver never
/// attached, NativeMorphDriver disabled, NP-side choreography neutral). Flip to
/// false to get the old custom flight back unchanged.
nonisolated(unsafe) let amrFrameworkTransition = true

/// Shared glass-morph geometry — ONE source of truth for the corner radius
/// (round 12: "corner radius adjustment is still buggy … sharp corners need
/// to be removed entirely"). The glass pane AND the background blur both
/// take this exact radius every frame, so they can never disagree again.
/// Golden-ratio shaping: open = p^φ ease-in (capsule holds shape, then
/// blooms); dismiss = p^(1/φ) (dissolves slowly, tightens into the capsule).
enum GlassMorph {
    static func shaped(_ p: CGFloat, dismissing: Bool) -> CGFloat {
        let clamped = min(max(p, 0), 1)
        let phi: CGFloat = 1.6180339887
        // OPEN keeps the golden ease-in. DISMISS is deliberately LINEAR: the
        // 1/phi (0.618) exponent was concave, so the collapse lingered almost
        // full-size and then dumped the last of the travel in the final
        // frames — it read as "not linear" and made the radius appear to
        // change at the end (owner report).
        return dismissing ? clamped : pow(clamped, phi)
    }

    /// Bar-capsule radius (~26.5, h≈53 capsule) → screen-concentric (~40).
    /// UNIFORM on all four corners — the same rounded silhouette as the
    /// library album transition, never square.
    static func radius(_ p: CGFloat, dismissing: Bool) -> CGFloat {
        radius(shaped: shaped(p, dismissing: dismissing))
    }

    /// Radius for an ALREADY-SHAPED progress: 0 = bar capsule … 1 = fullscreen.
    static func radius(shaped s: CGFloat) -> CGFloat {
        lerp(26.5, 40, s)
    }

    /// ROUND 30 — THE DISMISSAL BOX.
    ///
    /// Owner, watching Apple Music: "the glass does grow big, but is cut off
    /// but is only allowed to be visible in a box that hangs from the top of
    /// the background blur", "the glass from the music bar isnt supposed to be
    /// big … it just moves from 1 spot to another", and "i think the box is
    /// twice as tall as the music bar".
    ///
    /// The box hangs from the top of the blur, which is the sheet's own top:
    /// the backdrop blur lives inside the popup content view and cannot draw
    /// above it. Its height is therefore expressed in MUSIC BAR HEIGHTS, and
    /// this is the one number to tune. The point of the box is that the glass
    /// may be as big as the morph wants while only a band of it is ever
    /// visible — which is also why Apple's glass reads as "cut off", with
    /// square bottom corners and no glass outline along the bottom: the CUT
    /// defines that edge, not a corner radius.
    static let dismissBoxBarHeights: CGFloat = 2.0

    /// Dismissal tail behaviour (owner: "the fullscreen glass should
    /// overreach down and then go back up into the music bar").
    ///
    /// ROUND 32: raised from 16 because the owner wants it BOUNCIER, and the
    /// tail is now a spring (below) rather than a single half-lobe.
    /// ROUND 33: 48pt over the LAST 6% of the dismissal.
    ///
    /// THE THROW IS MEASURED AGAINST THE BAR, NOT AGAINST THE PATH. This is the
    /// number that was wrong twice, and it is worth writing down because the
    /// arithmetic is not obvious: the glass's top edge is the SHEET's top edge
    /// (`top = sheetTop`), and the sheet still has `≈ 705·p` points left to
    /// travel at progress p. So an offset of A over a window of `tail` only
    /// carries the glass PAST the bar's resting place by `A·sin(πx) − 705·p`:
    ///
    ///     A = 26, tail = 0.30  →  max past = 0.0pt   (never got there at all)
    ///     A = 44, tail = 0.14  →  max past = 6.4pt   (applied exactly, invisible)
    ///     A = 48, tail = 0.06  →  max past = 28.7pt  at p = 0.025
    ///
    /// The first attempt was therefore not a tuning miss but a structural one:
    /// a 30%-long window spends most of its throw catching up with a descent
    /// that is still running, and the glass arrives at the bar without ever
    /// going beyond it. The device trace agrees — `glassTop − sheetTop` measured
    /// 7.5 / 14.3 / 14.8 / 13.3 at p = 0.27 / 0.21 / 0.17 / 0.14, matching
    /// `overreach` to a tenth of a point — while the owner reported "i still
    /// dont see the overreach".
    ///
    /// The window must be SHORT and LATE, so the throw lands while the glass is
    /// already capsule-sized and within a bar's height of its seat: 6% of the
    /// flight, peaking at p = 0.025. That is ~8 frames of a real dismissal.
    /// ROUND 38 — the tail is a tenth of the flight, not 6%.
    ///
    /// Measured on device (build 122, BOX trace): a whole dismissal is sampled
    /// by only ~10 ticks, and the p-spacing COLLAPSES toward the end (…0.083,
    /// 0.050, 0.039, 0.023) because the sheet's own curve decelerates there. A
    /// 6% tail therefore put the entire throw — the dive past the bar AND the
    /// return — inside one or two of those samples, which is exactly what the
    /// owner reported watching it: the box "ends up settling at the final
    /// position with no bounce back". The tail has to span enough SAMPLES to be
    /// seen, and the amplitude has to be big enough to overcome the sheet's own
    /// remaining descent (at the tail's start the sheet is still ~80pt above
    /// the dock). 96pt of throw takes the box's top to ~800 at the peak — well
    /// past the bar's BOTTOM (753), so the surface visibly stretches out from
    /// under the bar as a band at the bottom of the screen and then collapses
    /// back up into it. Anything that only just passes the bar's top (705) is
    /// invisible, because the bar itself covers it.
    /// ROUND 50 (owner): the tail moves too fast — trim 96 -> 72. Peak
    /// velocities drop ~25% (bottom yo-yo, content dip, elongation) while
    /// the throw still clears the descent and stays visible past the bar.
    static let dismissOvershoot: CGFloat = 72
    /// ROUND 50 (owner): the tail moves too fast — the bottom rise and the
    /// width return read as rushed snaps. Widen 0.11 -> 0.16 so the same
    /// excursion spreads over ~45% more progress (endpoints and
    /// dock-anchoring unchanged — everything keys off this constant).
    static let dismissOvershootTail: CGFloat = 0.16

    /// ROUND 37 (owner's answer): "to reach the bottom 7/8ths of total screen
    /// height for the top of the background blur/glass".
    ///
    /// The horizontal collapse is measured against the BOX'S OWN TOP EDGE, not
    /// against the flight's progress. The box keeps its full width while its top
    /// is above the bar's top, then narrows to the bar's measured width as the
    /// top descends to 7/8 of the screen height (0.875 × 844 = 738.5 — which is
    /// BELOW the bar's top, so it is only reachable on the throw, exactly where
    /// the owner says Apple's width completes). The result is LATCHED in
    /// `apply()`, because the top comes back UP into the bar afterwards and the
    /// width must not re-expand on the return.
    ///
    /// (Round 34 read the same sentence as "7/8 of the travel" and completed the
    /// collapse at 73% of the screen, which is the wrong end: the owner's
    /// follow-up pinned it to the top's own position.)
    static let widthCollapseDoneScreenH: CGFloat = 0.875

    /// 0 through the body of a dismissal, ramping to 1 across the throw tail —
    /// the fraction of the COLLAPSE onto the music bar. Owner: the bounce "passes
    /// through the final position, grabs onto it, stretches even more forward
    /// then collapses back"; this is the "collapses back", and it is why the
    /// box's bottom can stay glued to the bottom of the app until the very end
    /// and still land exactly on the capsule at p = 0.
    static func landing(_ p: CGFloat) -> CGFloat {
        1 - settleX(p)
    }

    /// ROUND 38 — the tail's own window on the p axis, mapped so every envelope
    /// reaches ZERO where the FLIGHT actually ends rather than at p = 0.
    ///
    /// The driver ends the surface when the sheet is within 0.5pt of the dock,
    /// which on device (build 124's own trace: 0.019, 0.014, 0.011, 0.008) is
    /// p ≈ 0.01, never 0. A sine that only reaches zero at p = 0 therefore still
    /// carried ~24pt of throw, and a bottom still ~31pt below the capsule, on
    /// the last frame the owner can see — a band of surface below the bar that
    /// simply VANISHES at the hand-off to the bar's own capsule. Ending the
    /// window at `dismissSettleEnd` means the box IS the capsule by the last
    /// frame, so the hand-off is geometry-identical.
    static let dismissSettleEnd: CGFloat = 0.012

    /// 1 at the window's start, 0 by the time the flight ends.
    /// Apple-like easing (smoothstep): zero slope at both ends, so the throw
    /// leaves and lands without the linear version's corner.
    static func settleX(_ p: CGFloat) -> CGFloat {
        let lo = dismissSettleEnd, hi = dismissOvershootTail
        guard hi > lo else { return 0 }
        let t = min(max((p - lo) / (hi - lo), 0), 1)
        return t * t * (3 - 2 * t)
    }

    /// The ELONGATION around the bar (round 37). Owner: the glass returning into
    /// bar is a "finger into plastic bag effect" — the surface is pulled in and
    /// stretches rather than moving rigidly. A rect cannot bulge, but it can
    /// stretch: this extends only the BOTTOM edge, peaking a few samples AFTER
    /// the throw (x ≈ 0.72, p ≈ 0.028), so the glass is thrown past the bar,
    /// grabs, then visibly elongates as it is drawn back in. Zero at both ends
    /// like `overreach`, so the resting geometry is untouched.
    static func stretch(_ p: CGFloat) -> CGFloat {
        let x = settleX(p)
        return dismissOvershoot * pow(x, 2) * sin(.pi * x)
    }

    /// ROUND 39 — the translation is SMALL. The tail reads as the glass
    /// hitting the capsule and then STRETCHING downward (see `stretch`), not
    /// sailing past it: the whole-box dive past the bar was what the owner
    /// rejected ("it shouldnt pass... it should hit the final position and
    /// then increase in height further down then reverse"). Round 40 zeroes it:
    /// the box never goes past final position at all; the STRETCH below does
    /// all the visible work. The bar keeps its own tiny kick (`barThrow`).
    static let dismissThrow: CGFloat = 0

    /// The bar rides the glass (owner 129: "the music bar UI doesn't move with
    /// glass"). A fixed-point envelope kept disconnecting the two surfaces
    /// every time the glass was retuned, so the bar takes a fixed QUARTER of
    /// whatever the glass stretch is — same envelope, same phase, locked
    /// together at any amplitude. Peak 24pt at full stretch, zero at both ends.
    /// (132 proved the wire was dead, not the number — controller self-heals
    /// in begin() now.)
    /// ROUND 48 — full overreach ride. The bar assembly (content + background,
    /// rigid — no internal shear) moves on the SAME `stretch` curve that
    /// drives the glass's dip, so the title/buttons sit inside the dipping
    /// glass instead of floating at the top of it. Damped shares (0.25×,
    /// 0.3×) were tried: any fraction leaves the content parked while the
    /// glass plunges, which is exactly the reported "doesn't factor in the
    /// overreach". Still exactly zero at both ends (envelope), so the bar
    /// lands precisely at rest; peak ≈38pt.
    static func barThrow(_ p: CGFloat) -> CGFloat { stretch(p) }

    /// Width joins the bounce (owner: "width also bouncing in that animation
    /// style"). Narrows the box a few points in phase with the throw, so the
    /// stretch reads as volume-preserving (plastic bag) rather than a slide.
    /// Round 40: gated off near the landing (owner 127: pinch visible "when
    /// bar is collapsed" is wrong) — full effect mid-tail, gone by the dock.
    /// ROUND 50 (owner): 12/side dipped 24pt below final and snapped back at
    /// the handoff — "a few points" was the spec, so 4/side.
    static func widthKick(_ p: CGFloat) -> CGFloat {
        let sx = settleX(p)
        return 4 * sin(.pi * sx) * min(max(sx / 0.3, 0), 1)
    }

    /// ROUND 40 — the cutoff box forms over the last THIRD of the flight, not
    /// inside the 10% tail (owner 127: the box "hasnt been present at all" —
    /// blending full-height into the box only across the tail kept the glass
    /// near-full-height through the whole bounce). 0 while p >= 0.35 (glass is
    /// the full sheet rect, top still following 1:1 at the same rate), 1 once
    /// the tail starts. Smoothstepped so the rate never steps.
    /// ROUND 51 (owner): the bottom rise is ~3x too fast, which trivializes
    /// the overshoot. Widen the window to ~3x (blend starts at p = 0.73, a
    /// third of the way down the descent) so the bottom creeps the whole
    /// way instead of rushing the last third. Existence unaffected — the box
    /// is present throughout, it just reshapes earlier and slower.
    static func boxMix(_ p: CGFloat) -> CGFloat {
        let t = min(max((p - dismissOvershootTail) / (0.73 - dismissOvershootTail), 0), 1)
        let e = 1 - t
        return e * e * (3 - 2 * e)
    }

    /// ROUND 32 — THE BOUNCE.
    ///
    /// Owner: "the glass should have the movement the background blur has, but
    /// it should be bouncier so it overeaches the position and slides back up
    /// into the music bar."
    ///
    /// A damped spring over the last `dismissOvershootTail` of the dismissal.
    /// It is applied to the WHOLE box — as a translation, position and size
    /// together — not to the bottom edge alone: stretching one edge reads as the
    /// box being squashed, whereas throwing the whole box reads as the glass
    /// overshooting and settling. And because `apply()` hands the identical
    /// rect to the blur's crop, the blur bounces with it instead of sliding
    /// serenely past.
    ///
    /// Positive = downward, the box's direction of travel on a dismissal.
    ///
    /// ONE lobe, not two (round 33). A full `sin(2πx)` cycle first ran the box
    /// AHEAD of its resting path and then BEHIND it, so the bounce read as a
    /// wobble in the middle of the descent rather than a throw — the owner's
    /// verdict on that version: "its bouncy, but in the wrong way. it needs to
    /// go past the music bar and then back like a boomerang." A single
    /// `sin(πx)` lobe is at or BEYOND the resting path for the whole tail: it
    /// dips deepest past the bar and then slides back up onto it — a boomerang,
    /// never a reversal. Exactly 0 at both ends of the tail, so the flight
    /// still starts and finishes on the resting geometry — no offset leaks into
    /// the closed state.
    ///
    /// NO envelope (round 33). The damped `exp(-1.25x)` that came with the
    /// two-lobe version pulled the peak forward to x ≈ 0.38, i.e. EARLY in the
    /// tail: the box was at its deepest while it was still hundreds of points
    /// tall and more than a hundred above the bar. A plain sine peaks at the
    /// middle of the tail, which (with the 10% window of round 38) lands at
    /// p = 0.05 — the last few frames of the dismissal, exactly when the glass
    /// has shrunk to the capsule and is arriving at the bar.
    static func overreach(_ p: CGFloat) -> CGFloat {
        // `settleX` is 1 at the tail's start and 0 by the flight's end, so the
        // sine is zero at both ends of the window and peaks in the middle of it.
        // Amplitude is `dismissThrow` (round 39): the box kisses past the bar,
        // the STRETCH below does the visible work.
        dismissThrow * sin(.pi * settleX(p))
    }

    /// The inset the carried artwork keeps inside the glass box. The art rides
    /// its own trajectory and can drift past the box's edge mid-flight, so the
    /// containment clamp (ArtMorphController.contain) pulls it back by this
    /// much and it always stays inside the ONE glass silhouette.
    ///
    /// Round 24: this no longer insets the backdrop blur. The blur used to be
    /// cropped a second time with this rim so a ring of glass showed around it;
    /// two crops of the same surface let the glass and the blur disagree about
    /// size and radius mid-flight. The glass silhouette is now the single crop
    /// (see SharedGlassController.applyShapeClip).
    static let containerRim: CGFloat = 8

    /// The moving box must ALWAYS be big enough for the album art to fit
    /// inside it (owner spec). The art is the subject of the morph, and it was
    /// sticking out above the box's top for most of the collapse — measured
    /// art top 186.7 vs box top 221.0 at p=0.69, 513.2 vs 562.6 at p=0.24,
    /// and it also poked past the box's left edge (art x -5.4 vs box x 3.8).
    /// The box is unioned with the art's live frame plus this margin, clamped
    /// to the screen, so the art is always contained.
    static let artContainMargin: CGFloat = 12
}

@MainActor
final class PopupTransitionProgress: ObservableObject {
    static let shared = PopupTransitionProgress()

    /// 0 = fully closed (bar docked), 1 = Now Playing fully open.
    @Published private(set) var progress: CGFloat = 0

    /// TRUE only mid-transition. Discrete flips drive SwiftUI (bar contents,
    /// NP art visibility, glass pane) without per-frame churn.
    @Published private(set) var transitioning = false

    /// True while the current transition is a dismissal (bar contents may
    /// reappear at ¼ dismissal — spec Q31).
    @Published private(set) var isDismissing = false

    /// Now Playing's animated cover should be showing: set at the START of an open
    /// flight (the bar tap), cleared at the start of a close. Drives the static ->
    /// animated crossfade so it runs with the flight, not after it.
    @Published private(set) var coverAnimated = false
    func setCoverAnimated(_ on: Bool) { if coverAnimated != on { coverAnimated = on } }

    /// TRUE while the owner's finger is down on an interactive dismiss/open
    /// drag (framework signal, round 53). While set, reaching the dock
    /// (p ~ 0) mid-drag must NOT read as "flight over": the teardown
    /// (overlay retired, glass ended, chrome restored) played before release
    /// — the owner's "it plays the animation when I'm not releasing". The
    /// tick holds the flight open until the release post clears this.
    /// Never STARTS a flight on its own (a tap/wiggle that never enters the
    /// band stays a non-flight); it only prevents ENDING one mid-hold.
    @Published private(set) var interactiveDragActive = false
    /// ROUND 54 (no animation before release): latched at the finger-down
    /// edge — true when the drag started near-open (a dismiss drag). While
    /// true the tick holds the whole choreography frozen (no morph begin,
    /// no progress apply, no chrome/blur move); the sheet itself still
    /// tracks the finger via the framework. The commit/cancel announce at
    /// release starts the fixed animation from the release point. Open
    /// drags latch false and keep today's live behavior.
    private var freezeDismissingDrag = false
    private var interactiveDragObserver: NSObjectProtocol?

    /// Timestamp of the last early announce — the snap filter must not fire
    /// inside its window (a starved first tick otherwise looks like a
    /// framework teleport and kills the morph).
    private var announcedAt: CFTimeInterval = 0

    /// TRUE whenever the NP art is being carried by the morph overlay —
    /// wider than `transitioning` (0.005–0.995) so the in-view art slot
    /// hides BEFORE the first display-link tick of a drag. The framework
    /// lays out the strip at fullscreen geometry for a frame or two while
    /// the bar is still docked; without this the real art flashed gigantic
    /// for those frames (device round-5: "way too big for a couple frames").
    /// Updates only at band crossings — no per-frame churn.
    @Published private(set) var artInFlight = false

    /// Dismiss-side art hold: the in-view NP artwork stays hidden past the
    /// landing — `artInFlight` clears at landing (the morph overlay + bar
    /// thumbnail need the handoff then), but the NP art slot sits at the top
    /// of the descending sheet and popping it back in for the last frames
    /// reads as a flicker. Set at dismiss-flight begin, cleared at the next
    /// open-flight begin — i.e. it stays hidden until the bar is opened
    /// again. Only `artSlot` reads this (via `hiddenPastDismissLanding`);
    /// the bar's own text/buttons keep the landing-timed hide.
    @Published private(set) var dismissHoldingArt = false

    /// The progress value at which the current dismissal flight began. The
    /// hanging music bar fades 0→1 from here to the dock, instead of popping
    /// to full opacity at the ¼ point. Additive chrome feature (owner 2026-10-20).
    var barFadeStartP: CGFloat = 1

    /// True while a dismiss drag is being CANCELLED back to open. The art
    /// must continue from the now-playing slot (not restart at the music
    /// bar), and the bar/capsule glass stay hidden — they were already
    /// hidden by the drag and must not reappear at the top on the way back.
    var cancelOpenFlight = false

    /// Set by the framework's pre-animator cancel edge. Survives a missed
    /// announce so the bar/art still treat this flight as a cancel; cleared
    /// at the next drag or at open rest.
    var cancelPrepared = false

    /// Shape direction used by the in-view glass. A cancelled dismiss is an
    /// OPEN flight even if the announce has not landed yet, so it must stay
    /// square on the way up.
    var shapeDismissing: Bool { isDismissing && !cancelOpenFlight }

    /// Called by the framework's release handler when a drag that started at
    /// Open is released back to Open. This is the authoritative cancel edge:
    /// it runs before the open animator, so the native driver begins at the
    /// live art slot and the bar/capsule stay hidden for the whole return.
    func prepareCancelOpen() {
        let p = currentP()
        guard p > 0.02, p < 0.995 else { return }
        isDismissing = false
        cancelOpenFlight = true
        cancelPrepared = true
        barFadeStartP = 1
        dismissHoldingArt = false
        hideBarChromeForFlight()
        // ROUND 50: a cancel is an open; the strip must be square on the way
        // back up even though it was rounded under the finger.
        (liveContentView as? LNPopupContentView)?.ln_amrSetGlassCornerRadius(-1)
        // The artwork stays in the Now Playing view for a cancel. Retire any
        // overlay left from the drag so it cannot draw a second copy — tick
        // AND native (the close swoop keyframe cannot run backwards, so a
        // native dismiss surface would park frozen at the release point).
        ArtMorphController.shared.endMorph()
        NativeMorphDriver.retireArtOverlay()
        // Late-orphan sweep: a duplicate/late announce can plant an overlay
        // AFTER this retire (the race the device still shows). On a cancel
        // there is never a legit overlay — the in-view art covers the whole
        // return — so anything carrying mid-flight is an orphan. Re-check
        // once the spring-back is underway; gated on no newer flight having
        // begun since (announcedAt bump = abort).
        // NOTE: no announcedAt gate — the commit announce legitimately
        // bumps it after prepare, and gating on it aborted every sweep
        // (which is why the freeze survived). cancelOpenFlight is cleared
        // by any non-cancel flight, so a stale sweep still cannot touch a
        // legit overlay.
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 250_000_000)
            guard cancelOpenFlight, transitioning else { return }
            ArtMorphController.shared.endMorph()
            NativeMorphDriver.retireArtOverlay()
        }
        // A cancel never reaches SharedGlassController.end(); hand the bar's
        // sublayer transform back now so the floating tab bar can move it
        // freely on the next scroll.
        SharedGlassController.shared.restoreBarThrow()
        if nativeArtHandoff == nil {
            nativeArtHandoff = liveArtSlotFrame
        }
        previousP = p
        announcedAt = CACurrentMediaTime()
        amrLastTickTime = CACurrentMediaTime()
        if debugLogging {
            PopupTransitionProgress.flog("TR cancel-open prepared p=\(String(format: "%.2f", p)) art=\(String(describing: nativeArtHandoff))")
        }
    }

    /// The artwork the morph is currently carrying.
    var morphImage: UIImage?

    /// The bar-art thumb frame captured while quiescent.
    private(set) var lastBarArtFrame: CGRect = .zero

    /// Provider supplies the bar thumb (window frame + image). Called by the
    /// driver ONLY at rest ticks; garbage frames are rejected by sanity
    /// checks, so mid-relayout values (v1's y=-20) never poison the morph.
    var barArtProvider: (() -> (frame: CGRect, image: UIImage?)?)?

    /// The REAL Now Playing art slot frame in window/global coordinates,
    /// registered by NowPlayingView's art slot when laid out. Used as the
    /// morph's end frame; the traced fallback covers first-open-before-layout.
    ///
    /// The setter VALIDATES: SwiftUI's onGeometryChange can fire a pre-window
    /// pass anchored at (0,0) — accepting it sent the morph to the top-left
    /// corner (device-confirmed: dismiss art grew from the corner and
    /// vanished; open overshot to the corner before the handoff jump). The
    /// real slot is centered (~x 70..121, y 138) and never touches an edge.
    private var _npArtFrame: CGRect = ArtMorphController.tracedNPArtFrame
    /// TRUE when the driver's current tick sees presentation == model (the
    /// sheet is genuinely at rest — the same signal endpoint calibration
    /// uses). The art endpoint only adopts frames from this state.
    private(set) var isAtRest = true
    private var pendingNPArtFrame: CGRect?
    private var npArtSettleTask: Task<Void, Never>?
    /// Last frame pushed by NowPlayingView's art sink, kept whether or not it
    /// was adopted. Pushes only happen on layout / isPlaying / showQueue
    /// changes; the driver adopts the latest one once it is genuinely at
    /// open-rest (see `tick()`), because the pushes that matter arrive while
    /// `transitioning` is still true and must not be adopted mid-flight.
    private var latestNPArtPush: CGRect?
    /// The art slot's visual side length, published DIRECTLY by the view
    /// (342 playing / 249.33 paused; nil in queue mode, which the geometry
    /// path owns). Required because the play-zoom is a `scaleEffect`: layout
    /// never changes, so the geometry callback cannot observe the size flip,
    /// and the endpoint stayed at the paused box forever.
    var npArtSide: CGFloat?

    var npArtFrame: CGRect {
        get {
            // The published side can be stale or still nil (it is only sent on a few
            // view events), and the flight then lands at the paused size and snaps to
            // the playing one. Ask the player at flight time (portrait: 342 playing,
            // 249.33 paused). nil + a small slot = queue mode (~98pt header art):
            // leave that to the geometry path. Landscape keeps its fitted value.
            var side = npArtSide
            if UIScreen.main.bounds.height > UIScreen.main.bounds.width,
               side != nil || _npArtFrame.width > 200 {
                side = MusicBackend.shared.player.isPlaying ? 342.0 : 249.33
            }
            guard let side else { return _npArtFrame }
            let cx = _npArtFrame.midX, cy = _npArtFrame.midY
            return CGRect(x: cx - side / 2, y: cy - side / 2,
                          width: side, height: side)
        }
        set {
            let screen = UIScreen.main.bounds
            // width > 60 (not 100): the QUEUE-state art slot is ~98pt wide
            // (compact header) — dismissing from the queue view must fly the
            // art from THERE (device report: "in queue view … art goes
            // nowhere"). The origin checks still reject (0,0)-anchored
            // pre-window garbage.
            guard newValue.width > 60, newValue.height > 60,
                  newValue.minX > 1, newValue.minY > 1,
                  newValue.maxX < screen.width + 1,
                  newValue.maxY < screen.height + 1 else {
                if debugLogging {
                    PopupTransitionProgress.flog("TR npArt REJECTED \(newValue)")
                }
                return
            }
            // Round 9 (device trace): during ANY transition the slot's
            // reported global frame is a MOVING target — the whole sheet is
            // sliding, so onGeometryChange streams mid-ride frames ((24, 230,
            // 342) at p≈0.98 was accepted and POISONED the morph endpoint;
            // the next open flew the art to that stale spot — "moving to the
            // wrong position"). Only fullscreen-rest layouts are trusted
            // (queue state included — it only exists at open rest).
            // Silent: this fires EVERY frame during a ride (expected — the
            // sheet is moving), and logging it would add per-frame file I/O
            // mid-transition.
            //
            // Round 19 (trace-proven): the open endpoints drifted (y=124,
            // 127, junk 207 vs the true rest 138.3/92) because adoption ran
            // at p>0.97 — the sheet still settles the last ~30pt AFTER
            // that, and the final true-rest frame event never replaces the
            // poisoned one. Gate on TRUE REST: the driver's presentation ==
            // model signal (the same one endpoint calibration trusts).
            // Frames during ANY residual motion are never queued.
            // Round 19 (pixel-proven): the play-zoom is a `scaleEffect` — it
            // never changes layout, so onGeometryChange does NOT re-fire when
            // `isPlaying` flips. The only pushes that occur at genuine rest
            // are the initial ones (progress == 0, before the popup ever
            // opened), so the old debounce flow adopted the paused 249.33 box
            // and NEVER refreshed it — telemetry: playing=true, npArt=249.33
            // for every frame of every flight. Keep the latest push and let
            // `tick()` adopt it once genuinely at open-rest. No debounce:
            // isAtRest already means "the sheet has settled".
            latestNPArtPush = newValue
            if !transitioning, isAtRest, progress > 0.5, newValue != _npArtFrame {
                _npArtFrame = newValue
                if debugLogging {
                    PopupTransitionProgress.flog("TR npArt adopted \(newValue)")
                }
            }
        }
    }

    // DEBUG-HARNESS (temporary): on-device transition tracing. TEMP=true
    // while verifying the v2 choreography from console logs; flip to false
    // for a clean release build.
    var debugLogging = false

    /// Throttle state for the sheet-width trace (see tick()).
    private var loggedSheetW: CGFloat = -1
    private var loggedSheetX: CGFloat = -1

    /// Throttle state for the round-30 BOX measurement (see `debugBoxMeasure`).
    private var loggedBoxH: CGFloat = -1
    private var loggedBoxBottom: CGFloat = -1

    /// DEBUG-HARNESS (temporary): dump REAL frames (PNG) + per-tick geometry
    /// for every flight. Enabled by the `-AMR-capture` launch arg. Inert
    /// otherwise; removed at sign-off.
    var captureFrames = false
    private var captureConfigured = false

    /// Device-side trace file — survives dead console captures (devicectl
    /// console attach silently drops sessions; this file can be pulled from
    /// the app container afterwards regardless).
    nonisolated static let logFileURL = URL(fileURLWithPath: NSTemporaryDirectory())
        .appendingPathComponent("amr-transition.log")

    static func flog(_ line: String) {
        // Call sites are already gated on debugLogging; this is the sink.
        print(line)
        let text = line + "\n"
        guard let data = text.data(using: .utf8) else { return }
        let fm = FileManager.default
        if let attrs = try? fm.attributesOfItem(atPath: logFileURL.path),
           (attrs[.size] as? Int) ?? 0 > 512_000 {
            try? fm.removeItem(at: logFileURL)
        }
        if let handle = try? FileHandle(forWritingTo: logFileURL) {
            defer { try? handle.close() }
            try? handle.seekToEnd()
            try? handle.write(contentsOf: data)
        } else {
            try? text.write(to: logFileURL, atomically: true, encoding: .utf8)
        }
    }

    /// DEBUG-HARNESS (round 28, temporary): a SECOND sink for the flight
    /// furniture inventory. `amr-transition.log` deletes itself once it passes
    /// 512 KB, so a one-shot dump written there can rotate away between pulls;
    /// this file is append-only and small.
    nonisolated static let furnitureFileURL = URL(fileURLWithPath: NSTemporaryDirectory())
        .appendingPathComponent("amr-furniture.log")

    /// Never gated on a launch flag: the duplicate music bar has to be named by
    /// the device, not guessed from the framework source.
    nonisolated static func flogFurniture(_ text: String) {
        print(text)
        print("---")
        guard let data = (text + "\n---\n").data(using: .utf8) else { return }
        if let handle = try? FileHandle(forWritingTo: furnitureFileURL) {
            defer { try? handle.close() }
            try? handle.seekToEnd()
            try? handle.write(contentsOf: data)
        } else {
            try? (text + "\n---\n").write(to: furnitureFileURL, atomically: true, encoding: .utf8)
        }
    }

    /// The live popup BAR view (the DOCKED bottom bar). Since the top
    /// resting bar (TopRestingBar) carries the bar UI through the dismissal
    /// ride, the docked bar is shown ONLY at rest-closed — hidden for the
    /// whole transition in both directions — and its art thumbnail returns
    /// when the morph hands the artwork back at the dock.
    var barViewProvider: (() -> LNPopupBar?)?

    /// The bar's REAL dock frame (window coords), captured at closed rest —
    /// the glass capsule's dismissal target (round 18: the fake 780 band
    /// sat 75pt below the real dock).
    private(set) var lastDockBarFrame: CGRect?

    private var displayLink: CADisplayLink?
    weak var contentView: UIView?

    /// STRONG ref held only for the duration of a flight. The framework
    /// releases its weak content view mid-dismissal, the weak property above
    /// then goes nil, and the tick's guard bailed ~690ms into the flight (only
    /// 2 motion frames in an 1100ms flight): the app-driven art + glass FROZE
    /// mid-collapse while the CA-driven sheet kept sliding. Released as soon
    /// as the flight ends at rest, so nothing outlives the popup.
    private var heldContentView: UIView?

    /// The view used for driving geometry: the framework's weak ref, falling
    /// back to the strong flight hold.
    var liveContentView: UIView? { contentView ?? heldContentView }
    private var previousP: CGFloat = 0
    /// Sticky dismiss-drag corner latch. Set once the sheet is being dragged
    /// below half from near-open, and held until the flight ends, so a jittery
    /// delta or a paused finger cannot flip the blur crop back to square.
    private(set) var dragCornersRounded = false
    /// True while the blur crop is in its dismiss (rounded-top) shape, so a
    /// cancel can restore the square crop even after the glass goes inactive.
    private var lastBlurDismissing = false
    // ROUND 44 (jank): view reordering fires layout passes — throttled below.
    private var lastZReorderAt: CFTimeInterval = 0
    private var cachedBarArt: (frame: CGRect, image: UIImage?)?
    /// Read-only view for NativeMorphDriver (spike): same snapshot the tick
    /// path's beginMorph uses, without touching the tick flow.
    var cachedBarArtForNative: (frame: CGRect, image: UIImage?)? { cachedBarArt }

    /// The art slot's CURRENT window frame, carried by the sheet's live
    /// presentation offset. Used when a flight hands the artwork from the
    /// finger to an animator mid-ride: the artwork must be picked up exactly
    /// where the eye last saw it, not at either endpoint.
    var liveArtSlotFrame: CGRect {
        guard let cv = liveContentView else { return npArtFrame }
        let top = cv.layer.presentation()?.frame.minY ?? cv.frame.minY
        return npArtFrame.offsetBy(dx: 0, dy: top - openMinY)
    }

    /// The art slot's frame when the sheet is fully down. The detached
    /// shadow rides this slot during a dismissal.
    var closedArtSlotFrame: CGRect {
        npArtFrame.offsetBy(dx: 0, dy: closedMinY - openMinY)
    }

    /// Mid-flight only: a live slot frame is a handoff candidate while the
    /// sheet is genuinely between the endpoints. At either rest we return
    /// nil so callers keep their direction-specific endpoint (bar thumb on
    /// an open, fullscreen slot on a close).
    var midFlightArtFrame: CGRect? {
        guard let cv = liveContentView else { return nil }
        let top = cv.layer.presentation()?.frame.minY ?? cv.frame.minY
        let span = closedMinY - openMinY
        guard span > 40,
              top > openMinY + 2,
              top < closedMinY - 40 else { return nil }
        return npArtFrame.offsetBy(dx: 0, dy: top - openMinY)
    }

    /// Spike: the animator is about to own the artwork. Retire the tick overlay
    /// first — two creators means two artworks, and the announce is not
    /// guaranteed to have told us early (the framework notes a manual drag need
    /// not announce). Idempotent.
    ///
    /// The frame is captured BEFORE teardown: the release seam must pick the
    /// art up where it currently is (owner: a cancelled drag lost the art, a
    /// committed one jumped to the fullscreen slot).
    func handArtToNativeDriver() {
        guard ArtMorphController.shared.isCarrying else { return }
        nativeArtHandoff = ArtMorphController.shared.debugFrame
        ArtMorphController.shared.endMorph()
    }
    private var nativeArtHandoff: CGRect?
    func takeNativeArtHandoff() -> CGRect? {
        defer { nativeArtHandoff = nil }
        return nativeArtHandoff
    }
    /// The tick overlay's live frame, if it is carrying one right now.
    var currentTickArtFrame: CGRect? {
        ArtMorphController.shared.isCarrying ? ArtMorphController.shared.debugFrame : nil
    }
    private var lastLoggedP: CGFloat = -1

    /// Full-resolution artwork for the morph. The bar's baked 90px thumbnail
    /// would be blown up to 342pt on the way to the NP slot — the "low quality"
    /// art the device report flagged. Loaded once per current track (cached in
    /// ArtworkLoader), falling back to the bar thumb until it arrives.
    private var fullArt: UIImage?
    /// Read-only view for NativeMorphDriver (spike).
    var fullArtForNative: UIImage? { fullArt }
    private var fullArtURL: URL?
    private var fullArtTask: Task<Void, Never>?

    private var announceObserver: NSObjectProtocol?

    /// Round 8: the framework announces the transition at the EXACT gesture
    /// moment (tap / drag start), before any animation frame. Everything
    /// visual flips HERE — morph begins from the true source frame, NP slot
    /// hides and the bar vanishes to 0 instantly — so the first animated
    /// frame is already fully choreographed. The next driver tick then
    /// recognizes the transition (band re-entrancy guard), resyncs
    /// previousP, and runs the normal state machine.
    private func wireEarlyAnnounce() {
        guard announceObserver == nil else { return }
        announceObserver = NotificationCenter.default.addObserver(
            forName: NSNotification.Name("LNPopupBarAMRTransitionWillBegin"),
            object: nil, queue: .main) { [weak self] note in
            // Extract the Sendable payload BEFORE crossing the isolation
            // boundary — the Notification itself must not cross (Swift 6
            // strict sending diagnostics).
            let opening = (note.userInfo?["opening"] as? NSNumber)?.boolValue ?? false
            // Spike: ownership for THIS flight, decided by the framework at the
            // announce (see LNPopupBar.h) — the driver's live flags do not
            // exist yet, and starting a tick overlay the seam will supersede a
            // few statements later is exactly what put art in two places.
            let nativeArt = (note.userInfo?["nativeArt"] as? NSNumber)?.boolValue ?? false
            let nativeGlass = (note.userInfo?["nativeGlass"] as? NSNumber)?.boolValue ?? false
            // ROUND 54 (no animation before release): the pre-drag setup is
            // not a commit — record direction + baseline, start nothing.
            let deferred = (note.userInfo?["deferred"] as? NSNumber)?.boolValue ?? false
            MainActor.assumeIsolated {
                guard let self else { return }
                self.handleEarlyAnnounce(opening: opening, nativeArt: nativeArt, nativeGlass: nativeGlass, deferred: deferred)
            }
        }
    }

    /// Early-wire: begin the morph NOW (frame truth from the providers),
    /// mark direction + flight immediately, resync the progress baseline.
    ///
    /// ROUND 54 (owner: nothing starts until release): a `deferred` announce
    /// is the pre-drag setup, not a commit — record direction/baseline/arm
    /// only. The commit/cancel announce arrives at release and runs the full
    /// path below, so a dismiss drag plays its fixed animation from the
    /// release point instead of fading mid-drag.
    private func handleEarlyAnnounce(opening: Bool, nativeArt announcedNativeArt: Bool, nativeGlass: Bool, deferred: Bool = false) {
        guard contentView?.superview != nil else { return }
        if amrFrameworkTransition { isDismissing = !opening; return }   // TEST 1e: no choreography
        // Owner (2026-10-20): both directions stay on the animator (one clock,
        // render-server smooth). OPEN is a straight frame interpolation; CLOSE
        // adds a CAKeyframeAnimation to the native overlay's position so the
        // art takes the down-first/sideways-second swoop without a tick.
        let nativeArt = announcedNativeArt
        NativeMorphDriver.noteAnnounce(opening: opening, nativeArt: nativeArt, nativeGlass: nativeGlass)
        let dismissing = !opening
        // A top-half release is a CANCELLED dismiss drag. At this moment the
        // finger-down latch is still set (the active=NO notification posts
        // after the transition starts), so this is the one place that can
        // tell a cancel from a normal tap/upward open. A cancel must continue
        // the art from the now-playing slot and keep the bar/capsule hidden.
        let pAtAnnounce = currentP()
        let isCancelOpen = opening && (freezeDismissingDrag || cancelPrepared) && pAtAnnounce > 0.02
        if deferred {
            isDismissing = dismissing
            cancelOpenFlight = false
            cancelPrepared = false
            announcedAt = CACurrentMediaTime()
            previousP = pAtAnnounce
            amrLastTickTime = CACurrentMediaTime()
            return
        }
        // Round 10 (device-proven): a drag RELEASE fires a second announce
        // (the commit). If the morph is already flying the SAME direction,
        // keep it — re-beginning re-anchored the overlay to its start frame.
        //
        // Spike: unless the ART just changed owners. The drag ran tick; its
        // release hands the art to the animator, so the tick overlay must
        // stand down here or the two overrides draw the same artwork.
        if ArtMorphController.shared.isCarrying && isDismissing == dismissing {
            if nativeArt {
                handArtToNativeDriver()
            }
            cancelOpenFlight = isCancelOpen
            if !opening {
                cancelPrepared = false
            }
            if isCancelOpen {
                hideBarChromeForFlight()
                if nativeArt, nativeArtHandoff == nil {
                    nativeArtHandoff = liveArtSlotFrame
                }
            }
            previousP = currentP()
            if debugLogging {
                PopupTransitionProgress.flog("TR announce (continuation, morph \(nativeArt ? "handed to animator" : "kept")) p=\(String(format: "%.2f", previousP))")
            }
            return
        }
        if ArtMorphController.shared.isCarrying {
            if nativeArt {
                handArtToNativeDriver()
            } else {
                ArtMorphController.shared.endMorph()
            }
        }
        cancelOpenFlight = isCancelOpen
        if !opening {
            cancelPrepared = false
        }
        if isCancelOpen {
            // The drag already hid the bar. Never let the open announce skip
            // the hide: without this the bar/capsule glass reappeared at the
            // top while the sheet sprang back (owner, 2026-10-20).
            hideBarChromeForFlight()
            // Begin the native art at the live now-playing slot, not the bar
            // thumb. `midFlightArtFrame` is unreliable at the seam because the
            // content model has already been set to open; this frame was
            // captured while the sheet was still at the release point.
            if nativeArt, nativeArtHandoff == nil {
                nativeArtHandoff = liveArtSlotFrame
            }
        }
        // Spike (native glass flight): the glass already rides the framework
        // animator — the tick's end/begin cycle would destroy the live view
        // (end() nils container/effectView) and rebuild a frozen one the
        // tick then refuses to drive. Skip the cycle; the capsule geometry
        // it captures does not move between flights. On a GESTURE release the
        // glass is still ours (`nativeGlass` false), so the cycle runs as
        // before and the finger-exact shaping and settle continue.
        if !nativeGlass {
            SharedGlassController.shared.end()
        }
        // Round 16: kill any pending endpoint adoption — a transition just
        // started; whatever was pending is a ride frame by definition.
        pendingNPArtFrame = nil
        npArtSettleTask?.cancel()
        npArtSettleTask = nil
        isDismissing = dismissing
        // Owner (2026-10-20): a cancelled dismiss must restore the in-view
        // artwork as the sheet springs back. `dismissHoldingArt` is latched
        // on the drag-down entry and used to keep the slot hidden through a
        // real dismissal's last frames; without this clear it stayed latched
        // forever after a top-half release, so the art was gone once the
        // handoff overlay retired. Open flights clear it; dismiss keeps it.
        if !dismissing {
            dismissHoldingArt = false
        }
        announcedAt = CACurrentMediaTime()
        // Round 19 (pixel-proven): do NOT set artInFlight here. The announce
        // fires BEFORE the strip moves, so the next tick() sees p still at the
        // extreme (0.000 open / 1.000 dismiss) -> nowArtInFlight=false -> the
        // artInFlight flip block called SharedGlassController.end() on frame 1,
        // destroying the glass before it ever drew (glassActive=false on every
        // captured frame). The tick owns artInFlight; let it set the flag when
        // p actually enters the band.
        previousP = currentP()
        // Bar chrome fades from 0 at the release point to 1 at the dock.
        // Open flights reset it; a dismissal records where it was let go.
        if dismissing {
            barFadeStartP = previousP
        } else {
            barFadeStartP = 1
        }
        // (Spike: on a native-ART flight the tick overlay is not created — the
        // driver's overlay owns the art from the animator's first frame, and
        // two creators means two artworks on screen. The glass follows its own
        // flag: a gesture release keeps the tick glass even when the art is
        // native. The Round-14 rule below still holds for tick flights: opens
        // fly from the dock to the LAST SETTLED fullscreen slot, which
        // _npArtFrame always holds.)
        if !nativeArt, !isCancelOpen {
            // Tick fallback only (native owns the real flight) — and never
            // on a cancel: the in-view art is pinned for the whole return,
            // so a fresh overlay from the dock would double-draw it.
            // Start at the live slot so a release never jumps vertically.
            let closeStart = opening ? nil : liveArtSlotFrame
            beginMorph(opening: opening, startP: previousP, startFrameOverride: closeStart)
        }
        if !nativeGlass {
            SharedGlassController.shared.begin(progress: previousP)
        }
        if captureFrames || !opening { TransitionFrameCapture.shared.begin(direction: opening) }
        // Arm the stall watchdog for this flight.
        amrLastTickTime = CACurrentMediaTime()
        amrFlightActive = true
        // Round 29 (device-dump proven): hide the docked bar's chrome HERE, at
        // the announced gesture moment — before the first animation frame.
        //
        // Round 31: only where the tick would hide it too, because the OPEN was
        // un-hidden and the two rules disagree there. On a DISMISSAL the tick's
        // chrome rule is `progress <= 0.75` and the announce arrives at p≈1.0,
        // so the tick hides the bar as well — they agree, no race. On an OPEN
        // the choreography is deliberately the opposite (round 25: "the music
        // bar should hang at the top of the glass shape when clicking" — the
        // bar's contents are part of the open stack), so the tick would RESTORE
        // whatever this hides one frame later: the bar would blink out for
        // frame 1 and put an empty frame at the head of every open. In
        // glass-only debug there is no such disagreement — the tick's target is
        // 0 for a whole flight, so the hide is kept in both directions.
        if !opening || amrGlassOnlyDebug {
            hideBarChromeForFlight()
        }
        if debugLogging {
            PopupTransitionProgress.flog("TR announce \(opening ? "OPEN" : "DISMISS") p=\(String(format: "%.2f", previousP))")
        }
    }

    /// Round 29: ONE authority for "the docked bar is not part of this frame".
    ///
    /// `handleEarlyAnnounce` has always promised "the bar vanishes to 0
    /// instantly — so the first animated frame is already fully choreographed",
    /// but the code that zeroes the bar lived only in the tick's bar-chrome
    /// block. A tick cannot act before it has SEEN the transition, which takes
    /// until p≈0.05–0.08, and the device says exactly what happens in that
    /// window. Pulled from `amr-furniture.log`, at the start of an open:
    ///
    ///     FURN begin-open p=0.06
    ///       bar LNPopupBar winFrame=(0,0,390,48) alpha=1.00 isHidden=N
    ///
    /// The real bar is at FULL opacity with its contents drawn while it is
    /// still leaving the dock — so at the bottom of the screen there are two
    /// bar-shaped things at once: the real bar (carrying the music bar's UI)
    /// and the app's glass pane, whose silhouette at p≈0 IS the capsule. That
    /// is the owner's "two duplicate bars at the bottom of the screen … when
    /// opening", and the tick's later hide is the "one not moving disappear".
    private func hideBarChromeForFlight() {
        guard let bar = barViewProvider?() else { return }
        if bar.alpha != 0 {
            bar.alpha = 0
            if debugLogging { PopupTransitionProgress.flog("TR flight chrome hide (announce)") }
        }
        if bar.isUserInteractionEnabled {
            bar.isUserInteractionEnabled = false
        }
        bar.ln_amrSetCapsuleGlassVisible(false)
        _ = bar.ln_amrSuppressTransitionMirror()
    }

    private init() {
        wireEarlyAnnounce()
        interactiveDragObserver = NotificationCenter.default.addObserver(
            forName: NSNotification.Name("LNPopupBarAMRInteractiveDrag"),
            object: nil, queue: .main) { [weak self] note in
            let active = (note.userInfo?["active"] as? NSNumber)?.boolValue ?? false
            MainActor.assumeIsolated {
                let was = self?.interactiveDragActive ?? false
                self?.interactiveDragActive = active
                // Latch the drag direction at the finger-down edge: a drag
                // that starts near-open is a dismiss drag (freeze it); one
                // that starts near-dock is an open drag (live, as today).
                // Do NOT clear on release: the cancel announce can run after
                // the active=NO notification, and it needs this latch to tell
                // a top-half cancel from a normal open. The next finger-down
                // resets it, and the tick only reads it while a drag is live.
                if active, !was {
                    self?.freezeDismissingDrag = (self?.progress ?? 1) > 0.5
                    self?.dragCornersRounded = false
                }
            }
        }
    }

    /// Called from the popupContentViewCustomizer (which re-runs on every
    /// popup state change — sometimes mid-flight). Silent repoint + resync;
    /// never emits events.
    nonisolated func attach(contentView: UIView) {
        MainActor.assumeIsolated {
            if !self.captureConfigured {
                self.captureConfigured = true
                if LaunchHooks.enabled, ProcessInfo.processInfo.arguments.contains("-AMR-capture") {
                    self.captureFrames = true
                    TransitionFrameCapture.shared.enabled = true
                }
                if LaunchHooks.enabled, ProcessInfo.processInfo.arguments.contains("-AMR-slowmo") {
                    // DEBUG: run every animation on the key window at a quarter
                    // speed. An OPEN is animated by the framework (only a
                    // dismissal is dragged 1:1 by the finger), so this is the
                    // only way to watch the open frame by frame. Inert unless
                    // the flag is passed; combine with `-AMR-cycle` for an
                    // unattended open/dismiss/open run.
                    UIApplication.shared.connectedScenes
                        .compactMap { $0 as? UIWindowScene }
                        // `-AMR-slowmo 0.02` picks the speed; a bare flag / YES = quarter speed.
                        .first?.keyWindow?.layer.speed = {
                            let s = UserDefaults.standard.double(forKey: "AMR-slowmo")
                            return Float(s > 0 && s < 1 ? s : 0.25)
                        }()
                }
            }
            if self.contentView !== contentView {
                self.contentView = contentView
                // Resync against the new view's on-screen position so the
                // next delta is honest.
                previousP = self.currentP()
                if debugLogging {
                    PopupTransitionProgress.flog("TR attach h=\(String(format: "%.0f", contentView.frame.height)) p=\(String(format: "%.2f", previousP))")
                }
            }
            if displayLink == nil {
                let link = CADisplayLink(target: self, selector: #selector(tick))
                link.add(to: .main, forMode: .common)
                // Round 7: the default mode starves during tracked pan
                // gestures (the dismiss/open drag) — the morph visibly
                // dropped to ~2/3 of the drag's frame rate. .tracking keeps
                // the driver live DURING an interactive drag.
                link.add(to: .main, forMode: .tracking)
                // Round 7: dense in-betweens along the curved art path —
                // request 120 Hz from the display link that drives the
                // morph (the overlay is a plain snapshot, never animated
                // internally, so per-frame interpolation is what matters).
                if #available(iOS 15.0, *) {
                    link.preferredFrameRateRange = CAFrameRateRange(minimum: 60, maximum: 120, preferred: 120)
                }
                displayLink = link
            }
        }
    }

    /// The framework's content-view backing effect view (weak, lazy-found).
    private weak var backingEffectView: UIVisualEffectView?
    private var didDumpSubviewTree = false
    private var lastChromeVisible: Bool?
    private var lastCapsuleVisible: Bool?
    private weak var lastChromeBar: LNPopupBar?

    /// The framework paints an OPAQUE systemBackground UIVisualEffectView
    /// behind the popup content when translucent == NO (LNPopupContentView
    /// `_applyBackgroundEffectWithContentViewController`, iOS 26.1 path).
    /// That white sheet sits under the ENTIRE choreography — it masked the
    /// liquid glass (the material could only blur the sheet, never the app),
    /// made the backdrop blur's fade read as dead, and showed as "a constant
    /// background that never fades". Re-assert a clear backing: both the
    /// customizer and the framework re-apply on state changes, so this is
    /// re-checked every tick. Direct children only — the SwiftUI hosting
    /// view's own material views are descendants, not children, and must
    /// not be touched.
    private func normalizeContentViewBackground() {
        guard let contentView, contentView.superview != nil else { return }
        if backingEffectView == nil || backingEffectView?.window == nil {
            backingEffectView = contentView.subviews
                .lazy
                .compactMap { $0 as? UIVisualEffectView }
                .first
        }
        guard let effectView = backingEffectView else {
            // One-time diagnosis: dump the content view's subtree so a miss
            // is visible in the console instead of silent.
            if debugLogging, !didDumpSubviewTree {
                didDumpSubviewTree = true
                let describe: (UIView, Int) -> String = { v, depth in
                    let pad = String(repeating: "  ", count: depth)
                    let kids = v.subviews.map { String(describing: type(of: $0)) }.joined(separator: ", ")
                    return "\(pad)\(type(of: v)) frame=\(v.frame) kids=[\(kids)]"
                }
                PopupTransitionProgress.flog("TR tree root=\(describe(contentView, 0))")
                for a in contentView.subviews {
                    PopupTransitionProgress.flog("TR tree   child=\(describe(a, 1))")
                    for b in a.subviews.prefix(6) {
                        PopupTransitionProgress.flog("TR tree     grand=\(describe(b, 2))")
                    }
                }
            }
            return
        }
        // isHidden is STICKY: the framework re-applies the systemBackground
        // color effect on every layout pass, so clearing `effect` loses the
        // race (the gray sheet kept flickering back). Hiding the view wins
        // permanently unless the framework explicitly unhides it — which we
        // detect and log.
        if !effectView.isHidden {
            effectView.isHidden = true
            if debugLogging {
                PopupTransitionProgress.flog("TR sheet hidden \(type(of: effectView)) effect=\(String(describing: effectView.effect))")
            }
        }
        if effectView.effect != nil { effectView.effect = nil }
        if effectView.backgroundColor != UIColor.clear {
            effectView.backgroundColor = UIColor.clear
        }
    }

    /// DEBUG-HARNESS (round 28, temporary): inventory the views around the popup
    /// bar, by class name, real window frame, alpha and hidden state.
    ///
    /// The owner's report cannot be settled from the framework source: during an
    /// open there are two music bars, one static and one carrying the bar's UI
    /// contents. Whatever paints the second one, the app's `bar.alpha`
    /// choreography cannot switch it off, and the reason is structural — alpha
    /// inherits down a view's OWN subtree, never sideways, so the culprit is a
    /// SIBLING of the bar, not a child of it. This dumps the bar, its host's
    /// children and the window's children (the three places a sibling can live)
    /// so the device names it. Pull `tmp/amr-furniture.log` afterwards.
    private func dumpFlightFurniture(_ tag: String) {
        var out = ["FURN \(tag) p=\(String(format: "%.2f", currentP()))"]

        func describe(_ label: String, _ v: UIView) {
            let f = v.convert(v.bounds, to: nil)
            out.append(String(format: "  %@ %@ winFrame=(%.0f,%.0f,%.0f,%.0f) alpha=%.2f isHidden=%@ layerHidden=%@ onWindow=%@",
                              label, String(describing: type(of: v)),
                              f.minX, f.minY, f.width, f.height,
                              v.alpha, v.isHidden ? "Y" : "N", v.layer.isHidden ? "Y" : "N",
                              v.window == nil ? "N" : "Y"))
        }

        guard let bar = barViewProvider?() else {
            out.append("  bar=nil (no provider)")
            PopupTransitionProgress.flogFurniture(out.joined(separator: "\n"))
            return
        }

        describe("bar", bar)
        if let host = bar.superview {
            out.append("  host=\(type(of: host)) children=\(host.subviews.count) (bar is child \(host.subviews.firstIndex(of: bar).map(String.init) ?? "?"))")
            for (i, s) in host.subviews.enumerated().prefix(30) {
                describe("host[\(i)]\(s === bar ? " <==BAR" : "") \(s === SharedGlassController.shared.glassContainerView ? " <==GLASS" : "") ", s)
            }
        } else {
            out.append("  host=nil")
        }
        if let win = bar.window {
            out.append("  window=\(type(of: win)) children=\(win.subviews.count)")
            for (i, s) in win.subviews.enumerated().prefix(30) {
                describe("win[\(i)]\(s === bar ? " <==BAR" : "") ", s)
            }
        } else {
            out.append("  window=nil")
        }
        out.append("  barChildren=\(bar.subviews.count)")
        for (i, s) in bar.subviews.enumerated().prefix(16) {
            describe("bar[\(i)] ", s)
            // One level deeper: the bar's actual artwork/labels/buttons live
            // under the touch passthrough view, so their alpha is the only way
            // to tell a bar that is hidden from a bar that is merely
            // background-less (its glass is stripped, but the CONTENT stays).
            for (j, t) in s.subviews.enumerated().prefix(12) {
                describe("bar[\(i)][\(j)] ", t)
            }
        }
        // ROUND 44: strip children (glass-container placement proof) + depth 3
        // (bar labels live under the content view — text-missing diagnosis).
        if let strip = liveContentView {
            out.append("  strip=\(type(of: strip)) children=\(strip.subviews.count)")
            for (i, s) in strip.subviews.enumerated().prefix(30) {
                describe("strip[\(i)]\(s === SharedGlassController.shared.glassContainerView ? " <==GLASS" : "") ", s)
            }
        } else {
            out.append("  strip=nil")
        }
        if let passthrough = bar.subviews.first {
            for (j, t) in passthrough.subviews.enumerated().prefix(12) {
                for (k, u) in t.subviews.enumerated().prefix(12) {
                    describe("barC[\(j)][\(k)] ", u)
                }
            }
        }
        PopupTransitionProgress.flogFurniture(out.joined(separator: "\n"))
    }

    private func currentP() -> CGFloat {
        guard let contentView = liveContentView,
              contentView.superview != nil else { return previousP }
        let presented = contentView.layer.presentation()
        let minY = presented?.frame.minY ?? contentView.frame.minY
        let span = closedMinY - openMinY
        guard calibrated, span > 1 else { return previousP }
        return max(0, min(1, 1 - (minY - openMinY) / span))
    }

    // Learned endpoints (rest-state only).
    private var closedMinY: CGFloat = 0
    private var openMinY: CGFloat = 0
    private var calibrated = false

    @objc private func tick() {
        MainActor.assumeIsolated {
            amrLastTickTime = CACurrentMediaTime()
            if let cv = contentView { heldContentView = cv }
            guard let contentView = heldContentView,
                  contentView.superview != nil,
                  contentView.window != nil else {
                // DECISIVE instrumentation: if BAIL lines keep arriving at
                // 60Hz through the "missing" dismissal frames then the
                // display link is alive and OUR guard is what stops the
                // driver (the framework detaches the strip mid-dismissal).
                // If no lines arrive at all, the main thread is blocked.
                if captureFrames {
                    let cv = heldContentView
                    TransitionFrameCapture.shared.noteBail(
                        cv == nil ? "no-view" : (cv!.superview == nil ? "no-superview" : "no-window"))
                }
                return
            }
            if !amrFrameworkTransition { normalizeContentViewBackground() }
            let modelFrame = contentView.frame
            let presented = contentView.layer.presentation()
            let presentedFrame = presented?.frame
            let minY = presentedFrame?.minY ?? modelFrame.minY

            // --- Endpoint learning, REST ONLY: presentation == model means
            // nothing is animating. The zero-height geometry identifies the
            // docked state; a fullscreen-positioned frame refines the open
            // endpoint.
            let atRest = presentedFrame == nil || presentedFrame == modelFrame
            isAtRest = atRest
            if atRest {
                if modelFrame.height < 2 {
                    closedMinY = modelFrame.minY
                    openMinY = contentView.superview?.bounds.minY ?? 0
                    calibrated = true
                } else if calibrated, minY < 1 {
                    openMinY = min(openMinY, minY)
                }
            }
            guard calibrated else { return }
            let span = closedMinY - openMinY
            guard span > 1 else { return }

            var p = 1 - (minY - openMinY) / span
            p = max(0, min(1, p))
            // Collapsed content is closed, wherever it sits. The docked strip
            // MOVES when the bar minimizes/expands (tab bar scroll), which
            // read as a fake opening against the calibrated closed Y and
            // flagged `transitioning` — blanking the bar's title/artist for
            // those frames (the minimize blink).
            if (presentedFrame ?? modelFrame).height < 2 { p = 0 }
            let delta = p - previousP

            // TEST 1e: read-only progress for the Now Playing view (drag bar, blur
            // fade-in). The framework transition owns every visual; nothing else
            // in this tick runs.
            if amrFrameworkTransition {
                let nowTransitioning = p > 0.015 && p < 0.985
                if nowTransitioning && !transitioning { isDismissing = delta < 0 }
                if nowTransitioning != transitioning { transitioning = nowTransitioning }
                if abs(p - progress) > 0.0015 || (!nowTransitioning && progress != p) { progress = p }
                previousP = p
                return
            }

            // ROUND 51: sticky dismiss-drag corners. Capture the state once
            // the finger has actually taken the sheet below half, and hold it
            // for the whole flight. Direction-based decisions flickered when
            // the finger paused or the presentation jittered by a pixel.
            if cancelOpenFlight {
                dragCornersRounded = false
            } else if interactiveDragActive {
                if p > 0.5 { dragCornersRounded = true }
            } else if !isDismissing {
                dragCornersRounded = false
            }

            // ROUND 50: round the strip's top pair for the WHOLE dismiss
            // drag. This runs before every early return below and before
            // apply(), which can evaluate to 0 near the open boundary (the
            // square flicker). A cancel flips `cancelOpenFlight` and hands
            // the silhouette back to -1.
            if dragCornersRounded,
               let cv = liveContentView as? LNPopupContentView {
                cv.ln_amrSetGlassCornerRadius(40)
            }

            // --- Quiescent bar-art capture (frame sanity: real size, on
            // screen). Never trust mid-flight geometry.
            // CLOSED-REST ONLY (p < 0.02): while the popup is open the
            // framework PARKS the bar (imageView converts to a top-left
            // frame ~(37, 9, 30, 30)) — caching that sent every dismissal
            // to the top-left corner. The docked frame (37, ~714) only
            // exists while the popup is closed.
            if atRest, p < 0.02, let art = barArtProvider?(),
               art.frame.width > 10, art.frame.height > 10,
               art.frame.minY > UIScreen.main.bounds.height * 0.5,
               art.frame.minY < UIScreen.main.bounds.height {
                if debugLogging, cachedBarArt?.frame != art.frame {
                    PopupTransitionProgress.flog("TR barArt cached \(art.frame) p=\(String(format: "%.2f", p))")
                }
                cachedBarArt = art
                // Real dock capsule frame for the glass dismissal target.
                if let bar = barViewProvider?(), bar.window != nil {
                    // Measured, like currentCapsuleFrame: the bar's frame is
                    // wider than its glass, so storing the raw frame made the
                    // pane's landing rect too wide.
                    let measured = bar.ln_amrCapsuleGlassFrameInWindow()
                    let barFrame = bar.convert(bar.bounds, to: nil)
                    let usable = !measured.isNull
                        && measured.width > 10
                        && measured.width <= barFrame.width - 18
                        && abs(measured.height - barFrame.height) <= 16
                    lastDockBarFrame = usable ? measured : barFrame
                }
            }

            // --- ROUND 54 (owner: nothing starts until release): a dismiss
            // drag holds the whole choreography frozen — the sheet still
            // tracks the finger (framework), but no morph begins, no
            // progress applies, no chrome/blur moves. Calibration + the
            // dock capture above still run; everything below waits for the
            // release. The baseline stays fresh so the commit never reads
            // as a teleport.
            if interactiveDragActive && freezeDismissingDrag {
                previousP = p
                return
            }

            // --- Snap filter: the framework teleports the frame at state
            // changes (and can restart the sweep on a fresh presentation).
            // Treat big jumps as resyncs, never as transitions.
            //
            // BUT never right after an announce: the main thread stalls for
            // ~150 ms at the start of an open (Metal backdrop pipeline), the
            // first ticks are starved, and p then jumps 0 -> 0.74. That was
            // read as a teleport and killed the morph on frame 2 — the art
            // snapped to fullscreen (owner: "the animation has 2 frames").
            // An announce is authoritative: inside its window, a big delta is
            // just a late sample, not a resync.
            let sinceAnnounce = CACurrentMediaTime() - announcedAt
            if abs(delta) > 0.45, sinceAnnounce > 0.6 {
                previousP = p
                if transitioning {
                    transitioning = false
                    ArtMorphController.shared.endMorph()
                    if debugLogging { PopupTransitionProgress.flog("TR snap resync p=\(String(format: "%.2f", p))") }
                }
                return
            }

            // --- State machine. Round 8: if the framework's early announce
            // already began this transition (morph live, direction set),
            // don't re-begin here — just adopt the state. Without the guard,
            // the first tick after the announce called beginMorph again,
            // RE-ANCHORING the morph a frame late (the "adjusts to the
            // bottom then goes to the final position" artifact).
            // ROUND 53 (owner: no animation before release): while the finger
            // is down, an in-flight transition stays in flight even at the
            // band edges — reaching the dock mid-drag is a hold, not a
            // landing. The `&& transitioning` / `&& artInFlight` terms mean
            // the flag only PREVENTS ending, never starts a flight.
            let nowTransitioning = (p > 0.015 && p < 0.985)
                || (interactiveDragActive && transitioning)
            if nowTransitioning != transitioning {
                if nowTransitioning {
                    let morphAlreadyLive = ArtMorphController.shared.isCarrying
                    let opening = delta > 0
                    isDismissing = !opening
                    // Owner: the NP art slot must not pop back in for the
                    // last frames of a dismiss — hold it hidden until the
                    // next open begins (the tick owns flight flags; see
                    // round 19 in handleEarlyAnnounce).
                    dismissHoldingArt = !opening
                    if cancelOpenFlight {
                        // Cancelled dismiss: the in-view art stays pinned and
                        // rides the sheet back — a tick overlay here would be
                        // the second art frozen at the release point.
                        ArtMorphController.shared.endMorph()
                    } else if !morphAlreadyLive {
                        let exactStart = opening ? nil : liveArtSlotFrame
                        beginMorph(opening: opening, startP: p, startFrameOverride: exactStart)
                    }
                    // A tick-begun transition is just as authoritative as an
                    // announce: protect it from the snap filter too.
                    announcedAt = CACurrentMediaTime()
                    // The framework's early announce normally starts the glass,
                    // but it can bail (or not fire for a programmatic dismiss —
                    // pixel-proven: glassActive=false for an entire dismiss
                    // flight). Starting it here too is idempotent.
                    // Spike: not when the animator owns the glass — that begin
                    // would re-anchor the live view onto the tick's capsule
                    // geometry and the animator would then interpolate from a
                    // frame it never declared.
                    if !SharedGlassController.shared.isActive,
                       !NativeMorphDriver.glassActiveThisFlight {
                        SharedGlassController.shared.begin(progress: p)
                    }
                    if debugLogging {
                        PopupTransitionProgress.flog("TR >>> \(opening ? "OPEN" : "DISMISS") begin p=\(String(format: "%.2f", p))")
                    }
                    // DEBUG-HARNESS (round 28): unconditional, once per flight.
                    dumpFlightFurniture(opening ? "begin-open" : "begin-dismiss")
                } else {
                    // The morph/glass are NOT ended here (see the art-in-flight
                    // block below). Ending them at the transition band (0.985)
                    // while the in-view art only returns at 0.995 left a gap
                    // where the overlay was gone AND the art was still hidden —
                    // the art visibly vanished, then popped in at the final
                    // position (owner report).
                    if debugLogging { PopupTransitionProgress.flog("TR <<< band end p=\(String(format: "%.2f", p))") }
                    // DEBUG-HARNESS (round 28): unconditional. This is the frame
                    // the second bar is reported to vanish on, so it must be
                    // captured with everything else still in place.
                    dumpFlightFurniture(isDismissing ? "end-dismiss" : "end-open")
                }
                transitioning = nowTransitioning
            }

            // Wider band for the art-in-flight flip (see artInFlight doc).
            // ROUND 53: held like `transitioning` above — the overlay must
            // survive the dock-hold until release.
            let nowArtInFlight = (p > 0.005 && p < 0.995)
                || (interactiveDragActive && artInFlight)
            // LANDING: a dismissal is only over when the SHEET reaches the
            // dock. p 0.005 is still ~3.5pt short (minY 701 vs 705), so ending
            // the pane on the p band released it 4pt above the capsule and the
            // bar's own capsule then popped in below it — "the glass isn't
            // connected to the music bar". Ending on the sheet's own arrival
            // puts the pane's final rect exactly on the capsule (9,705,372,48)
            // before the handoff.
            let dismissLanded = isDismissing && !interactiveDragActive
                && closedMinY > 1 && minY >= closedMinY - 0.5
            // Self-recording dismiss: flush ~1s after landing so the file
            // exists without a follow-up flight (the spring tail still runs
            // after landing). Token-guarded: a re-grab (transitioning) or a
            // new flight (new begin) cancels. Only while running, so this
            // schedules once per flight, not once per rest tick.
            if dismissLanded, TransitionFrameCapture.shared.isRunning {
                let f = TransitionFrameCapture.shared.flightNumber
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    TransitionFrameCapture.shared.finishIfSettled(f)
                }
            }
            // `&& artInFlight` so the landing path fires only on the frame the
            // pane is still alive — otherwise it would re-run every tick while
            // sitting at closed rest.
            if nowArtInFlight != artInFlight || (dismissLanded && artInFlight) {
                artInFlight = dismissLanded ? false : nowArtInFlight
                // SPEC Q35 (audit fix): the glass switches 0/1 EXACTLY at the
                // fullscreen boundary — not at the transition band exit
                // (0.985), which popped it off 1.5% early. The flight band
                // (0.995) is the tightest discrete window at the boundary.
                if !artInFlight {
                    // Safety net for a cancelled dismiss whose announce was
                    // missed: once the art band closes on the open side, the
                    // in-view slot must be allowed back (p > 0.5 == open
                    // rest; a landed dismissal sits at p ≈ 0 and keeps the
                    // hold through its last frames).
                    if p > 0.5 {
                        dismissHoldingArt = false
                    }
                    // End the morph on the SAME boundary the in-view art comes
                    // back on, so the handoff is seamless (no blink).
                    // Spike: each surface retires on its own owner. A native-
                    // owned surface is retired by the animator's completion (the
                    // driver holds the end pixels for a beat there); ending it
                    // here would kill the live view mid-interpolation.
                    if !NativeMorphDriver.artActiveThisFlight {
                        ArtMorphController.shared.endMorph()
                    }
                    if !NativeMorphDriver.glassActiveThisFlight {
                        SharedGlassController.shared.end()
                    }
                }
            }

            // Adopt the slot's latest pushed endpoint once genuinely at
            // open-rest (pushes arrive mid-flight; see the setter doc).
            if !transitioning, isAtRest, progress > 0.5,
               let f = latestNPArtPush, f != _npArtFrame {
                _npArtFrame = f
            }
            // Open rest with no flight: collect a native overlay the seam
            // never closed (frozen second art on dismiss-cancel). Young
            // bridge overlays are protected by age — only seconds-old,
            // ownerless ones go.
            if !transitioning, isAtRest, progress > 0.5 {
                NativeMorphDriver.retireStaleOverlay()
            }
            // The cancel's open flight is finished; the sticky "prepared"
            // fallback is no longer needed. Keep cancelOpenFlight for the
            // open rest (parked bar/capsule stay hidden).
            if cancelOpenFlight, !transitioning, isAtRest, progress > 0.98 {
                cancelPrepared = false
            }
            // ROUND 50: snapshot the capsule ONLY at true closed rest
            // (thumb visible, chrome restored) — the tail convergence
            // target. Mid-flight/restore live reads flicker with the
            // content-sized capsule and poison the handoff.
            if !transitioning, !artInFlight, isAtRest, progress < 0.02 {
                SharedGlassController.shared.captureRestCapsule()
            }

            // Arm the capture AND the stall watchdog from the DRIVER, not only
            // from the framework's announce: a manual drag may not announce
            // (and the announce is also not guaranteed for every path), in
            // which case neither the frame log nor the watchdog ever armed and
            // every measurement silently described the scripted probe instead
            // of the owner's gesture.
            if transitioning {
                amrFlightActive = true
                amrLastTickTime = CACurrentMediaTime()
                if (captureFrames || isDismissing), !TransitionFrameCapture.shared.isRunning {
                    TransitionFrameCapture.shared.begin(direction: !isDismissing)
                }
            } else if !artInFlight {
                amrFlightActive = false
                // Defensive: at rest there must be NO silhouette mask on the
                // strip or the blur. A skipped flight (fast swipe) would
                // otherwise leave one attached and clip the whole surface
                // away on the next open.
                if let cv = liveContentView, cv.layer.mask != nil {
                    SharedGlassController.shared.clearMasks()
                }
            }

            // The landing frame forces a final apply even if p barely moved:
            // endMorph/ end() above retire the overlay on this exact tick, and
            // the bar thumbnail comes back on the same boundary — skipping the
            // apply here was a one-frame art blink (owner: art "reappears"
            // where the NP art would be at the end of the animation).
            if abs(p - progress) > 0.0015 || dismissLanded {
                progress = p
                ArtMorphController.shared.apply(progress: p)
                // Shape follows the actual motion of the sheet, not a
                // stale direction latch: up = open/square, down =
                // dismiss/round. This keeps a top-half cancel square on
                // the way back even if its announce is late.
                //
                // While the finger is down, `freezeDismissingDrag` is the
                // reliable latch: it was captured at drag start from the
                // progress (near-open = dismiss drag, near-dock = open drag).
                // Delta can be zero on the first frame, which used to leave
                // the blur square for the whole drag.
                let dragActive = interactiveDragActive
                let glassDismissing: Bool
                if dragActive {
                    glassDismissing = dragCornersRounded && !cancelOpenFlight
                } else {
                    glassDismissing = delta > 0.0005 ? false : (delta < -0.0005 ? true : shapeDismissing)
                }
                // ROUND 50: the blur is clipped by applyShapeClip, which used
                // to run only while the glass container was alive (i.e. after
                // release). The finger-down drag therefore stayed square and
                // then snapped into the glass at release. Keep applying the
                // crop through the whole drag, and once more on the cancel
                // tick that returns it to square.
                if SharedGlassController.shared.isActive || glassDismissing || lastBlurDismissing || dragActive {
                    SharedGlassController.shared.apply(progress: p, dismissing: glassDismissing, sheetTop: minY)
                }
                lastBlurDismissing = glassDismissing
            }
            // ROUND 50: keep the strip's top pair pinned to the sheet radius
            // for the whole dismiss drag. This runs AFTER apply(), because
            // apply's per-frame radius can briefly evaluate to 0 near the
            // open boundary. The latch is cleared by a cancel.
            if dragCornersRounded,
               let cv = liveContentView as? LNPopupContentView {
                cv.ln_amrSetGlassCornerRadius(40)
            }
            previousP = p

            // Sheet horizontal geometry (owner: "the glass isn't collapsing
            // horizontally to fit music bar"). The box's width is currently
            // driven by OUR curve from the SCREEN width; if the framework
            // narrows the sheet itself, our box is wider than the surface it
            // is supposed to be the edge of. Throttled to real changes so the
            // trace stays small.
            if captureFrames {
                let sw = presentedFrame?.width ?? modelFrame.width
                let sx = presentedFrame?.minX ?? modelFrame.minX
                if abs(sw - loggedSheetW) > 0.5 || abs(sx - loggedSheetX) > 0.5 {
                    loggedSheetW = sw
                    loggedSheetX = sx
                    PopupTransitionProgress.flog(String(format: "TR sheet x=%.1f w=%.1f top=%.1f p=%.3f", sx, sw, minY, p))
                }
            }

            // DEBUG-HARNESS (round 30) + ROUND 43: the BOX measurement. Round 30
            // left this UNGATED so every installed build did file I/O plus
            // view-tree string building on EVERY tick of EVERY flight — the
            // device log proves ~10 ticks/flight instead of ~80, so the whole
            // tail (bounce/rim/bar) lived for 2 frames and read as absent.
            // Gated on captureFrames now: launch with -AMR-capture to measure.
            if captureFrames, artInFlight || transitioning, let sheet = presentedFrame {
                if abs(sheet.height - loggedBoxH) > 0.5 || abs(sheet.maxY - loggedBoxBottom) > 0.5 {
                    loggedBoxH = sheet.height
                    loggedBoxBottom = sheet.maxY
                    PopupTransitionProgress.flogFurniture(
                        SharedGlassController.shared.debugBoxMeasure(p: p, sheet: sheet))
                }
            }
            // Self-recorded dismiss flights (auto-armed, no flag) must write
            // too — note() itself guards `active`, so gating on isRunning
            // covers both paths.
            if captureFrames || TransitionFrameCapture.shared.isRunning {
                TransitionFrameCapture.shared.note(
                    p: p,
                    stripMinY: minY,
                    bar: barViewProvider?().flatMap { $0.window != nil ? $0.convert($0.bounds, to: nil) : nil },
                    art: ArtMorphController.shared.debugFrame,
                    glass: SharedGlassController.shared.debugMaskRect,
                    npArt: npArtFrame,
                    barAlpha: barViewProvider?()?.alpha)
                TransitionFrameCapture.shared.noteTree {
                    var s = SharedGlassController.shared.debugContainerInfo + " || contentViewSubs=["
                    if let cv = PopupTransitionProgress.shared.liveContentView {
                        for (i, sub) in cv.subviews.enumerated() {
                            s += "\(i):\(type(of: sub)) \(sub.frame)\(sub.isHidden ? " HID" : "") | "
                        }
                    }
                    s += "] || barSubs=["
                    if let bar = barViewProvider?() {
                        s += "bar.alpha=\(bar.alpha) window=\(bar.window != nil) "
                        for (i, sub) in bar.subviews.enumerated() {
                            s += "\(i):\(type(of: sub))\(sub.isHidden ? " HID" : "") | "
                        }
                    }
                    return s + "]"
                }
            }

            // --- Bar chrome choreography (framework-true, round 5). The
            // framework PARKS the real bar just above the screen top while
            // open and drags it 1:1 with the finger during dismissal — the
            // bar IS the rider, so the owner's "top resting place" is the
            // framework's own parked bar. Its glass capsule is the traveling
            // glass: chrome stays VISIBLE for the whole flight (Q6 — build20
            // alpha=0'd it and the glass died instantly). Text/buttons inside
            // it blank via popupItem(at:) (Q5/Q32). Art thumbnail hidden for
            // the morph window; it returns when the morph hands off at the
            // dock. ¼-dismissal: the real bar reappears IMMEDIATELY, no
            // fade (Q15/Q31) — hidden until then so the strip never
            // "collapses" into a bar that isn't there yet.
            if let bar = barViewProvider?() {
                // ROUND 25 (owner spec): the bar's contents are part of the
                // OPEN stack too — glass → bar contents → background blur →
                // NP UI. "The music bar should hang at the top of the glass
                // shape when clicking": the framework couples the strip's top
                // edge to the bar's top, so the bar rides the GLASS'S top edge
                // on the way up exactly as it rides the blur's top edge down on
                // the way back.
                let chromeVisible: Bool
                if artInFlight || transitioning {
                    // Dismissal (Q15/Q31): the bar UI appears IMMEDIATELY, no
                    // fade, at ¼ of the dismissal, then rides down to the dock.
                    // p counts DOWN during dismissal — ¼ elapsed = p 0.75. Open
                    // (round 46): the pill is gone almost immediately on the
                    // way up (owner: pill + buttons visible while expanding).
                    chromeVisible = isDismissing ? (progress <= 0.75) : (progress < 0.05)
                } else {
                    // Rest: only the docked (closed) bar has chrome; the bar
                    // parked at the top while open stays at 0.
                    chromeVisible = p < 0.02
                }
                if debugLogging, chromeVisible != lastChromeVisible {
                    lastChromeVisible = chromeVisible
                    PopupTransitionProgress.flog("TR chrome \(chromeVisible ? "visible" : "hidden") p=\(String(format: "%.2f", progress)) dismissing=\(isDismissing)")
                }
                // OPEN hand-off (round 25): the background blur ramps in from
                // halfway up, so the bar's contents are handed over to it as it
                // arrives — the bar's opacity is that ramp inverted. The bar
                // and the blur live in different view layers, so matching the
                // two opacities is how the "background blur over the music bar
                // contents" stack is delivered.
                var target: CGFloat = chromeVisible ? 1 : 0
                if cancelOpenFlight {
                    // A cancelled dismiss: the bar was hidden by the drag and
                    // must stay hidden while the sheet springs back, even if a
                    // late/wrong dismiss announce left isDismissing set.
                    target = 0
                } else if isDismissing {
                    if interactiveDragActive {
                        // Finger still down: the bar is not committed and must
                        // not hang at the top of the glass. It used to start
                        // fading on the drag itself, so a top-half cancel left
                        // it visible while the sheet sprang back.
                        target = 0
                    } else {
                        // ADDITIVE (owner 2026-10-20): the hanging bar fades
                        // in 0→1 from the let-go point to the dock. It used to
                        // pop to 1 at the ¼ waypoint, which read as a flash.
                        let span = max(0.001, 1 - barFadeStartP)
                        target = max(0, min(1, (1 - progress) / span))
                    }
                } else if chromeVisible {
                    target *= 1 - ChoreographedBackdrop.openBlurOpacity(progress)
                }
                // DEBUG (see amrGlassOnlyDebug): hidden for the DURATION OF A
                // FLIGHT only. It must never be zeroed at rest: a view at alpha
                // 0.01 or less is excluded from hit testing, so an always-zero
                // bar is not merely invisible, it is a bar that cannot be swiped
                // up at all (owner: "the music bar briefly appears but
                // disappears before I can swipe it up … it really isn't there").
                if amrGlassOnlyDebug, artInFlight || transitioning { target = 0 }
                if abs(bar.alpha - target) > 0.01 { bar.alpha = target }
                // Z-order (owner: "the music bar is below background blur"):
                // the backdrop blur lives INSIDE the popup content view, which
                // the framework keeps above the bar, so while the chrome is
                // visible the bar must be lifted above it — otherwise the
                // still-opaque blur washes the bar's content out during the
                // first half of the dismissal. Guarded so it is a no-op once
                // the bar is already frontmost.
                //
                // The bar and the popover content view are window siblings, but
                // they do not have to SHARE a parent (the liquid-glass layout
                // puts the tab-bar container between them), so lifting the bar
                // inside its own superview is not enough on its own: the bar's
                // whole host must come to the front of the window as well. Both
                // calls are no-ops once that view is already last.
                if chromeVisible {
                    bar.layer.zPosition = max(bar.layer.zPosition, 1000)
                    // ROUND 44 (jank): bringSubviewToFront fires layout passes
                    // and the framework re-inserts constantly, so this used to
                    // run nearly every tick. zPosition above holds the order
                    // robustly; reordering re-asserts at 4Hz.
                    let reorderDue = CACurrentMediaTime() - lastZReorderAt > 0.25
                    if reorderDue { lastZReorderAt = CACurrentMediaTime() }
                    if reorderDue, let sup = bar.superview, sup.subviews.last !== bar {
                        sup.bringSubviewToFront(bar)
                    }
                    if let win = bar.window,
                       let barHost = bar.superview,
                       let stripHost = PopupTransitionProgress.shared.liveContentView?.superview,
                       barHost !== stripHost,
                       barHost.superview === win,
                       stripHost.superview === win {
                        barHost.layer.zPosition = max(barHost.layer.zPosition, 999)
                        if reorderDue, win.subviews.last !== barHost {
                            win.bringSubviewToFront(barHost)
                        }
                    }
                }
                // The bar now parks IN VIEW at the top while open (framework
                // patch): an alpha-0 bar must not eat touches meant for the
                // NP UI (its tap gesture would close the popup).
                if bar.isUserInteractionEnabled != chromeVisible {
                    bar.isUserInteractionEnabled = chromeVisible
                }
                // END STATE of the morph. The pane's silhouette at p=0 IS the
                // capsule, so the bar's own glass capsule is what the
                // fullscreen glass morphs INTO: it must be present at closed
                // rest, otherwise the flight ends by destroying the pane while
                // the bar is also stripped and there is NO glass at all
                // (owner: "0 glass" everywhere). During every flight the pane
                // is the only glass — showing both at once reads as two
                // separate surfaces (round 19).
                let capsuleVisible = !artInFlight && !cancelOpenFlight
                if capsuleVisible != lastCapsuleVisible || bar !== lastChromeBar {
                    lastCapsuleVisible = capsuleVisible
                    lastChromeBar = bar
                    bar.ln_amrSetCapsuleGlassVisible(capsuleVisible)
                }
                // ROUND 27 — the second music bar (owner, frame by frame):
                // "there is some frames where there is two music bar. one not
                // moving, and one moving with the music bar ui contents. then i
                // see the one moving go down and the one not moving disappear at
                // the same frame."
                //
                // That second bar is the framework's iOS 26 presentation
                // MIRROR: presenting the popup bar builds a `_LNPopupTransitionView`
                // — a live `_UIPortalView` of the bar's content container with
                // `hidesSourceView` ON — inserts it as a SIBLING of the bar, and
                // removes it when the bar-presentation animation completes
                // (which is why the two vanish on the same frame). Being a
                // SIBLING, it survives `bar.alpha = 0` above: alpha inherits
                // down a view's own subtree, never sideways. And because it
                // hides its source, the bar itself draws NO contents while the
                // mirror lives — the contents are the mirror.
                //
                // The app owns the bar's motion for the whole flight, so the
                // mirror is suppressed for every flight, in BOTH directions.
                // Called per tick because the mirror is created mid-flight; the
                // framework side settles its `hidden` flag so after the first
                // hit this is one pointer compare, and a freshly built mirror is
                // caught on the next tick.
                if transitioning || artInFlight,
                   bar.ln_amrSuppressTransitionMirror(), debugLogging {
                    PopupTransitionProgress.flog("TR suppressed the bar presentation mirror p=\(String(format: "%.2f", progress)) dismissing=\(isDismissing)")
                }

                // Art thumb: visible ONLY at closed rest (docked bar). During
                // any flight the morph owns the artwork; at open rest the bar
                // is parked/invisible and its thumb must be 0 too — otherwise
                // a duplicate art sits in the bar position while the player
                // is fullscreen (device round 10).
                let ivAlpha: CGFloat = (ArtMorphController.shared.isCarrying || p >= 0.02) ? 0 : 1
                if abs(bar.imageView.alpha - ivAlpha) > 0.01 {
                    if debugLogging { PopupTransitionProgress.flog("TR barArt iv alpha -> \(ivAlpha)") }
                    bar.imageView.alpha = ivAlpha
                }
            } else if debugLogging, !transitioning, lastChromeVisible != nil {
                lastChromeVisible = nil
                PopupTransitionProgress.flog("TR chrome provider nil")
            }

            if debugLogging, transitioning, abs(p - lastLoggedP) >= 0.15 {
                lastLoggedP = p
                PopupTransitionProgress.flog("TR p=\(String(format: "%.2f", p)) minY=\(String(format: "%.0f", minY)) closed=\(String(format: "%.0f", closedMinY)) open=\(String(format: "%.0f", openMinY))")
            }
            if !transitioning { lastLoggedP = -1 }
            // Drop the flight hold once we are at rest outside a transition
            // (the weak ref, refreshed at the top of every tick, is alive in
            // that state — the hold exists for the window where it is not).
            if !transitioning, isAtRest, contentView === self.heldContentView {
                heldContentView = nil
            }
        }
    }

    /// Kick off the full-res artwork load for the current track. Cheap:
    /// ArtworkLoader caches by URL, so this is one decode per track.
    func loadFullArt(from url: URL?) {
        guard url != fullArtURL else { return }
        fullArtURL = url
        fullArtTask?.cancel()
        guard let url else {
            fullArt = nil
            return
        }
        fullArtTask = Task { @MainActor [weak self] in
            let image = await ArtworkLoader.uiImage(from: url)
            guard let self, self.fullArtURL == url else { return }
            self.fullArt = image
            if self.debugLogging {
                PopupTransitionProgress.flog("TR full art \(image.map { "\(Int($0.size.width))x\(Int($0.size.height))" } ?? "nil")")
            }
        }
    }

    private func beginMorph(opening: Bool, startP: CGFloat, startFrameOverride: CGRect? = nil) {
        PopupTransitionProgress.shared.setCoverAnimated(opening)
        PopupTransitionProgress.flog("CROSSFADE-DBG TICK beginMorph opening=\(opening) nativeArtActive=\(NativeMorphDriver.artActiveThisFlight)")
        // Native flight: when the animator owns THIS flight, the overlay
        // rides the framework animator — the tick overlay must not be created
        // or the two paths fight. Finger-driven flights stay fully tick
        // (activeThisFlight is false there). Everything else in the tick
        // still runs (glass, chrome, in-view hiding via artInFlight).
        guard !NativeMorphDriver.artActiveThisFlight else { return }
        // Cancelled dismissal: keep the artwork in the Now Playing view. It
        // is pinned at fullscreen and must stay pinned while the sheet
        // springs back, not fly as a detached overlay.
        if opening && cancelOpenFlight { return }
        let dockArt = cachedBarArt ?? barArtProvider?()
        guard let dockArt, dockArt.frame.width > 10 else {
            if debugLogging { PopupTransitionProgress.flog("TR morph skipped (no cached bar art)") }
            return
        }
        lastBarArtFrame = dockArt.frame
        // Full-res art preferred; the bar thumbnail is only the pre-load
        // fallback (and the geometric source of truth for the dock frame).
        guard let image = fullArt ?? dockArt.image else {
            if debugLogging { PopupTransitionProgress.flog("TR morph skipped (no image)") }
            return
        }
        // Round 7: the dismiss flight read slow because a 249pt→30pt shrink
        // front-loads the visual change. Compress the path parameter toward
        // the start (accelerate-in) on dismissal so most of the distance is
        // covered in the first half; opening keeps the natural sweep.
        // ArtMorphController applies it per frame (needs the direction).
        morphImage = image
        // Corner radius ratios, per ENDPOINT: ArtworkView clips at
        // `size * 0.04` (10pt @249.33, scaled by the play-zoom → 13.7 @342),
        // the bar thumb at its own ≈0.125. Using these by endpoint identity
        // (not by start/end slot) keeps the handoff continuous in BOTH
        // directions.
        let npArtRatio: CGFloat = 0.04
        let dockArtRatio: CGFloat = 0.125
        var startFrame = dockArt.frame
        var endFrame = dockArt.frame
        if opening {
            endFrame = npArtFrame
            if cancelOpenFlight {
                // Cancelled dismiss: continue from the now-playing art slot,
                // never from the docked music bar. Without this the tick
                // fallback flew in from the bottom after a top-half release.
                let live = startFrameOverride ?? liveArtSlotFrame
                if live.width > 10, live.height > 10, saneRect(live) {
                    startFrame = live
                }
            } else if let live = barArtProvider?(),
               live.frame.width > 10, live.frame.height > 10,
               live.frame.midY > UIScreen.main.bounds.height * 0.4,
               live.frame.maxY < UIScreen.main.bounds.height + 1 {
                startFrame = live.frame
            }
        } else {
            // Owner (2026-10-20): the dismiss begins at the artwork's actual
            // last on-screen frame. The announce passes `liveArtSlotFrame`
            // (the sheet's presentation offset), so the art never jumps up;
            // npArtFrame is only the fallback when no live frame exists.
            startFrame = startFrameOverride ?? npArtFrame
            // Dismissal flies INTO the dock — the bar's final resting frame
            // (captured at closed rest) — never into the parked top bar.
            endFrame = dockArt.frame
        }
        ArtMorphController.shared.begin(image: image,
                                        from: startFrame,
                                        to: endFrame,
                                        startRadiusOverride: startFrame.width * ((opening && !cancelOpenFlight) ? dockArtRatio : npArtRatio),
                                        endRadiusOverride: endFrame.width * (opening ? npArtRatio : dockArtRatio),
                                        opening: opening,
                                        startProgress: startP)
    }
}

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
    /// sampling region and blends the glass shapes inside it (Apple, WWDC25
    /// "Build a UIKit app with the new design": configure a UIVisualEffectView
    /// with a UIGlassContainerEffect and add your glass views as subviews).
    private var container: UIView?
    /// The ONE glass surface. Its own frame and corner radius ARE the morph.
    private var effectView: UIVisualEffectView?
    /// Read-only views for NativeMorphDriver (spike): the driver declares the
    /// animator end-states from the same geometry the tick path uses.
    var glassViewForNative: UIView? { effectView }
    // ROUND 42 (owner 129: the cutoff box never reads). 1pt rim light pinned
    // to the glass's bottom edge — the clip edge reads as light, like real
    // Liquid Glass. Lives in the container's contentView above the glass so it
    // dies with the container; alpha follows the box formation.
    private var cutoffRim: UIView?
    private var capsuleFrame: CGRect = .zero
    /// Read-only view for NativeMorphDriver (spike): window-space dock frame.
    var capsuleFrameForNative: CGRect { capsuleFrame }

    /// DEBUG: live capsule read (settles whether the overlay converges
    /// to the bar's real capsule or a corrupted in-flight reading).
    /// DEBUG: live capsule read (settles whether the overlay converges
    /// to the bar's real capsule or a corrupted in-flight reading).
    var liveCapsuleForDebug: CGRect { currentCapsuleFrame() }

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
    /// The dismissal box is 2 x the music bar — measured off the owner's Apple
    /// Music frame: box y 1797 -> 2079 = 282px = 94.0pt = 1.96 x a 48pt bar. It
    /// must NOT be 2 x `capsuleFrame.height`: that is the measured CAPSULE GLASS
    /// frame, which `currentCapsuleFrame()` accepts up to 16pt SHORTER than the
    /// bar (`abs(measured.height - barFrame.height) <= 16`), and whose fallback
    /// is the bar frame inset by ZERO vertically. Multiplying the capsule would
    /// silently produce a box as small as 64pt where the reference shows 96pt.
    /// The thing the owner is measuring against is the bar, padding included.
    private var barHeight: CGFloat = .zero

    /// ROUND 37: the horizontal collapse is LATCHED per dismissal (see
    /// `apply`). The box's width is keyed to its top edge reaching 7/8 of the
    /// screen height, but the top comes back UP into the bar after the throw, and
    /// the width must not re-expand on the way back. Reset at `begin()`.
    private var widthLatch: CGFloat = 0

    /// ROUND 37/51: the VERTICAL DELTA this driver has added to the bar's
    /// `sublayerTransform.m42`.
    ///
    /// The framework owns that property on iOS 26: it copies the floating tab
    /// bar container's transform onto the popup bar as the tab bar collapses.
    /// Caching the whole transform and restoring it later therefore handed
    /// back a stale copy, while the tab bar had already moved on — the bar
    /// then travelled twice as far (or not at all). Track only our own delta
    /// and add/subtract it from whatever the framework currently has.
    private var barAppliedThrow: CGFloat = 0

    /// The bar's own `zPosition` before `liftBar` raised it (round 38), and the
    /// value it is raised to — high enough to clear the tab-bar container, low
    /// enough not to fight the album art's overlay window (a different window
    /// entirely, so nothing here can reach it).
    private var barBaseZPosition: CGFloat?
    // ROUND 44 (jank): same reorder throttle as the tick driver.
    private var lastHostReorderAt: CFTimeInterval = 0
    static let barLiftedZPosition: CGFloat = 1000

    /// The WINDOW rect the shape is expressed in.
    private var screenRect: CGRect = .zero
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
    private func currentCapsuleFrame() -> CGRect {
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
    private(set) var lastDiag = ""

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

    func apply(progress p: CGFloat, dismissing: Bool, sheetTop: CGFloat) {
        guard let strip = PopupTransitionProgress.shared.liveContentView else { return }
        let screen = screenRect.isEmpty
            ? (container?.bounds ?? strip.window?.bounds ?? UIScreen.main.bounds)
            : screenRect

        // Round 17 (owner report: "glass behaving weirdly when swiping
        // down"): the old mask lerped against an ABSTRACT capsule target —
        // a hardcoded fake dock (y=780, 75pt below the real bar) and a
        // shaped top edge that ran AHEAD of the sheet (p^0.618 vs the
        // bar's linear position: glassless sheet band above the glass).
        // Geometry-only fix: the LIVE BAR FRAME is the glass top edge —
        // the bar IS the sheet's rider (framework couples the strip top to
        // the bar top 1:1, F2), so its converted frame tracks the finger
        // EXACTLY: dock (y 705) ⇄ parked (y 0), no formulas.
        // Top edge = the LIVE SHEET TOP, passed in by the driver's tick (the
        // same value it logged), NOT re-read here: a second presentation()
        // read can disagree with the tick's own and hand back the model frame
        // (705 docked) while the sheet is still at 29 — which made the pane
        // jump straight to a thin bottom band on the first dismissal frame.
        let top = min(max(sheetTop, 0), screen.maxY)
        // Drive the whole shrink from the SHEET'S OWN measured position, not
        // from the framework's discrete p. The top edge rides the sheet
        // (framework easing) while the height/width used to ride
        // `shaped(p)` — a DIFFERENT curve — and two easings made the box read
        // as being FOLDED/compressed from the top instead of shrinking as one
        // piece (owner: "shouldn't be like a book folding, should be like a
        // box shrinking in height and width"). Measuring the sheet puts all
        // four edges on one driver: the box narrows and shortens in lockstep
        // with its descent, and the radius rides the same shaped value.
        let openP: CGFloat
        if capsuleFrame.minY > 1 {
            openP = min(max(1 - top / capsuleFrame.minY, 0), 1)
        } else {
            openP = min(max(p, 0), 1)
        }
        // ROUND 32 — ONE MOTION, SHARED WITH THE BLUR.
        //
        // Owner: "the glass should have the movement the background blur has",
        // "the background blur needs to be synced to the new glass animation".
        //
        // `openP` just above is already the SHEET'S OWN measured travel — which
        // IS the blur's motion, because the blur lives inside the popup content
        // view and rides it. It used to be pushed through `GlassMorph.shaped`, a
        // golden-ratio exponent applied ON TOP of a value that is itself a
        // position, so the glass's edges travelled on a different curve in TIME
        // from the blur's own edge — the very "two easings" this file complains
        // about further up. Taken linearly, the box's edges move when the blur
        // moves and by the same amount. The crop below is handed this identical
        // rect, so glass and blur cannot drift apart by construction.
        let motion = min(max(openP, 0), 1)
        let shaped = motion

        // OPEN: ONE progress drives all four edges.
        //
        // Owner: "the music bar moves up to midpoint of screen and then it
        // actually starts getting big — that's horrible" and "it needs to
        // expand outward to hit all edges of screen at the same time with 4
        // rounded corners".
        //
        // The cause was three different curves on one flight: the top edge rode
        // the SHEET's own position 1:1, while the bottom and the width rode
        // `1 - (1-p)^2` (ease-out quad). One linear input against two lagging
        // quads means the rectangle TRANSLATES upward as a narrow slab for the
        // first half and only widens once the quad catches up — exactly the
        // "moves up first, then gets big" read.
        //
        // `p` is already the sheet's own spring (the framework animator carries
        // dampingRatio 0.78 over the measured 0.45s), so using it unmodified for
        // all four edges gives one spring-driven radial growth with nothing
        // hand-shaped on top. At p=0 the box IS the capsule; at p=1 it IS the
        // screen; every edge lands together by construction.
        let openS = min(max(p, 0), 1)
        // Radius on the same progress, so the four corners round in lockstep
        // with the four edges instead of on their own golden-ratio curve.
        let radius = dismissing
            ? GlassMorph.radius(shaped: shaped)
            : GlassMorph.radius(shaped: openS)

        // ROUND 50 (owner: "when dragging down/dismissing corners should be
        // rounded but they are square. opening should remain square.") The
        // content strip was never clipped — applyShapeClip only masks the blur
        // host — so the Now Playing UI kept its square corners all the way
        // down. Feed the strip's top pair the same radius as the glass while
        // dismissing, and hand it back (-1 = square) for open/cancel. The
        // radius eases in over the first 2% of travel so it doesn't pop at
        // fullscreen; the bar capsule radius takes over at the dock.
        if let strip = strip as? LNPopupContentView {
            let lift = min(max((1 - motion) / 0.02, 0), 1)
            let dragPin = PopupTransitionProgress.shared.dragCornersRounded
            strip.ln_amrSetGlassCornerRadius(dragPin ? 40 : (dismissing ? radius * lift : -1))
        }

        // Bottom: capsule bottom ⇄ screen bottom (opens downward as the
        // popover grows; contracts to the capsule as it shrinks).
        // ROUND 37 — THE BLUR NEVER LEAVES THE BOTTOM OF THE APP (owner): "the
        // background blur ... is always touching the bottom of the app while
        // dismissing (until background blur fades out (doesnt stop moving down)
        // and glass bounces back into music bar)". On a dismissal the box's
        // bottom is therefore the bottom of the APP for the whole body of the
        // flight, and the box shrinks from the TOP only. The open keeps the old
        // downward growth (that is what reveals the popup).
        // ROUND 45 (owner: on open the glass/blur must touch the screen bottom
        // BEFORE the top arrives). The shared phi easing let the top (sheet
        // 1:1) win while the bottom lagged. Bottom now rides an ease-out quad
        // on p directly: fast off the line, parked before the top lands,
        // identical endpoints, no corner.
        var bottom = dismissing
            ? screen.maxY
            : lerp(capsuleFrame.maxY, screen.maxY, openS)
        // Dismissal tail (owner-specified): the box OVERREACHES down past the
        // music bar and then springs back UP into it. Zero at both ends of the
        // tail, peaking mid-tail.
        //
        // ROUND 38 — THE THROW IS COMPUTED FIRST, before the width. The box's
        // own TOP EDGE (throw included) is what the horizontal collapse is keyed
        // to, and round 37 computed the width from a `top` that had not been
        // thrown yet; it also keyed it to the SHEET's top, which never descends
        // past the capsule (see below).
        //
        // The spring (round 32) is a TRANSLATION of the whole box, not a
        // stretch of its bottom edge — see GlassMorph.overreach — and `stretch`
        // then extends the bottom again a few samples later, which is the
        // "grabs onto it, stretches even more forward" half of the owner's
        // description.
        var overreach: CGFloat = 0
        // OPEN: the top edge grows from the capsule's top to the screen's top on
        // the SAME progress as the bottom and the sides, so all four edges are
        // reached simultaneously. It used to ride the sheet's position 1:1
        // (`var topEdge = top`) against lagging quads for width and bottom,
        // which is the translation-then-growth the owner described.
        var topEdge = dismissing ? top : lerp(capsuleFrame.minY, screen.minY, openS)
        var stretch: CGFloat = 0
        if dismissing {
            // The collapse onto the capsule (see `GlassMorph.landing`): the top
            // is drawn in to the bar's top and the bottom leaves the bottom of
            // the app, which is what finally turns this rectangle into the bar.
            let t = GlassMorph.landing(p)
            if t > 0 {
                bottom = lerp(screen.maxY, capsuleFrame.maxY, t)
                topEdge = lerp(top, capsuleFrame.minY, t)
            }
            overreach = GlassMorph.overreach(p)
            stretch = GlassMorph.stretch(p)
        }
        // The box's own visible top edge, throw included: the edge the owner is
        // watching when they say "the top of the blur".
        let boxTop = topEdge + overreach
        // Horizontal: the MEASURED capsule's own side margin at the capsule, full
        // width at fullscreen. ROUND 37/38 — the collapse is keyed to the BOX'S
        // OWN TOP EDGE reaching 7/8 of the screen height (see
        // `GlassMorph.widthCollapseDoneScreenH`) and LATCHED, because the top
        // comes back up into the bar afterwards and the width must not re-expand.
        // Was a hardcoded 9pt before that, which is wider than the real floating
        // bar's glass on this OS build.
        //
        // ROUND 38 FIXED THE SIGN. Round 37 used `(top - capsuleFrame.minY)`,
        // which is NEGATIVE for the entire descent — the sheet lands AT the
        // capsule's top and never below it — so it clamped to 0 on the first
        // frame of every dismissal and the box came out at the bar's width for
        // the whole flight: the exact opposite of the owner's "reaches the
        // horizontal width when the top of the blur is 7/8ths down". Measured
        // against the box's THROWN top, the box now keeps the FULL screen width
        // through the descent and collapses to the bar's width as the top passes
        // 738.5 (0.875 × 844) on the dive — late and fast, the "isnt a linear
        // shrink from 1 position to the other" the owner asked for, instead of a
        // taper spread across the whole flight.
        let widthShapedRaw: CGFloat
        if dismissing {
            // ROUND 42 — keyed to the LANDING, not the box top. Round 40 zeroed
            // the throw, so the top now stops at the capsule (705) and can never
            // reach 738.5 — the old trigger was dead and the width sat full
            // until the handoff snap. Landing is 0 until the tail and eased to
            // 1 at the dock: full width through the descent, late fast
            // collapse, capsule at rest. The latch still blocks re-expansion.
            widthShapedRaw = 1 - GlassMorph.landing(p)
        } else {
            // ROUND 45 (owner: open reads as the glass following the bar).
            // The phi curve kept the box bar-narrow through mid-flight, so it
            // tracked the dock instead of becoming the sheet.
            //
            // Now the SAME progress as the top edge and the bottom: the sides
            // open in lockstep with the vertical growth, so the box expands
            // outward from the capsule rather than translating up as a slab.
            widthShapedRaw = openS
        }
        // ROUND 38 — THE LATCH IS A MINIMUM, NOT A MAXIMUM.
        //
        // `widthShaped` is "how much of the screen's width this box still has",
        // so the box starts the dismissal at 1 (full) and must STAY at whatever
        // narrowest value the dive produced as it rises back into the bar — a
        // MINIMUM. Round 37 latched with `max`, which meant the full-width value
        // from the body of the flight always won and the box never collapsed at
        // all: computed against build 124's own device samples, the width sat at
        // 390pt for every single frame of the dismissal, which is the very
        // "takes awhile for it to collapse horizontally" the owner reported.
        // ROUND 41 — self-healing latch (owner 128: "width isnt properly
        // collapsing"). The latch only ever narrows and resets in begin(); a
        // bailed/skipped begin left it stuck narrow for the whole next flight.
        // p > 0.5 is always full-width by geometry, so re-seed here.
        if dismissing, p > 0.5 { widthLatch = 1 }
        let widthShaped = dismissing ? min(widthLatch, widthShapedRaw) : widthShapedRaw
        widthLatch = dismissing ? widthShaped : 0
        let capsuleInset = max((screen.width - capsuleFrame.width) / 2, 0)
        let kick = dismissing ? GlassMorph.widthKick(p) * (1 - widthShaped) : 0
        var inset = lerp(capsuleInset, 0, widthShaped) + kick
        // OWNER (like the bottom clamp): the left/right edges must never go
        // inward past their final resting place (the capsule sides) — only
        // the kick can push past it, and that dip-below-final is exactly
        // the "decreases too much then snaps back" read. Open untouched.
        if dismissing { inset = min(inset, capsuleInset) }
        let width = max(screen.width - inset * 2, 0)
        let height = max(bottom - topEdge + stretch, 0)
        // ROUND 39 — the cutoff box (owner: twice as tall as the bar, and
        // "hasnt been present at all"). In the tail the glass is NOT the whole
        // sheet-height rect: it is the box hanging from the blur's top, 2x the
        // bar, elongated downward by the stretch and back. `landing` blends
        // full-height into the box over the tail; `settleX` converges the box
        // itself onto the capsule by the last frame so the handoff is exact.
        // Top-anchored at the (lightly thrown) boxTop. The BLUR's crop below
        // stays the full glued rect — only the glass gets the cutoff.
        let cutoffH = capsuleFrame.height * 2
        var glassH: CGFloat
        if dismissing {
            // Round 40: the box forms over the last third (`boxMix`), the
            // stretch elongates it, `settleX` converges it onto the capsule.
            let bt = GlassMorph.boxMix(p)
            let sx = GlassMorph.settleX(p)
            let targetH = cutoffH + stretch + (capsuleFrame.height - cutoffH) * (1 - sx)
            glassH = max(height - (height - targetH) * bt, 0)
        } else {
            glassH = height
        }
        // OWNER: the glass bottom must never rise above its final resting
        // place (the capsule bottom) mid-flight — it reads as the glass
        // jumping up, then dropping back at landing. One-sided clamp:
        // fullscreen and body-of-flight bottoms stay glued where they are,
        // only the overshoot is cut.
        if dismissing, boxTop + glassH < capsuleFrame.maxY {
            glassH = capsuleFrame.maxY - boxTop
        }
        let rect = CGRect(x: inset, y: boxTop, width: width, height: glassH)
        // The bar's own UI rides the same throw, so the bar's row bounces back
        // with the glass instead of settling flat (owner: "the music bar ui isnt
        // moving with the glass, it ends up settling at the final position with
        // no bounce back").
        // Spike (native flight): the end-state morph runs on the framework
        // animator — the tick must not hand-write the same views or the two
        // paths fight. Per-FLIGHT ownership (not per-flag): finger-driven
        // flights stay fully tick even with the flag on. Crop/clip/latch
        // below keep running (strip-glued and exact); only the
        // thrown/follower writes stand down.
        let nativeFlight = NativeMorphDriver.glassActiveThisFlight
        if !nativeFlight {
            // ROUND 49 (owner): pin the bar assembly to the glass's TOP edge,
            // not its stretch. Round 48's full-stretch ride let the
            // title/buttons exit through the top of the glass when the
            // overreach starts (the box top plunges on `landing` while
            // `stretch` lags on its sine). Tracking the plunge
            // (boxTop - top) is zero at both ends by construction — the
            // sheet docks AT the capsule — so the bar still lands exactly
            // at rest, and content can never rise above the box top. A
            // quarter share of stretch keeps the dip-back feel.
            let topRide = dismissing ? (boxTop - top) + 0.25 * GlassMorph.stretch(p) : 0
            // Only a committed dismissal needs the bar's row to ride the
            // throw. While the finger is down the bar is hidden, and a cancel
            // is not a dismissal at all. Applying it during either left a
            // stale `m42` on the bar that then fought the iOS 26 floating tab
            // bar's collapse on the next scroll.
            let committedDismiss = dismissing
                && !PopupTransitionProgress.shared.cancelOpenFlight
                && !PopupTransitionProgress.shared.interactiveDragActive
            if committedDismiss {
                // ROUND 51: the framework itself writes this property on
                // iOS 26 (it mirrors the floating tab bar container's
                // transform). Even a delta-composed throw fights that mirror
                // while the tab bar is collapsing, so the throw is parked
                // until it can be moved to a wrapper view. The bar's own
                // layout still animates; do not touch sublayerTransform.
                // applyBarThrow(topRide)
            } else {
                restoreBarThrow()
            }
            _ = topRide
        }
        // CONTAINMENT (owner: "the album art to be contained in the glass/blur
        // moving box"). NOT solved by growing the box upward to reach the art:
        // the backdrop blur lives inside the popup content view and cannot
        // draw above the sheet's top, so an upward-grown box showed glass with
        // no blur behind it — "the glass is too big, it doesn't match blur
        // size" and "album art doesn't always have background blur behind
        // it". The box stays glued to the sheet; the ART is clamped into it
        // instead, inset by the rim so the art always has blur behind it.
        // Runs here (after the morph has positioned the art this tick) so the
        // clamp wins for the frame. No tick overlay under the native flight,
        // so there is nothing to contain.
        if !nativeFlight {
            ArtMorphController.shared.contain(inside: rect, inset: GlassMorph.containerRim)
        }
        // GLASS (window space) AND CROP (strip space), each in the space that
        // belongs to it. The glass sits in a static window-level container, so
        // its placement is a plain conversion with no moving coordinate frame
        // to drift against; the crop must live on the strip, because that is
        // where the content it clips is.
        // The container is a full-size child of the strip, so the container's
        // coordinate space IS the strip's local space — the same space the crop
        // below is built in. The glass and the blur therefore get the IDENTICAL
        // rect, and both ride the strip between ticks instead of one of them
        // being pinned to the window and lagging the other.
        let glassBox = localRect(rect, in: strip)
        // ROUND 30 — THE BOX (owner theory, and it accounts for every oddity
        // they listed in Apple's animation):
        //
        // "the glass does grow big, but is cut off but is only allowed to be
        // visible in a box that hangs from the top of the background blur" /
        // "it overreaches the glass with the bottom part of the glass seemingly
        // cut off, giving it square corners and no glass outline on the
        // bottom".
        //
        // In Apple's implementation the glass lives INSIDE the popup content
        // view, so that container clips it: big glass, small visible box, a
        // square cut along the bottom. OURS IS A WINDOW-LEVEL SIBLING of the
        // strip — `begin()` deliberately inserts the container at window level
        // below the strip so the framework's OWN strip rounding cannot crop the
        // pane — and the price of that is that NOTHING crops it, so the pane is
        // free to be as big as this function makes it. That is why the owner
        // sees it "take up the whole view on dismiss" instead of a small box.
        //
        // The box is the strip's own live rect, which is also the box the owner
        // describes: its TOP is the top of the backdrop blur (the blur lives
        // inside the popup content view and cannot draw above the sheet), and
        // its BOTTOM is the sheet's own collapsing bottom edge. So its exact
        // height is not a constant to guess — it is
        // `strip.layer.presentation().frame.height`, logged per flight as
        // `BOX … sheetH=… sheetBottom=…` (see `debugBoxMeasure`). The CUT is
        // what defines the box's bottom edge, which is why there is no glass
        // outline along the bottom.
        // ROUND 33 — THE GLASS IS THE SIZE OF THE BLUR.
        //
        // ROUND 30's "field" (the glass clipped to 2 music bar heights hanging
        // from the blur's top) is GONE. It made the glass a short band sitting
        // at the top of a much larger backdrop, which is exactly what the owner
        // reported next: "glass still is above background blur, and the glass
        // isnt the size of background blur". The two were structurally unable
        // to agree — the glass VIEW was handed this field-clipped box while THE
        // ONE CROP below was handed the uncut `rect`, so the blur always showed
        // a rectangle taller than the glass that sits on top of it.
        //
        // There is now ONE box. `rect` is the blur's own visible rectangle (the
        // crop that defines it), and the glass view takes that same rectangle,
        // so glass and blur are the same size by construction and the blur can
        // never show anywhere the glass doesn't. The cut that makes the glass
        // read as "only visible in a box" is still there — it is the crop, and
        // it is the same edge for both surfaces. The field can be re-derived
        // from any flight if it is ever wanted again: the BOX trace prints
        // `sheetTop` / `sheetH` / `sheetBottom` every tick, and the field was
        // `sheetTop + 2 × barH`.
        let maxRadius = max(min(glassBox.height, glassBox.width) / 2, 0.5)
        // Native flight: the glass frame rides the framework animator (see
        // NativeMorphDriver) — skip the tick's hand-writes and rim tail.
        if !nativeFlight {
            effectView?.frame = glassBox
            effectView?.layer.cornerRadius = min(radius, maxRadius)
        }
        // ROUND 42 rim: bottom edge of the glass box, inset past the corner
        // curve so it never pokes out; visible only while the box is formed.
        // Stood down with the rest of the native flight (it is the tail's
        // outline — the tail doesn't run there).
        if !nativeFlight, let rim = cutoffRim {
            let r = min(radius, maxRadius)
            rim.frame = CGRect(x: glassBox.minX + r * 0.7, y: glassBox.maxY - 1,
                               width: max(glassBox.width - r * 1.4, 0), height: 1)
            rim.layer.cornerRadius = 0.5
            rim.alpha = dismissing ? Double(GlassMorph.boxMix(p)) * 0.6 : 0
        }
        // DIAG 134: snapshot for the on-screen readout (proves apply runs,
        // where the container lives, and what values the tail carries).
        lastDiag = String(format: "p=%.2f boxY=%.0f boxH=%.0f rim=%.2f bar=%+.0f sup=%@",
            p, glassBox.minY, glassBox.height, cutoffRim?.alpha ?? -1,
            dismissing ? GlassMorph.barThrow(p) : 0,
            container?.superview.map { String(describing: type(of: $0)) } ?? "nil")
        applyGlassOnly(strip)
        // THE ONE CROP of the Now Playing surface (the backdrop blur and every
        // UI element live inside the popup content view). SQUARE on the way up
        // — owner round 25: "the background blur is supposed to have square
        // corners, not rounded. it's still supposed to match w/h of glass" —
        // and the GLASS'S OWN RADIUS on the way down (owner: the dismissal's
        // corners must be round, and the blur must stay cropped to the glass).
        // It is presentation-corrected, so it stays where the sheet is on
        // screen while a finger is moving (the reported swipe desync).
        // ROUND 37 — the blur and the glass are cropped to DIFFERENT rectangles
        // now, which is the point: the blur stays glued to the bottom of the app
        // with the bottom two corners SQUARE, while the glass keeps its own
        // rounded corners and collapses into the bar. Owner: "the background
        // blur ... has the bottom two corners squared" / "glass has no square
        // corners for the bottom 2". Their tops and widths are still the same
        // numbers, so they cannot drift in the way that matters.
        var cropBox = rect
        var cropRadius = radius
        var squareBottom = false
        if dismissing {
            // ROUND 38 — THE BLUR DOES NOT BOUNCE, THE GLASS DOES.
            //
            // Owner: the blur "is always touching the bottom of the app while
            // dismissing (until background blur fades out (doesnt stop moving
            // down) and glass bounces back into music bar (stretching, finger
            // into plastic bag effect))". So the blur's top is the UNTHROWN top
            // (`topEdge`): it descends monotonically, never reverses, and its
            // bottom stays welded to the bottom of the app — square, because it
            // is the screen's own edge — until it has faded out. The glass keeps
            // the thrown rect, so only the surface the owner is watching bounce
            // goes past the bar and springs back.
            //
            // During the body of the flight the two are the same numbers
            // (`overreach` is 0 outside the tail), so this only separates them
            // in the last tenth — where the blur is already almost transparent.
            cropBox = CGRect(x: rect.minX, y: topEdge, width: rect.width,
                             height: max(screen.maxY - topEdge, 0))
            squareBottom = true
        } else {
            cropRadius = 0
        }
        applyShapeClip(localRect: localRect(cropBox, in: strip),
                       radius: cropRadius,
                       squareBottom: squareBottom)
        // The framework re-orders the popup's furniture on every layout pass,
        // so the spec's stack is re-stated on every frame. Cheap: two index
        // lookups, and the glass is only moved when its position is actually
        // wrong (never a fight — the framework only ever touches its OWN
        // views, and lifting those can only push the glass further down).
        enforceGlassZOrder()
    }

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

    /// Tag handed to the glass container so a container left behind by a
    /// skipped flight can be recognised (see `begin()`).
    static let glassContainerTag = 0x414D5201

    /// Remove any glass container a skipped flight left in `parent`'s direct
    /// children. Shallow on purpose: the container is always a direct child of
    /// the window or of the host.
    static func sweepStaleGlass(in parent: UIView) {
        for v in parent.subviews where v.tag == glassContainerTag {
            v.removeFromSuperview()
        }
    }

    /// The backdrop blur (a Metal MTKView) living inside the popup content
    /// view. Found by walking the subtree (class-name check keeps MetalKit
    /// out of this file's imports).
    private weak var blurView: UIView?
    private var contentMask: CAShapeLayer?

    private func backdropBlurView() -> UIView? {
        if let v = blurView, v.window != nil { return v }
        guard let cv = PopupTransitionProgress.shared.liveContentView else { return nil }
        func walk(_ v: UIView) -> UIView? {
            if String(describing: type(of: v)).contains("MTKView") { return v }
            for s in v.subviews { if let f = walk(s) { return f } }
            return nil
        }
        blurView = walk(cv)
        return blurView
    }

    /// THE ONE CROP of the popover content — the glass's own rectangle, and
    /// the glass's own radius on a dismissal (square on an open). It is
    /// deliberately ALONE: the framework also rounds the strip on every layout
    /// pass (`ln_amrSetGlassCornerRadius`, fed a radius derived from the
    /// framework's own percent), and two crops of one surface driven by two
    /// different progress values is exactly what made the blur disagree with
    /// the glass. This mask takes the SAME rect and radius the glass view was
    /// just given, converted into the content view's presentation-correct local
    /// space, so the two cannot diverge.
    private func applyShapeClip(localRect local: CGRect, radius: CGFloat,
                                squareBottom: Bool = false) {
        // ROUND 36 — THE CROP MASKS THE BLUR'S HOST, NOT THE STRIP.
        //
        // It used to mask `liveContentView` itself, which was right while the
        // glass was a window-level sibling of the strip and outside the mask.
        // The glass now lives INSIDE the strip (see `begin()`), where a mask on
        // the strip would clip it too — and the strip's crop is SQUARE on the
        // way up, so the glass's morphing rounded corners would be squared off
        // for the whole open, the exact "sharp corners" the owner reported in
        // earlier rounds. Masking the blur's own host instead crops the blur and
        // the NP UI (which live inside it) and leaves the glass's own corner
        // radius alone — which is also what lets the blur have square bottom
        // corners and the glass keep round ones, as the owner specified.
        guard let anchor = backdropAnchor() else { return }
        let mask: CAShapeLayer
        if let existing = contentMask, existing.superlayer === anchor.layer {
            mask = existing
        } else {
            let m = CAShapeLayer()
            anchor.layer.mask = m
            contentMask = m
            mask = m
        }
        mask.frame = anchor.bounds
        let maxR = max(min(local.width, local.height) / 2, 0.5)
        let r = min(radius, maxR)
        // ROUND 37: `squareBottom` keeps only the TOP corners rounded, so a blur
        // that reaches the bottom of the app has exactly the square bottom edge
        // the owner described — and it is a property of the PATH, not of anything
        // the screen happens to clip, so it holds however far the box travels.
        if squareBottom {
            mask.path = UIBezierPath(roundedRect: local,
                                     byRoundingCorners: [.topLeft, .topRight],
                                     cornerRadii: CGSize(width: r, height: r)).cgPath
        } else {
            mask.path = UIBezierPath(roundedRect: local,
                                     cornerRadius: r).cgPath
        }
    }

    /// DEBUG-HARNESS (round 30, temporary): the numbers that decide the BOX, so
    /// its height can be read off a real flight instead of guessed. If the box
    /// really is the popup content view, then the cut line the owner sees in
    /// Apple's animation is `sheetBottom`, and it must coincide with the
    /// backdrop blur's bottom edge (`blurBottom`) — the blur is what makes the
    /// box visible at all when it fades out past halfway down.
    func debugBoxMeasure(p: CGFloat, sheet: CGRect) -> String {
        // ROUND 38 — `dt` (ms since the previous sample) rides every line.
        // `p` alone cannot say whether the throw's tail is 30ms or 150ms of
        // wall clock, and that difference is the whole question of whether the
        // bounce can be SEEN: the trace showed a whole dismissal arriving in
        // ~10 samples, so a tail expressed only as a fraction of `p` is a
        // fraction of a handful of frames.
        let now = CACurrentMediaTime()
        let dt = lastBoxTime > 0 ? (now - lastBoxTime) * 1000 : 0
        lastBoxTime = now
        var s = String(format: "BOX dt=%.0fms p=%.3f sheetTop=%.1f sheetH=%.1f sheetBottom=%.1f barH=%.1f capsuleH=%.1f fieldH=%.1f (%.2f barH)", dt, p, sheet.minY, sheet.height, sheet.maxY, barHeight, capsuleFrame.height, barHeight * GlassMorph.dismissBoxBarHeights, GlassMorph.dismissBoxBarHeights)
        if let blur = backdropBlurView(), let win = blur.window {
            let b = blur.convert(blur.bounds, to: win)
            s += String(format: " blurTop=%.1f blurH=%.1f blurBottom=%.1f blurAlpha=%.2f", b.minY, b.height, b.maxY, blur.alpha)
        } else {
            s += " blur=none"
        }
        if let g = effectView {
            s += String(format: " glassTop=%.1f glassH=%.1f glassBottom=%.1f", g.frame.minY, g.frame.height, g.frame.maxY)
        }
        return s
    }

    /// Timestamp of the previous BOX sample (see `debugBoxMeasure`).
    private var lastBoxTime: CFTimeInterval = 0

    /// A WINDOW rect expressed in `view`'s own coordinates, using the view's
    /// PRESENTATION position. `view.convert(_:from:)` resolves through the
    /// MODEL frame — and during a flight that is the animation's DESTINATION:
    /// the framework snaps the model and sweeps the presentation layer. A rect
    /// measured from the on-screen strip was therefore placed wherever the
    /// model frame had already jumped to, which is what put the crop somewhere
    /// other than the glass.
    private func localRect(_ rect: CGRect, in view: UIView) -> CGRect {
        let model = view.frame
        let presented = view.layer.presentation()?.frame ?? model
        let shift = CGPoint(x: model.minX - presented.minX,
                            y: model.minY - presented.minY)
        return view.convert(rect.offsetBy(dx: shift.x, dy: shift.y), from: nil)
    }

    /// Detach the content mask. Called defensively whenever the popup is at
    /// rest: a fast swipe can outrun the driver (the snap filter reads a >0.45
    /// delta as a framework resync and skips the flight), so `end()` may never
    /// run — and the stale mask then clips the WHOLE Now Playing surface away
    /// on the next flight.
    func clearMasks() {
        // The crop lives on the blur's host (round 36), but the strip's own
        // layer is cleared too: a mask left there by an older build's flight, or
        // by the framework, would clip the whole surface away.
        backdropAnchor()?.layer.mask = nil
        PopupTransitionProgress.shared.liveContentView?.layer.mask = nil
        contentMask = nil
    }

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

    /// The ancestor of the blur that is a DIRECT child of the popup content
    /// view — the backdrop host. Inserting the pane INSIDE that host (as a
    /// sibling of the MTKView) put it under the host's own compositing and it
    /// never appeared at all (device: "0 glass" while flying, even with an
    /// 8pt rim that should have shown). Inserting BESIDE the host puts the
    /// pane behind the whole backdrop but above the content view's background.
    private func backdropAnchor() -> UIView? {
        guard let blur = backdropBlurView() else { return nil }
        guard let cv = PopupTransitionProgress.shared.liveContentView else {
            return blur.superview
        }
        var v: UIView = blur
        while let sup = v.superview {
            if sup === cv { return v }
            if sup is UIWindow { break }
            v = sup
        }
        return blur.superview
    }

    /// DEBUG (amrGlassOnlyDebug): the glass container, so the driver can hide
    /// every OTHER subview of the popup content view for a flight.
    var glassContainerView: UIView? { container }

    /// DEBUG (amrGlassOnlyDebug): the content-view subviews this hid, so each
    /// one is restored to the visibility it had before the flight.
    private var glassOnlyHidden: [UIView] = []

    /// DEBUG (amrGlassOnlyDebug): hide everything inside the popup content view
    /// except the glass, so a flight shows the glass alone. Re-asserted every
    /// tick because the framework re-lays-out its subviews on state changes.
    private func applyGlassOnly(_ strip: UIView) {
        guard amrGlassOnlyDebug else { return }
        for sub in strip.subviews where sub !== container {
            if !sub.isHidden {
                sub.isHidden = true
                glassOnlyHidden.append(sub)
            }
        }
    }

    /// DEBUG: where the glass container actually sits (superview class, its
    /// index, and the blur's index in the same superview).
    var debugContainerInfo: String {
        guard let c = container else { return "container=nil" }
        var s = "glass frame=\(effectView?.frame ?? .zero) corner=\(String(format: "%.1f", effectView?.layer.cornerRadius ?? 0))"
        if let sup = c.superview {
            s += " glassIn \(type(of: sup)) idx=\(sup.subviews.firstIndex(of: c) ?? -1)/\(sup.subviews.count)"
        } else {
            s += " glassNO-SUPERVIEW"
        }
        // The crop's placement, both as written and as the screen will show it:
        // `maskLocal` is what the mask path says, `maskWindow` where that lands
        // once the strip's own position is applied.
        if let cv = PopupTransitionProgress.shared.liveContentView {
            let model = cv.frame
            let pres = cv.layer.presentation()?.frame ?? model
            s += " | stripModel=\(model) stripPres=\(pres)"
            s += " stripIn=\(type(of: cv.superview)) idx=\(cv.superview?.subviews.firstIndex(of: cv) ?? -1) sameSuper=\(cv.superview === c.superview) hidden=\(cv.isHidden) alpha=\(cv.alpha)"
            if let p = contentMask?.path {
                let bb = p.boundingBox
                s += " | maskLocal=\(bb)"
                s += " maskWindowAtModel=\(bb.offsetBy(dx: model.minX, dy: model.minY))"
                s += " maskWindowAtPres=\(bb.offsetBy(dx: pres.minX, dy: pres.minY))"
            }
        }
        if let blur = backdropBlurView() {
            s += " | blurIn \(type(of: blur.superview)) idx=\(blur.superview?.subviews.firstIndex(of: blur) ?? -1) frame=\(blur.frame) hidden=\(blur.isHidden) alpha=\(blur.alpha)"
        } else {
            s += " | blur=NOT-FOUND"
        }
        if let bar = PopupTransitionProgress.shared.barViewProvider?() {
            s += " | barIn \(type(of: bar.superview)) idx=\(bar.superview?.subviews.firstIndex(of: bar) ?? -1)/\(bar.superview?.subviews.count ?? 0) frameW=\(bar.convert(bar.bounds, to: nil)) alpha=\(String(format: "%.2f", bar.alpha)) hidden=\(bar.isHidden) sameSuper=\(bar.superview === c.superview)"
        }
        return s
    }

    var isActive: Bool { container != nil }

    /// The live top edge of the sheet (strip presentation minY), falling back
    /// to the model frame and then the dock.
    private func currentSheetTop() -> CGFloat {
        guard let cv = PopupTransitionProgress.shared.liveContentView else {
            return capsuleFrame.maxY
        }
        return cv.layer.presentation()?.frame.minY ?? cv.frame.minY
    }

    /// DEBUG (-AMR-capture): the live glass rect (window coords — the glass
    /// lives in a window-level container, so its frame already is one).
    var debugMaskRect: CGRect? { effectView?.frame }
}

/// The album-art morph: a window-level image view carrying the artwork
/// between the bar thumb and the Now Playing slot along the curved
/// trajectory — never clipped (above everything), 100% opacity, linear
/// corner-radius interpolation, continuous scale (spec Q24/27/28/29/30).
/// Driven per frame by `apply(progress:)` from the shared driver.
@MainActor
final class ArtMorphController {
    static let shared = ArtMorphController()

    /// Traced Now Playing art slot (Frame 4: 211,415 748x748 px @3x →
    /// 249.33pt box, top at 138.33pt) in screen points — iPhone 13 fallback
    /// until the live sink registers the real frame.
    static let tracedNPArtFrame = CGRect(x: 70.335, y: 138.33, width: 249.33, height: 249.33)

    /// THE SHARED ELEMENT (round 14 — "fuck the snapshot overlay"): ONE
    /// persistent image view for the app's lifetime. It is reparented into
    /// the window for every flight and carries the LIVE full-res image —
    /// the same view instance on open and dismiss, image changes reflect
    /// mid-flight. No new snapshot per transition.
    private let sharedView: UIImageView = {
        let v = UIImageView()
        v.contentMode = .scaleAspectFill
        v.clipsToBounds = true
        v.isUserInteractionEnabled = false
        v.layer.cornerCurve = .continuous
        return v
    }()

    private var overlay: UIImageView?
    private(set) var overlayWindow: UIWindow?
    private var startFrame: CGRect = .zero
    private var endFrame: CGRect = .zero
    private var startRadius: CGFloat = 0
    private var endRadius: CGFloat = 0
    /// Direction of the current morph (open = bar → slot, dismiss = slot → bar).
    private var opening = true
    /// The shared progress at which this morph began — the path parameter is
    /// normalized from it so the artwork starts/ends exactly at its frames.
    private var startProgressValue: CGFloat = 0

    /// TRUE while the window-level overlay is carrying the artwork (the bar
    /// thumb must stay hidden exactly for this window — no longer, or the
    /// art double-draws/vanishes in the pre-morph frames).
    var isCarrying: Bool { overlay != nil }

    /// DEBUG (-AMR-capture): the overlay's actual on-screen frame.
    var debugFrame: CGRect? { overlay?.frame }

    private init() {}

    func begin(image: UIImage, from start: CGRect, to end: CGRect,
               startRadiusOverride: CGFloat, endRadiusOverride: CGFloat,
               opening: Bool, startProgress: CGFloat) {
        endMorph()
        // DEBUG (see amrGlassOnlyDebug): the art is one of the things hidden
        // while the glass is being tuned, so don't carry it at all.
        if amrGlassOnlyDebug { return }
        guard !start.isEmpty, !end.isEmpty, start != end,
              saneRect(start), saneRect(end) else {
            if PopupTransitionProgress.shared.debugLogging { PopupTransitionProgress.flog("MORPH rejected frames \(start) -> \(end)") }
            return
        }
        self.opening = opening
        startProgressValue = startProgress
        startFrame = start
        endFrame = end
        // Owner (2026-10-20): OPEN art flies STRAIGHT between its slots (the
        // animator's direct travel). CLOSE art takes the Apple swoop: down
        // first, sideways second — a plain quadratic whose control sits at
        // (start.x, end.y), not a hand-tuned spline.
        // Radii are passed in per ENDPOINT IDENTITY (see beginMorph):
        // the in-view art is clipped by ArtworkView's proportional radius
        // (size * 0.04), the bar thumb by its own ratio. Assigning them by
        // start/end SLOT made a dismissal start at 342*0.125 = 42.75 against
        // the in-view 13.7 — the corners snapped the instant the drag began.
        self.startRadius = startRadiusOverride
        self.endRadius = endRadiusOverride
        let window = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first?.keyWindow ?? UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene }).first?.windows.first
        if let window {
            // Shared element: reparent the SAME view, never a fresh snapshot.
            sharedView.image = image
            window.addSubview(sharedView)
            overlayWindow = window
            overlay = sharedView
        }
        apply(progress: 0)
        if PopupTransitionProgress.shared.debugLogging {
            PopupTransitionProgress.flog("MORPH begin \(opening ? "open" : "dismiss") p0=\(String(format: "%.2f", startProgress)) \(start) -> \(end) img=\(image.size)")
        }
    }

    /// Per-frame geometry from the shared transition progress. The path
    /// parameter is NORMALIZED per direction: opening runs t 0→1 as p climbs
    /// startProgress→1; dismissal runs t 0→1 as p FALLS startProgress→0.
    /// (Before this, t was raw p — on dismissal the overlay first rendered at
    /// the BAR end (p≈0.96 → t≈1) and then flew to fullscreen as p fell:
    /// exactly the device-reported "art moves from music bar to fullscreen
    /// when dismissing".)
    func apply(progress p: CGFloat) {
        guard let view = overlay else { return }
        let raw: CGFloat = opening
            ? (p - startProgressValue) / max(0.0001, 1 - startProgressValue)
            : (startProgressValue - p) / max(0.0001, startProgressValue)
        // Round 10: NO extra path shaping. The commit spring already owns
        // the easing; stacking an ease-out here front-loaded the travel into
        // the first ~100ms and then crawled ("doesn't update until the
        // animation is finished", "not snappy"). t is linear in p.
        let t: CGFloat
        do {
            var tt = min(max(raw, 0), 1)
            if !opening {
                // ROUND 42 (owner 129: art gone for the last frames). Linear t
                // parks the overlay in the dock thumb while the sheet is still
                // ~40pt up. Hold travel back through the tail so the art is
                // still visibly arriving and only reaches the thumb on the
                // landing tick.
                // ROUND 44 (owner: art flash at landing). Converge EXACTLY on
                // the last tick so overlay == endFrame the same frame it
                // retires and the thumb returns — no mismatch frame.
                if !opening, p <= GlassMorph.dismissSettleEnd { tt = 1 }
                tt = min(tt, 1 - 0.12 * GlassMorph.settleX(p))
            }
            t = tt
        }
        // Owner (2026-10-20): open travels straight; close swoops DOWN first
        // then slides sideways into the dock. A single quadratic with the
        // control at (start.x, end.y) is the plain geometric version of that
        // path — no arbitrary control-point tuning.
        let center: CGPoint
        if opening {
            center = CGPoint(x: lerp(startFrame.midX, endFrame.midX, t),
                             y: lerp(startFrame.midY, endFrame.midY, t))
        } else {
            let control = CGPoint(x: startFrame.midX, y: endFrame.midY)
            let inv = 1 - t
            center = CGPoint(
                x: inv * inv * startFrame.midX + 2 * inv * t * control.x + t * t * endFrame.midX,
                y: inv * inv * startFrame.midY + 2 * inv * t * control.y + t * t * endFrame.midY
            )
        }
        let width = lerp(startFrame.width, endFrame.width, t)
        let height = lerp(startFrame.height, endFrame.height, t)
        view.frame = CGRect(x: center.x - width / 2,
                            y: center.y - height / 2,
                            width: width,
                            height: height)
        view.layer.cornerRadius = lerp(startRadius, endRadius, t)
    }

    /// Clamp the carried artwork inside `box` (window coordinates), inset so
    /// the art keeps blur behind it. The art rides its own path and can drift
    /// above the box's top mid-flight, because the box's top tracks
    /// the sheet on the framework's easing while the art travels on its own
    /// curve. The box must not grow to meet it (see SharedGlassController
    /// .apply), so the art is pulled back inside instead.
    func contain(inside box: CGRect, inset: CGFloat) {
        guard let v = overlay, !box.isEmpty, v.frame.width > 0, v.frame.height > 0,
              v.frame.origin.x.isFinite, v.frame.origin.y.isFinite else { return }
        let allowed = box.insetBy(dx: inset, dy: inset)
        guard allowed.width > 1, allowed.height > 1 else { return }
        // CENTRE clamp, never a frame clamp. Constraining the four EDGES turns
        // itself on and off as the box crosses the art's own size — the art was
        // pinned for a frame and then released, which is the "it bounces out
        // instead of smoothly moving out" the owner reported. Clamping the
        // CENTRE is continuous: the allowed centre range collapses to a single
        // point when the box is smaller than the art, so the art slides out of
        // the way as the box shrinks and slides back as it grows.
        var c = CGPoint(x: v.frame.midX, y: v.frame.midY)
        let xRange = allowed.insetBy(dx: v.frame.width / 2, dy: 0)
        let yRange = allowed.insetBy(dx: 0, dy: v.frame.height / 2)
        c.x = xRange.width >= 0 ? min(max(c.x, xRange.minX), xRange.maxX) : allowed.midX
        c.y = yRange.height >= 0 ? min(max(c.y, yRange.minY), yRange.maxY) : allowed.midY
        // A live frame read can glitch non-finite for a tick or two near
        // landing (device-proven `inf` overlay). Never plant it: keep the
        // last good frame instead of vanishing the art.
        guard c.x.isFinite, c.y.isFinite else { return }
        // OWNER: scale the art down to FIT the box when it is forced inside.
        // Centre-clamping alone leaves a too-big art overflowing the box,
        // where it reads as vanished for a stretch. Uniform fit is
        // continuous (unlike the old edge clamp — no on/off pop), and the
        // radius scales with it (apply() re-seeds it fresh every frame, so
        // there is no compounding across ticks).
        let fit = min(1, allowed.width / v.frame.width, allowed.height / v.frame.height)
        if fit < 1 {
            let w = v.frame.width * fit, h = v.frame.height * fit
            v.frame = CGRect(x: c.x - w / 2, y: c.y - h / 2, width: w, height: h)
            v.layer.cornerRadius *= fit
        } else if c != v.center {
            v.center = c
        }
    }

    func endMorph() {
        overlay?.removeFromSuperview()
        overlay = nil
        overlayWindow = nil
        PopupTransitionProgress.shared.morphImage = nil
    }}

/// The liquid-glass pane of the Now Playing surface (spec Q3/Q19/Q35): fully
/// opaque for the ENTIRE visible transition, switching to 0% exactly at
/// fullscreen (open) and jumping back to 100% at dismissal start — discrete
/// flips, no gradual fade. Sits UNDER the backdrop blur (dismissal stack:
/// glass → blur → bar UI, Q21) inside the popup content view, so it expands
/// and contracts with the framework's own surface motion and its top edge
/// always lines up with the moving square blur above it (Q6/Q38).
struct GlassPane: View {
    @ObservedObject private var transition = PopupTransitionProgress.shared

    /// Round 16 (owner directive: UIKit, geometry-only): the SwiftUI glass
    /// is DEAD — the UIKit SharedGlassController (one live UIGlassEffect
    /// view, morphing CAShapeLayer mask, inserted below the strip) is the
    /// only glass surface. This slot renders nothing.

    /// Bar-capsule radius → fullscreen-popover radius, interpolated with the
    /// shared progress so the glass reads as the BAR growing into the popover
    /// (user spec: "the music bar transitions to the fullscreen liquid glass
    /// rounded corner radius popover … line up at the top edge").
    /// ONE shared morph radius (GlassMorph) — round 12: the pane must never
    /// show a square corner at ANY progress (the old bottom-radius→0 lerp
    /// squared the pane's lower corners mid-flight: "still see sharp
    /// corners"). Uniform on all four corners, like the library album
    /// transition the owner cited.

    private var morphShaped: CGFloat {
        GlassMorph.shaped(transition.progress, dismissing: transition.shapeDismissing)
    }

    private var morphRadius: CGFloat {
        GlassMorph.radius(transition.progress, dismissing: transition.shapeDismissing)
    }

    var body: some View {
        // UIKit-only glass (round 16): nothing renders here.
        Color.clear
        // THE MISSING GLASS MORPH (glassEffectID-equivalent, geometric —
        // round 11): the pane does not fill the strip — it STARTS AS THE BAR
        // CAPSULE. At p=0 the inset (9pt — the bar's floating side margin)
        // and radius match the capsule exactly, so the pane and the bar's
        // glass are ONE continuous surface; as p grows both expand with the
        // shaped progress until the pane IS the fullscreen popover.
        .padding(.horizontal, lerp(9, 0, morphShaped))
        // Round 13: feed the SAME shared radius to the strip's UIKit mask
        // (ln_amrSetGlassCornerRadius) — pane, blur, and mask are one
        // silhouette; the mask's square layout-reset can never square a
        // corner again.
        // Discrete flip only (invariant 4, Q19/Q35): 100% for the whole
        // flight, 0 at both rests — keyed on artInFlight (0.005–0.995), the
        // tightest flight window: the flips land within half a percent of
        // the endpoints, so the glass never reads as anything but fully
        // opaque while moving (round 8: "not at 100% the whole time" — the
        // old transitioning-band flip turned it off while the flight was
        // still finishing).
        .opacity(transition.artInFlight ? 1 : 0)
        // Dev note: the strip's own mask (framework, LNPopupContentView
        // layoutSubviews) provides the capsule→popover shape of this pane.
        .ignoresSafeArea()
    }
}

/// Hides its content while the popup is mid-transition — used for the NP art
/// (the morph overlay owns the artwork visually during that window) and for
/// the bar's text/buttons (they vanish "almost immediately", spec Q5/Q32).
struct HiddenDuringTransition: ViewModifier {
    @ObservedObject private var transition = PopupTransitionProgress.shared

    func body(content: Content) -> some View {
        // artInFlight (not transitioning): covers the framework's layout-gap
        // frames before the first driver tick of a drag — the NP art slot
        // must never flash at fullscreen size while the bar is still docked
        // (device round-5). Cheap: flips only at band crossings.
        content.opacity(transition.artInFlight ? 0 : 1)
    }
}

extension View {
    /// See `HiddenDuringTransition`.
    func hiddenDuringTransition() -> some View {
        modifier(HiddenDuringTransition())
    }

    /// Like `hiddenDuringTransition`, but the hide survives the landing:
    /// for the NP art slot, which would otherwise flicker back in at the
    /// top of the nearly-docked sheet. Cleared when the next open begins.
    func hiddenPastDismissLanding() -> some View {
        modifier(HiddenPastDismissLanding())
    }
}

/// See `hiddenPastDismissLanding`.
struct HiddenPastDismissLanding: ViewModifier {
    @ObservedObject private var transition = PopupTransitionProgress.shared

    func body(content: Content) -> some View {
        // A cancelled dismissal keeps the real in-view artwork: it is pinned
        // at fullscreen and must ride the spring back with the rest of the UI.
        // Hiding it there left a hole that read as a jump when the flight
        // ended.
        content.opacity((transition.artInFlight || transition.dismissHoldingArt)
                        && !transition.cancelOpenFlight ? 0 : 1)
    }
}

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
                isActive: amrFrameworkTransition || transition.progress > 0 || transition.transitioning)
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
            // content in with progress, so the visible fill is ~u^2 — fitted to Apple's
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

// MARK: - DEBUG real-frame capture (-AMR-capture)

/// DEBUG-HARNESS (temporary): records what actually renders during a flight,
/// instead of what the driver intends. Two independent pixel paths per frame —
/// the render-server snapshot (`UIScreen.snapshotView`) and the model-tree draw
/// (`drawHierarchy`, what the toolbar rig used) — so a single run shows which
/// one reflects presentation-layer state. Plus a geometry line per tick for
/// every layer the transition moves (strip, bar, art overlay, glass mask).
///
/// Inert unless `-AMR-capture` is passed. Entire block removed at sign-off.
@MainActor
final class TransitionFrameCapture {
    static let shared = TransitionFrameCapture()
    var enabled = false

    private var active = false
    private var flight = 0
    private var frame = 0
    private var t0: CFTimeInterval = 0
    private var lines: [String] = []
    private var flightDir: URL?
    private let root: URL
    private let io = DispatchQueue(label: "amr.capture", qos: .userInitiated)

    private init() {
        root = URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent("amr-frames")
    }

    var isRunning: Bool { active }

    /// Monotonic id of the current/last flight, for finish-generation
    /// guards.
    var flightNumber: Int { flight }

    /// Flush + stop, but only if flight `f` is still the latest and no
    /// transition is running (a re-grab keeps recording; a new flight
    /// flushes separately via begin).
    func finishIfSettled(_ f: Int) {
        guard active, f == flight else { return }
        guard !PopupTransitionProgress.shared.transitioning else { return }
        flush()
        active = false
    }

    private var treePending = false

    /// One-shot per-flight hierarchy dump (view order is the one thing the
    /// geometry log cannot show).
    func noteTree(_ build: () -> String) {
        guard active, treePending else { return }
        treePending = false
        lines.append("TREE " + build())
    }

    func begin(direction opening: Bool) {
        // Dismiss flights self-record (no launch args needed): the active
        // width/bottom-overshoot investigation needs real dismiss frames.
        // Opens still require -AMR-capture. Entire block removed at sign-off.
        guard enabled || !opening else { return }
        flush()
        flight += 1
        frame = 0
        t0 = CACurrentMediaTime()
        active = true
        treePending = true
        let d = root.appendingPathComponent(String(format: "f%02d-%@", flight, opening ? "open" : "dismiss"))
        try? FileManager.default.removeItem(at: d)
        try? FileManager.default.createDirectory(at: d, withIntermediateDirectories: true)
        flightDir = d
        lines = []
        if PopupTransitionProgress.shared.debugLogging {
            PopupTransitionProgress.flog("CAPTURE begin f\(flight) \(opening ? "open" : "dismiss")")
        }
    }

    func noteBail(_ reason: String) {
        guard active else { return }
        let ms = (CACurrentMediaTime() - t0) * 1000
        let t = PopupTransitionProgress.shared
        lines.append(String(format: "t=%.1f BAIL %@ cvWeak=%@ cvLive=%@ cvSuper=%@ cvWin=%@",
                            ms, reason,
                            String(describing: t.contentView != nil),
                            String(describing: t.liveContentView != nil),
                            String(describing: t.liveContentView?.superview != nil),
                            String(describing: t.liveContentView?.window != nil)))
        if ms > 5000 { flush(); active = false }
    }

    func note(p: CGFloat, stripMinY: CGFloat, bar: CGRect?, art: CGRect?, glass: CGRect?, npArt: CGRect, barAlpha: CGFloat?) {
        guard active else { return }
        let ms = (CACurrentMediaTime() - t0) * 1000
        frame += 1
        let t = PopupTransitionProgress.shared
        // Liveness of the strip: which ref is alive, is it still in a
        // superview/window. This is what decides whether the tick keeps
        // running to the END of a dismissal (owner: "music bar completely
        // missing" / "no bar content at 1/4" / "no glass behind the blur").
        let cvWeak = t.contentView != nil
        let cvLive = t.liveContentView != nil
        let cvSuper = t.liveContentView?.superview != nil
        let cvWin = t.liveContentView?.window != nil
        lines.append(String(format: "t=%.1f p=%.3f playing=%@ artInFlight=%@ trans=%@ dismissing=%@ stripMinY=%.1f bar=%@ barAlpha=%@ art=%@ glass=%@ glassActive=%@ glassFail=%@ npArt=%@ cvWeak=%@ cvLive=%@ cvSuper=%@ cvWin=%@",
                            ms, p,
                            String(describing: MusicBackend.shared.player.isPlaying),
                            String(describing: t.artInFlight), String(describing: t.transitioning),
                            String(describing: t.isDismissing), stripMinY,
                            Self.s(bar), barAlpha.map { String(format: "%.2f", $0) } ?? "-", Self.s(art), Self.s(glass),
                            String(describing: SharedGlassController.shared.isActive),
                            SharedGlassController.shared.lastBeginFailure ?? "-",
                            Self.s(npArt),
                            String(describing: cvWeak), String(describing: cvLive),
                            String(describing: cvSuper), String(describing: cvWin)))

        // Geometry line only. The PNG draw used to run HERE, on the main
        // thread inside the display-link tick — rendering the whole window
        // took ~140 ms and starved the next ticks, which then saw a huge
        // progress delta and (via the snap filter) killed the morph. The
        // measurement was breaking the thing it measured. Geometry text is
        // cheap and lands reliably; pixel capture, if needed, must happen off
        // the display-link path.
        if ms > 5000 {
            flush()
            active = false
        }
    }

    private func write(_ image: UIImage, name: String) {
        guard let dir = flightDir, let data = image.pngData() else { return }
        let url = dir.appendingPathComponent(name)
        io.async { try? data.write(to: url) }
    }

    /// Save whatever the current/last flight recorded into Documents (no
    /// stop, no clear) — called from the SwiftUI-side settle/backstops so
    /// a dismiss always leaves a pullable file even when landing detection
    /// never fires and no follow-up flight ever begins.
    func saveLatest() {
        guard !lines.isEmpty else { return }
        let text = lines.joined(separator: "\n") + "\n"
        io.async {
            if let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first {
                try? text.write(to: docs.appendingPathComponent("flight-frames.log"), atomically: true, encoding: .utf8)
            }
        }
    }

    /// Frames recorded so far (diagnostic: tells a settle tag whether the
    /// recorder ever armed for this flight).
    var recordedFrames: Int { lines.count }

    private func flush() {
        guard let dir = flightDir, !lines.isEmpty else { return }
        let text = lines.joined(separator: "\n") + "\n"
        io.async { try? text.write(to: dir.appendingPathComponent("frames.log"), atomically: true, encoding: .utf8) }
        // DEBUG fetch: tmp/ isn't pullable off-device; mirror the latest
        // flight into Documents (overwritten per flight) so devicectl can
        // fetch it. Only runs when a capture ran.
        io.async {
            if let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first {
                try? text.write(to: docs.appendingPathComponent("flight-frames.log"), atomically: true, encoding: .utf8)
            }
        }
        lines = []
    }

    private static func s(_ r: CGRect?) -> String {
        guard let r else { return "nil" }
        return String(format: "(%.1f,%.1f,%.1f,%.1f)", r.minX, r.minY, r.width, r.height)
    }

    private var keyWindow: UIWindow? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first?.keyWindow
    }

    private func renderer(_ size: CGSize) -> UIGraphicsImageRenderer {
        let f = UIGraphicsImageRendererFormat()
        f.scale = 1
        f.opaque = false
        return UIGraphicsImageRenderer(size: size, format: f)
    }

    /// Render-server snapshot — expected to reflect presentation (in-flight) state.
    private func snapshotImage() -> UIImage? {
        guard let win = keyWindow else { return nil }
        let b = win.bounds
        let sv = UIScreen.main.snapshotView(afterScreenUpdates: false)
        return renderer(b.size).image { ctx in sv.layer.render(in: ctx.cgContext) }
    }

    /// Model-tree draw — the method the toolbar rig used.
    private func drawHierarchyImage() -> UIImage? {
        guard let win = keyWindow else { return nil }
        let b = win.bounds
        return renderer(b.size).image { _ in win.drawHierarchy(in: b, afterScreenUpdates: false) }
    }
}

