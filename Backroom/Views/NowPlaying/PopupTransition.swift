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
    @Published var progress: CGFloat = 0

    /// TRUE only mid-transition. Discrete flips drive SwiftUI (bar contents,
    /// NP art visibility, glass pane) without per-frame churn.
    @Published var transitioning = false

    /// True while the current transition is a dismissal (bar contents may
    /// reappear at ¼ dismissal — spec Q31).
    @Published var isDismissing = false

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
    @Published var interactiveDragActive = false
    /// ROUND 54 (no animation before release): latched at the finger-down
    /// edge — true when the drag started near-open (a dismiss drag). While
    /// true the tick holds the whole choreography frozen (no morph begin,
    /// no progress apply, no chrome/blur move); the sheet itself still
    /// tracks the finger via the framework. The commit/cancel announce at
    /// release starts the fixed animation from the release point. Open
    /// drags latch false and keep today's live behavior.
    var freezeDismissingDrag = false
    private var interactiveDragObserver: NSObjectProtocol?

    /// Timestamp of the last early announce — the snap filter must not fire
    /// inside its window (a starved first tick otherwise looks like a
    /// framework teleport and kills the morph).
    var announcedAt: CFTimeInterval = 0

    /// TRUE whenever the NP art is being carried by the morph overlay —
    /// wider than `transitioning` (0.005–0.995) so the in-view art slot
    /// hides BEFORE the first display-link tick of a drag. The framework
    /// lays out the strip at fullscreen geometry for a frame or two while
    /// the bar is still docked; without this the real art flashed gigantic
    /// for those frames (device round-5: "way too big for a couple frames").
    /// Updates only at band crossings — no per-frame churn.
    @Published var artInFlight = false

    /// Dismiss-side art hold: the in-view NP artwork stays hidden past the
    /// landing — `artInFlight` clears at landing (the morph overlay + bar
    /// thumbnail need the handoff then), but the NP art slot sits at the top
    /// of the descending sheet and popping it back in for the last frames
    /// reads as a flicker. Set at dismiss-flight begin, cleared at the next
    /// open-flight begin — i.e. it stays hidden until the bar is opened
    /// again. Only `artSlot` reads this (via `hiddenPastDismissLanding`);
    /// the bar's own text/buttons keep the landing-timed hide.
    @Published var dismissHoldingArt = false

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

    /// The artwork the morph is currently carrying.
    var morphImage: UIImage?

    /// The bar-art thumb frame captured while quiescent.
    var lastBarArtFrame: CGRect = .zero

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
    var _npArtFrame: CGRect = ArtMorphController.tracedNPArtFrame
    /// TRUE when the driver's current tick sees presentation == model (the
    /// sheet is genuinely at rest — the same signal endpoint calibration
    /// uses). The art endpoint only adopts frames from this state.
    var isAtRest = true
    var pendingNPArtFrame: CGRect?
    var npArtSettleTask: Task<Void, Never>?
    /// Last frame pushed by NowPlayingView's art sink, kept whether or not it
    /// was adopted. Pushes only happen on layout / isPlaying / showQueue
    /// changes; the driver adopts the latest one once it is genuinely at
    /// open-rest (see `tick()`), because the pushes that matter arrive while
    /// `transitioning` is still true and must not be adopted mid-flight.
    var latestNPArtPush: CGRect?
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
    var loggedSheetW: CGFloat = -1
    var loggedSheetX: CGFloat = -1

    /// Throttle state for the round-30 BOX measurement (see `debugBoxMeasure`).
    var loggedBoxH: CGFloat = -1
    var loggedBoxBottom: CGFloat = -1

    /// DEBUG-HARNESS (temporary): dump REAL frames (PNG) + per-tick geometry
    /// for every flight. Enabled by the `-AMR-capture` launch arg. Inert
    /// otherwise; removed at sign-off.
    var captureFrames = false
    var captureConfigured = false

    /// Device-side trace file — survives dead console captures (devicectl
    /// console attach silently drops sessions; this file can be pulled from
    /// the app container afterwards regardless).
    nonisolated static let logFileURL = URL(fileURLWithPath: NSTemporaryDirectory())
        .appendingPathComponent("amr-transition.log")

    /// DEBUG-HARNESS (round 28, temporary): a SECOND sink for the flight
    /// furniture inventory. `amr-transition.log` deletes itself once it passes
    /// 512 KB, so a one-shot dump written there can rotate away between pulls;
    /// this file is append-only and small.
    nonisolated static let furnitureFileURL = URL(fileURLWithPath: NSTemporaryDirectory())
        .appendingPathComponent("amr-furniture.log")

    /// The live popup BAR view (the DOCKED bottom bar). Since the top
    /// resting bar (TopRestingBar) carries the bar UI through the dismissal
    /// ride, the docked bar is shown ONLY at rest-closed — hidden for the
    /// whole transition in both directions — and its art thumbnail returns
    /// when the morph hands the artwork back at the dock.
    var barViewProvider: (() -> LNPopupBar?)?

    /// The bar's REAL dock frame (window coords), captured at closed rest —
    /// the glass capsule's dismissal target (round 18: the fake 780 band
    /// sat 75pt below the real dock).
    var lastDockBarFrame: CGRect?

    var displayLink: CADisplayLink?
    weak var contentView: UIView?

    /// STRONG ref held only for the duration of a flight. The framework
    /// releases its weak content view mid-dismissal, the weak property above
    /// then goes nil, and the tick's guard bailed ~690ms into the flight (only
    /// 2 motion frames in an 1100ms flight): the app-driven art + glass FROZE
    /// mid-collapse while the CA-driven sheet kept sliding. Released as soon
    /// as the flight ends at rest, so nothing outlives the popup.
    var heldContentView: UIView?

    /// The view used for driving geometry: the framework's weak ref, falling
    /// back to the strong flight hold.
    var liveContentView: UIView? { contentView ?? heldContentView }
    var previousP: CGFloat = 0
    /// Sticky dismiss-drag corner latch. Set once the sheet is being dragged
    /// below half from near-open, and held until the flight ends, so a jittery
    /// delta or a paused finger cannot flip the blur crop back to square.
    var dragCornersRounded = false
    /// True while the blur crop is in its dismiss (rounded-top) shape, so a
    /// cancel can restore the square crop even after the glass goes inactive.
    var lastBlurDismissing = false
    // ROUND 44 (jank): view reordering fires layout passes — throttled below.
    var lastZReorderAt: CFTimeInterval = 0
    var cachedBarArt: (frame: CGRect, image: UIImage?)?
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
    var nativeArtHandoff: CGRect?
    func takeNativeArtHandoff() -> CGRect? {
        defer { nativeArtHandoff = nil }
        return nativeArtHandoff
    }
    /// The tick overlay's live frame, if it is carrying one right now.
    var currentTickArtFrame: CGRect? {
        ArtMorphController.shared.isCarrying ? ArtMorphController.shared.debugFrame : nil
    }
    var lastLoggedP: CGFloat = -1

    /// Full-resolution artwork for the morph. The bar's baked 90px thumbnail
    /// would be blown up to 342pt on the way to the NP slot — the "low quality"
    /// art the device report flagged. Loaded once per current track (cached in
    /// ArtworkLoader), falling back to the bar thumb until it arrives.
    var fullArt: UIImage?
    /// Read-only view for NativeMorphDriver (spike).
    var fullArtForNative: UIImage? { fullArt }
    var fullArtURL: URL?
    var fullArtTask: Task<Void, Never>?

    var announceObserver: NSObjectProtocol?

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

    /// The framework's content-view backing effect view (weak, lazy-found).
    weak var backingEffectView: UIVisualEffectView?
    var didDumpSubviewTree = false
    var lastChromeVisible: Bool?
    var lastCapsuleVisible: Bool?
    weak var lastChromeBar: LNPopupBar?

    // Learned endpoints (rest-state only).
    var closedMinY: CGFloat = 0
    var openMinY: CGFloat = 0
    var calibrated = false
}
