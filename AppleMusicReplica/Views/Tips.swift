import SwiftUI
import TipKit
import UIKit

// Onboarding hints for hidden gestures (owner's picks, docs/HIDDEN-FEATURES.md).
// TipKit shows each tip once, only on the screen it belongs to; popovers point at
// one control, inline cards sit at the top of a list whose rows hide a gesture.

struct MiniBarTip: Tip {
    var title: Text { Text("The music bar") }
    var message: Text? { Text("Tap it to open Now Playing. Swipe it left or right to skip songs.") }
    var image: Image? { Image(systemName: "hand.tap") }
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
                    .foregroundStyle(.tint)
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
        .padding(14)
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
