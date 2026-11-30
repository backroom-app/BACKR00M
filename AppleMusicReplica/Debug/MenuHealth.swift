import UIKit

// MARK: - Context-menu survival across the Now Playing transition

/// Heals the wedging that made context menus DEAD after opening Now Playing:
/// the regression the owner reports as "the context menu in album view is
/// not clickable again".
///
/// WHY THIS EXISTS (and why it came BACK): a menu dismissed, or open, at the
/// moment the popup transition starts gets its dismissal HIJACKED. The
/// proven failure mode, captured live before this was automated, was:
///
///     _UIContextMenuActionsOnlyViewController
///       frame=[-390,0,56x36]   <-- parked a full screen-width to the LEFT
///       [dismissing][coordinator] forever
///
/// That VC never finishes dismissing, so it is never deallocated and keeps a
/// dead interaction alive. `dismiss(animated:)` is a NO-OP on it, and
/// toggling `isEnabled` does not move its recognizers: they are private
/// continuous `_UIFlex`/selection pans, and once wedged in `.began`/`.changed`
/// they swallow every later menu touch until the app is restarted. The
/// user-visible symptom is exactly the report — items highlight grey and
/// never fire, or the menu refuses to appear, and the FIRST tap after
/// returning from Now Playing is always the one that dies.
///
/// THE FIX is therefore not "dismiss harder": find those wedged objects and
/// EUTHANIZE them (rip the view out, `removeGestureRecognizer` rather than
/// toggle) at every point where the leak can form — transition start,
/// transition settle, popup open, and 2s/6s after close. Everything is
/// scoped by class name to menu machinery and the popup bar's own long-press;
/// scroll views and every other recognizer are never touched, because a broad
/// sweep would break scrolling and is not needed.
///
/// Restored from 9cd57a5^ (where it shipped working) after commit 9cd57a5
/// dropped it while rewriting this file. Only the HEALING is restored: the
/// original's menu-health log, screenshot capture and Settings UI stayed out,
/// so this writes nothing to disk and draws nothing.
enum MenuHealth {
    /// Every window, not just the key window: a context menu frequently
    /// lives in its own window, so a keyWindow-only scan misses both the
    /// stuck VC and its wedged recognizers entirely.
    private static func allWindows() -> [UIWindow] {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
    }

    /// Is this context-menu VC actually visible on screen?
    ///
    /// The parked-bug signature is a VC that claims to be alive (view
    /// loaded, not hidden) while sitting entirely off-screen and tiny, so
    /// geometry — not presentation flags — is what distinguishes a healthy
    /// menu from a dead one.
    private static func contextGeometry(_ vc: UIViewController) -> (frame: CGRect, onScreen: Bool) {
        guard let v = vc.viewIfLoaded, let w = v.window else { return (.zero, false) }
        let screen = w.windowScene?.screen.bounds ?? UIScreen.main.bounds
        func toScreen(_ rectInWindow: CGRect) -> CGRect {
            CGRect(origin: CGPoint(x: w.frame.origin.x + rectInWindow.origin.x,
                                   y: w.frame.origin.y + rectInWindow.origin.y),
                   size: rectInWindow.size)
        }
        // Inner menu content first: the VC root is usually full-screen even
        // when the visible menu is a tiny parked box. Largest platter, not
        // a cell — cells are small even in a healthy menu.
        if let inner = largestMenuContentFrame(in: v, window: w) {
            let f = toScreen(inner)
            let tiny = f.width < 80 && f.height < 80
            let on = !f.isNull && !f.isEmpty && !v.isHidden && v.alpha >= 0.01
                && screen.intersects(f) && !tiny
            return (f, on)
        }
        let inWindow = v.convert(v.bounds, to: w)
        let f = toScreen(inWindow)
        let tiny = f.width < 80 && f.height < 80
        let on = !f.isNull && !f.isEmpty && !v.isHidden && v.alpha >= 0.01
            && screen.intersects(f) && !tiny
        return (f, on)
    }

    /// Window-frame of the largest menu-platter-like subview (the visible
    /// menu box), nil when none found. Largest, not smallest: cells are
    /// small even in a healthy menu. Class-name based so this file needs no
    /// private UIKit imports.
    private static func largestMenuContentFrame(in root: UIView,
                                                window: UIWindow) -> CGRect? {
        var best: CGRect?
        var bestArea: CGFloat = 0
        var visited = 0
        func walk(_ view: UIView) {
            guard visited < 4000 else { return }
            visited += 1
            let n = String(describing: type(of: view))
            let isPlatter = n.contains("ContextMenu") && !n.contains("Cell")
            if isPlatter, let superview = view.superview {
                let f = superview.convert(view.bounds, to: window)
                if f.width > 20, f.height > 20, f.width * f.height > bestArea {
                    bestArea = f.width * f.height
                    best = f
                }
            }
            for sub in view.subviews { walk(sub) }
        }
        walk(root)
        return best
    }

    /// Heal everything wedged. Idempotent and cheap when healthy: it walks
    /// the presented chains and gesture lists and changes nothing unless it
    /// finds one of the specific failure shapes above.
    ///
    /// - Parameters:
    ///   - force: dismiss ANY context-menu VC, on-screen included. Used at
    ///     transition start, where no menu may legitimately survive.
    ///   - aggressiveWindowPans: allow REMOVING window-level menu pans. Off
    ///     at menu-open time, where the opening menu's own pans are
    ///     installed and ripping them would break the menu being opened.
    /// - Returns: whether anything was actually healed.
    @discardableResult
    static func healIfStuck(force: Bool = false,
                            aggressiveWindowPans: Bool = true) -> Bool {
        let windows = allWindows()
        guard !windows.isEmpty else { return false }
        var healed = false
        var zombies: [UIViewController] = []
        var healthyMenuOpen = false
        for window in windows {
            var vc = window.rootViewController
            var depth = 0
            while let current = vc, depth < 8 {
                let next = current.presentedViewController
                let name = String(describing: type(of: current))
                if name.contains("ContextMenu") {
                    if current.isBeingDismissed || current.transitionCoordinator != nil {
                        let geo = contextGeometry(current)
                        // A legit animated dismissal stays on-screen near its
                        // source rect; the wedge parks fully off-screen and
                        // tiny and never completes.
                        if current.isBeingDismissed && !geo.onScreen {
                            zombies.append(current)
                        }
                    } else if force || !contextGeometry(current).onScreen {
                        current.dismiss(animated: false)
                        healed = true
                    } else {
                        healthyMenuOpen = true
                    }
                }
                vc = next
                depth += 1
            }
        }
        for z in zombies {
            if euthanize(z) { healed = true }
        }
        // A stuck dimmed tint reads exactly like the report: menu items flat
        // gray as if disabled, no touch-selection highlight, yet taps
        // sometimes going through. UIKit dims the presenting window while a
        // sheet/menu is up; a leaked presentation leaves it dimmed forever.
        for w in windows where w.tintAdjustmentMode == .dimmed {
            // A live sheet or alert dims its window legitimately (review PR #8):
            // only a window with nothing presented is a leaked dim.
            if let presented = w.rootViewController?.presentedViewController, !presented.isBeingDismissed {
                continue
            }
            w.tintAdjustmentMode = .automatic
            healed = true
        }
        // Began/changed recognizers that never settle. The menu window is
        // NOT the key window, so every window is walked. Scoped to menu
        // machinery + the popup bar's own wedged long-press — never scrolls.
        var visited = 0
        func walk(_ view: UIView) {
            guard visited < 12000 else { return }
            visited += 1
            let vn = String(describing: type(of: view))
            for g in view.gestureRecognizers ?? [] {
                guard g.state == .began || g.state == .changed else { continue }
                // A finger still down means the user is mid-gesture (a long-press,
                // a drag through a menu, a selection), not a wedge (review PR #8).
                guard g.numberOfTouches == 0 else { continue }
                let n = String(describing: type(of: g))
                let menuMachinery = n.contains("Flex") || n.contains("ContextMenu") ||
                    n.contains("Selection") || n.contains("Preview") || n.contains("Menu")
                // Plain container pan wedged changed, on menu views only.
                let containerPan = n == "UIPanGestureRecognizer"
                    && (vn.contains("ContextMenu") || vn.contains("Menu"))
                // The bar's own long-press wedged began by the transition.
                let barPress = n.contains("LongPress") && vn.contains("PopupBar")
                guard menuMachinery || containerPan || barPress else { continue }
                if view is UIWindow, !healthyMenuOpen, aggressiveWindowPans,
                   menuMachinery || containerPan {
                    // Owner is dead (no healthy menu needs it): removal, not
                    // toggle — toggles demonstrably don't move these private
                    // continuous pans once wedged.
                    view.removeGestureRecognizer(g)
                } else {
                    g.isEnabled = false
                    g.isEnabled = true
                }
                healed = true
            }
            for sub in view.subviews { walk(sub) }
        }
        // Menu/other windows first (cheap, where zombies live), the big key
        // window tree last so the visit budget is spent where it matters.
        let ordered = windows.filter { !$0.isKeyWindow } + windows.filter { $0.isKeyWindow }
        for w in ordered { walk(w) }
        return healed
    }

    /// A context-menu VC stuck mid-dismissal whose coordinator never
    /// completes: dismiss() no-ops on it, so its view (the tiny parked box)
    /// is ripped out and its subtree gestures detached. The presenter
    /// re-dismiss is best-effort and skipped while the presenter itself is
    /// mid-transition.
    private static func euthanize(_ vc: UIViewController) -> Bool {
        var did = false
        if let v = vc.viewIfLoaded {
            detachMenuGestures(in: v)
            did = true
            // Belt and suspenders: a dead coordinator can re-insert the view
            // (frames keep changing between samples). Hidden + zero alpha +
            // detached from the hierarchy = harmless either way.
            v.isHidden = true
            v.alpha = 0
            if v.superview != nil { v.removeFromSuperview() }
        }
        if vc.presentingViewController?.transitionCoordinator == nil {
            vc.presentingViewController?.dismiss(animated: false)
        }
        return did
    }

    /// Detach (not toggle) the dead interaction's recognizers inside the
    /// zombie's subtree. Plain pans only on menu/container views — scrolls
    /// are never touched.
    private static func detachMenuGestures(in root: UIView) {
        var visited = 0
        func walk(_ view: UIView) {
            guard visited < 4000 else { return }
            visited += 1
            let vn = String(describing: type(of: view))
            for g in view.gestureRecognizers ?? [] {
                let n = String(describing: type(of: g))
                if n.contains("Flex") || n.contains("ContextMenu") ||
                    n.contains("Selection") || n.contains("Preview") || n.contains("Menu") ||
                    (n == "UIPanGestureRecognizer" &&
                     (vn.contains("ContextMenu") || vn.contains("Menu"))) {
                    view.removeGestureRecognizer(g)
                }
            }
            for sub in view.subviews { walk(sub) }
        }
        walk(root)
    }
}
