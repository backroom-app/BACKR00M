import SwiftUI
import TipKit
import UIKit

// Onboarding hints for hidden gestures (owner's picks, docs/HIDDEN-FEATURES.md).
// TipKit shows each tip once, only on the screen it belongs to; popovers point at
// one control, inline cards sit at the top of a list whose rows hide a gesture.

struct MiniBarOpenTip: Tip {
    var title: Text { Text("Open the player") }
    var message: Text? { Text("Tap the bar to open Now Playing.") }
    var image: Image? { Image(systemName: "hand.tap") }
}

struct MiniBarSwipeTip: Tip {
    var title: Text { Text("Skip from the bar") }
    var message: Text? { Text("Swipe the bar left or right to change songs.") }
    var image: Image? { Image(systemName: "arrow.left.and.right") }
}

struct NowPlayingSwipeTip: Tip {
    var title: Text { Text("Swipe to skip") }
    var message: Text? { Text("Swipe the artwork or title left or right to change songs.") }
    var image: Image? { Image(systemName: "arrow.left.and.right") }
}

struct ArtistMenuTip: Tip {
    var title: Text { Text("Go to the artist") }
    var message: Text? { Text("Tap the artist name to jump to the album or artist.") }
    var image: Image? { Image(systemName: "person.crop.circle") }
}

struct QueueSwipeTip: Tip {
    var title: Text { Text("Remove from Up Next") }
    var message: Text? { Text("Swipe a song left to remove it.") }
    var image: Image? { Image(systemName: "hand.draw") }
}

struct LyricMeaningTip: Tip {
    var title: Text { Text("Lyric meanings") }
    var message: Text? { Text("Tap an underlined line to see what it means.") }
    var image: Image? { Image(systemName: "text.quote") }
}

struct LongPressTip: Tip {
    var title: Text { Text("More options") }
    var message: Text? { Text("Press and hold any song or album for more options.") }
    var image: Image? { Image(systemName: "hand.point.up.left") }
}

struct TrackSwipeTip: Tip {
    var title: Text { Text("Remove a song") }
    var message: Text? { Text("Swipe a song left to remove or archive it.") }
    var image: Image? { Image(systemName: "hand.draw") }
}

struct QualityTip: Tip {
    var title: Text { Text("Audio quality") }
    var message: Text? { Text("Tap the quality label to see each track's file details.") }
    var image: Image? { Image(systemName: "waveform") }
}

struct StatsSwipeTip: Tip {
    var title: Text { Text("More stats") }
    var message: Text? { Text("Swipe left or right to see Artists, Albums and Songs.") }
    var image: Image? { Image(systemName: "arrow.left.and.right") }
}

struct ModuleSwipeTip: Tip {
    var title: Text { Text("Remove a module") }
    var message: Text? { Text("Swipe a module left to remove it.") }
    var image: Image? { Image(systemName: "hand.draw") }
}

enum AppTips {
    /// Call once at launch. `AMR_RESET_TIPS=1` (Debug) shows every tip again.
    static func configure() {
        #if DEBUG
        if ProcessInfo.processInfo.environment["AMR_RESET_TIPS"] != nil { try? Tips.resetDatastore() }
        #endif
        try? Tips.configure([.displayFrequency(.immediate)])
    }
}

/// The mini bar is LNPopup's UIKit view, so its tips use TipKit's UIKit popover
/// anchored to the real bar (a SwiftUI popover on a guessed spot landed over the
/// bar, off-centre). Shown one after the other, only while the bar has a song
/// and Now Playing is closed.
@MainActor
final class MiniBarTipPresenter {
    static let shared = MiniBarTipPresenter()
    weak var bar: UIView?
    var canShow: () -> Bool = { false }
    private var started = false
    private weak var shown: UIViewController?

    func start() {
        guard !started else { return }
        started = true
        Task {
            await run(MiniBarOpenTip())
            await run(MiniBarSwipeTip())
        }
    }

    private func run<T: Tip>(_ tip: T) async {
        while true {
            if case .invalidated = tip.status { shown?.dismiss(animated: true); return }
            let ok = canShow() && tip.shouldDisplay
            if ok, shown == nil, let bar, let window = bar.window, var top = window.rootViewController {
                while let next = top.presentedViewController { top = next }
                let popover = TipUIPopoverViewController(tip, sourceItem: bar)
                popover.popoverPresentationController?.permittedArrowDirections = .down
                top.present(popover, animated: true)
                shown = popover
            } else if !ok, let current = shown {
                current.dismiss(animated: true)
                shown = nil
            }
            try? await Task.sleep(nanoseconds: 700_000_000)
        }
    }
}
