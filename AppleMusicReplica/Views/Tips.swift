import SwiftUI
import TipKit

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

/// The mini bar is LNPopup's UIKit view: a popover can't anchor to it cleanly
/// (on device it covered the bar, off-centre). An inline card floating just
/// above the bar, arrow pointing down at it, lands in a predictable place.
struct MiniBarTipAnchor: View {
    @State private var tips = TipGroup(.ordered) {
        MiniBarOpenTip()
        MiniBarSwipeTip()
    }

    var body: some View {
        if let tip = tips.currentTip {
            TipView(tip, arrowEdge: .bottom)
                .padding(.horizontal, 16)
                .padding(.bottom, 150)
        }
    }
}
