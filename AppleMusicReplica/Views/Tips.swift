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
    }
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
/// bar, off-centre). Shown only while the bar has a song
/// and Now Playing is closed.
/// Keeps a popover a popover on iPhone (it would otherwise become a sheet).
final class PopoverStaysPopover: NSObject, UIPopoverPresentationControllerDelegate {
    static let shared = PopoverStaysPopover()
    func adaptivePresentationStyle(for controller: UIPresentationController,
                                   traitCollection: UITraitCollection) -> UIModalPresentationStyle { .none }
}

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
        Task { await run(MiniBarTip()) }
    }

    private func run<T: Tip>(_ tip: T) async {
        while true {
            if case .invalidated = tip.status { shown?.dismiss(animated: true); return }
            let ok = canShow() && tip.shouldDisplay
            if ok, shown == nil, let bar, let window = bar.window, var top = window.rootViewController {
                while let next = top.presentedViewController { top = next }
                // A hosted SwiftUI TipView (not TipUIPopoverViewController) so the
                // centred-icon style applies here too.
                let width = min(bar.window?.bounds.width ?? 390, 420) - 32
                // Clear card background: the popover's own glass is the only surface
                // (the card drew a second dark box inside it). Size = the tip's
                // natural size, kept in sync by the hosting controller.
                let host = UIHostingController(rootView: TipView(tip)
                    .tipViewStyle(CenteredIconTipStyle())
                    .tipBackground(Color.clear)
                    .frame(width: width))
                host.sizingOptions = [.preferredContentSize]
                host.view.backgroundColor = .clear
                host.modalPresentationStyle = .popover
                if let pop = host.popoverPresentationController {
                    pop.backgroundColor = .clear   // glass only, no dark fill (owner)
                    pop.sourceView = bar
                    pop.sourceRect = bar.bounds
                    pop.permittedArrowDirections = .down
                    pop.delegate = PopoverStaysPopover.shared
                }
                // Freeze the size once shown: when ✕ hides the tip, the content
                // collapses and a live-sizing popover ballooned while fading out.
                top.present(host, animated: true) { host.sizingOptions = [] }
                shown = host
            } else if !ok, let current = shown {
                current.dismiss(animated: true)
                shown = nil
            }
            // Quick while showing, so ✕ closes it at once; relaxed otherwise.
            try? await Task.sleep(nanoseconds: shown == nil ? 700_000_000 : 120_000_000)
        }
    }
}
