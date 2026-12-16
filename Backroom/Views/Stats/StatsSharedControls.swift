import SwiftUI

@MainActor @Observable
final class StatsPageScrolls {
    private var offsets: [Int: CGFloat] = [:]

    func set(_ offset: CGFloat, for page: Int) {
        if offsets[page] != offset { offsets[page] = offset }
    }

    func offset(of page: Int) -> CGFloat { offsets[page] ?? 0 }
}

struct StatsSharedControls<Content: View>: View {
    let swipe: PageSwipeState
    let scrolls: StatsPageScrolls
    let shown: Int
    let ranked: (Int) -> Bool
    @ViewBuilder let content: Content

    static func share(shown: Bool, neighbor: Bool?, progress: CGFloat) -> CGFloat {
        guard let neighbor, neighbor != shown else { return shown ? 1 : 0 }
        return shown ? 1 - progress : progress
    }

    static func lift(shown: CGFloat, neighbor: CGFloat?, progress: CGFloat) -> CGFloat {
        guard let neighbor else { return shown }
        return shown + (neighbor - shown) * progress
    }

    var body: some View {
        let width = max(swipe.drag.pageWidth, 1)
        let progress = min(1, abs(swipe.drag.dragX) / width)
        let neighbor = swipe.neighbor
        let share = Self.share(shown: ranked(shown), neighbor: neighbor.map(ranked), progress: progress)
        let lift = Self.lift(shown: scrolls.offset(of: shown), neighbor: neighbor.map(scrolls.offset(of:)),
                             progress: progress)
        content
            .offset(y: -lift)
            .opacity(share)
            .allowsHitTesting(share >= 1)
    }
}
