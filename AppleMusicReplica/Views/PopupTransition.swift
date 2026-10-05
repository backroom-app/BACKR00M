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

/// Quadratic Bézier point — the curved path (spec Q27: "100% curved … like
/// the golden ratio"): control at the corner of the horizontal through the
/// start and the vertical through the end, reading like iOS's app-close
/// motion.
private func quadBezier(_ p0: CGPoint, _ p1: CGPoint, _ p2: CGPoint, _ t: CGFloat) -> CGPoint {
    let u = 1 - t
    return CGPoint(
        x: u * u * p0.x + 2 * u * t * p1.x + t * t * p2.x,
        y: u * u * p0.y + 2 * u * t * p1.y + t * t * p2.y)
}

private extension CGRect {
    var midPoint: CGPoint { CGPoint(x: midX, y: midY) }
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
nonisolated(unsafe) var amrGlassOnlyDebug = true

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

    /// Dismissal tail behaviour (owner: "the fullscreen glass should
    /// overreach down and then go back up into the music bar"). The box's
    /// bottom edge dips this many points past its resting place across the
    /// last `dismissOvershootTail` of the dismissal, then settles back up.
    static let dismissOvershoot: CGFloat = 16
    static let dismissOvershootTail: CGFloat = 0.30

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
            guard let side = npArtSide else { return _npArtFrame }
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
    private var cachedBarArt: (frame: CGRect, image: UIImage?)?
    private var lastLoggedP: CGFloat = -1

    /// Full-resolution artwork for the morph. The bar's baked 90px thumbnail
    /// would be blown up to 342pt on the way to the NP slot — the "low quality"
    /// art the device report flagged. Loaded once per current track (cached in
    /// ArtworkLoader), falling back to the bar thumb until it arrives.
    private var fullArt: UIImage?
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
            MainActor.assumeIsolated {
                guard let self else { return }
                self.handleEarlyAnnounce(opening: opening)
            }
        }
    }

    /// Early-wire: begin the morph NOW (frame truth from the providers),
    /// mark direction + flight immediately, resync the progress baseline.
    private func handleEarlyAnnounce(opening: Bool) {
        guard contentView?.superview != nil else { return }
        let dismissing = !opening
        // Round 10 (device-proven): a drag RELEASE fires a second announce
        // (the commit). If the morph is already flying the SAME direction,
        // keep it — re-beginning re-anchored the overlay to its start frame.
        if ArtMorphController.shared.isCarrying && isDismissing == dismissing {
            previousP = currentP()
            if debugLogging {
                PopupTransitionProgress.flog("TR announce (continuation, morph kept) p=\(String(format: "%.2f", previousP))")
            }
            return
        }
        if ArtMorphController.shared.isCarrying {
            ArtMorphController.shared.endMorph()
        }
        SharedGlassController.shared.end()
        // Round 16: kill any pending endpoint adoption — a transition just
        // started; whatever was pending is a ride frame by definition.
        pendingNPArtFrame = nil
        npArtSettleTask?.cancel()
        npArtSettleTask = nil
        isDismissing = dismissing
        announcedAt = CACurrentMediaTime()
        // Round 19 (pixel-proven): do NOT set artInFlight here. The announce
        // fires BEFORE the strip moves, so the next tick() sees p still at the
        // extreme (0.000 open / 1.000 dismiss) -> nowArtInFlight=false -> the
        // artInFlight flip block called SharedGlassController.end() on frame 1,
        // destroying the glass before it ever drew (glassActive=false on every
        // captured frame). The tick owns artInFlight; let it set the flag when
        // p actually enters the band.
        previousP = currentP()
        // Round 14 (trace-proven): opens adopted junk endpoints ((24, 107)
        // / (24, 207) — hidden-slot / mid-ride frames written after a
        // dismissal ended). An OPEN must fly from the dock to the LAST
        // SETTLED fullscreen slot (paused 249.33 @ 138 or playing 342) —
        // which _npArtFrame always holds (it only updates when settled).
        if captureFrames { TransitionFrameCapture.shared.begin(direction: opening) }
        // Arm the stall watchdog for this flight.
        amrLastTickTime = CACurrentMediaTime()
        amrFlightActive = true
        beginMorph(opening: opening, startP: previousP)
        SharedGlassController.shared.begin(progress: previousP)
        if debugLogging {
            PopupTransitionProgress.flog("TR announce \(opening ? "OPEN" : "DISMISS") p=\(String(format: "%.2f", previousP))")
        }
    }

    private init() {
        wireEarlyAnnounce()
    }

    /// Called from the popupContentViewCustomizer (which re-runs on every
    /// popup state change — sometimes mid-flight). Silent repoint + resync;
    /// never emits events.
    nonisolated func attach(contentView: UIView) {
        MainActor.assumeIsolated {
            if !self.captureConfigured {
                self.captureConfigured = true
                if ProcessInfo.processInfo.arguments.contains("-AMR-capture") {
                    self.captureFrames = true
                    TransitionFrameCapture.shared.enabled = true
                }
                if ProcessInfo.processInfo.arguments.contains("-AMR-slowmo") {
                    // DEBUG: run every animation on the key window at a quarter
                    // speed. An OPEN is animated by the framework (only a
                    // dismissal is dragged 1:1 by the finger), so this is the
                    // only way to watch the open frame by frame. Inert unless
                    // the flag is passed; combine with `-AMR-cycle` for an
                    // unattended open/dismiss/open run.
                    UIApplication.shared.connectedScenes
                        .compactMap { $0 as? UIWindowScene }
                        .first?.keyWindow?.layer.speed = 0.25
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
            normalizeContentViewBackground()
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
            let delta = p - previousP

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
            let nowTransitioning = p > 0.015 && p < 0.985
            if nowTransitioning != transitioning {
                if nowTransitioning {
                    let morphAlreadyLive = ArtMorphController.shared.isCarrying
                    let opening = delta > 0
                    isDismissing = !opening
                    if !morphAlreadyLive {
                        beginMorph(opening: opening, startP: p)
                    }
                    // A tick-begun transition is just as authoritative as an
                    // announce: protect it from the snap filter too.
                    announcedAt = CACurrentMediaTime()
                    // The framework's early announce normally starts the glass,
                    // but it can bail (or not fire for a programmatic dismiss —
                    // pixel-proven: glassActive=false for an entire dismiss
                    // flight). Starting it here too is idempotent.
                    if !SharedGlassController.shared.isActive {
                        SharedGlassController.shared.begin(progress: p)
                    }
                    if debugLogging {
                        PopupTransitionProgress.flog("TR >>> \(opening ? "OPEN" : "DISMISS") begin p=\(String(format: "%.2f", p))")
                    }
                } else {
                    // The morph/glass are NOT ended here (see the art-in-flight
                    // block below). Ending them at the transition band (0.985)
                    // while the in-view art only returns at 0.995 left a gap
                    // where the overlay was gone AND the art was still hidden —
                    // the art visibly vanished, then popped in at the final
                    // position (owner report).
                    if debugLogging { PopupTransitionProgress.flog("TR <<< band end p=\(String(format: "%.2f", p))") }
                }
                transitioning = nowTransitioning
            }

            // Wider band for the art-in-flight flip (see artInFlight doc).
            let nowArtInFlight = p > 0.005 && p < 0.995
            // LANDING: a dismissal is only over when the SHEET reaches the
            // dock. p 0.005 is still ~3.5pt short (minY 701 vs 705), so ending
            // the pane on the p band released it 4pt above the capsule and the
            // bar's own capsule then popped in below it — "the glass isn't
            // connected to the music bar". Ending on the sheet's own arrival
            // puts the pane's final rect exactly on the capsule (9,705,372,48)
            // before the handoff.
            let dismissLanded = isDismissing && closedMinY > 1 && minY >= closedMinY - 0.5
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
                    // End the morph on the SAME boundary the in-view art comes
                    // back on, so the handoff is seamless (no blink).
                    ArtMorphController.shared.endMorph()
                    SharedGlassController.shared.end()
                }
            }

            // Adopt the slot's latest pushed endpoint once genuinely at
            // open-rest (pushes arrive mid-flight; see the setter doc).
            if !transitioning, isAtRest, progress > 0.5,
               let f = latestNPArtPush, f != _npArtFrame {
                _npArtFrame = f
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
                if captureFrames, !TransitionFrameCapture.shared.isRunning {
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

            if abs(p - progress) > 0.0015 {
                progress = p
                ArtMorphController.shared.apply(progress: p)
                if SharedGlassController.shared.isActive {
                    SharedGlassController.shared.apply(progress: p, dismissing: isDismissing, sheetTop: minY)
                }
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
            if captureFrames {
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
                    // (round 25): visible for the whole ride up.
                    chromeVisible = isDismissing ? (progress <= 0.75) : true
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
                // contents" stack is delivered. Dismissal is untouched: there
                // the bar must stay fully legible over the still-opaque blur
                // (Q15/Q16).
                var target: CGFloat = chromeVisible ? 1 : 0
                if chromeVisible, !isDismissing {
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
                    if let sup = bar.superview, sup.subviews.last !== bar {
                        sup.bringSubviewToFront(bar)
                    }
                    if let win = bar.window,
                       let barHost = bar.superview,
                       let stripHost = PopupTransitionProgress.shared.liveContentView?.superview,
                       barHost !== stripHost,
                       barHost.superview === win,
                       stripHost.superview === win,
                       win.subviews.last !== barHost {
                        win.bringSubviewToFront(barHost)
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
                let capsuleVisible = !artInFlight
                if capsuleVisible != lastCapsuleVisible || bar !== lastChromeBar {
                    lastCapsuleVisible = capsuleVisible
                    lastChromeBar = bar
                    bar.ln_amrSetCapsuleGlassVisible(capsuleVisible)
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

    private func beginMorph(opening: Bool, startP: CGFloat) {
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
            // The driver's band opens ~15% into the framework's open sweep
            // (the strip's presentation starts moving late), so the bar is
            // ALREADY riding when the morph begins. Start the art where it
            // visually is — the live thumb — never at the stale dock frame
            // (a visible backwards jump), and never at garbage geometry
            // (lower-half + on-screen sanity, mirroring the quiescent rule).
            if let live = barArtProvider?(),
               live.frame.width > 10, live.frame.height > 10,
               live.frame.midY > UIScreen.main.bounds.height * 0.4,
               live.frame.maxY < UIScreen.main.bounds.height + 1 {
                startFrame = live.frame
            }
        } else {
            startFrame = npArtFrame
            // Dismissal flies INTO the dock — the bar's final resting frame
            // (captured at closed rest) — never into the parked top bar.
            endFrame = dockArt.frame
        }
        ArtMorphController.shared.begin(image: image,
                                        from: startFrame,
                                        to: endFrame,
                                        startRadiusOverride: startFrame.width * (opening ? dockArtRatio : npArtRatio),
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
    private var capsuleFrame: CGRect = .zero

    /// The WINDOW rect the shape is expressed in.
    private var screenRect: CGRect = .zero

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

    func begin(progress: CGFloat) {
        guard container == nil, #available(iOS 26.0, *) else {
            lastBeginFailure = "already-active-or-old-os"
            return
        }
        let window = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene }).first?.keyWindow
        guard let window else { lastBeginFailure = "no-key-window"; return }

        capsuleFrame = currentCapsuleFrame()
        guard capsuleFrame.width > 10 else {
            lastBeginFailure = "capsule-width=\(capsuleFrame.width)"
            return
        }
        lastBeginFailure = nil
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
        let containerEffect = UIVisualEffectView(effect: UIGlassContainerEffect())
        containerEffect.frame = window.bounds
        containerEffect.isUserInteractionEnabled = false

        let glass = UIVisualEffectView(effect: UIGlassEffect())
        glass.isUserInteractionEnabled = false
        glass.clipsToBounds = true
        glass.layer.cornerCurve = .continuous
        containerEffect.contentView.addSubview(glass)

        if let strip = PopupTransitionProgress.shared.liveContentView,
           let host = strip.superview {
            host.insertSubview(containerEffect, belowSubview: strip)
            containerEffect.frame = host.bounds
        } else {
            window.addSubview(containerEffect)
        }
        container = containerEffect
        effectView = glass
        apply(progress: progress,
              dismissing: PopupTransitionProgress.shared.isDismissing,
              sheetTop: currentSheetTop())
        if PopupTransitionProgress.shared.debugLogging {
            PopupTransitionProgress.flog("GLASS shared begin capsule=\(capsuleFrame) below-strip")
        }
    }

    func apply(progress p: CGFloat, dismissing: Bool, sheetTop: CGFloat) {
        guard let strip = PopupTransitionProgress.shared.liveContentView,
              container != nil else { return }
        let screen = screenRect.isEmpty ? (container?.bounds ?? UIScreen.main.bounds) : screenRect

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
        let shaped = GlassMorph.shaped(openP, dismissing: dismissing)
        let radius = GlassMorph.radius(shaped: shaped)
        let barBottom = top + capsuleFrame.height
        // Bottom: capsule bottom ⇄ screen bottom (opens downward as the
        // popover grows; contracts to the capsule as it shrinks).
        let bottom = lerp(barBottom, screen.maxY, shaped)
        // Horizontal: the MEASURED capsule's own side margin at the capsule,
        // full width at fullscreen (the sheet narrows horizontally into the
        // capsule). Was a hardcoded 9pt, which is wider than the real floating
        // bar's glass on this OS build.
        let capsuleInset = max((screen.width - capsuleFrame.width) / 2, 0)
        let inset = lerp(capsuleInset, 0, shaped)
        let width = max(screen.width - inset * 2, 0)
        // Dismissal tail (owner-specified): the box OVERREACHES down past the
        // music bar and then springs back UP into it. Applied to the BOTTOM
        // edge only, so the top stays glued to the sheet (no seam) while the
        // box visibly dips below its resting place and settles back. Zero at
        // both ends of the tail, peaking mid-tail.
        var overshoot: CGFloat = 0
        if dismissing, p < GlassMorph.dismissOvershootTail {
            let tail = (GlassMorph.dismissOvershootTail - p) / GlassMorph.dismissOvershootTail
            overshoot = GlassMorph.dismissOvershoot * sin(.pi * tail)
        }
        let height = max(bottom - top, 0) + overshoot
        let rect = CGRect(x: inset, y: top, width: width, height: height)
        // CONTAINMENT (owner: "the album art to be contained in the glass/blur
        // moving box"). NOT solved by growing the box upward to reach the art:
        // the backdrop blur lives inside the popup content view and cannot
        // draw above the sheet's top, so an upward-grown box showed glass with
        // no blur behind it — "the glass is too big, it doesn't match blur
        // size" and "album art doesn't always have background blur behind
        // it". The box stays glued to the sheet; the ART is clamped into it
        // instead, inset by the rim so the art always has blur behind it.
        // Runs here (after the morph has positioned the art this tick) so the
        // clamp wins for the frame.
        ArtMorphController.shared.contain(inside: rect, inset: GlassMorph.containerRim)
        // GLASS (window space) AND CROP (strip space), each in the space that
        // belongs to it. The glass sits in a static window-level container, so
        // its placement is a plain conversion with no moving coordinate frame
        // to drift against; the crop must live on the strip, because that is
        // where the content it clips is.
        let glassBox = container?.convert(rect, from: nil) ?? rect
        let maxRadius = max(min(glassBox.height, glassBox.width) / 2, 0.5)
        effectView?.frame = glassBox
        effectView?.layer.cornerRadius = min(radius, maxRadius)
        applyGlassOnly(strip)
        // THE ONE CROP of the Now Playing surface (the backdrop blur and every
        // UI element live inside the popup content view). SQUARE on the way up
        // — owner round 25: "the background blur is supposed to have square
        // corners, not rounded. it's still supposed to match w/h of glass" —
        // and the GLASS'S OWN RADIUS on the way down (owner: the dismissal's
        // corners must be round, and the blur must stay cropped to the glass).
        // It is presentation-corrected, so it stays where the sheet is on
        // screen while a finger is moving (the reported swipe desync).
        applyShapeClip(localRect: localRect(rect, in: strip),
                       radius: dismissing ? radius : 0)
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
    private func applyShapeClip(localRect local: CGRect, radius: CGFloat) {
        guard let cv = PopupTransitionProgress.shared.liveContentView else { return }
        let mask: CAShapeLayer
        if let existing = contentMask, existing.superlayer != nil {
            mask = existing
        } else {
            let m = CAShapeLayer()
            cv.layer.mask = m
            contentMask = m
            mask = m
        }
        mask.frame = cv.bounds
        let maxR = max(min(local.width, local.height) / 2, 0.5)
        mask.path = UIBezierPath(roundedRect: local,
                                 cornerRadius: min(radius, maxR)).cgPath
    }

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
        PopupTransitionProgress.shared.liveContentView?.layer.mask = nil
        contentMask = nil
    }

    func end() {
        if let cv = PopupTransitionProgress.shared.liveContentView {
            cv.layer.mask = nil
        }
        contentMask = nil
        // DEBUG (amrGlassOnlyDebug): put back exactly what this flight hid.
        for v in glassOnlyHidden { v.isHidden = false }
        glassOnlyHidden = []
        container?.removeFromSuperview()
        container = nil
        effectView = nil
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
    private var controlPoint: CGPoint = .zero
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
        guard !start.isEmpty, !end.isEmpty, start != end else {
            if PopupTransitionProgress.shared.debugLogging { PopupTransitionProgress.flog("MORPH rejected frames \(start) -> \(end)") }
            return
        }
        self.opening = opening
        startProgressValue = startProgress
        startFrame = start
        endFrame = end
        // The swoop control: horizontal-through-start × vertical-through-end.
        controlPoint = CGPoint(x: end.midPoint.x, y: start.midPoint.y)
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
        let t = min(max(raw, 0), 1)
        let center = quadBezier(startFrame.midPoint, controlPoint, endFrame.midPoint, t)
        let width = lerp(startFrame.width, endFrame.width, t)
        let height = lerp(startFrame.height, endFrame.height, t)
        view.frame = CGRect(x: center.x - width / 2,
                            y: center.y - height / 2,
                            width: width,
                            height: height)
        view.layer.cornerRadius = lerp(startRadius, endRadius, t)
    }

    /// Clamp the carried artwork inside `box` (window coordinates), inset so
    /// the art keeps blur behind it. The art rides its own quadratic path and
    /// can drift above the box's top mid-flight, because the box's top tracks
    /// the sheet on the framework's easing while the art travels on its own
    /// curve. The box must not grow to meet it (see SharedGlassController
    /// .apply), so the art is pulled back inside instead.
    func contain(inside box: CGRect, inset: CGFloat) {
        guard let v = overlay, !box.isEmpty, v.frame.width > 0, v.frame.height > 0 else { return }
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
        if c != v.center { v.center = c }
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
        GlassMorph.shaped(transition.progress, dismissing: transition.isDismissing)
    }

    private var morphRadius: CGFloat {
        GlassMorph.radius(transition.progress, dismissing: transition.isDismissing)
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
        AnimatedArtworkBackground(
            artworkURL: artworkURL,
            fallbackName: fallbackName,
            audioFileURL: audioFileURL,
            isPlaying: isPlaying)
            // Round 7: +2pt framing contained the blur INSIDE the glass pane
            // (the glass mask clipped its edges). The blur must sit behind the
            // glass, not inside it (owner spec: "not masked inside the glass")
            // — frame the full screen with margin to spare.
            .frame(width: UIScreen.main.bounds.width + 80,
                   height: UIScreen.main.bounds.height + 80)
            .ignoresSafeArea()
            // OPEN (round 25): 0% until half way up, then one continuous ramp
            // to 100% at fullscreen (see openBlurOpacity). DISMISS is 100→75%
            // over the first half, 75→0% over the second — one continuous
            // piecewise easing that hits 0 exactly when dismissal finishes.
            // The old single p² collapsed in the first third of a dismissal
            // and then held 0 — it read as "the blur never fades, it just
            // leaves".
            .opacity(amrGlassOnlyDebug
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

    /// Owner estimate (Q36): dismissal 100→75% over the first half, 75→0%
    /// over the second — one continuous piecewise easing that hits 0 exactly
    /// when dismissal finishes. (The old max(0,(p-0.5)*2) collapsed to 0 AT
    /// the halfway point and then held — the blur "just left" instead of
    /// fading 75→0 over the second half.)
    /// Owner spec (round 23): "for the bottom 1/4 of the animation the
    /// background blur should be at 0% opacity, so the background blur starts
    /// decreasing at 1/2 down". p counts DOWN during a dismissal, so:
    ///   p 1.00 → 0.50  full (1.0)
    ///   p 0.50 → 0.25  fades 1.0 → 0
    ///   p 0.25 → 0.00  gone (0)
    /// The old curve (0.5+0.5p above the half, 1.5p below) only reached 0 at
    /// the very last frame — "the background blur isn't disappearing fast
    /// enough", which also kept the glass covered for the whole last quarter.
    static func dismissBlurOpacity(_ p: CGFloat) -> CGFloat {
        guard p > 0.25 else { return 0 }
        return p >= 0.5 ? 1 : (p - 0.25) / 0.25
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

    private var treePending = false

    /// One-shot per-flight hierarchy dump (view order is the one thing the
    /// geometry log cannot show).
    func noteTree(_ build: () -> String) {
        guard active, treePending else { return }
        treePending = false
        lines.append("TREE " + build())
    }

    func begin(direction opening: Bool) {
        guard enabled else { return }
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
        if ms > 1100 { flush(); active = false }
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
        if ms > 1100 {
            flush()
            active = false
        }
    }

    private func write(_ image: UIImage, name: String) {
        guard let dir = flightDir, let data = image.pngData() else { return }
        let url = dir.appendingPathComponent(name)
        io.async { try? data.write(to: url) }
    }

    private func flush() {
        guard let dir = flightDir, !lines.isEmpty else { return }
        let text = lines.joined(separator: "\n") + "\n"
        io.async { try? text.write(to: dir.appendingPathComponent("frames.log"), atomically: true, encoding: .utf8) }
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
