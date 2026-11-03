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
    @objc static func isEnabled() -> Bool { true }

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

    private static func animateGlass() {
        guard let view = glassView, !glassEndFrame.isEmpty else { return }
        view.frame = glassEndFrame
        view.layer.cornerRadius = glassEndRadius
    }
}
