#if DEBUG
import QuartzCore
import UIKit

@MainActor
final class ScreenLaunch: NSObject {
    private static var shared: ScreenLaunch?

    private struct LayerParts: Equatable {
        let name: String
        let frame: CGRect
        let bounds: CGRect
        let opacity: Float
        let hidden: Bool
        let background: [CGFloat]
        let contents: ObjectIdentifier?

        func differing(from other: LayerParts) -> String? {
            if frame != other.frame { return "frame" }
            if bounds != other.bounds { return "bounds" }
            if opacity != other.opacity { return "opacity" }
            if hidden != other.hidden { return "isHidden" }
            if background != other.background { return "backgroundColor" }
            if contents != other.contents { return "contents" }
            return nil
        }

        func add(to hasher: inout Hasher) {
            for rect in [frame, bounds] {
                hasher.combine(Double(rect.minX))
                hasher.combine(Double(rect.minY))
                hasher.combine(Double(rect.width))
                hasher.combine(Double(rect.height))
            }
            hasher.combine(opacity)
            hasher.combine(hidden)
            for component in background { hasher.combine(Double(component)) }
            hasher.combine(contents)
        }
    }

    private let screen: NamedScreen
    private var settle: ScreenSettle
    private var link: CADisplayLink?
    private var present: Set<ScreenMark> = []
    private var frames: [ScreenMark: CGRect] = [:]
    private var previous: [LayerParts] = []

    private init(screen: NamedScreen) {
        self.screen = screen
        settle = ScreenSettle(screen)
    }

    static func start() {
        guard shared == nil, let screen = LaunchHooks.screen else { return }
        let launch = ScreenLaunch(screen: screen)
        shared = launch
        let link = CADisplayLink(target: launch, selector: #selector(ScreenLaunch.tick(_:)))
        link.add(to: .main, forMode: .common)
        launch.link = link
    }

    static func appeared(_ mark: ScreenMark) {
        shared?.present.insert(mark)
    }

    static func disappeared(_ mark: ScreenMark) {
        shared?.present.remove(mark)
    }

    static func moved(_ mark: ScreenMark, to frame: CGRect) {
        shared?.frames[mark] = frame
    }

    @objc private func tick(_ link: CADisplayLink) {
        let key = UIApplication.shared.appKeyWindow
        let windows = key?.windowScene?.windows.filter { !$0.isHidden } ?? []
        var layers: [CALayer] = []
        for window in windows { collect(window.layer, into: &layers) }
        let parts = layers.map(Self.parts(of:))
        var hasher = Hasher()
        hasher.combine(parts.count)
        for part in parts { part.add(to: &hasher) }
        let tick = ScreenSettle.Tick(
            marks: shownMarks(in: key?.bounds),
            conditionMet: conditionMet,
            animating: Self.animating(in: layers),
            covered: covered(key: key, windows: windows),
            fingerprint: hasher.finalize(),
            changed: changed(to: parts))
        previous = parts
        switch settle.next(tick) {
        case .wait:
            break
        case .act(let action):
            run(action)
        case .ready:
            stop()
            let top = Double(key?.safeAreaInsets.top ?? 0)
            let scale = Double(key?.windowScene?.screen.scale ?? key?.traitCollection.displayScale ?? 0)
            Self.write(NamedScreen.readyLine(name: screen.rawValue, top: top, scale: scale))
        case .fail(let reason):
            stop()
            Self.write(NamedScreen.failLine(name: screen.rawValue, reason: reason, facts: ScreenFacts.current().summary))
            exit(1)
        }
    }

    private func run(_ action: ScreenAction) {
        switch action {
        case .openInbox:
            SocialInboxState.shared.set(true, animated: false)
        }
    }

    private func stop() {
        link?.invalidate()
        link = nil
    }

    private var conditionMet: Bool {
        switch screen.condition {
        case .none:
            return true
        case .libraryEmpty:
            return MediaLibrary.shared.isFullyLoaded && MediaLibrary.shared.albums.isEmpty
        }
    }

    private func shownMarks(in bounds: CGRect?) -> Set<ScreenMark> {
        guard let bounds else { return [] }
        return present.filter { mark in
            frames[mark].map { ScreenMark.isShown(frame: $0, in: bounds) } ?? false
        }
    }

    private func covered(key: UIWindow?, windows: [UIWindow]) -> String? {
        let facts = ScreenFacts.current()
        if facts.presentedOnTop { return facts.top }
        guard let other = windows.first(where: { $0 !== key }) else { return nil }
        let root = other.rootViewController.map { Self.className(of: $0) } ?? "none"
        return "\(Self.className(of: other))/\(root)"
    }

    private func changed(to parts: [LayerParts]) -> String? {
        guard !previous.isEmpty else { return nil }
        guard parts.count == previous.count else { return "layers/count" }
        for (now, before) in zip(parts, previous) {
            if now.name != before.name { return "\(now.name)/class" }
            if let part = now.differing(from: before) { return "\(now.name)/\(part)" }
        }
        return nil
    }

    private func collect(_ layer: CALayer, into layers: inout [CALayer]) {
        layers.append(layer)
        for sublayer in layer.sublayers ?? [] { collect(sublayer, into: &layers) }
    }

    private static func parts(of layer: CALayer) -> LayerParts {
        LayerParts(
            name: className(of: layer),
            frame: layer.frame,
            bounds: layer.bounds,
            opacity: layer.opacity,
            hidden: layer.isHidden,
            background: layer.backgroundColor?.components ?? [],
            contents: layer.contents.map { ObjectIdentifier($0 as AnyObject) })
    }

    private static func animating(in layers: [CALayer]) -> String? {
        for layer in layers {
            if let key = layer.animationKeys()?.first { return "\(className(of: layer))/\(key)" }
        }
        return nil
    }

    private static func className(of object: AnyObject) -> String {
        String(String(describing: type(of: object)).prefix { $0 != "<" })
    }

    private static func write(_ line: String) {
        FileHandle.standardError.write(Data((line + "\n").utf8))
    }
}
#endif
