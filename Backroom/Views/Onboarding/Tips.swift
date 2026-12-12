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
    var image: Image? { Image(icon: "hand.tap") }
}

struct NowPlayingSwipeTip: Tip {
    var rules: [Rule] { [#Rule(MiniBarTip.$tourRunning) { $0 == false }] }
    var title: Text { Text("Swipe to skip") }
    var message: Text? { Text("Swipe the artwork or title to skip songs.") }
    var image: Image? { Image(icon: "arrow.left.and.right") }
}

struct ArtistMenuTip: Tip {
    var rules: [Rule] { [#Rule(MiniBarTip.$tourRunning) { $0 == false }] }
    var title: Text { Text("Tap to open the album or artist") }
    var message: Text? { nil }
    var image: Image? { Image(icon: "person.crop.circle") }
}

struct QueueSwipeTip: Tip {
    var rules: [Rule] { [#Rule(MiniBarTip.$tourRunning) { $0 == false }] }
    var title: Text { Text("Swipe to remove from queue") }
    var message: Text? { nil }
    var image: Image? { Image(icon: "trash") }
}

struct LyricMeaningTip: Tip {
    var rules: [Rule] { [#Rule(MiniBarTip.$tourRunning) { $0 == false }] }
    var title: Text { Text("Lyric meanings") }
    var message: Text? { Text("Hold an underlined lyric to see what it means.") }
    var image: Image? { Image(icon: "text.quote") }
}

// The four lyrics buttons (drafted copy, the owner rewrites it). Shown one at a
// time, in this order, by a TipGroup in LyricsPane.
struct LyricsReloadTip: Tip {
    var rules: [Rule] { [#Rule(MiniBarTip.$tourRunning) { $0 == false }] }
    var title: Text { Text("Try different lyrics") }
    var message: Text? { Text("Each tap shows the next version found for this song, from another source.") }
    var image: Image? { Image(icon: "arrow.clockwise") }
}

struct LyricsStarTip: Tip {
    var rules: [Rule] { [#Rule(MiniBarTip.$tourRunning) { $0 == false }] }
    var title: Text { Text("Keep these lyrics") }
    var message: Text? { Text("Always use this version for this song. Tap again to let the app choose.") }
    var image: Image? { Image(icon: "star") }
}

struct LyricsOffsetTip: Tip {
    var rules: [Rule] { [#Rule(MiniBarTip.$tourRunning) { $0 == false }] }
    var title: Text { Text("Lyrics out of sync?") }
    var message: Text? { Text("Move them earlier or later for this song.") }
    var image: Image? { Image(icon: "timer") }
}

struct LyricsAttachTip: Tip {
    var rules: [Rule] { [#Rule(MiniBarTip.$tourRunning) { $0 == false }] }
    var title: Text { Text("Add your own lyrics") }
    var message: Text? { Text("From a .lrc or .ttml file, pasted text, or a search.") }
    var image: Image? { Image(icon: "paperclip") }
}

struct LongPressTip: Tip {
    var rules: [Rule] { [#Rule(MiniBarTip.$tourRunning) { $0 == false }] }
    var title: Text { Text("More options") }
    var message: Text? { Text("Press and hold any tile to manage it.") }
    var image: Image? { Image(icon: "hand.point.up.left") }
}

struct TrackSwipeTip: Tip {
    var rules: [Rule] { [#Rule(MiniBarTip.$tourRunning) { $0 == false }] }
    var title: Text { Text("Swipe to delete/archive a song") }
    var message: Text? { nil }
    var image: Image? { Image(icon: "hand.draw") }
}

struct QualityTip: Tip {
    var rules: [Rule] { [#Rule(MiniBarTip.$tourRunning) { $0 == false }] }
    var title: Text { Text("Tap to see audio quality of all songs") }
    var message: Text? { nil }
    var image: Image? { Image(icon: "waveform") }
}

struct StatsSwipeTip: Tip {
    var rules: [Rule] { [#Rule(MiniBarTip.$tourRunning) { $0 == false }] }
    var title: Text { Text("Swipe left or right for Artists, Albums and Songs") }
    var message: Text? { nil }
    var image: Image? { Image(icon: "arrow.left.and.right") }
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
        .onDisappear {
            if !TipParking.isParked(configuration.tip.id) { configuration.tip.invalidate(reason: .tipClosed) }
        }
    }
}

@MainActor
enum TipParking {
    private static var ids: Set<String> = []

    static func park(_ id: String) { ids.insert(id) }
    static func unpark(_ id: String) { ids.remove(id) }
    static func isParked(_ id: String) -> Bool { ids.contains(id) }
}

@MainActor
enum TipArea {
    static var screen: CGRect { UIApplication.shared.appKeyWindow?.bounds ?? .null }
    static var top: CGFloat { UIApplication.shared.appKeyWindow?.safeAreaInsets.top ?? 0 }
    static var bottomBars: [CGRect] { [MiniBarFrame.shared.frame, MiniBarFrame.shared.tabFrame] }
}

extension View {
    func anchoredTip(_ tip: (any Tip)?, works: Bool = true, arrowEdge: Edge = .top) -> some View {
        modifier(AnchoredTip(tip: tip, works: works, arrowEdge: arrowEdge))
    }

    fileprivate func parkedTip(_ tip: (any Tip)?, showing: Bool, arrowEdge: Edge) -> some View {
        popoverTip(showing ? tip : nil, arrowEdge: arrowEdge)
            .onChange(of: showing) { _, now in
                guard let id = tip?.id else { return }
                if now { TipParking.unpark(id) } else { TipParking.park(id) }
            }
    }
}

private struct AnchoredTip: ViewModifier {
    let tip: (any Tip)?
    let works: Bool
    let arrowEdge: Edge
    @State private var fits = false

    func body(content: Content) -> some View {
        let active = tip != nil
        let screen = active ? TipArea.screen : .null
        let top = TipArea.top
        let bars = active ? TipArea.bottomBars : []
        content
            .onGeometryChange(for: Bool.self) { [active, screen, top, bars] proxy in
                guard active else { return false }
                let frame = proxy.frame(in: .global)
                let scrolled = proxy.bounds(of: .scrollView).map { $0.offsetBy(dx: frame.minX, dy: frame.minY) }
                let clear = TipRule.clearArea(screen: screen, top: top, bottomBars: bars, within: scrolled)
                return TipRule.mayShow(target: frame, clear: clear, works: true)
            } action: { fits = $0 }
            .parkedTip(tip, showing: fits && works && active, arrowEdge: arrowEdge)
    }
}

struct TipCard: View {
    let image: Image?
    let title: Text?
    let message: Text?
    let onClose: () -> Void

    var body: some View {
        HStack(alignment: .center, spacing: Design.Space.l) {
            if let image {
                image
                    .font(.system(size: Design.Onboarding.tipIconSize))
                    .foregroundStyle(ModSettings.accent)
                    .frame(width: Design.Onboarding.tipIconWidth)
            }
            VStack(alignment: .leading, spacing: Design.Onboarding.textLineGap) {
                title?
                    .font(.headline)
                message?
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Button(action: onClose) {
                Image(icon: "xmark")
                    .font(.system(size: Design.Onboarding.tipCloseSize, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .padding(Design.Space.s)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Close tip")
        }
        .padding(.horizontal, Design.Onboarding.tipPadX)
        .padding(.vertical, Design.Onboarding.tipPadY)
        .fixedSize(horizontal: false, vertical: true)
        .glassPresentationBackground()
    }
}

enum AppTips {
    /// Call once at launch. `AMR_RESET_TIPS=1` (Debug) shows every tip again.
    static func configure() {
        #if DEBUG
        if ProcessInfo.processInfo.environment["AMR_RESET_TIPS"] != nil {
            try? Tips.resetDatastore()
        }
        if LaunchHooks.screen != nil {
            Tips.hideAllTipsForTesting()
        }
        #endif
        try? Tips.configure([.displayFrequency(.immediate)])
        MiniBarTip.tourRunning = false
    }
}

/// The music bar is LNPopup's UIKit view. Its on-screen frame is tracked here so
/// the tip can be a normal SwiftUI popover on an invisible box over the bar: same
/// glass style as every other tip, and the system handles dismissal.
@MainActor
final class MiniBarFrame: ObservableObject {
    static let shared = MiniBarFrame()
    @Published private(set) var frame: CGRect = .null
    weak var bar: UIView? { didSet { start() } }
    weak var tabBar: UIView? { didSet { start() } }
    @Published private(set) var tabFrame: CGRect = .null
    @Published private(set) var lane: BottomStack.Lane?
    private var memory = BottomStack.Memory(saved: FileDefaults.shared.data(forKey: "bottomStackRests")) {
        FileDefaults.shared.set($0, forKey: "bottomStackRests")
    }
    private var watches: [NSKeyValueObservation] = []
    private var watched: [ObjectIdentifier] = []

    private func start() {
        watch()
        update(.system)
    }

    private func watch() {
        let layers = Self.watchedLayers(bar: bar, tabBar: tabBar)
        let ids = layers.map(ObjectIdentifier.init)
        guard ids != watched else { return }
        watched = ids
        watches = layers.flatMap { layer in
            [layer.observe(\.position) { [weak self] layer, _ in self?.moved(Self.motion(of: layer)) },
             layer.observe(\.bounds) { [weak self] layer, _ in self?.moved(Self.motion(of: layer)) },
             layer.observe(\.opacity) { [weak self] layer, _ in self?.moved(Self.motion(of: layer)) },
             layer.observe(\.isHidden) { [weak self] layer, _ in self?.moved(Self.motion(of: layer)) }]
        }
    }

    nonisolated private func moved(_ found: BarMotion?) {
        MainActor.assumeIsolated {
            watch()
            update(BarMotion.following(found, inheritedSeconds: UIView.inheritedAnimationDuration))
        }
    }

    private func update(_ motion: BarMotion) {
        let target = shownBar
        guard target != frame || tabMoved else { return }
        withAnimation(BottomStack.followsBar(from: lane) ? Self.animation(motion) : nil) {
            frame = target
            refreshStack()
        }
    }

    private static func animation(_ motion: BarMotion) -> Animation {
        switch motion {
        case .system: .smooth
        case let .spring(mass, stiffness, damping, velocity):
            .interpolatingSpring(mass: mass, stiffness: stiffness, damping: damping, initialVelocity: velocity)
        case let .curve(x1, y1, x2, y2, seconds): .timingCurve(x1, y1, x2, y2, duration: seconds)
        }
    }

    nonisolated private static func motion(of layer: CALayer) -> BarMotion? {
        let moves = (layer.animationKeys() ?? []).filter { $0.hasPrefix("position") || $0.hasPrefix("bounds") }
        guard let move = moves.last.flatMap(layer.animation(forKey:)) else { return nil }
        if let spring = move as? CASpringAnimation {
            return .spring(mass: Double(spring.mass), stiffness: Double(spring.stiffness),
                           damping: Double(spring.damping), velocity: Double(spring.initialVelocity))
        }
        guard let timing = move.timingFunction else { return nil }
        var first: [Float] = [0, 0]
        var second: [Float] = [0, 0]
        timing.getControlPoint(at: 1, values: &first)
        timing.getControlPoint(at: 2, values: &second)
        return .curve(x1: Double(first[0]), y1: Double(first[1]), x2: Double(second[0]), y2: Double(second[1]),
                      seconds: move.duration)
    }

    private static func watchedLayers(bar: UIView?, tabBar: UIView?) -> [CALayer] {
        var views: [UIView] = []
        for view in [bar, tabBar].compactMap({ $0 }) {
            var next: UIView? = view
            while let current = next {
                views.append(current)
                next = current.superview
            }
        }
        if let tabBar { views += parts(of: tabBar) }
        var seen: Set<ObjectIdentifier> = []
        return views.filter { seen.insert(ObjectIdentifier($0)).inserted }.map(\.layer)
    }

    private static func parts(of view: UIView, depth: Int = 0) -> [UIView] {
        guard depth < 4 else { return [] }
        return view.subviews.flatMap { [$0] + parts(of: $0, depth: depth + 1) }
    }

    private var shownBar: CGRect {
        guard let bar, bar.window != nil, BottomStack.shows(Self.layers(of: bar)) else { return .null }
        return BottomStack.barGlass(view: bar.convert(bar.bounds, to: nil), capsule: bar.musicBarCapsuleInWindow).integral
    }

    private var tabMoved: Bool {
        guard let tabBar, tabBar.window != nil else { return !tabFrame.isNull }
        return tabBar.convert(tabBar.bounds, to: nil).integral != tabFrame
    }

    private func refreshStack() {
        let window = bar?.window ?? tabBar?.window
        var tab = CGRect.null
        var glass = CGRect.null
        if let tabBar, let window, tabBar.window != nil, BottomStack.shows(Self.layers(of: tabBar)) {
            let shown = tabBar.convert(tabBar.bounds, to: nil).integral
            if shown.minY < window.bounds.maxY {
                tab = shown
                glass = BottomStack.glass(parts: Self.glassParts(of: tabBar), tabBar: shown)
            }
        }
        if tab != tabFrame {
            tabFrame = tab
            #if DEBUG
            if let tabBar { Self.logTabParts(tabBar) }
            #endif
        }
        memory.see(window.flatMap { BottomStack.rest(bar: frame, tabBar: tab, screen: $0.bounds) })
        let rest = window.flatMap { memory.rest(width: $0.bounds.width) }
        let next = window.flatMap { BottomStack.lane(bar: frame, tabBar: tab, screen: $0.bounds, remembered: rest, tabGlass: glass) }
        if next != lane {
            lane = next
            #if DEBUG
            TouchLog.log("bottom stack bar=\(frame) tab=\(tab) gap=\(rest.map { "\($0.gap)" } ?? "nil") lane=\(next.map { "\($0.minX)...\($0.maxX) bottom \($0.maxY)" } ?? "nil")")
            #endif
        }
    }

    private static func layers(of view: UIView) -> [BottomStack.Layer] {
        var layers: [BottomStack.Layer] = []
        var next: UIView? = view
        while let current = next {
            layers.append(BottomStack.Layer(hidden: current.isHidden, alpha: current.alpha))
            next = current.superview
        }
        return layers
    }

    private static func glassParts(of view: UIView, depth: Int = 0) -> [CGRect] {
        guard depth < 4 else { return [] }
        return view.subviews.filter { !$0.isHidden && $0.alpha > 0.01 }.flatMap { part in
            [part.convert(part.bounds, to: nil).integral] + glassParts(of: part, depth: depth + 1)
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
}

struct MiniBarTipAnchor: View {
    @ObservedObject private var bar = MiniBarFrame.shared
    let enabled: Bool

    var body: some View {
        let frame = bar.frame.isNull ? CGRect.zero : bar.frame
        let showing = enabled && frame.width > 40 && TipRule.mayShow(target: frame, clear: TipArea.screen, works: true)
        GeometryReader { geo in
            let origin = geo.frame(in: .global).origin
            Color.clear
                .frame(width: frame.width, height: frame.height)
                .position(x: frame.midX - origin.x, y: frame.midY - origin.y)
                .allowsHitTesting(false)
                .parkedTip(MiniBarTip(), showing: showing, arrowEdge: .bottom)
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}
