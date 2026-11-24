import Combine
import SwiftUI
import UIKit

/// Taps that land while a navigation pop is still animating never reach the
/// screen underneath: during the zoom-back the tapped tile isn't in the view
/// hierarchy yet (measured: window touch-downs at 8.1–8.7s, pop finished at
/// 8.86s, no tile tap). This relay watches the window, notices a tap made
/// during a pop, and replays its point once the pop lands, so a grid can open
/// the tile that was tapped (see `reopensTilesTappedDuringPop`).
@MainActor
final class TransitionTapRelay {
    static let shared = TransitionTapRelay()
    struct Replay {
        let point: CGPoint
        let touchDown: TimeInterval
    }
    let replays = PassthroughSubject<Replay, Never>()

    /// Install once at the app root: `.background(TransitionTapRelay.Installer())`.
    struct Installer: UIViewRepresentable {
        func makeUIView(context: Context) -> UIView { HostView() }
        func updateUIView(_ uiView: UIView, context: Context) {}
    }

    private final class HostView: UIView {
        private let watcher = TapWatcher()
        override func didMoveToWindow() {
            super.didMoveToWindow()
            guard let window, window.gestureRecognizers?.contains(watcher) != true else { return }
            window.addGestureRecognizer(watcher)
        }
    }

    /// Observes touches without ever recognizing or blocking anything.
    private final class TapWatcher: UIGestureRecognizer {
        private var start: (point: CGPoint, time: TimeInterval)?

        init() {
            super.init(target: nil, action: nil)
            cancelsTouchesInView = false
            delaysTouchesBegan = false
            delaysTouchesEnded = false
        }

        override func canPrevent(_ other: UIGestureRecognizer) -> Bool { false }
        override func canBePrevented(by other: UIGestureRecognizer) -> Bool { false }

        override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
            LaunchProbe.signposter.emitEvent("album tap: finger down")
            // Fail at once unless a navigation transition is running: a watcher left
            // in .possible blocks every pan that waits for others to fail
            // (LNPopup's Now Playing dismiss drag requires all of them to).
            guard touches.count == 1, let t = touches.first, let w = view as? UIWindow,
                  Self.navigationControllers(in: w.rootViewController).contains(where: { $0.transitionCoordinator != nil })
            else {
                TouchLog.log("relay skip: no nav transition at touch-down")
                state = .failed; return
            }
            start = (t.location(in: w), t.timestamp)
        }

        override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent) {
            // No longer a tap: stop holding other gestures up.
            guard let start, let t = touches.first, let w = view else { state = .failed; return }
            let p = t.location(in: w)
            if hypot(p.x - start.point.x, p.y - start.point.y) >= 12 { state = .failed }
        }

        override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent) {
            defer { state = .failed }
            guard let start, let t = touches.first, let window = view as? UIWindow else {
                return TouchLog.log("relay skip: touchesEnded without start/window")
            }
            let end = t.location(in: window)
            guard t.timestamp - start.time < 0.4, hypot(end.x - start.point.x, end.y - start.point.y) < 12 else {
                return TouchLog.log("relay skip: not a tap dt=\(String(format: "%.3f", t.timestamp - start.time)) moved=\(Int(hypot(end.x - start.point.x, end.y - start.point.y)))")
            }
            for nav in Self.navigationControllers(in: window.rootViewController) {
                guard let coordinator = nav.transitionCoordinator,
                      let from = coordinator.viewController(forKey: .from) else { continue }
                let revealed = coordinator.viewController(forKey: .to)
                let replay = Replay(point: end, touchDown: start.time)
                coordinator.animate(alongsideTransition: nil) { context in
                    // Popped (not cancelled, not a push): replay the tap.
                    let popped = !nav.viewControllers.contains(from)
                    TouchLog.log("relay completion cancelled=\(context.isCancelled) popped=\(popped) uptime=\(String(format: "%.3f", ProcessInfo.processInfo.systemUptime))")
                    guard !context.isCancelled, !nav.viewControllers.contains(from) else {
                        return TouchLog.log("relay skip: \(context.isCancelled ? "transition cancelled" : "not a pop")")
                    }
                    DispatchQueue.main.async {
                        guard nav.transitionCoordinator == nil, revealed == nil || nav.topViewController === revealed else {
                            return TouchLog.log("tap replay dropped: page already opened coordinator=\(nav.transitionCoordinator != nil) topIsRevealed=\(nav.topViewController === revealed)")
                        }
                        TouchLog.log("relay send replay (\(Int(replay.point.x)), \(Int(replay.point.y))) touchDown=\(String(format: "%.3f", replay.touchDown))")
                        TransitionTapRelay.shared.replays.send(replay)
                    }
                }
                TouchLog.log("tap during pop queued at (\(Int(end.x)), \(Int(end.y)))")
                return
            }
            TouchLog.log("relay skip: no nav transition at touch-up")
        }

        override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent) { state = .failed }

        override func reset() { start = nil }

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

/// Tile frames (window coordinates) for one grid. A plain reference so frame
/// updates while scrolling never re-render the grid.
final class TileFrames {
    var frames: [AnyHashable: CGRect] = [:]
}

extension View {
    /// Records this tile's on-screen frame for `reopensTilesTappedDuringPop`.
    func tileFrame(_ id: AnyHashable, in frames: TileFrames) -> some View {
        onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { frames.frames[id] = $0 }
    }

    @ViewBuilder
    func logsTileTap(_ title: String) -> some View {
        #if DEBUG
        simultaneousGesture(TapGesture().onEnded { AlbumDrawClock.tileTapped(); TouchLog.log("album tile tapped \(title)") })
        #else
        self
        #endif
    }

    @ViewBuilder
    func logsTileLifecycle(_ title: String) -> some View {
        #if DEBUG
        onAppear { TouchLog.log("album tile APPEAR \(title)") }
            .onDisappear { TouchLog.log("album tile DISAPPEAR \(title)") }
        #else
        self
        #endif
    }

    /// When a pop lands after a tap that hit one of this grid's tiles, push
    /// that tile's destination (only while this grid is the visible screen).
    func reopensTilesTappedDuringPop<Item: Identifiable, Destination: View>(
        _ items: [Item], frames: TileFrames,
        @ViewBuilder destination: @escaping (Item) -> Destination
    ) -> some View {
        modifier(ReopenTappedTile(items: items, frames: frames, destination: destination))
    }
}

private struct ReopenTappedTile<Item: Identifiable, Destination: View>: ViewModifier {
    let items: [Item]
    let frames: TileFrames
    let destination: (Item) -> Destination
    @State private var visible = false
    @State private var coveredAt: TimeInterval = 0
    @State private var reopen: Item?

    func body(content: Content) -> some View {
        content
            .onAppear { visible = true }
            .onDisappear {
                visible = false
                coveredAt = ProcessInfo.processInfo.systemUptime
            }
            .onReceive(TransitionTapRelay.shared.replays) { replay in
                TouchLog.log("reopen received (\(Int(replay.point.x)), \(Int(replay.point.y))) visible=\(visible) coveredAt=\(String(format: "%.3f", coveredAt)) touchDown=\(String(format: "%.3f", replay.touchDown)) tiles=\(frames.frames.count)")
                guard coveredAt < replay.touchDown else { return TouchLog.log("tap replay dropped: grid covered after tap (coveredAt >= touchDown)") }
                guard visible else { return TouchLog.log("tap replay ignored: grid not visible") }
                let point = replay.point
                guard let hit = items.first(where: { frames.frames[AnyHashable($0.id)]?.contains(point) == true }) else {
                    return TouchLog.log("tap replay at (\(Int(point.x)), \(Int(point.y))) hit no tile")
                }
                TouchLog.log("tap replay opened \((hit as? LocalAlbum)?.title ?? "\(hit.id)")")
                reopen = hit
            }
            .navigationDestination(isPresented: Binding(get: { reopen != nil },
                                                        set: { if !$0 { reopen = nil } })) {
                if let reopen {
                    destination(reopen)
                        .onAppear { TouchLog.log("replayed album page APPEAR") }
                        .onDisappear { TouchLog.log("replayed album page DISAPPEAR") }
                }
            }
    }
}
