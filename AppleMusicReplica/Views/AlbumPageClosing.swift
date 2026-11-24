import SwiftUI
import UIKit

@MainActor
final class AlbumCatchGrid {
    var frames: [AnyHashable: CGRect] = [:]
    weak var pageProbe: UIView?
    var openedID: AnyHashable?
    var pendingID: AnyHashable?
    weak var pendingPop: AnyObject?
    var setReopen: (AnyHashable?) -> Void = { _ in }
    var title: (AnyHashable) -> String = { "\($0)" }

    init() { AlbumCloseCatcher.register(self) }

    func shows(_ page: UIViewController) -> Bool {
        guard let probe = pageProbe, let view = page.viewIfLoaded else { return false }
        return probe.isDescendant(of: view)
    }
}

@MainActor
enum AlbumCloseCatcher {
    private final class WeakGrid {
        weak var grid: AlbumCatchGrid?
        init(_ grid: AlbumCatchGrid) { self.grid = grid }
    }
    private static var grids: [WeakGrid] = []

    static func register(_ grid: AlbumCatchGrid) {
        grids.removeAll { $0.grid == nil }
        grids.append(WeakGrid(grid))
    }

    static func grid(showing page: UIViewController) -> AlbumCatchGrid? {
        grids.lazy.compactMap(\.grid).first { $0.shows(page) }
    }

    struct Installer: UIViewRepresentable {
        func makeUIView(context: Context) -> UIView { HostView() }
        func updateUIView(_ uiView: UIView, context: Context) {}
    }

    private final class HostView: UIView {
        private let catcher = Catcher()
        override func didMoveToWindow() {
            super.didMoveToWindow()
            guard let window, window.gestureRecognizers?.contains(catcher) != true else { return }
            window.addGestureRecognizer(catcher)
        }
    }

    private struct Pop {
        let nav: UINavigationController
        let coordinator: UIViewControllerTransitionCoordinator
        let from: UIViewController
        let revealed: UIViewController?
    }

    private final class Catcher: UIGestureRecognizer, UIGestureRecognizerDelegate {
        private var claimed = false
        private var outcome: UIGestureRecognizer.State = .possible

        init() {
            super.init(target: nil, action: nil)
            cancelsTouchesInView = true
            delaysTouchesBegan = false
            delaysTouchesEnded = false
            delegate = self
        }

        func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer,
                               shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool { !claimed }

        override func canPrevent(_ preventedGestureRecognizer: UIGestureRecognizer) -> Bool { claimed }
        override func canBePrevented(by preventingGestureRecognizer: UIGestureRecognizer) -> Bool { false }

        override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
            guard !claimed, touches.count == 1, let touch = touches.first, let window = view as? UIWindow,
                  let pop = Self.albumPop(in: window), let grid = AlbumCloseCatcher.grid(showing: pop.from)
            else { return finish(.failed) }
            let point = touch.location(in: window)
            let inside = Self.presentedFrame(of: pop.from.view, in: window)?.contains(point) == true
            TouchLog.log("close tap at (\(Int(point.x)), \(Int(point.y))) progress=\(String(format: "%.2f", pop.coordinator.percentComplete)) interactive=\(pop.coordinator.isInteractive) insideClosingPage=\(inside)")
            guard !pop.coordinator.isInteractive else { return finish(.failed) }
            let target = inside ? grid.openedID : grid.frames.first { $0.value.contains(point) }?.key
            guard let target else {
                TouchLog.log("close tap hit no album")
                return finish(.failed)
            }
            claimed = true
            finish(.recognized)
            AlbumCloseCatcher.reopen(target, in: grid, after: pop)
        }

        override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent) {}
        override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent) { finish(.failed) }
        override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent) { finish(.failed) }

        override func reset() {
            super.reset()
            #if DEBUG
            TouchLog.log("catcher state \(Self.name(outcome)) claimed=\(claimed)")
            #endif
            claimed = false
            outcome = .possible
        }

        private func finish(_ end: UIGestureRecognizer.State) {
            guard state == .possible else { return }
            outcome = end
            state = end
        }

        private static func name(_ state: UIGestureRecognizer.State) -> String {
            switch state {
            case .possible: "possible"
            case .began: "began"
            case .changed: "changed"
            case .ended: "recognized"
            case .cancelled: "cancelled"
            case .failed: "failed"
            @unknown default: "unknown"
            }
        }

        private static func albumPop(in window: UIWindow) -> Pop? {
            for nav in navigationControllers(in: window.rootViewController) {
                guard let coordinator = nav.transitionCoordinator,
                      let from = coordinator.viewController(forKey: .from),
                      !nav.viewControllers.contains(from) else { continue }
                return Pop(nav: nav, coordinator: coordinator, from: from,
                           revealed: coordinator.viewController(forKey: .to))
            }
            return nil
        }

        private static func presentedFrame(of page: UIView?, in window: UIWindow) -> CGRect? {
            guard let page else { return nil }
            guard let layer = page.layer.presentation(), let windowLayer = window.layer.presentation() else {
                return page.convert(page.bounds, to: window)
            }
            return layer.convert(layer.bounds, to: windowLayer)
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

    private static func reopen(_ id: AnyHashable, in grid: AlbumCatchGrid, after pop: Pop) {
        guard grid.pendingPop !== pop.coordinator else {
            return TouchLog.log("reopen dropped: already requested during this close \(grid.title(id))")
        }
        grid.pendingPop = pop.coordinator
        grid.pendingID = id
        grid.setReopen(id)
        TouchLog.log("reopen push requested \(grid.title(id))")
        let nav = pop.nav
        let revealed = pop.revealed
        pop.coordinator.animate(alongsideTransition: nil) { context in
            guard !context.isCancelled else {
                TouchLog.log("reopen cancelled: close was cancelled")
                grid.pendingID = nil
                grid.setReopen(nil)
                return
            }
            DispatchQueue.main.async {
                guard grid.pendingID == id, nav.transitionCoordinator == nil,
                      revealed == nil || nav.topViewController === revealed else {
                    return TouchLog.log("reopen honored mid-flight \(grid.title(id)) pushing=\(nav.transitionCoordinator != nil)")
                }
                TouchLog.log("reopen push deferred to pop end \(grid.title(id))")
                grid.setReopen(nil)
                DispatchQueue.main.async { grid.setReopen(id) }
            }
        }
    }
}

extension View {
    func catchTileFrame(_ id: AnyHashable, in grid: AlbumCatchGrid) -> some View {
        onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { grid.frames[id] = $0 }
    }

    func catchablePage(_ id: AnyHashable, in grid: AlbumCatchGrid) -> some View {
        background(PageProbe(grid: grid, id: id))
    }

    func catchesClosingAlbums<Item: Identifiable, Destination: View>(
        _ items: [Item], grid: AlbumCatchGrid, title: @escaping (Item) -> String,
        @ViewBuilder destination: @escaping (Item) -> Destination
    ) -> some View {
        modifier(CatchClosingAlbums(items: items, grid: grid, title: title, destination: destination))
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
}

private struct PageProbe: UIViewRepresentable {
    let grid: AlbumCatchGrid
    let id: AnyHashable

    func makeUIView(context: Context) -> ProbeView { ProbeView() }

    func updateUIView(_ uiView: ProbeView, context: Context) {
        uiView.grid = grid
        uiView.id = id
        uiView.claim()
    }

    final class ProbeView: UIView {
        weak var grid: AlbumCatchGrid?
        var id: AnyHashable?

        init() {
            super.init(frame: .zero)
            isUserInteractionEnabled = false
        }
        required init?(coder: NSCoder) { fatalError() }

        override func didMoveToWindow() {
            super.didMoveToWindow()
            claim()
        }

        func claim() {
            guard window != nil, let grid, let id else { return }
            grid.pageProbe = self
            grid.openedID = id
        }
    }
}

private struct CatchClosingAlbums<Item: Identifiable, Destination: View>: ViewModifier {
    let items: [Item]
    let grid: AlbumCatchGrid
    let title: (Item) -> String
    let destination: (Item) -> Destination
    @State private var reopen: AnyHashable?

    func body(content: Content) -> some View {
        let lookup = Dictionary(items.map { (AnyHashable($0.id), $0) }, uniquingKeysWith: { first, _ in first })
        grid.title = { lookup[$0].map(title) ?? "\($0)" }
        let binding = $reopen
        grid.setReopen = { binding.wrappedValue = $0 }
        return content
            .navigationDestination(isPresented: Binding(get: { reopen != nil },
                                                        set: { if !$0 { reopen = nil } })) {
                if let reopen, let item = lookup[reopen] {
                    destination(item)
                        .catchablePage(reopen, in: grid)
                        .onAppear {
                            grid.pendingID = nil
                            TouchLog.log("reopened album page APPEAR \(title(item))")
                        }
                        .onDisappear { TouchLog.log("reopened album page DISAPPEAR \(title(item))") }
                }
            }
    }
}
