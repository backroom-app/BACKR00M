import UIKit
import SwiftUI
import Combine
import LNPopupController
import Foundation
import QuartzCore

extension PopupTransitionProgress {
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
        if debugLogging {
            PopupTransitionProgress.flog("TR cancel-open prepared p=\(String(format: "%.2f", p)) art=\(String(describing: nativeArtHandoff))")
        }
    }

    /// Kick off the full-res artwork load for the current track. Cheap:
    /// ArtworkLoader caches by URL, so this is one decode per track.
    func loadFullArt(from url: URL?) {
        guard !amrFrameworkTransition, url != fullArtURL else { return }
        fullArtURL = url
        fullArtTask?.cancel()
        fullArt = nil
        guard let url else { return }
        fullArtTask = Task { @MainActor [weak self] in
            let image = await ArtworkLoader.uiImage(from: url)
            guard let self, self.fullArtURL == url else { return }
            self.fullArt = image
            if self.debugLogging {
                PopupTransitionProgress.flog("TR full art \(image.map { "\(Int($0.size.width))x\(Int($0.size.height))" } ?? "nil")")
            }
        }
    }

    func beginMorph(opening: Bool, startP: CGFloat, startFrameOverride: CGRect? = nil) {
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
        let npArtRatio: CGFloat = Design.Shared.pictureCornerShare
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
