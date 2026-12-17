import UIKit
import SwiftUI
import Combine
import LNPopupController
import Foundation
import QuartzCore

extension PopupTransitionProgress {
    /// Called from the popupContentViewCustomizer (which re-runs on every
    /// popup state change — sometimes mid-flight). Silent repoint + resync;
    /// never emits events.
    nonisolated func attach(contentView: UIView) {
        MainActor.assumeIsolated {
            if !self.captureConfigured {
                self.captureConfigured = true
                if LaunchHooks.argument("-AMR-capture") {
                    self.captureFrames = true
                    TransitionFrameCapture.shared.enabled = true
                }
                if LaunchHooks.argument("-AMR-slowmo") {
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
                            let s = LaunchHooks.double("AMR-slowmo")
                            return Float(s > 0 && s < 1 ? s : 0.25)
                        }()
                }
            }
            if self.contentView !== contentView {
                self.contentView = contentView
                // Resync against the new view's on-screen position so the
                // next delta is honest.
                previousP = self.currentP()
                displayLink?.isPaused = false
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
    func normalizeContentViewBackground() {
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
}
