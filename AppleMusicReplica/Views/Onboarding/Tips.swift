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
        TipCard(image: configuration.image, title: configuration.title, message: configuration.message) {
            configuration.tip.invalidate(reason: .tipClosed)
            dismiss()
        }
        .onDisappear { configuration.tip.invalidate(reason: .tipClosed) }
    }
}

struct TipCard: View {
    let image: Image?
    let title: Text?
    let message: Text?
    let onClose: () -> Void

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            if let image {
                image
                    .font(.system(size: 28))
                    .foregroundStyle(ModSettings.accent)
                    .frame(width: 34)
            }
            VStack(alignment: .leading, spacing: 3) {
                title?
                    .font(.headline)
                message?
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .padding(6)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Close tip")
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 18)
        .fixedSize(horizontal: false, vertical: true)
        .glassPresentationBackground()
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
        exit(0)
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
    weak var tabBar: UIView? { didSet { start() } }
    @Published private(set) var tabFrame: CGRect = .null
    @Published private(set) var lane: BottomStack.Lane?
    private var memory = BottomStack.Memory(saved: FileDefaults.shared.data(forKey: "bottomStackRests")) {
        FileDefaults.shared.set($0, forKey: "bottomStackRests")
    }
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

    private let driver = PageSlideDriver()
    private var following = false
    private var follower = BarFollow()

    private func update() {
        defer { refreshStack() }
        guard let bar, bar.window != nil, !bar.isHidden, bar.alpha > 0.01 else {
            stopFollowing()
            if !frame.isNull { frame = .null }
            return
        }
        let target = bar.convert(bar.bounds, to: nil).integral
        if target != frame { follow() }
    }

    private func follow() {
        guard !following else { return }
        following = true
        follower = BarFollow()
        driver.run(onFrame: { [weak self] _ in self?.tick() ?? true }, done: { [weak self] in self?.following = false })
        _ = tick()
    }

    private func stopFollowing() {
        driver.stop()
        following = false
    }

    private func tick() -> Bool {
        defer { refreshStack() }
        guard let bar, let window = bar.window, !bar.isHidden, bar.alpha > 0.01 else {
            if !frame.isNull { frame = .null }
            return true
        }
        let target = bar.convert(bar.bounds, to: nil).integral
        let done = follower.step(live: Self.liveFrame(of: bar, in: window) ?? target, target: target)
        if follower.shown != frame { frame = follower.shown }
        return done
    }

    private func refreshStack() {
        let window = bar?.window ?? tabBar?.window
        var tab = CGRect.null
        if let tabBar, let window, tabBar.window != nil, !tabBar.isHidden, tabBar.alpha > 0.01 {
            let shown = tabBar.convert(tabBar.bounds, to: nil).integral
            if shown.minY < window.bounds.maxY { tab = shown }
        }
        if tab != tabFrame {
            tabFrame = tab
            #if DEBUG
            if let tabBar { Self.logTabParts(tabBar) }
            #endif
        }
        memory.see(window.flatMap { BottomStack.rest(bar: frame, tabBar: tab, screen: $0.bounds) })
        let rest = window.flatMap { memory.rest(width: $0.bounds.width) }
        let next = window.flatMap { BottomStack.lane(bar: frame, tabBar: tab, screen: $0.bounds, remembered: rest) }
        if next != lane {
            lane = next
            #if DEBUG
            TouchLog.log("bottom stack bar=\(frame) tab=\(tab) gap=\(rest.map { "\($0.gap)" } ?? "nil") lane=\(next.map { "\($0.minX)...\($0.maxX) bottom \($0.maxY)" } ?? "nil")")
            #endif
        }
    }

    #if DEBUG
    private static func logTabParts(_ view: UIView, depth: Int = 0) {
        guard depth < 4 else { return }
        let frame = view.convert(view.bounds, to: nil).integral
        TouchLog.log("bottom stack tab part \(String(repeating: ".", count: depth))\(type(of: view)) \(frame) hidden=\(view.isHidden) alpha=\(view.alpha)")
        view.subviews.forEach { logTabParts($0, depth: depth + 1) }
    }
    #endif

    private static func liveFrame(of view: UIView, in window: UIWindow) -> CGRect? {
        guard let layer = view.layer.presentation(), let root = window.layer.presentation() else { return nil }
        return layer.convert(layer.bounds, to: root).integral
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
