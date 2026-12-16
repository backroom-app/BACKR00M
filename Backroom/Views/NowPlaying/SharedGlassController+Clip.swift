import UIKit
import QuartzCore
import LNPopupController

extension SharedGlassController {
    func backdropBlurView() -> UIView? {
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
    func applyShapeClip(localRect local: CGRect, radius: CGFloat,
                                squareBottom: Bool = false) {
        // ROUND 36 — THE CROP MASKS THE BLUR'S HOST, NOT THE STRIP.
        //
        // It used to mask `liveContentView` itself, which was right while the
        // glass was a window-level sibling of the strip and outside the mask.
        // The glass now lives INSIDE the strip (see `begin()`), where a mask on
        // the strip would clip it too — and the strip's crop is SQUARE on the
        // way up, so the glass's morphing rounded corners would be squared off
        // for the whole open, the exact "sharp corners" the owner reported in
        // earlier rounds. Masking the blur's own host instead crops the blur and
        // the NP UI (which live inside it) and leaves the glass's own corner
        // radius alone — which is also what lets the blur have square bottom
        // corners and the glass keep round ones, as the owner specified.
        guard let anchor = backdropAnchor() else { return }
        let mask: CAShapeLayer
        if let existing = contentMask, existing.superlayer === anchor.layer {
            mask = existing
        } else {
            let m = CAShapeLayer()
            anchor.layer.mask = m
            contentMask = m
            mask = m
        }
        mask.frame = anchor.bounds
        let maxR = max(min(local.width, local.height) / 2, 0.5)
        let r = min(radius, maxR)
        // ROUND 37: `squareBottom` keeps only the TOP corners rounded, so a blur
        // that reaches the bottom of the app has exactly the square bottom edge
        // the owner described — and it is a property of the PATH, not of anything
        // the screen happens to clip, so it holds however far the box travels.
        if squareBottom {
            mask.path = UIBezierPath(roundedRect: local,
                                     byRoundingCorners: [.topLeft, .topRight],
                                     cornerRadii: CGSize(width: r, height: r)).cgPath
        } else {
            mask.path = UIBezierPath(roundedRect: local,
                                     cornerRadius: r).cgPath
        }
    }

    /// A WINDOW rect expressed in `view`'s own coordinates, using the view's
    /// PRESENTATION position. `view.convert(_:from:)` resolves through the
    /// MODEL frame — and during a flight that is the animation's DESTINATION:
    /// the framework snaps the model and sweeps the presentation layer. A rect
    /// measured from the on-screen strip was therefore placed wherever the
    /// model frame had already jumped to, which is what put the crop somewhere
    /// other than the glass.
    func localRect(_ rect: CGRect, in view: UIView) -> CGRect {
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
        // The crop lives on the blur's host (round 36), but the strip's own
        // layer is cleared too: a mask left there by an older build's flight, or
        // by the framework, would clip the whole surface away.
        backdropAnchor()?.layer.mask = nil
        PopupTransitionProgress.shared.liveContentView?.layer.mask = nil
        contentMask = nil
    }

    /// The ancestor of the blur that is a DIRECT child of the popup content
    /// view — the backdrop host. Inserting the pane INSIDE that host (as a
    /// sibling of the MTKView) put it under the host's own compositing and it
    /// never appeared at all (device: "0 glass" while flying, even with an
    /// 8pt rim that should have shown). Inserting BESIDE the host puts the
    /// pane behind the whole backdrop but above the content view's background.
    func backdropAnchor() -> UIView? {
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

    /// DEBUG (amrGlassOnlyDebug): hide everything inside the popup content view
    /// except the glass, so a flight shows the glass alone. Re-asserted every
    /// tick because the framework re-lays-out its subviews on state changes.
    func applyGlassOnly(_ strip: UIView) {
        guard amrGlassOnlyDebug else { return }
        for sub in strip.subviews where sub !== container {
            if !sub.isHidden {
                sub.isHidden = true
                glassOnlyHidden.append(sub)
            }
        }
    }

    /// The live top edge of the sheet (strip presentation minY), falling back
    /// to the model frame and then the dock.
    func currentSheetTop() -> CGFloat {
        guard let cv = PopupTransitionProgress.shared.liveContentView else {
            return capsuleFrame.maxY
        }
        return cv.layer.presentation()?.frame.minY ?? cv.frame.minY
    }
}
