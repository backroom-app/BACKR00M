import UIKit
import QuartzCore
import LNPopupController

extension SharedGlassController {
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
        // they listed in the reference app's animation):
        //
        // "the glass does grow big, but is cut off but is only allowed to be
        // visible in a box that hangs from the top of the background blur" /
        // "it overreaches the glass with the bottom part of the glass seemingly
        // cut off, giving it square corners and no glass outline on the
        // bottom".
        //
        // In the reference app's implementation the glass lives INSIDE the popup content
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
}
