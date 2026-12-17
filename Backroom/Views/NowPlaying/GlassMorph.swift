import UIKit

/// Frame-math helpers for the morph trajectory.
func lerp(_ a: CGFloat, _ b: CGFloat, _ t: CGFloat) -> CGFloat {
    a + (b - a) * t
}

/// Finite-and-nondegenerate rect check. A live frame read can glitch for a
/// frame or two mid-flight (device-proven: overlay minY printed `inf` for
/// two ticks near landing); an infinite endpoint would poison every later
/// interpolation/contain computation, so bearing rects are rejected up front
/// and the overlay keeps its last good frame instead of vanishing.
func saneRect(_ r: CGRect) -> Bool {
    r.origin.x.isFinite && r.origin.y.isFinite &&
    r.width.isFinite && r.height.isFinite && r.width >= 0 && r.height >= 0
}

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
    /// Owner, watching the reference app: "the glass does grow big, but is cut off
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
    /// visible — which is also why the reference app's glass reads as "cut off", with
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
    /// the owner says the reference app's width completes). The result is LATCHED in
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
    /// Easing like the reference app's (smoothstep): zero slope at both ends, so the throw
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
    static let containerRim: CGFloat = Design.NowPlaying.glassContainerRim

    /// The moving box must ALWAYS be big enough for the album art to fit
    /// inside it (owner spec). The art is the subject of the morph, and it was
    /// sticking out above the box's top for most of the collapse — measured
    /// art top 186.7 vs box top 221.0 at p=0.69, 513.2 vs 562.6 at p=0.24,
    /// and it also poked past the box's left edge (art x -5.4 vs box x 3.8).
    /// The box is unioned with the art's live frame plus this margin, clamped
    /// to the screen, so the art is always contained.
    static let artContainMargin: CGFloat = Design.NowPlaying.glassArtMargin
}
