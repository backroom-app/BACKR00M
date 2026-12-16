import UIKit
import SwiftUI
import Combine
import LNPopupController
import Foundation
import QuartzCore

extension PopupTransitionProgress {
    /// Round 8: the framework announces the transition at the EXACT gesture
    /// moment (tap / drag start), before any animation frame. Everything
    /// visual flips HERE — morph begins from the true source frame, NP slot
    /// hides and the bar vanishes to 0 instantly — so the first animated
    /// frame is already fully choreographed. The next driver tick then
    /// recognizes the transition (band re-entrancy guard), resyncs
    /// previousP, and runs the normal state machine.
    func wireEarlyAnnounce() {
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
        if amrFrameworkTransition { wakeTick() }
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
    func hideBarChromeForFlight() {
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
}
