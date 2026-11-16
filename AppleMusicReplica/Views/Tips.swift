import SwiftUI
import TipKit
import UIKit

// Onboarding hints for hidden gestures (owner's picks, docs/HIDDEN-FEATURES.md).
// TipKit shows each tip once, only on the screen it belongs to; popovers point at
// one control, inline cards sit at the top of a list whose rows hide a gesture.

struct MiniBarTip: Tip {
    /// True while the guided tour runs: every tip stays hidden (Tour.swift).
    @Parameter static var tourRunning: Bool = false
    var rules: [Rule] { [#Rule(MiniBarTip.$tourRunning) { $0 == false }] }
    var title: Text { Text("Now Playing") }
    var message: Text? { Text("Tap to open, swipe to skip songs.") }
    var image: Image? { Image(systemName: "hand.tap") }
}

struct NowPlayingSwipeTip: Tip {
    var rules: [Rule] { [#Rule(MiniBarTip.$tourRunning) { $0 == false }] }
    var title: Text { Text("Swipe to skip") }
    var message: Text? { Text("Swipe the artwork or title to skip songs.") }
    var image: Image? { Image(systemName: "arrow.left.and.right") }
}

struct ArtistMenuTip: Tip {
    var rules: [Rule] { [#Rule(MiniBarTip.$tourRunning) { $0 == false }] }
    var title: Text { Text("Tap to open the album or artist") }
    var message: Text? { nil }
    var image: Image? { Image(systemName: "person.crop.circle") }
}

struct QueueSwipeTip: Tip {
    var rules: [Rule] { [#Rule(MiniBarTip.$tourRunning) { $0 == false }] }
    var title: Text { Text("Swipe to remove from queue") }
    var message: Text? { nil }
    var image: Image? { Image(systemName: "trash") }
}

struct LyricMeaningTip: Tip {
    var rules: [Rule] { [#Rule(MiniBarTip.$tourRunning) { $0 == false }] }
    var title: Text { Text("Lyric meanings") }
    var message: Text? { Text("Hold an underlined lyric to see what it means.") }
    var image: Image? { Image(systemName: "text.quote") }
}

// The four lyrics buttons (drafted copy, the owner rewrites it). Shown one at a
// time, in this order, by a TipGroup in LyricsPane.
struct LyricsReloadTip: Tip {
    var rules: [Rule] { [#Rule(MiniBarTip.$tourRunning) { $0 == false }] }
    var title: Text { Text("Try different lyrics") }
    var message: Text? { Text("Each tap shows the next version found for this song, from another source.") }
    var image: Image? { Image(systemName: "arrow.clockwise") }
}

struct LyricsStarTip: Tip {
    var rules: [Rule] { [#Rule(MiniBarTip.$tourRunning) { $0 == false }] }
    var title: Text { Text("Keep these lyrics") }
    var message: Text? { Text("Always use this version for this song. Tap again to let the app choose.") }
    var image: Image? { Image(systemName: "star") }
}

struct LyricsOffsetTip: Tip {
    var rules: [Rule] { [#Rule(MiniBarTip.$tourRunning) { $0 == false }] }
    var title: Text { Text("Lyrics out of sync?") }
    var message: Text? { Text("Move them earlier or later for this song.") }
    var image: Image? { Image(systemName: "timer") }
}

struct LyricsAttachTip: Tip {
    var rules: [Rule] { [#Rule(MiniBarTip.$tourRunning) { $0 == false }] }
    var title: Text { Text("Add your own lyrics") }
    var message: Text? { Text("From a .lrc or .ttml file, pasted text, or a search.") }
    var image: Image? { Image(systemName: "paperclip") }
}

struct LongPressTip: Tip {
    var rules: [Rule] { [#Rule(MiniBarTip.$tourRunning) { $0 == false }] }
    var title: Text { Text("More options") }
    var message: Text? { Text("Press and hold any tile to manage it.") }
    var image: Image? { Image(systemName: "hand.point.up.left") }
}

struct TrackSwipeTip: Tip {
    var rules: [Rule] { [#Rule(MiniBarTip.$tourRunning) { $0 == false }] }
    var title: Text { Text("Swipe to delete/archive a song") }
    var message: Text? { nil }
    var image: Image? { Image(systemName: "hand.draw") }
}

struct QualityTip: Tip {
    var rules: [Rule] { [#Rule(MiniBarTip.$tourRunning) { $0 == false }] }
    var title: Text { Text("Tap to see audio quality of all songs") }
    var message: Text? { nil }
    var image: Image? { Image(systemName: "waveform") }
}

struct StatsSwipeTip: Tip {
    var rules: [Rule] { [#Rule(MiniBarTip.$tourRunning) { $0 == false }] }
    var title: Text { Text("Swipe left or right to see other Stats") }
    var message: Text? { nil }
    var image: Image? { Image(systemName: "arrow.left.and.right") }
}

struct ModuleSwipeTip: Tip {
    var rules: [Rule] { [#Rule(MiniBarTip.$tourRunning) { $0 == false }] }
    var title: Text { Text("Swipe to remove a module") }
    var message: Text? { nil }
    var image: Image? { Image(systemName: "hand.draw") }
}

/// TipKit's default layout pins the icon to the top, beside the title; this keeps
/// the same pieces but centres the icon vertically against both lines (owner).
struct CenteredIconTipStyle: TipViewStyle {
    func makeBody(configuration: Configuration) -> some View {
        CenteredTipCard(configuration: configuration)
    }
}

private struct CenteredTipCard: View {
    let configuration: TipViewStyleConfiguration
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            if let image = configuration.image {
                image
                    .font(.system(size: 28))
                    .foregroundStyle(ModSettings.storedAccent())   // the user's Accent Color
                    .frame(width: 34)
            }
            VStack(alignment: .leading, spacing: 3) {
                configuration.title?
                    .font(.headline)
                configuration.message?
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Button {
                configuration.tip.invalidate(reason: .tipClosed)
                dismiss()   // close the popover itself (invalidating alone left it up)
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .padding(6)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Close tip")
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 18)   // 14 read tight above the title / below the text (owner)
        // Natural height only: without this the popover stretched the card tall.
        .fixedSize(horizontal: false, vertical: true)
        // Liquid Glass instead of the popover's flat dark fill (owner).
        .presentationBackground {
            Rectangle().fill(.clear).glassEffect(.regular, in: .rect)
        }
        // However the tip goes away (✕, tapping outside), it was seen: never again.
        .onDisappear { configuration.tip.invalidate(reason: .tipClosed) }
    }
}

enum AppTips {
    /// Call once at launch. `AMR_RESET_TIPS=1` (Debug) shows every tip again.
    static func configure() {
        let defaults = UserDefaults.standard
        var reset = defaults.bool(forKey: resetKey)
        #if DEBUG
        if ProcessInfo.processInfo.environment["AMR_RESET_TIPS"] != nil { reset = true }
        #endif
        if reset {
            try? Tips.resetDatastore()   // only allowed before configure()
            defaults.removeObject(forKey: resetKey)
        }
        try? Tips.configure([.displayFrequency(.immediate)])
    }

    private static let resetKey = "AMRResetTipsNextLaunch"

    /// Settings "Show tips again": TipKit can only be reset before it starts, so
    /// flag it and quit (same as the merged-tab-bar setting); the next launch resets.
    static func resetOnNextLaunch() {
        UserDefaults.standard.set(true, forKey: resetKey)
        UserDefaults.standard.synchronize()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { exit(0) }
    }
}

/// The mini bar is LNPopup's UIKit view, so its tips use TipKit's UIKit popover
/// anchored to the real bar (a SwiftUI popover on a guessed spot landed over the
/// bar, off-centre). Shown only while the bar has a song
/// and Now Playing is closed.
/// The music bar is LNPopup's UIKit view. Its on-screen frame is tracked here so
/// the tip can be a normal SwiftUI popover on an invisible box over the bar: same
/// glass style as every other tip, and the system handles dismissal.
@MainActor
final class MiniBarFrame: ObservableObject {
    static let shared = MiniBarFrame()
    @Published private(set) var frame: CGRect = .null
    /// The bar has collapsed into the tab bar (scrolled down). Set by ContentView's watcher.
    @Published var minimized = false {
        // Read the new frame now, not on the next poll, so the Stats dots move with the bar.
        didSet { if minimized != oldValue { DispatchQueue.main.async { self.update() } } }
    }
    weak var bar: UIView? { didSet { start() } }
    private var timer: Timer?

    private func start() {
        guard timer == nil else { return }
        // Polled: the bar moves when it docks into the tab bar on scroll.
        let timer = Timer(timeInterval: 0.25, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.update() }
        }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
        update()
    }

    private func update() {
        guard let bar, bar.window != nil, !bar.isHidden, bar.alpha > 0.01 else {
            if !frame.isNull { frame = .null }
            return
        }
        let f = bar.convert(bar.bounds, to: nil).integral
        if f != frame { frame = f }
    }
}

struct MiniBarTipAnchor: View {
    @ObservedObject private var bar = MiniBarFrame.shared
    let enabled: Bool

    var body: some View {
        GeometryReader { geo in
            let origin = geo.frame(in: .global).origin
            if enabled, !bar.frame.isNull, bar.frame.width > 40 {
                Color.clear
                    .frame(width: bar.frame.width, height: bar.frame.height)
                    .position(x: bar.frame.midX - origin.x, y: bar.frame.midY - origin.y)
                    .allowsHitTesting(false)
                    .popoverTip(MiniBarTip(), arrowEdge: .bottom)
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}
