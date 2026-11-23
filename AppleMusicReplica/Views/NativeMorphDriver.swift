import AVFoundation
import UIKit

/// Tick-free flight (owner decision 2026-10-20: always on — the old
/// `AMRModNativeMorph` toggle is gone): the ART overlay and (on taps) the GLASS surface declare
/// their END states inside LNPopup's own UIViewPropertyAnimator — via the
/// seam in LNPopupController.mm. Core Animation interpolates every frame on
/// the render server: same clock as the sheet, zero publishes, zero SwiftUI
/// rebuilds, drags scrubbed with the finger.
///
/// OWNERSHIP IS PER-SURFACE, PER-FLIGHT (the "one thing" rule):
///
///   tap open / tap close        art: native   glass: native
///   drag release (gesture)      art: native   glass: tick
///   finger drag in progress     art: tick     glass: tick
///
/// A finger drag in progress has no framework animator to ride, so it stays
/// fully tick. Its release DOES get a spring animator (with overshoot), so
/// the art hands over to that clock there; the glass does not, because the
/// tick's finger-exact shaping and settle are what the owner asked for and a
/// spring would dip the glass below the bar. Never mixed within one surface,
/// never one flag for both — `artActiveThisFlight` and `glassActiveThisFlight`
/// are the two questions the tick path asks.
///
/// End-states only: the tick path's mid-flight shaping does not run here —
/// the spring owns the middle. Same endpoints, one curve. Bar chrome, blur
/// crop and the rest keep tick behavior, so the look is preserved while the
/// motion unifies.
///
/// Calls arrive from ObjC (decoupled via NSClassFromString — the package
/// never links app symbols). With the flag off nothing here runs and the
/// tick path is untouched.
@MainActor
@objc final class NativeMorphDriver: NSObject {
    private static var overlay: UIImageView?
    /// The animated cover riding the flying art, so the static -> animated
    /// crossfade is visible DURING the flight (the in-view cover is hidden under
    /// the overlay until the landing, so fading it there happens out of sight).
    private static var overlayVideo: FlightVideoView?
    /// When the current overlay went up. A flight overlay is young; a
    /// dismiss-cancel the seam never closed leaves its overlay behind
    /// with no owner — retireStaleOverlay collects those at open rest.
    private static var overlayBornAt: CFTimeInterval = 0
    private static var endFrame: CGRect = .zero
    private static var endRadius: CGFloat = 0
    /// Separate shadow surface (owner 2026-10-20): the album-art shadow is
    /// NOT parented to the flying artwork. It sits at the art slot and moves
    /// with the sheet, fading in as the sheet opens (fading out on dismiss),
    /// so it never pops in when the flight lands.
    private static var shadowView: UIView?
    private static var shadowEndFrame: CGRect = .zero
    private static var shadowEndAlpha: CGFloat = 0
    private static var shadowEndRadius: CGFloat = 0
    private static var shadowStartPath: CGPath?
    private static var glassView: UIView?
    /// Which way the current flight goes. Tap-CLOSES need the boomerang
    /// tail in `finish(completed:)`; tap-OPENS must not dip. Defaults to
    /// open (no tail) so a finish without a begin can never dip.
    private static var glassWasOpening = true
    /// The glass whose close-bounce spring may still be running after the
    /// framework animator finishes. `resetNow` drops it so a re-tap mid-bounce
    /// starts from the model (capsule) frame.
    private static weak var bounceView: UIView?
    /// When the close-bounce spring settles; `finish` holds `end()` until then.
    private static var bounceEndsAt: CFTimeInterval = 0
    /// Release velocity, normalized to the travel (0 for taps), from the seam.
    private static var flightVelocity: CGFloat = 0
    private static var glassEndFrame: CGRect = .zero
    private static var glassEndRadius: CGFloat = 0
    private static var finishToken = 0
    /// The framework animator's duration, handed over by the ObjC seam so the
    /// close keyframe runs on the same clock as the sheet.
    ///
    /// 0.45s is measured, not chosen: the owner's reference recording
    /// (2026-10-28 22:23, Donda tap-open) shows the popover's leading edge
    /// moving across frames 187..214 at 60fps = 0.450s exactly. This literal
    /// is only the fallback for a direct call; the real value always arrives
    /// from the framework via `setFlightDuration:` (the ObjC seam calls
    /// `[hook setFlightDuration:animator.duration]`), carrying the same 0.45s
    /// the sheet itself is built with in LNPopupController.mm.
    private static var flightDuration: CFTimeInterval = 0.45

    /// True while a native-owned ART flight is in the air. The tick path
    /// stands down its overlay create/apply/contain writes only then.
    private static var artOwned = false
    /// True while the native driver owns the GLASS for this flight (taps
    /// only). The tick path stands down its glass end/begin/throw/frame
    /// writes — and nothing else — only then.
    private static var glassOwned = false

    /// The two questions the tick path asks. Both are gated on the flag so a
    /// stale latch can never outlive the experiment.
    static var artActiveThisFlight: Bool { isEnabled() && artOwned }
    static var glassActiveThisFlight: Bool { isEnabled() && glassOwned }
    /// Any surface native-owned — used by the announce path to decide
    /// whether the flight is native at all.
    static var activeThisFlight: Bool { artActiveThisFlight || glassActiveThisFlight }

    /// The framework's announce told us this flight is native BEFORE the
    /// animator exists.
    ///
    /// That decision also has to survive the case where the announce never
    /// fires at all (the framework's own comments note a manual drag need not
    /// announce, and it is not guaranteed for every path): there the tick path
    /// has been fully live for the whole drag and is still carrying an overlay
    /// when the seam join hands the art to the animator. `beginArtOverlay`
    /// therefore retires the tick overlay itself rather than relying on having
    /// been told early.

    /// Callable from the tick path and ObjC (always main-thread here).
    /// The owner removed the toggle: this is the permanent morph path now.
    @objc static func isEnabled() -> Bool { !amrFrameworkTransition }

    // MARK: - Zoom-to-fill (EXPERIMENT)

    /// Alternative OPEN/CLOSE choreography, kept behind a switch so both
    /// behaviours ship in one binary: instead of the sheet rising from the
    /// dock, the whole popup content SCALES UP out of the music bar's
    /// capsule and grows to fill the screen — the album-grid zoom, applied to
    /// Now Playing. Closing runs it backwards into the capsule.
    ///
    /// Rides a CA animation on the content view's LAYER, never its frame or
    /// center. That distinction is the whole design: the framework's own
    /// animator is already moving that view's frame, so writing geometry here
    /// would be overwritten (or would overwrite the sheet) every tick. A
    /// layer animation is presentation-only, so the sheet's motion and the
    /// zoom COMPOSE — the sheet still travels however it travels, while the
    /// content is scaled about the bar.
    ///
    /// Off unless switched on. One binary serves both behaviours:
    ///
    ///     DEVICECTL_CHILD_AMR_ZOOM_OPEN=1 \
    ///     xcrun devicectl device process launch --device <id> music.replica
    ///
    /// (Env channel for the same reason as `AMR_BLEED_REFERENCE_FILL`:
    /// devicectl mis-parses a leading-dash launch argument as its own option.)
    /// `UserDefaults` key `zoomOpen` also works, for a Runtime settings toggle.
    ///
    /// OFF by default, deliberately — and that is a reversal of what this
    /// comment said an hour ago, because the reason is different from the
    /// reason it originally had.
    ///
    /// This scales the content view's layer ON TOP OF the framework's own
    /// sheet flight, and both run at once. Enabled, the open renders TWICE
    /// over: the sheet still rises from the dock while the content also
    /// blooms out of the capsule. That is not what the reference recording
    /// shows, and not what "like Apple's" means — Apple has ONE motion, and
    /// here that motion is the sheet itself, now carrying the measured spring
    /// (dampingRatio 0.78 over 0.45s) in LNPopupController.mm.
    ///
    /// Kept rather than deleted because it is a real alternative
    /// choreography, and deleting it once already cost the owner work. Turn
    /// it on to A/B it: AMR_ZOOM_OPEN=1, or
    /// `defaults write <bundle> zoomOpen -bool YES`.
    nonisolated(unsafe) static let zoomOpenEnabled: Bool = {
        guard LaunchHooks.enabled else { return false }
        #if DEBUG
        if let v = ProcessInfo.processInfo.environment["AMR_ZOOM_OPEN"] {
            return v != "0" && v.lowercased() != "no" && v.lowercased() != "false"
        }
        #endif
        if UserDefaults.standard.object(forKey: "zoomOpen") != nil {
            return UserDefaults.standard.bool(forKey: "zoomOpen")
        }
        return false
    }()

    /// The view the zoom is applied to, latched at `begin` so a mid-flight
    /// content-view swap can't retarget a running animation.
    private static var zoomView: UIView?

    // MARK: zoom spring constants (measured, not guessed)

    /// Derived from the owner's reference recording (2026-10-28 22:23, Donda
    /// tap-open) by `scripts/motion-extract/segment.py`. That tool tracks the
    /// popover's leading edge by COVERAGE (rows above it still show the old
    /// screen, rows below already show the new content) rather than by
    /// gradient, because gradient tracking kept jumping to the album art.
    ///
    /// Measured track: the edge travels 371 -> 0 px of 422 in ~0.53s, with a
    /// fast rise (0.13s to ~93% of the distance) then a long slow settle.
    /// Fitted against candidate curves, a damped spring beats every plain
    /// easing (rmse 0.098 vs 0.120 easeOutCubic, 0.099 linear), so the motion
    /// is spring-driven and a CAMediaTimingFunction easeOut is the wrong
    /// model for it.
    ///
    /// Best fit: zeta 0.78 (slightly under-damped) at omega 14 rad/s.
    /// CASpringAnimation takes mass/stiffness/damping, so these are DERIVED
    /// from the fitted pair rather than tuned by hand:
    ///   stiffness = m * omega^2          = 1 * 196   = 196
    ///   damping   = 2 * zeta * omega * m = 2*0.78*14 = 21.84
    /// settlingDuration = 4/(zeta*omega) ~= 0.37s, consistent with the
    /// recording's 0.45s visible motion window.
    ///
    /// The SHEET carries the same spring: LNPopupController builds the flight
    /// with UISpringTimingParameters at dampingRatio 0.78 over 0.45s
    /// (LNPopupController.mm), so zoom and sheet share one curve instead of
    /// the zoom being an independently-tuned layer effect that fights it.
    ///
    /// This is the Apple-shaped answer: a damping ratio plus a natural
    /// frequency, which is exactly what UISpringTimingParameters carries —
    /// rather than a hand-tuned bezier.
    private static let zoomMass: CGFloat = 1
    private static let zoomDampingRatio: CGFloat = 0.78
    private static let zoomOmega: CGFloat = 14
    private static var zoomStiffness: CGFloat {
        zoomMass * zoomOmega * zoomOmega
    }
    private static var zoomDamping: CGFloat {
        2 * zoomDampingRatio * zoomOmega * zoomMass
    }

    private static func zoomSourceRect(opening: Bool, in host: UIView) -> CGRect? {
        // The bar's capsule is the source on the way up and the destination
        // on the way down; both flights key off the same resting capsule.
        let capsule = SharedGlassController.shared.capsuleFrameForNative
        let rect = host.convert(capsule, from: nil)
        guard rect.width > 10, rect.height > 10,
              !rect.origin.x.isNaN, !rect.origin.y.isNaN else { return nil }
        return rect
    }

    /// Called from `begin`, before the animator exists. Only latches the view.
    private static func beginZoom(opening: Bool) {
        guard zoomOpenEnabled else { return }
        zoomView = PopupTransitionProgress.shared.liveContentView
        _ = opening
    }

    /// Called inside the animator's animation block, so the animation starts
    /// on the framework's clock with the sheet's own motion.
    private static func animateZoom(opening: Bool) {
        guard zoomOpenEnabled, let view = zoomView,
              let host = view.superview else { return }
        guard view.bounds.width > 1, view.bounds.height > 1 else { return }
        guard let src = zoomSourceRect(opening: opening, in: host) else { return }

        // Scale about the view's own center (anchorPoint 0.5 — untouched, so
        // no compensation is needed), then translate that center onto the
        // capsule's center. End state is identity: the content simply IS the
        // screen once the zoom completes.
        let sx = src.width / view.bounds.width
        let sy = src.height / view.bounds.height
        // Zooming UP starts small-but-visible rather than an invisible speck:
        // uniform aspect is what reads as a zoom, not a stretch, so take the
        // LARGER axis and let the other crop (like the album transition).
        let scale = max(sx, sy)
        let target = opening
            ? CATransform3DIdentity                       // grow TO the screen
            : CATransform3DScale(CATransform3DIdentity, scale, scale, 1)
        let start = opening
            ? CATransform3DTranslate(
                CATransform3DScale(CATransform3DIdentity, scale, scale, 1),
                src.midX - view.center.x, src.midY - view.center.y, 0)
            : CATransform3DIdentity
        // A dismissal ends ON the capsule, so its end state carries the
        // translation too; an open ends at identity.
        let end: CATransform3D = opening
            ? target
            : CATransform3DTranslate(target,
                                     src.midX - view.center.x,
                                     src.midY - view.center.y, 0)

        // A spring, not a bezier: the recording's edge moves fast then
        // settles slowly, which no single CAMediaTimingFunction reproduces
        // (easeOutCubic left a 0.120 rmse against the measured track).
        //
        // Still presentation-only: the model transform is never written, so
        // dropping the animation (endZoom) restores the resting content
        // instantly with no pose to unwind.
        let spring = CASpringAnimation(keyPath: "transform")
        spring.fromValue = start
        spring.toValue = end
        spring.mass = zoomMass
        spring.stiffness = zoomStiffness
        spring.damping = zoomDamping
        // Released from rest: a tap has no throw behind it. (A swipe release
        // would pass the finger's velocity here — same spring, per the
        // spec's invariant that tap and swipe are one animation.)
        spring.initialVelocity = 0
        // A spring owns its own duration; settlingDuration is derived from
        // the constants above rather than imposed.
        spring.duration = spring.settlingDuration
        spring.isRemovedOnCompletion = true
        spring.fillMode = .backwards
        view.layer.add(spring, forKey: "amr.zoom.flight")
        if PopupTransitionProgress.shared.debugLogging {
            PopupTransitionProgress.flog(
                "NM zoom \(opening ? "open" : "dismiss") scale=\(String(format: "%.3f", scale)) settle=\(String(format: "%.3f", spring.settlingDuration)) src=\(src)")
        }
    }

    /// Drop a running zoom before the next flight declares its own state, so
    /// a stale layer animation can never composite with a new one.
    private static func endZoom() {
        zoomView?.layer.removeAnimation(forKey: "amr.zoom.flight")
        zoomView = nil
    }

    /// Framework cancel edge: called at release when a drag that began Open
    /// is opening again. Runs before the open animator, so the art handoff
    /// frame and the hidden bar are live by the time the driver begins.
    @objc static func prepareCancelOpen() {
        PopupTransitionProgress.shared.prepareCancelOpen()
    }

    /// ObjC seam hands over the animator's duration before `begin` so the
    /// close keyframe and the sheet finish together.
    @objc static func setFlightVelocity(_ velocity: CGFloat) {
        flightVelocity = velocity.isFinite ? velocity : 0
    }

    @objc static func setFlightDuration(_ duration: TimeInterval) {
        flightDuration = duration > 0 ? duration : 0.45
    }

    /// Record the framework's per-flight ownership decision, taken at announce
    /// time from the same inputs the seam join uses (direction + triggered-by-
    /// gesture). Debug-only: the tick path already receives these flags in the
    /// notification payload, and the live flags below are the source of truth
    /// once the animator exists. Kept as a trace point for the spike.
    static func noteAnnounce(opening: Bool, nativeArt: Bool, nativeGlass: Bool) {
        guard isEnabled(), PopupTransitionProgress.shared.debugLogging else { return }
        PopupTransitionProgress.flog("NM announce \(opening ? "open" : "dismiss") art=\(nativeArt) glass=\(nativeGlass)")
    }

    /// Place overlays at their START values. Called from the .mm seam just
    /// before the animator runs. No animation here — just the start state.
    @objc static func begin(opening: Bool, interactive: Bool) {
        PopupTransitionProgress.shared.setCoverAnimated(opening)
        resetNow()
        glassWasOpening = opening
        // Every close (tap or swipe) is native: one spring, one value, the
        // swipe only adds its velocity. Gesture cancels back to open stay tick.
        let takesGlass = !interactive || !opening
        if takesGlass {
            beginGlass(opening: opening)
        }
        glassOwned = takesGlass && glassView != nil
        // Both directions ride the animator. The close overlay adds a CA
        // keyframe on position (down first, sideways second) while the
        // animator still owns size/radius and the sheet clock.
        //
        // A cancelled dismissal is different: the artwork must stay ATTACHED
        // to the Now Playing view, exactly like fullscreen, and ride the
        // sheet's spring back up. Starting a detached overlay here is what
        // made it separate from the view and lag behind the buttons.
        if opening && PopupTransitionProgress.shared.cancelOpenFlight {
            ArtMorphController.shared.endMorph()
            artOwned = false
        } else {
            artOwned = beginArtOverlay(opening: opening)
        }
        PopupTransitionProgress.flog("CROSSFADE-DBG native begin opening=\(opening) interactive=\(interactive) artOwned=\(artOwned) overlay=\(overlay != nil) video=\(overlayVideo != nil) cancelOpen=\(PopupTransitionProgress.shared.cancelOpenFlight)")
        beginZoom(opening: opening)
    }

    /// The ART overlay. Returns whether it went up. Position comes from the
    /// live handoff providers (tick overlay, then the live art slot, then the
    /// bar thumb), so a release mid-drag picks the artwork up exactly where
    /// the eye last saw it.
    private static func beginArtOverlay(opening: Bool) -> Bool {
        let progress = PopupTransitionProgress.shared
        let dockArt = progress.cachedBarArtForNative ?? progress.barArtProvider?()
        guard let dockArt else { return false }
        guard let image = progress.fullArtForNative ?? dockArt.image else { return false }
        let npArtRatio: CGFloat = 0.04
        let dockArtRatio: CGFloat = 0.125

        // Handoff from a gesture: the art must start EXACTLY where it is on
        // screen when the finger lifts. Two sources, in order:
        //   1. the tick overlay's own frame, when the tick was carrying it
        //      (open drags race the release; capture happens in
        //      `handArtToNativeDriver`);
        //   2. the in-view slot's live frame, derived from the sheet's
        //      presentation offset — a frozen dismiss drag has no overlay.
        // The old code started a dismissal at the fullscreen slot (visible
        // jump upward) and a cancelled dismissal at the bar thumb (the art
        // vanished off the draggable pane). Both are the release-point
        // positions, not the current ones.
        let handoff = progress.takeNativeArtHandoff()
            ?? progress.currentTickArtFrame
            ?? progress.midFlightArtFrame
        let startFrame: CGRect
        let startIsInViewArt: Bool
        if let handoff {
            startFrame = handoff
            startIsInViewArt = true
            endFrame = opening ? progress.npArtFrame : dockArt.frame
        } else if opening {
            // Start where the art visually is (live thumb), never the stale
            // dock frame — same sanity rule as the tick path's beginMorph.
            if let live = progress.barArtProvider?(),
               live.frame.width > 10, live.frame.height > 10,
               live.frame.midY > UIScreen.main.bounds.height * 0.4,
               live.frame.maxY < UIScreen.main.bounds.height + 1 {
                startFrame = live.frame
            } else {
                startFrame = dockArt.frame
            }
            startIsInViewArt = false
            endFrame = progress.npArtFrame
        } else {
            // Dismissal: the live slot, not the open-rest slot. npArtFrame is
            // the fullscreen position and made the art jump UP at release;
            // liveArtSlotFrame reads the sheet's presentation top, so the art
            // starts at the exact y the eye last saw.
            startFrame = progress.liveArtSlotFrame
            startIsInViewArt = true
            endFrame = dockArt.frame
        }
        let startRadius = startFrame.width * (startIsInViewArt ? npArtRatio : dockArtRatio)
        endRadius = endFrame.width * (opening ? npArtRatio : dockArtRatio)
        guard !startFrame.isEmpty, !endFrame.isEmpty, startFrame != endFrame,
              let window = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene }).first?.keyWindow
        else { return false }
        let view = UIImageView(image: image)
        view.contentMode = .scaleAspectFill
        view.clipsToBounds = true
        view.layer.cornerCurve = .continuous
        // The in-view art's hairline (white 10%) lives on the SwiftUI side,
        // which is hidden mid-flight — so the line only appeared at landing.
        // The overlay carries the same inner-edge line for the whole ride.
        view.layer.borderColor = UIColor.white.withAlphaComponent(0.1).cgColor
        view.layer.borderWidth = 1.0 / 3.0
        view.isUserInteractionEnabled = false
        view.frame = startFrame
        view.layer.cornerRadius = startRadius
        // A tick overlay may already be carrying (no announce, or an announce
        // that named the glass native but not the art). Retire it before ours
        // goes up so the two overrides never draw the same artwork. Its frame
        // was already folded into `handoff` above, so plain teardown here
        // (capturing again would leave a stale frame for the next flight).
        ArtMorphController.shared.endMorph()
        window.addSubview(view)
        overlay = view
        overlayBornAt = CACurrentMediaTime()
        overlayVideo = nil
        if let track = MusicBackend.shared.player.currentTrack, let album = track.albumTitle,
           let motion = AnimatedArtworkService.shared.cachedAlbumMotionVideo(
                albumTitle: album, artist: track.albumArtistName ?? track.artistName) {
            let video = FlightVideoView(url: motion)
            video.frame = view.bounds
            video.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            video.alpha = opening ? 0 : 1
            view.addSubview(video)
            overlayVideo = video
            PopupTransitionProgress.flog("CROSSFADE-DBG video added url=\(motion.lastPathComponent) bounds=\(view.bounds)")
        } else {
            PopupTransitionProgress.flog("CROSSFADE-DBG no saved cover for track=\(MusicBackend.shared.player.currentTrack?.albumTitle ?? "nil")")
        }

        // The detached shadow. It rides the flight at FULL from the first
        // frame — same clock as the artwork, same end geometry as the
        // in-view shadow — so it reads as one shadow glued to the art.
        // (Fading it 0 → 1 never worked: the alpha never visibly ramped
        // and the shadow just popped in at the landing.) On CLOSE it rides
        // back down to the slot and is removed there.
        let slotNow = progress.liveArtSlotFrame
        let shadowStartFrame = opening ? startFrame : slotNow
        let shadowStartRadius = opening ? startRadius : slotNow.width * npArtRatio
        shadowEndFrame = opening ? progress.npArtFrame : progress.closedArtSlotFrame
        shadowEndAlpha = opening ? 1 : 0
        shadowEndRadius = shadowEndFrame.width * npArtRatio
        let shadow = UIView(frame: shadowStartFrame)
        shadow.backgroundColor = .clear
        shadow.isUserInteractionEnabled = false
        shadow.layer.cornerCurve = .continuous
        shadow.layer.cornerRadius = shadowStartRadius
        shadow.layer.shadowColor = UIColor.black.cgColor
        shadow.layer.shadowOpacity = 0.4
        shadow.layer.shadowRadius = 30
        shadow.layer.shadowOffset = CGSize(width: 0, height: 10)
        shadow.layer.shadowPath = UIBezierPath(
            roundedRect: CGRect(origin: .zero, size: shadowStartFrame.size),
            cornerRadius: shadowStartRadius).cgPath
        shadowStartPath = shadow.layer.shadowPath
        // Fade with the flight, not pop: open starts transparent and the
        // animator takes it to 1 (shadowEndAlpha); close starts opaque and
        // fades out. (The old parented shadow's 0→1 never visibly ramped;
        // this separate surface's view-alpha rides the framework clock.)
        shadow.alpha = opening ? 0 : 1
        // Above the flying art, not below: the overlay is opaque, so a
        // shadow parented under it stays hidden for the whole flight and
        // pops in at landing. Above, only the soft edge shows past the
        // art — it fades in with the flight and hands off to the in-view
        // shadow exactly at the boundary.
        window.insertSubview(shadow, aboveSubview: view)
        shadowView = shadow
        return true
    }

    /// Declare the END states. Called INSIDE the framework animator block —
    /// frame + cornerRadius are interpolated on the framework's own clock.
    @objc static func animate() {
        if let view = overlay, !endFrame.isEmpty {
            // Capture the start center BEFORE declaring the end state.
            let startCenter = view.center
            if !glassWasOpening {
                // Size/radius ride the animator. Position is driven by the
                // explicit keyframe below, so set its model value with actions
                // disabled — otherwise the animator's implicit straight move
                // would compete with the path.
                view.bounds = CGRect(origin: .zero, size: endFrame.size)
                view.layer.cornerRadius = endRadius
                CATransaction.begin()
                CATransaction.setDisableActions(true)
                view.layer.position = CGPoint(x: endFrame.midX, y: endFrame.midY)
                CATransaction.commit()
            } else {
                view.frame = endFrame
                view.layer.cornerRadius = endRadius
            }
            if !glassWasOpening {
                // Owner (2026-10-20): close swoops DOWN first, then sideways.
                // A plain quadratic with the control at (start.x, end.y) is
                // the standard shape; the keyframe runs on the render server
                // on the framework animator's duration, so it stays smooth
                // and does not tick/publish SwiftUI on every frame.
                let endCenter = CGPoint(x: endFrame.midX, y: endFrame.midY)
                let path = CGMutablePath()
                path.move(to: startCenter)
                path.addQuadCurve(
                    to: endCenter,
                    control: CGPoint(x: startCenter.x, y: endCenter.y)
                )
                let swoop = CAKeyframeAnimation(keyPath: "position")
                swoop.path = path
                swoop.duration = flightDuration
                swoop.timingFunction = CAMediaTimingFunction(name: .easeOut)
                swoop.isRemovedOnCompletion = true
                view.layer.add(swoop, forKey: "amr.close.swoop")
            }
        }
        if let video = overlayVideo {
            // Static -> animated on open, back on close, on the flight's own clock.
            let to: Float = glassWasOpening ? 1 : 0
            video.alpha = CGFloat(to)
            let fade = CABasicAnimation(keyPath: "opacity")
            fade.fromValue = 1 - to
            fade.toValue = to
            fade.duration = flightDuration
            fade.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
            video.layer.add(fade, forKey: "amr.coverFade")
        }
        if let shadow = shadowView {
            shadow.frame = shadowEndFrame
            shadow.alpha = shadowEndAlpha
            // Explicit fade on the framework clock: the bare alpha assignment
            // inside the animator block landed instantly (no visible ramp),
            // so the shadow popped in at the end instead of fading with the
            // flight. Same values — this only guarantees the ramp.
            let fade = CABasicAnimation(keyPath: "opacity")
            fade.fromValue = shadowEndAlpha == 1 ? 0 : 1
            fade.toValue = shadowEndAlpha
            fade.duration = flightDuration
            fade.timingFunction = CAMediaTimingFunction(name: .easeOut)
            shadow.layer.add(fade, forKey: "amr.shadowFade")
            let endPath = UIBezierPath(
                roundedRect: CGRect(origin: .zero, size: shadowEndFrame.size),
                cornerRadius: shadowEndRadius).cgPath
            if let startPath = shadowStartPath {
                // UIView cannot animate shadowPath, so add it explicitly on
                // the same clock as the artwork. Without this the open shadow
                // stayed the bar-thumb size while the artwork grew to full.
                shadow.layer.shadowPath = endPath
                let pathAnim = CABasicAnimation(keyPath: "shadowPath")
                pathAnim.fromValue = startPath
                pathAnim.toValue = endPath
                pathAnim.duration = flightDuration
                pathAnim.timingFunction = CAMediaTimingFunction(name: .easeOut)
                shadow.layer.add(pathAnim, forKey: "amr.shadowPath")
            } else {
                shadow.layer.shadowPath = endPath
            }
        }
        animateGlass()
        animateZoom(opening: glassWasOpening)
    }

    /// Retire the flight. Completed flights bridge the tick-settle gap: the
    /// art overlay sits on its exact end pixels (identical to the unhiding
    /// in-view art underneath) for a beat, so there is never a frame with
    /// neither. Overlap is invisible; a gap would flash. Cancelled flights
    /// clear immediately — the sheet is moving anyway.
    @objc static func finish(completed: Bool) {
        let ownedGlass = glassOwned
        let wasOpening = glassWasOpening
        let closingGlass = glassView
        artOwned = false
        glassOwned = false
        glassView = nil
        glassEndFrame = .zero
        endFrame = .zero
        // The zoom is a presentation-only layer animation on the content view
        // (the model transform was never touched), so dropping it here restores
        // the resting content instantly — no pose to unwind, no scaled view left
        // behind if the flight is interrupted mid-zoom.
        endZoom()
        if completed {
            // A native glass flight is retired HERE, by its owner: the tick's
            // band-boundary end is stood down while the flag is set, so
            // nothing else would ever remove the container (it would sit over
            // the bar as a detached rounded rect).
            if ownedGlass {
                let wait = bounceEndsAt - CACurrentMediaTime()
                if !wasOpening, closingGlass != nil, wait > 0 {
                    // The close-bounce spring outlives the sheet's bounce-0
                    // spring; hand off once it has settled on the capsule.
                    let token = finishToken
                    DispatchQueue.main.asyncAfter(deadline: .now() + wait) {
                        if token == finishToken { SharedGlassController.shared.end() }
                    }
                } else {
                    SharedGlassController.shared.end()
                }
            }
            finishToken &+= 1
            let token = finishToken
            let view = overlay
            overlay = nil
            // The in-view art (and its SwiftUI shadow) is already visible at
            // this point. Retire the detached shadow NOW: holding it with the
            // art overlay would composite two 0.4 shadows for 0.12s and read
            // as a dark flash right at landing.
            shadowView?.removeFromSuperview()
            shadowView = nil
            shadowEndFrame = .zero
            shadowStartPath = nil
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                if token == finishToken { view?.removeFromSuperview() }
            }
        } else {
            // Interrupted: leave the live glass view where the animator left
            // it and hand it straight back to the tick, which keeps writing
            // frames to the same view (positional continuity). Ending it here
            // would blank the pane, and the tick only re-creates it when it
            // observes a fresh band entry.
            finishToken &+= 1
            overlay?.removeFromSuperview()
            overlay = nil
            shadowView?.removeFromSuperview()
            shadowView = nil
            shadowEndFrame = .zero
            shadowStartPath = nil
        }
    }

    /// Cancel edge (called from prepareCancelOpen): the artwork stays in the
    /// Now Playing view for the whole return, so retire any native art
    /// surface from the drag NOW — the close swoop is an explicit keyframe
    /// that cannot run backwards, so without this it parks frozen at the
    /// release point while the in-view art rides back correctly (two arts).
    /// Ownership-blind by design: the drag flight is over either way, and
    /// the open begin's resetNow would clear these a moment later anyway.
    /// Glass is untouched (still tick-owned on a gesture release).
    static func retireArtOverlay() {
        overlay?.removeFromSuperview()
        overlay = nil
        overlayBornAt = 0
        endFrame = .zero
        shadowView?.removeFromSuperview()
        shadowView = nil
        shadowEndFrame = .zero
        shadowStartPath = nil
        artOwned = false
    }

    /// Open-rest garbage collection for overlays the seam never closed
    /// (top-half dismiss-cancel with no animator callbacks freezes the
    /// overlay at the release frame while the in-view art rides back
    /// correctly — two arts). Only collects when NO flight owns a surface
    /// and the overlay is older than any legit bridge (finish() holds its
    /// overlay 0.12s; a frozen one is seconds old). Called from the tick's
    /// open-rest landing.
    static func retireStaleOverlay(maxAge: CFTimeInterval = 3) {
        guard !artOwned, !glassOwned, let v = overlay else { return }
        guard CACurrentMediaTime() - overlayBornAt > maxAge else { return }
        v.removeFromSuperview()
        overlay = nil
        overlayBornAt = 0
        shadowView?.removeFromSuperview()
        shadowView = nil
        shadowEndFrame = .zero
        shadowStartPath = nil
    }

    private static func resetNow() {
        finishToken &+= 1
        // A re-tap mid-zoom: drop the layer animation before the new flight
        // latches anything, so the two zooms never composite.
        endZoom()
        // A re-tap mid-bounce: drop the spring (the view snaps to its model,
        // the capsule) and let the new flight own the view.
        closeBounceKeys.forEach { bounceView?.layer.removeAnimation(forKey: $0) }
        bounceView = nil
        bounceEndsAt = 0
        overlay?.removeFromSuperview()
        overlay = nil
        shadowView?.removeFromSuperview()
        shadowView = nil
        shadowEndFrame = .zero
        shadowStartPath = nil
        endFrame = .zero
        glassView = nil
        glassEndFrame = .zero
        artOwned = false
        glassOwned = false
    }

    // MARK: - Glass (same seam, same clock; taps only)

    /// Start = where the tick path puts the resting glass; end = the tick
    /// path's own endpoints (superview bounds at open rest, dock capsule at
    /// closed rest, same radii).
    ///
    /// The previous flight's `end()` nils the container AND the effect view,
    /// so at the start of a new flight there is usually nothing to ride: the
    /// driver builds the surface with the tick's own `begin(progress:)`
    /// (which also self-heals a container left behind by a skipped flight),
    /// then declares the animator's end state on that live view.
    private static func beginGlass(opening: Bool) {
        let glass = SharedGlassController.shared
        if !glass.isActive {
            // 0 = docked capsule at the start of an ascent, 1 = fully open at
            // the start of a descent — the same baseline the tick's early
            // announce passes as `previousP`.
            glass.begin(progress: opening ? 0 : 1)
        }
        guard let view = glass.glassViewForNative,
              let sup = view.superview else { return }
        let startFrame = view.frame
        guard startFrame.width > 10 else { return }
        if opening {
            glassEndFrame = sup.bounds
            glassEndRadius = GlassMorph.radius(shaped: 1)
        } else {
            glassEndFrame = sup.convert(glass.capsuleFrameForNative, from: nil)
            glassEndRadius = GlassMorph.radius(shaped: 0)
        }
        guard !glassEndFrame.isEmpty, glassEndFrame != startFrame else { return }
        glassView = view
    }

    /// Apple's close glass, from the HD trace (f106-135, rmse 0.25pt): two
    /// plain springs, position and size, both seeded with the release velocity.
    ///   top edge / center x: bounce 0.2 (zeta 0.80), perceptual 0.34s — the
    ///     top falls fast and dips ~10pt past the bar.
    ///   height / width: bounce 0.06 (zeta 0.94), perceptual 0.40s — the glass
    ///     shrinks slower than the top falls.
    /// The bottom edge is just top + height, so it is pushed down past the
    /// screen edge and then pulled back up to the bar (the "fist in a bag").
    /// No delay, no keyframes: the lag falls out of the two springs.
    static let closeTopDuration: TimeInterval = 0.34
    static let closeTopBounce: CGFloat = 0.2
    static let closeSizeDuration: TimeInterval = 0.40
    static let closeSizeBounce: CGFloat = 0.06
    private static let closeBounceKeys = ["x", "w", "yTop", "ySize", "h"].map { "amr.glass.close." + $0 }

    private static func closeGlass(_ view: UIView) {
        let layer = view.layer
        let from = layer.presentation()?.frame ?? view.frame
        let to = glassEndFrame
        view.layer.cornerRadius = glassEndRadius
        // Model at the capsule with actions off: the frame belongs to the
        // springs, not the framework animator's implicit move.
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        layer.position = CGPoint(x: to.midX, y: to.midY)
        layer.bounds = CGRect(origin: .zero, size: to.size)
        CATransaction.commit()
        // Additive offsets from the capsule, one spring per motion.
        func add(_ key: String, _ path: String, _ offset: CGFloat, size: Bool) -> CFTimeInterval {
            let spring = size
                ? CASpringAnimation(perceptualDuration: closeSizeDuration, bounce: closeSizeBounce)
                : CASpringAnimation(perceptualDuration: closeTopDuration, bounce: closeTopBounce)
            spring.keyPath = path
            spring.isAdditive = true
            spring.fromValue = offset
            spring.toValue = 0
            spring.initialVelocity = flightVelocity
            spring.duration = spring.settlingDuration
            layer.add(spring, forKey: "amr.glass.close." + key)
            return spring.duration
        }
        let dTop = from.minY - to.minY, dH = from.height - to.height
        let settle = [
            add("x", "position.x", from.midX - to.midX, size: false),
            add("w", "bounds.size.width", from.width - to.width, size: true),
            add("yTop", "position.y", dTop, size: false),     // top edge moves the whole box...
            add("ySize", "position.y", dH / 2, size: true),   // ...and height grows downward from it
            add("h", "bounds.size.height", dH, size: true),
        ].max() ?? 0
        bounceView = view
        bounceEndsAt = CACurrentMediaTime() + settle
    }

    private static func animateGlass() {
        guard let view = glassView, !glassEndFrame.isEmpty else { return }
        if !glassWasOpening {
            closeGlass(view)
            return
        }
        view.frame = glassEndFrame
        view.layer.cornerRadius = glassEndRadius
        // The glass HANDS OFF at fullscreen instead of being deleted.
        //
        // The animation spec (NowPlayingView.swift's Q35 note) already says the
        // glass pane is "100% through every visible transition moment, 0 exactly
        // at fullscreen". That was never implemented on this path: the glass was
        // set to the fullscreen frame and then `SharedGlassController.end()`
        // removed its container outright. Owner, seeing exactly that: "it's not
        // fucking glass, it's black glass sits above black and disappears".
        //
        // A full-bleed UIGlassEffect samples the opaque Now Playing background
        // and reads as a flat dark sheet, so the last frames of the open were a
        // black rectangle growing to fill the screen, followed by a pop when the
        // container vanished. Fading to 0 over the second half of the flight
        // makes the handoff continuous and matches the spec's endpoint.
        if glassWasOpening {
            let fade = CABasicAnimation(keyPath: "opacity")
            fade.fromValue = 1
            fade.toValue = 0
            // Begin after the growth is legible, so the surface reads as glass
            // while it is expanding rather than fading the whole way.
            fade.beginTime = CACurrentMediaTime() + flightDuration * 0.45
            fade.duration = flightDuration * 0.55
            fade.fillMode = .forwards
            fade.isRemovedOnCompletion = false
            view.layer.add(fade, forKey: "amr.glassHandoff")
        }
    }
}

/// A ready-to-play player for the current track's animated cover. Starting a
/// player at the tap takes ~0.3s to produce a first frame, which is most of the
/// 0.5s flight, so the player is built and prerolled ahead of time.
@MainActor
final class FlightVideoPrewarm {
    static let shared = FlightVideoPrewarm()
    private var url: URL?
    private var player: AVPlayer?

    /// Build (or keep) the player for `url`; nil clears it.
    func prepare(_ url: URL?) {
        guard let url else { self.url = nil; player = nil; return }
        if url == self.url, player != nil { return }
        let item = AVPlayerItem(url: url)
        let p = AVPlayer(playerItem: item)
        p.isMuted = true
        p.automaticallyWaitsToMinimizeStalling = false
        self.url = url
        player = p
        Task { @MainActor in
            for _ in 0..<60 {
                if item.status == .readyToPlay { _ = await p.preroll(atRate: 1.0); return }
                if item.status == .failed { return }
                try? await Task.sleep(nanoseconds: 100_000_000)
            }
        }
    }

    func player(for url: URL) -> AVPlayer {
        prepare(url)
        return player!
    }
}

/// Muted video drawn by a plain player layer, parented to the flying art overlay.
final class FlightVideoView: UIView {
    override class var layerClass: AnyClass { AVPlayerLayer.self }
    private let player: AVPlayer

    @MainActor
    init(url: URL, startAt: CMTime? = nil) {
        player = FlightVideoPrewarm.shared.player(for: url)
        super.init(frame: .zero)
        (layer as! AVPlayerLayer).player = player
        (layer as! AVPlayerLayer).videoGravity = .resizeAspectFill
        isUserInteractionEnabled = false
        player.seek(to: startAt ?? .zero, toleranceBefore: .zero, toleranceAfter: .zero)
        player.play()
    }

    required init?(coder: NSCoder) { fatalError() }
    deinit { player.pause() }
}

/// Looked up by name from the LNPopup package (`_AMRFlightCoverHook.h`).
@objc(AMRFlightCover)
final class AMRFlightCover: NSObject {
    // Explicit name: Swift would export `startFramePumpOn:`, which the package's hook never finds.
    @objc(startFramePumpOnLayer:) static func startFramePump(on layer: CALayer) -> FlightFramePump? {
        nonisolated(unsafe) let target = layer
        return MainActor.assumeIsolated { () -> FlightFramePump? in
            guard let url = flightVideoURL(),
                  let source = FrameVideoSource.nowPlaying, source.url == url else { return nil }
            return FlightFramePump(layer: target, source: source)
        }
    }

    @objc static func stopFramePump(_ pump: FlightFramePump?) {
        MainActor.assumeIsolated { pump?.stop() }
    }

    @objc static func coverFrameImage() -> UIImage? {
        MainActor.assumeIsolated {
            guard let url = flightVideoURL(),
                  let frame = FrameVideoSource.latestFrames[url] else { return nil }
            return UIImage(cgImage: frame)
        }
    }

    /// The cover video Now Playing is showing: the tall one in full-bleed,
    /// else the square one. The flight draws its frames.
    @MainActor private static func flightVideoURL() -> URL? {
        guard let track = MusicBackend.shared.player.currentTrack, let album = track.albumTitle else { return nil }
        return AnimatedArtworkService.shared.cachedAlbumMotionVideo(
            albumTitle: album, artist: track.albumArtistName ?? track.artistName,
            type: FrameVideoSource.fullBleedActive ? "tall" : "square")
    }

    @objc static func isFullBleedNow() -> Bool {
        MainActor.assumeIsolated { FrameVideoSource.fullBleedActive }
    }

    /// The current cover frame's average colour, darkened: what Apple's tall-cover open shows
    /// beside the narrow art (its blurred backdrop), where ours showed the box's black.
    @objc static func flightBoxColor() -> UIColor? {
        MainActor.assumeIsolated {
            guard let url = flightVideoURL(), let frame = FrameVideoSource.latestFrames[url] else { return nil }
            var px = [UInt8](repeating: 0, count: 4)
            guard let ctx = CGContext(data: &px, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
                                      space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
            ctx.interpolationQuality = .medium
            ctx.draw(frame, in: CGRect(x: 0, y: 0, width: 1, height: 1))
            let dim: CGFloat = 0.35   // eyeballed against Apple's Pink Tape open, frames 88-95
            return UIColor(red: CGFloat(px[0]) / 255 * dim, green: CGFloat(px[1]) / 255 * dim,
                           blue: CGFloat(px[2]) / 255 * dim, alpha: 1)
        }
    }

    @objc static func isPlayingNow() -> Bool {
        MainActor.assumeIsolated { MusicBackend.shared.player.isPlaying }
    }

    @objc static func playZoom() -> CGFloat {
        MainActor.assumeIsolated {
            // Portrait only; nil side = queue mode (small header art, no zoom).
            guard UIScreen.main.bounds.height > UIScreen.main.bounds.width,
                  PopupTransitionProgress.shared.npArtSide != nil,
                  MusicBackend.shared.player.isPlaying else { return 1 }
            return 342.0 / 249.33
        }
    }
}

/// Draws Now Playing's live animated cover into a layer's contents, one frame per display tick.
/// It reads the player that is already running, so there is no seek to wait for (a second player
/// sat frozen for the open flight) and the frame on the flight is the frame in the view it lands on.
/// Swapping contents a frame late is invisible; the layer's size is animated by the framework, and
/// its contents are scaled by the render server, so it cannot snap at the end of a flight.
@MainActor
final class FlightFramePump: NSObject {
    private var link: CADisplayLink?
    private weak var layer: CALayer?
    private let source: FrameVideoSource

    init(layer: CALayer, source: FrameVideoSource) {
        self.layer = layer
        self.source = source
        super.init()
        let link = CADisplayLink(target: self, selector: #selector(tick))
        link.add(to: .main, forMode: .common)
        self.link = link
    }

    @objc private func tick() {
        guard let layer else { stop(); return }
        guard let frame = source.frame() else { return }
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        layer.contents = frame
        CATransaction.commit()
    }

    func stop() {
        link?.invalidate()
        link = nil
    }
}
