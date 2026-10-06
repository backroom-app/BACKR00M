import SwiftUI
import Combine

/// Own sheet, no LNPopup. Single source of truth for the mini-player sheet.
///
/// progress: 0 = docked capsule, 1 = fullscreen. Tap transitions run a
/// SwiftUI spring on this value; drags write it directly (1:1 scrub) and
/// release continues with velocity. No sampling, no display link, no ticks —
/// the value IS the clock, so glass/blur/art always agree by construction.
/// Debug scrub falls out: any gesture can write progress.
final class SheetState: ObservableObject {
    /// 0 docked … 1 open. The only progress in the system.
    @Published var progress: CGFloat = 0
    /// Whether the sheet is (or is heading) open. Drives presentation.
    @Published var isOpen = false
    /// Direction of travel (drives blur fade + chrome). Set alongside progress.
    @Published var isDismissing = false

    /// Spring used for tap open/close. Matches the old flight feel
    /// (critically damped, ~0.5s) until device eyes retune it.
    var spring: Animation {
        .spring(response: 0.45, dampingFraction: 1.0)
    }

    /// Tap open / tap close / programmatic.
    func setOpen(_ open: Bool, animated: Bool = true) {
        isOpen = open
        isDismissing = !open
        if animated {
            withAnimation(spring) { progress = open ? 1 : 0 }
        } else {
            progress = open ? 1 : 0
        }
    }

    /// Drag scrub, anchored: `start` is the progress when the finger landed,
    /// so mid-flight grabs never jump. Finger owns the clock 1:1.
    func scrub(from start: CGFloat, translation: CGFloat, travel: CGFloat) {
        guard travel > 1 else { return }
        progress = max(0, min(1, start - translation / travel))
        isDismissing = translation > 0
    }

    /// Legacy absolute scrub (drag measured from open). Prefer anchored.
    func scrub(drag: CGFloat, travel: CGFloat) {
        scrub(from: 1, translation: drag, travel: travel)
    }

    /// Drag release: fling down (or past halfway) closes, else re-opens.
    /// Velocity carry comes with the animator slice; direction first.
    func release(dragVelocity: CGFloat, travel: CGFloat) {
        let shouldClose = dragVelocity > 500 || progress < 0.5
        isOpen = !shouldClose
        isDismissing = shouldClose
        withAnimation(.spring(response: 0.42, dampingFraction: 1.0, blendDuration: 0)) {
            progress = shouldClose ? 0 : 1
        }
    }
}
