import SwiftUI
import UIKit

/// Debug-only touch diagnostics: appends lines to Documents/amr-touch.log
/// (pull with `pymobiledevice3 apps pull`/afc). Used to find where a touch
/// is lost while something is closing. No-ops in Release.
enum TouchLog {
    #if DEBUG
    private static let lock = Locked<[String]>([])
    private static let keptLines = 40
    private static let start = CFAbsoluteTimeGetCurrent()
    private static let maxLogBytes: UInt64 = 8 * 1024 * 1024
    private static let keptTailBytes: UInt64 = 4 * 1024 * 1024
    private static let handle: FileHandle? = {
        let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("amr-touch.log")
        if !FileManager.default.fileExists(atPath: url.path) {
            FileManager.default.createFile(atPath: url.path, contents: nil)
        }
        let handle = try? FileHandle(forUpdating: url)
        _ = try? handle?.seekToEnd()
        return handle
    }()

    private static func keepRecentTail(_ handle: FileHandle, size: UInt64) throws {
        guard size > maxLogBytes else { return }
        try handle.seek(toOffset: size - keptTailBytes)
        guard let tail = try handle.readToEnd(),
              let newline = tail.firstIndex(of: UInt8(ascii: "\n")) else { return }
        try handle.truncate(atOffset: 0)
        try handle.write(contentsOf: tail[tail.index(after: newline)...])
    }
    #endif

    static func begin() {
        #if DEBUG
        log("touchlog started \(Date().formatted(.iso8601)) \(BuildStamp.text)")
        #endif
    }

    static func recentLines() -> [String] {
        #if DEBUG
        return lock.current
        #else
        return []
        #endif
    }

    static func log(_ line: String) {
        #if DEBUG
        lock.withLock { recent in
            let text = String(format: "%8.3f ", CFAbsoluteTimeGetCurrent() - start) + line + "\n"
            recent.append(text)
            if recent.count > keptLines { recent.removeFirst(recent.count - keptLines) }
            print("[touch] " + line)
            guard let handle else { return print("[touch] log file unavailable") }
            do {
                _ = try handle.seekToEnd()
                try handle.write(contentsOf: Data(text.utf8))
                try keepRecentTail(handle, size: handle.offset())
            } catch {
                print("[touch] log write failed \(error)")
            }
        }
        #endif
    }
}

#if DEBUG
/// Logs every finger-down the window receives, without consuming anything.
/// Attach once (`.background(TouchLogProbe())`).
struct TouchLogProbe: UIViewRepresentable {
    func makeUIView(context: Context) -> UIView { ProbeView() }
    func updateUIView(_ uiView: UIView, context: Context) {}

    private final class ProbeView: UIView {
        private let watcher = Watcher()
        override func didMoveToWindow() {
            super.didMoveToWindow()
            guard let window, window.gestureRecognizers?.contains(watcher) != true else { return }
            window.addGestureRecognizer(watcher)
        }
    }

    /// Never recognizes; just observes touches and lets everything through.
    private final class Watcher: UIGestureRecognizer {
        init() {
            super.init(target: nil, action: nil)
            cancelsTouchesInView = false
            delaysTouchesBegan = false
            delaysTouchesEnded = false
        }
        override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
            if let t = touches.first, let w = view {
                let p = t.location(in: w)
                TouchLog.log("window touch-down (\(Int(p.x)), \(Int(p.y))) ignoringEvents=\(!w.isUserInteractionEnabled)" + Self.hitReport(at: p, in: w))
            }
            state = .failed
        }
        override func canPrevent(_ preventedGestureRecognizer: UIGestureRecognizer) -> Bool { false }

        private static func hitReport(at p: CGPoint, in w: UIView) -> String {
            let hit = w.hitTest(p, with: nil)
            var chain: [String] = []
            var anims = 0
            var v: UIView? = hit
            while let cur = v {
                anims += cur.layer.animationKeys()?.count ?? 0
                if cur !== hit, chain.count < 4 { chain.append(String(describing: type(of: cur))) }
                v = cur.superview
            }
            let coordinating = navigationControllers(in: (w as? UIWindow)?.rootViewController)
                .contains { $0.transitionCoordinator != nil }
            guard let hit else {
                return "  hit=nil navTransition=\(coordinating)"
            }
            return "  hit=\(type(of: hit)) hidden=\(hit.isHidden) alpha=\(String(format: "%.2f", hit.alpha)) "
                + "uie=\(hit.isUserInteractionEnabled) supers=[\(chain.joined(separator: ","))] "
                + "navTransition=\(coordinating) anims=\(anims)"
                + scrollReport(of: hit)
                + " presented=[\(presentedNames(from: (w as? UIWindow)?.rootViewController))]"
        }

        private static func scrollReport(of hit: UIView) -> String {
            guard let scroll = hit.enclosingScrollView else { return " scroll=none" }
            let frame = scroll.convert(scroll.bounds, to: nil)
            return " scroll=(y=\(Int(scroll.contentOffset.y)) top=\(Int(frame.minY)) height=\(Int(frame.height))"
                + " dragging=\(scroll.isDragging) decelerating=\(scroll.isDecelerating) animating=\(scroll.isScrollAnimating))"
        }

        private static func presentedNames(from root: UIViewController?) -> String {
            var names: [String] = []
            var controller = root?.presentedViewController
            while let current = controller {
                names.append(String(String(describing: type(of: current)).prefix(60)))
                controller = current.presentedViewController
            }
            return names.joined(separator: ",")
        }

        private static func navigationControllers(in vc: UIViewController?) -> [UINavigationController] {
            guard let vc else { return [] }
            var out: [UINavigationController] = []
            if let nav = vc as? UINavigationController { out.append(nav) }
            for child in vc.children { out += navigationControllers(in: child) }
            out += navigationControllers(in: vc.presentedViewController)
            return out
        }
    }
}
#endif

@MainActor
enum LastTouch {
    static var global: CGPoint = .zero

    struct Probe: UIViewRepresentable {
        func makeUIView(context: Context) -> UIView { ProbeView() }
        func updateUIView(_ uiView: UIView, context: Context) {}
    }

    private final class ProbeView: UIView {
        override func didMoveToWindow() {
            super.didMoveToWindow()
            guard let window, window.gestureRecognizers?.contains(where: { $0 is Watcher }) != true else { return }
            window.addGestureRecognizer(Watcher())
        }

        override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? { nil }
    }

    private final class Watcher: UIGestureRecognizer {
        init() {
            super.init(target: nil, action: nil)
            cancelsTouchesInView = false
            delaysTouchesBegan = false
            delaysTouchesEnded = false
        }

        override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
            if let touch = touches.first { LastTouch.global = touch.location(in: nil) }
            state = .failed
        }

        override func canPrevent(_ preventedGestureRecognizer: UIGestureRecognizer) -> Bool { false }
    }
}
