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

import Foundation
import QuartzCore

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
                if active { self?.wakeTick() }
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

    private func wakeTick() {
        guard let displayLink, displayLink.isPaused else { return }
        tick()
        displayLink.isPaused = false
    }

    @objc private func tick() {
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
