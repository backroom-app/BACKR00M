import UIKit
import SwiftUI
import Combine
import LNPopupController
import Foundation
import QuartzCore

extension PopupTransitionProgress {
    func currentP() -> CGFloat {
        guard let contentView = liveContentView,
              contentView.superview != nil else { return previousP }
        let presented = contentView.layer.presentation()
        let minY = presented?.frame.minY ?? contentView.frame.minY
        let span = closedMinY - openMinY
        guard calibrated, span > 1 else { return previousP }
        return max(0, min(1, 1 - (minY - openMinY) / span))
    }

    func wakeTick() {
        guard let displayLink, displayLink.isPaused else { return }
        tick()
        displayLink.isPaused = false
    }

    @objc func tick() {
        MainActor.assumeIsolated {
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
                if atRest, !nowTransitioning, !interactiveDragActive { displayLink?.isPaused = true }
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

            if transitioning {
                if (captureFrames || isDismissing), !TransitionFrameCapture.shared.isRunning {
                    TransitionFrameCapture.shared.begin(direction: !isDismissing)
                }
            } else if !artInFlight {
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
}
