import UIKit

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
        guard !start.isEmpty, !end.isEmpty, start != end,
              saneRect(start), saneRect(end) else {
            if PopupTransitionProgress.shared.debugLogging { PopupTransitionProgress.flog("MORPH rejected frames \(start) -> \(end)") }
            return
        }
        self.opening = opening
        startProgressValue = startProgress
        startFrame = start
        endFrame = end
        // Owner (2026-10-20): OPEN art flies STRAIGHT between its slots (the
        // animator's direct travel). CLOSE art takes the reference app's swoop: down
        // first, sideways second — a plain quadratic whose control sits at
        // (start.x, end.y), not a hand-tuned spline.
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
        let t: CGFloat
        do {
            var tt = min(max(raw, 0), 1)
            if !opening {
                // ROUND 42 (owner 129: art gone for the last frames). Linear t
                // parks the overlay in the dock thumb while the sheet is still
                // ~40pt up. Hold travel back through the tail so the art is
                // still visibly arriving and only reaches the thumb on the
                // landing tick.
                // ROUND 44 (owner: art flash at landing). Converge EXACTLY on
                // the last tick so overlay == endFrame the same frame it
                // retires and the thumb returns — no mismatch frame.
                if !opening, p <= GlassMorph.dismissSettleEnd { tt = 1 }
                tt = min(tt, 1 - 0.12 * GlassMorph.settleX(p))
            }
            t = tt
        }
        // Owner (2026-10-20): open travels straight; close swoops DOWN first
        // then slides sideways into the dock. A single quadratic with the
        // control at (start.x, end.y) is the plain geometric version of that
        // path — no arbitrary control-point tuning.
        let center: CGPoint
        if opening {
            center = CGPoint(x: lerp(startFrame.midX, endFrame.midX, t),
                             y: lerp(startFrame.midY, endFrame.midY, t))
        } else {
            let control = CGPoint(x: startFrame.midX, y: endFrame.midY)
            let inv = 1 - t
            center = CGPoint(
                x: inv * inv * startFrame.midX + 2 * inv * t * control.x + t * t * endFrame.midX,
                y: inv * inv * startFrame.midY + 2 * inv * t * control.y + t * t * endFrame.midY
            )
        }
        let width = lerp(startFrame.width, endFrame.width, t)
        let height = lerp(startFrame.height, endFrame.height, t)
        view.frame = CGRect(x: center.x - width / 2,
                            y: center.y - height / 2,
                            width: width,
                            height: height)
        view.layer.cornerRadius = lerp(startRadius, endRadius, t)
    }

    /// Clamp the carried artwork inside `box` (window coordinates), inset so
    /// the art keeps blur behind it. The art rides its own path and can drift
    /// above the box's top mid-flight, because the box's top tracks
    /// the sheet on the framework's easing while the art travels on its own
    /// curve. The box must not grow to meet it (see SharedGlassController
    /// .apply), so the art is pulled back inside instead.
    func contain(inside box: CGRect, inset: CGFloat) {
        guard let v = overlay, !box.isEmpty, v.frame.width > 0, v.frame.height > 0,
              v.frame.origin.x.isFinite, v.frame.origin.y.isFinite else { return }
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
        // A live frame read can glitch non-finite for a tick or two near
        // landing (device-proven `inf` overlay). Never plant it: keep the
        // last good frame instead of vanishing the art.
        guard c.x.isFinite, c.y.isFinite else { return }
        // OWNER: scale the art down to FIT the box when it is forced inside.
        // Centre-clamping alone leaves a too-big art overflowing the box,
        // where it reads as vanished for a stretch. Uniform fit is
        // continuous (unlike the old edge clamp — no on/off pop), and the
        // radius scales with it (apply() re-seeds it fresh every frame, so
        // there is no compounding across ticks).
        let fit = min(1, allowed.width / v.frame.width, allowed.height / v.frame.height)
        if fit < 1 {
            let w = v.frame.width * fit, h = v.frame.height * fit
            v.frame = CGRect(x: c.x - w / 2, y: c.y - h / 2, width: w, height: h)
            v.layer.cornerRadius *= fit
        } else if c != v.center {
            v.center = c
        }
    }

    func endMorph() {
        overlay?.removeFromSuperview()
        overlay = nil
        overlayWindow = nil
        PopupTransitionProgress.shared.morphImage = nil
    }}
