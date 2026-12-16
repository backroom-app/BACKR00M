import UIKit
import QuartzCore

extension SharedGlassController {
    /// DEBUG: live capsule read (settles whether the overlay converges
    /// to the bar's real capsule or a corrupted in-flight reading).
    /// DEBUG: live capsule read (settles whether the overlay converges
    /// to the bar's real capsule or a corrupted in-flight reading).
    var liveCapsuleForDebug: CGRect { currentCapsuleFrame() }

    /// DEBUG-HARNESS (round 30, temporary): the numbers that decide the BOX, so
    /// its height can be read off a real flight instead of guessed. If the box
    /// really is the popup content view, then the cut line the owner sees in
    /// the reference app's animation is `sheetBottom`, and it must coincide with the
    /// backdrop blur's bottom edge (`blurBottom`) — the blur is what makes the
    /// box visible at all when it fades out past halfway down.
    func debugBoxMeasure(p: CGFloat, sheet: CGRect) -> String {
        // ROUND 38 — `dt` (ms since the previous sample) rides every line.
        // `p` alone cannot say whether the throw's tail is 30ms or 150ms of
        // wall clock, and that difference is the whole question of whether the
        // bounce can be SEEN: the trace showed a whole dismissal arriving in
        // ~10 samples, so a tail expressed only as a fraction of `p` is a
        // fraction of a handful of frames.
        let now = CACurrentMediaTime()
        let dt = lastBoxTime > 0 ? (now - lastBoxTime) * 1000 : 0
        lastBoxTime = now
        var s = String(format: "BOX dt=%.0fms p=%.3f sheetTop=%.1f sheetH=%.1f sheetBottom=%.1f barH=%.1f capsuleH=%.1f fieldH=%.1f (%.2f barH)", dt, p, sheet.minY, sheet.height, sheet.maxY, barHeight, capsuleFrame.height, barHeight * GlassMorph.dismissBoxBarHeights, GlassMorph.dismissBoxBarHeights)
        if let blur = backdropBlurView(), let win = blur.window {
            let b = blur.convert(blur.bounds, to: win)
            s += String(format: " blurTop=%.1f blurH=%.1f blurBottom=%.1f blurAlpha=%.2f", b.minY, b.height, b.maxY, blur.alpha)
        } else {
            s += " blur=none"
        }
        if let g = effectView {
            s += String(format: " glassTop=%.1f glassH=%.1f glassBottom=%.1f", g.frame.minY, g.frame.height, g.frame.maxY)
        }
        return s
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

    /// DEBUG (-AMR-capture): the live glass rect (window coords — the glass
    /// lives in a window-level container, so its frame already is one).
    var debugMaskRect: CGRect? { effectView?.frame }
}
