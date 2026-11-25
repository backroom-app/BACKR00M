import SwiftUI
import UIKit

@MainActor
final class AlbumZoomGrid {
    private final class WeakView {
        weak var view: UIView?
        init(_ view: UIView) { self.view = view }
    }

    private struct PreparedPage {
        let albumID: String
        let host: AlbumPageHost
    }

    private var anchors: [String: WeakView] = [:]
    private var prepared: PreparedPage?
    fileprivate weak var probe: UIViewController?

    fileprivate func register(_ view: UIView, for id: String) {
        if anchors[id]?.view !== view { anchors[id] = WeakView(view) }
    }

    fileprivate func touchDown(_ album: LocalAlbum) {
        AlbumBackdropBlur.prepare(album.artworkURL)
        if let url = album.artworkURL { ArtworkView.warmFile(url, size: ArtworkView.albumHeaderSide) }
    }

    fileprivate func touchHeldStill(_ album: LocalAlbum) {
        guard prepared?.albumID != album.id, let nav = probe?.navigationController else { return }
        discardPrepared()
        let started = CFAbsoluteTimeGetCurrent()
        #if DEBUG
        AlbumDrawClock.tileTapped()
        #endif
        let host = makeHost(album, nav: nav, builtBeforeOpen: true)
        host.layOutBehind(nav)
        prepared = PreparedPage(albumID: album.id, host: host)
        #if DEBUG
        TouchLog.log(String(format: "album prepared on touch-down %.1f %@", (CFAbsoluteTimeGetCurrent() - started) * 1000, album.title))
        #endif
    }

    fileprivate func touchMoved() {
        discardPrepared()
    }

    private func discardPrepared() {
        guard prepared != nil else { return }
        #if DEBUG
        AlbumDrawClock.cancel()
        TouchLog.log("album prepared page dropped")
        #endif
        prepared = nil
    }

    func open(_ album: LocalAlbum) {
        guard let nav = probe?.navigationController else {
            discardPrepared()
            return TouchLog.log("album push nav found=false")
        }
        let ready = prepared?.albumID == album.id ? prepared?.host : nil
        if ready == nil {
            discardPrepared()
            #if DEBUG
            AlbumDrawClock.tileTapped()
            #endif
            AlbumBackdropBlur.prepare(album.artworkURL)
        }
        prepared = nil
        #if DEBUG
        TouchLog.log("album tile tapped \(album.title)")
        TouchLog.log("album push used prepared=\(ready != nil)")
        #endif
        TouchLog.log("album push during transition=\(nav.transitionCoordinator != nil)")
        AlbumPageNavigator(nav: nav).push(ready ?? makeHost(album, nav: nav))
        noteAlbumDraw("tap end")
    }

    private func makeHost(_ album: LocalAlbum, nav: UINavigationController, builtBeforeOpen: Bool = false) -> AlbumPageHost {
        let id = album.id
        let title = album.title
        let page = LocalAlbumView(album: album)
            .environment(\.albumBuiltBeforeOpen, builtBeforeOpen)
            .onAppear { LaunchProbe.signposter.emitEvent("album push started") }
            .onAppear { TouchLog.log("album page APPEAR \(title)") }
            .onDisappear { TouchLog.log("album page DISAPPEAR \(title)") }
        return AlbumPageNavigator(nav: nav).makeHost(page) { [self] in
            let view = self.anchors[id]?.view
            noteAlbumDraw("zoom source asked")
            #if DEBUG
            TouchLog.log("zoom source \(title) found=\(view != nil) inWindow=\(view?.window != nil) size=\(Int(view?.bounds.width ?? -1))x\(Int(view?.bounds.height ?? -1)) subviews=\(view?.subviews.count ?? -1) anchors=\(self.anchors.count)")
            #endif
            return view
        }
    }
}

@MainActor
struct AlbumPageNavigator {
    weak var nav: UINavigationController?

    func push<Page: View>(_ page: Page, zoomSource: (@MainActor () -> UIView?)? = nil) {
        push(makeHost(page, zoomSource: zoomSource))
    }

    func push(_ host: AlbumPageHost) {
        guard let nav else { return }
        noteAlbumDraw("push start")
        nav.pushViewController(host, animated: true)
        noteAlbumDraw("push returned")
    }

    func makeHost<Page: View>(_ page: Page, zoomSource: (@MainActor () -> UIView?)? = nil) -> AlbumPageHost {
        let ref = AlbumPageHostRef()
        let closer = AlbumPageCloser { [weak nav, ref] in
            guard let nav, let host = ref.host, let index = nav.viewControllers.firstIndex(of: host), index > 0 else { return }
            nav.popToViewController(nav.viewControllers[index - 1], animated: true)
        }
        let host = AlbumPageHost(rootView: AnyView(page
            .tint(nil)
            .environment(\.albumPageNavigator, self)
            .environment(\.albumPageCloser, closer)
            .environment(\.albumOpensWithZoom, zoomSource != nil)))
        ref.host = host
        noteAlbumDraw("host init")
        if let zoomSource {
            host.preferredTransition = .zoom { _ in zoomSource() }
        }
        return host
    }
}

@MainActor
private final class AlbumPageHostRef {
    weak var host: UIViewController?
}

final class AlbumPageHost: UIHostingController<AnyView> {
    func layOutBehind(_ nav: UINavigationController) {
        let outer = nav.view.safeAreaInsets
        let inner = nav.topViewController?.view.safeAreaInsets ?? outer
        additionalSafeAreaInsets = UIEdgeInsets(top: max(0, inner.top - outer.top),
                                                left: max(0, inner.left - outer.left),
                                                bottom: max(0, inner.bottom - outer.bottom),
                                                right: max(0, inner.right - outer.right))
        view.frame = nav.view.bounds
        nav.view.insertSubview(view, at: 0)
        view.layoutIfNeeded()
        noteAlbumDraw("laid out behind")
        view.removeFromSuperview()
    }

    #if DEBUG
    deinit {
        MainActor.assumeIsolated { noteAlbumDraw("old page freed") }
    }
    #endif

    override func viewDidLoad() {
        super.viewDidLoad()
        noteAlbumDraw("host viewDidLoad")
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        noteAlbumDraw("host willAppear")
        setTakesTaps(true)
    }

    override func viewIsAppearing(_ animated: Bool) {
        super.viewIsAppearing(animated)
        additionalSafeAreaInsets = .zero
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        noteAlbumDraw("host didAppear")
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        noteAlbumDraw("old page gone")
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        guard isMovingFromParent else { return }
        noteAlbumDraw("old page closing")
        setTakesTaps(false)
        transitionCoordinator?.notifyWhenInteractionChanges { [weak self] context in
            if context.isCancelled { self?.setTakesTaps(true) }
        }
    }

    private func setTakesTaps(_ takes: Bool) {
        guard view.isUserInteractionEnabled != takes else { return }
        view.isUserInteractionEnabled = takes
        #if DEBUG
        TouchLog.log("album page takes taps=\(takes)")
        #endif
    }
}

struct AlbumPageCloser {
    let close: @MainActor () -> Void
}

extension EnvironmentValues {
    @Entry var albumPageNavigator: AlbumPageNavigator?
    @Entry var albumPageCloser: AlbumPageCloser?
    @Entry var albumOpensWithZoom = false
    @Entry var albumBuiltBeforeOpen = false
}

@propertyWrapper
struct AlbumPageDismiss: DynamicProperty {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.albumPageCloser) private var closer

    var wrappedValue: AlbumPageDismissAction { AlbumPageDismissAction(dismiss: dismiss, closer: closer) }
}

struct AlbumPageDismissAction {
    let dismiss: DismissAction
    let closer: AlbumPageCloser?

    @MainActor func callAsFunction() {
        if let closer { closer.close() } else { dismiss() }
    }
}

struct AlbumPageLink<Destination: View, Label: View>: View {
    @ViewBuilder let destination: () -> Destination
    @ViewBuilder let label: () -> Label
    @Environment(\.albumPageNavigator) private var navigator

    var body: some View {
        if let navigator {
            Button { navigator.push(destination()) } label: { label() }
        } else {
            NavigationLink(destination: destination, label: label)
        }
    }
}

extension View {
    @ViewBuilder
    func albumZoomSource(_ album: LocalAlbum, in grid: AlbumZoomGrid?, side: CGFloat) -> some View {
        if let grid {
            AlbumZoomSource(id: album.id, grid: grid, content: self)
                .frame(width: side, height: side)
                .overlay {
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture { grid.open(album) }
                }
        } else {
            self
        }
    }

    @ViewBuilder
    func albumZoomTap(_ album: LocalAlbum, in grid: AlbumZoomGrid?) -> some View {
        if let grid {
            contentShape(Rectangle())
                .onTapGesture { grid.open(album) }
                .gesture(AlbumTileTouch(album: album, grid: grid))
        } else {
            self
        }
    }

    func albumZoomProbe(_ grid: AlbumZoomGrid) -> some View {
        background(AlbumZoomProbe(grid: grid).frame(width: 0, height: 0))
    }

    func albumPageDestination<Item: Hashable, Page: View>(
        item: Binding<Item?>,
        @ViewBuilder page: @escaping (Item) -> Page
    ) -> some View {
        modifier(AlbumPageDestination(item: item, page: page))
    }
}

private struct AlbumPageDestination<Item: Hashable, Page: View>: ViewModifier {
    @Binding var item: Item?
    let page: (Item) -> Page
    @Environment(\.albumPageNavigator) private var navigator

    func body(content: Content) -> some View {
        if let navigator {
            content.onChange(of: item) { _, next in
                guard let next else { return }
                item = nil
                navigator.push(page(next))
            }
        } else {
            content.navigationDestination(item: $item, destination: page)
        }
    }
}

private struct AlbumTileTouch: UIGestureRecognizerRepresentable {
    let album: LocalAlbum
    let grid: AlbumZoomGrid

    func makeCoordinator(converter: CoordinateSpaceConverter) -> Coordinator { Coordinator() }

    func makeUIGestureRecognizer(context: Context) -> Recognizer {
        let recognizer = Recognizer()
        recognizer.delegate = context.coordinator
        recognizer.cancelsTouchesInView = false
        recognizer.delaysTouchesEnded = false
        update(recognizer)
        return recognizer
    }

    func updateUIGestureRecognizer(_ recognizer: Recognizer, context: Context) {
        update(recognizer)
    }

    private func update(_ recognizer: Recognizer) {
        recognizer.onDown = { [album, grid] in grid.touchDown(album) }
        recognizer.onStill = { [album, grid] in grid.touchHeldStill(album) }
        recognizer.onMoved = { [grid] in grid.touchMoved() }
    }

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        func gestureRecognizer(_ gesture: UIGestureRecognizer,
                               shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool { true }
    }

    final class Recognizer: UIGestureRecognizer {
        private static let stillSlop: CGFloat = 4
        private static let moveSlop: CGFloat = 10
        private static let stillFrames = 2

        var onDown: @MainActor () -> Void = {}
        var onStill: @MainActor () -> Void = {}
        var onMoved: @MainActor () -> Void = {}
        private var start: CGPoint?
        private var farthest: CGFloat = 0
        private var frames = 0
        private var prepared = false
        private var link: CADisplayLink?

        override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
            guard start == nil, let touch = touches.first, touches.count == 1 else {
                return finish(moved: prepared)
            }
            start = touch.location(in: view)
            onDown()
            let link = CADisplayLink(target: self, selector: #selector(tick))
            link.add(to: .main, forMode: .common)
            self.link = link
        }

        override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent) {
            guard let start, let point = touches.first?.location(in: view) else { return }
            farthest = max(farthest, hypot(point.x - start.x, point.y - start.y))
            if farthest > Self.stillSlop { stopWatching() }
            if farthest > Self.moveSlop { finish(moved: true) }
        }

        override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent) {
            finish(moved: false)
        }

        override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent) {
            finish(moved: true)
        }

        override func reset() {
            super.reset()
            stopWatching()
            start = nil
            farthest = 0
            prepared = false
        }

        @objc private func tick() {
            frames += 1
            guard frames >= Self.stillFrames else { return }
            stopWatching()
            guard start != nil, farthest <= Self.stillSlop else { return }
            prepared = true
            onStill()
        }

        private func stopWatching() {
            link?.invalidate()
            link = nil
            frames = 0
        }

        private func finish(moved: Bool) {
            if moved && prepared { onMoved() }
            stopWatching()
            if state == .possible { state = .failed }
        }
    }
}

private struct AlbumZoomSource<Content: View>: UIViewRepresentable {
    let id: String
    let grid: AlbumZoomGrid
    let content: Content

    func makeUIView(context: Context) -> UIView {
        let container = UIView()
        container.isUserInteractionEnabled = false
        container.clipsToBounds = true
        let hosted = configuration(context).makeContentView()
        hosted.frame = container.bounds
        hosted.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        container.addSubview(hosted)
        grid.register(container, for: id)
        return container
    }

    func updateUIView(_ container: UIView, context: Context) {
        (container.subviews.first as? UIContentView)?.configuration = configuration(context)
        grid.register(container, for: id)
    }

    private func configuration(_ context: Context) -> UIHostingConfiguration<some View, EmptyView> {
        UIHostingConfiguration {
            content.environment(\.colorScheme, context.environment.colorScheme)
        }
        .margins(.all, 0)
    }
}

private struct AlbumZoomProbe: UIViewControllerRepresentable {
    let grid: AlbumZoomGrid

    func makeUIViewController(context: Context) -> ProbeController {
        let probe = ProbeController()
        grid.probe = probe
        return probe
    }

    func updateUIViewController(_ probe: ProbeController, context: Context) {
        grid.probe = probe
    }

    final class ProbeController: UIViewController {
        override func loadView() {
            let view = UIView()
            view.isUserInteractionEnabled = false
            self.view = view
        }
    }
}
