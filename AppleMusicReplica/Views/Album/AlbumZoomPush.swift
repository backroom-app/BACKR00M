import SwiftUI
import UIKit

#if DEBUG
@MainActor
enum AlbumOpenClock {
    static var downAt: CFAbsoluteTime = 0
    static var tapAt: CFAbsoluteTime = 0
    static var willAppearAt: CFAbsoluteTime = 0
    static var zoomSourceAt: CFAbsoluteTime = 0
    static var active = false

    static func ms(_ from: CFAbsoluteTime, _ to: CFAbsoluteTime = CFAbsoluteTimeGetCurrent()) -> String {
        String(format: "%.1f", (to - from) * 1000)
    }

    static func tapped() {
        tapAt = CFAbsoluteTimeGetCurrent()
        willAppearAt = 0
        zoomSourceAt = 0
        active = true
    }

    static func willAppear() {
        guard active, willAppearAt == 0 else { return }
        willAppearAt = CFAbsoluteTimeGetCurrent()
        TouchLog.log("album open tap->willAppear \(ms(tapAt, willAppearAt))ms")
        logZoomGap()
    }

    static func zoomSource() {
        guard active, zoomSourceAt == 0 else { return }
        zoomSourceAt = CFAbsoluteTimeGetCurrent()
        logZoomGap()
    }

    private static func logZoomGap() {
        guard willAppearAt > 0, zoomSourceAt > 0 else { return }
        TouchLog.log("album open willAppear->zoom source \(ms(willAppearAt, zoomSourceAt))ms")
    }

    static func finished() {
        active = false
    }
}
#endif

@MainActor
final class AlbumZoomGrid {
    private final class WeakView {
        weak var view: UIView?
        init(_ view: UIView) { self.view = view }
    }

    private struct KeptPage {
        let albumID: String
        let host: AlbumPageHost
    }

    private static let closedLimit = 2

    private var anchors: [String: WeakView] = [:]
    private var prepared: KeptPage?
    private var closed: [KeptPage] = []
    fileprivate weak var probe: UIViewController?

    fileprivate func register(_ view: UIView, for id: String) {
        if anchors[id]?.view !== view { anchors[id] = WeakView(view) }
    }

    fileprivate func touchDown(_ album: LocalAlbum) {
        #if DEBUG
        AlbumOpenClock.downAt = CFAbsoluteTimeGetCurrent()
        #endif
        AlbumBackdropBlur.prepare(album.artworkURL)
        if let url = album.artworkURL { ArtworkView.warmFile(url, size: ArtworkView.albumHeaderSide) }
    }

    fileprivate func touchHeldStill(_ album: LocalAlbum) {
        guard prepared?.albumID != album.id,
              !closed.contains(where: { $0.albumID == album.id }),
              let nav = probe?.navigationController else { return }
        discardPrepared()
        let started = CFAbsoluteTimeGetCurrent()
        #if DEBUG
        AlbumDrawClock.tileTapped()
        TouchLog.log("album open held-still \(AlbumOpenClock.ms(AlbumOpenClock.downAt, started))ms")
        #endif
        let host = makeHost(album, nav: nav, builtBeforeOpen: true)
        #if DEBUG
        let hosted = CFAbsoluteTimeGetCurrent()
        TouchLog.log("album open prepare host \(AlbumOpenClock.ms(started, hosted))ms")
        #endif
        host.layOutBehind(nav)
        #if DEBUG
        TouchLog.log("album open prepare layout \(AlbumOpenClock.ms(hosted))ms")
        #endif
        prepared = KeptPage(albumID: album.id, host: host)
        #if DEBUG
        TouchLog.log(String(format: "album prepared on touch-down %.1f %@", (CFAbsoluteTimeGetCurrent() - started) * 1000, album.title))
        #endif
    }

    fileprivate func touchMoved() {
        discardPrepared()
    }

    private func discardPrepared() {
        guard let page = prepared else { return }
        #if DEBUG
        AlbumDrawClock.cancel()
        TouchLog.log("album prepared page dropped")
        #endif
        prepared = nil
        AlbumPageRetirement.shared.retire(page.host)
    }

    private func takeClosed(_ albumID: String) -> AlbumPageHost? {
        guard let index = closed.firstIndex(where: { $0.albumID == albumID }) else { return nil }
        return closed.remove(at: index).host
    }

    private func keepClosed(_ host: AlbumPageHost, albumID: String) {
        if let older = takeClosed(albumID), older !== host { AlbumPageRetirement.shared.retire(older) }
        closed.append(KeptPage(albumID: albumID, host: host))
        while closed.count > Self.closedLimit {
            AlbumPageRetirement.shared.retire(closed.removeFirst().host)
        }
    }

    func open(_ album: LocalAlbum) {
        guard let nav = probe?.navigationController else {
            discardPrepared()
            return TouchLog.log("album push nav found=false")
        }
        #if DEBUG
        AlbumOpenClock.tapped()
        #endif
        let ready = prepared?.albumID == album.id ? prepared?.host : nil
        let reused = ready == nil ? takeClosed(album.id) : nil
        if ready == nil {
            discardPrepared()
            #if DEBUG
            AlbumDrawClock.tileTapped(generation: reused?.drawGeneration)
            #endif
            if reused == nil { AlbumBackdropBlur.prepare(album.artworkURL) }
        }
        prepared = nil
        #if DEBUG
        TouchLog.log("album tile tapped \(album.title)")
        TouchLog.log("album push used prepared=\(ready != nil)")
        if reused != nil { TouchLog.log("album page reused \(album.title)") }
        #endif
        TouchLog.log("album push during transition=\(nav.transitionCoordinator != nil)")
        reused?.prepareReopen()
        AlbumPageNavigator(nav: nav).push(ready ?? reused ?? makeHost(album, nav: nav))
        noteAlbumDraw("tap end")
    }

    @discardableResult
    func open<Page: View>(id: String, title: String, page: Page, onClosed: (@MainActor () -> Void)? = nil) -> Bool {
        guard let nav = probe?.navigationController else {
            TouchLog.log("album push nav found=false")
            return false
        }
        let zoom = anchors[id]?.view?.window != nil
        let host = makeHost(page, id: id, title: title, zoom: zoom)
        if let onClosed {
            host.onClosed = { closedHost in
                onClosed()
                AlbumPageRetirement.shared.retire(closedHost)
            }
        }
        AlbumPageNavigator(nav: nav).push(host)
        return zoom
    }

    var canCover: Bool { probe != nil }

    @discardableResult
    func cover<Page: View>(
        id: String,
        page: Page,
        onClosing: (@MainActor () -> Void)? = nil,
        onClosed: @escaping @MainActor () -> Void
    ) -> Bool {
        guard let from = probe?.navigationController ?? probe else {
            TouchLog.log("zoom cover presenter found=false")
            return false
        }
        let host = ZoomCoverHost(rootView: AnyView(EmptyView()))
        let closer = AlbumPageCloser(
            close: { [weak host] in host?.dismiss(animated: false) },
            follow: { [weak host] moved in host?.follow(moved) },
            release: { [weak host] closes in host?.release(closes: closes) }
        )
        host.rootView = AnyView(page.tint(nil).environment(\.albumPageCloser, closer))
        host.onClosed = onClosed
        host.onClosing = onClosing
        let zoom = anchors[id]?.view?.window != nil
        host.grow = ZoomCoverGrow { [weak self] in self?.anchors[id]?.view }
        host.modalPresentationStyle = .overFullScreen
        from.present(host, animated: false)
        return zoom
    }

    private func makeHost(_ album: LocalAlbum, nav: UINavigationController, builtBeforeOpen: Bool = false) -> AlbumPageHost {
        let id = album.id
        let title = album.title
        let page = AlbumVersionsPage(album: album)
            .environment(\.albumBuiltBeforeOpen, builtBeforeOpen)
            .onAppear { LaunchProbe.signposter.emitEvent("album push started") }
            .onAppear {
                TouchLog.log("album page APPEAR \(title)")
                noteAlbumDraw("page appear \(title)")
            }
            .onDisappear {
                TouchLog.log("album page DISAPPEAR \(title)")
                noteAlbumDraw("page disappear \(title)")
            }
        let host = makeHost(page, id: id, title: title, nav: nav)
        host.onClosed = { [weak self] closedHost in self?.keepClosed(closedHost, albumID: id) }
        #if DEBUG
        host.drawGeneration = AlbumDrawClock.generation
        #endif
        return host
    }

    private func makeHost<Page: View>(_ page: Page, id: String, title: String, nav: UINavigationController? = nil, zoom: Bool = true) -> AlbumPageHost {
        let anchorView: @MainActor () -> UIView? = { [weak self] in
            let view = self?.anchors[id]?.view
            noteAlbumDraw("zoom source asked")
            #if DEBUG
            AlbumOpenClock.zoomSource()
            #endif
            #if DEBUG
            TouchLog.log("zoom source \(title) found=\(view != nil) inWindow=\(view?.window != nil) size=\(Int(view?.bounds.width ?? -1))x\(Int(view?.bounds.height ?? -1)) subviews=\(view?.subviews.count ?? -1) anchors=\(self?.anchors.count ?? 0)")
            #endif
            return view
        }
        let source = zoom ? anchorView : nil
        return AlbumPageNavigator(nav: nav ?? probe?.navigationController).makeHost(page, name: title, zoomSource: source)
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
        #if DEBUG
        TouchLog.log("album push stack \(nav.viewControllers.count) closing \(nav.transitionCoordinator != nil) page \(host.name)")
        FrameHitchMeter.shared.markCommits(3)
        #endif
        AlbumPageRetirement.shared.follow(nav)
        noteAlbumDraw("push start")
        nav.pushViewController(host, animated: true)
        noteAlbumDraw("push returned")
    }

    func makeHost<Page: View>(_ page: Page, name: String = "", zoomSource: (@MainActor () -> UIView?)? = nil) -> AlbumPageHost {
        let ref = AlbumPageHostRef()
        let closer = AlbumPageCloser(close: { [weak nav, ref] in
            guard let nav, let host = ref.host, let index = nav.viewControllers.firstIndex(of: host), index > 0 else { return }
            nav.popToViewController(nav.viewControllers[index - 1], animated: true)
        })
        let activity = AlbumPageActivity()
        let host = AlbumPageHost(rootView: AnyView(page
            .tint(nil)
            .environment(\.albumPageNavigator, self)
            .environment(\.albumPageCloser, closer)
            .environment(\.albumPageActivity, activity)
            .environment(\.albumOpensWithZoom, zoomSource != nil)))
        host.activity = activity
        host.name = name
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

extension View {
    @ViewBuilder
    func albumZoomAnchor(id: String, in grid: AlbumZoomGrid?, side: CGFloat) -> some View {
        if let grid {
            AlbumZoomSource(id: id, grid: grid, content: self)
                .frame(width: side, height: side)
        } else {
            self
        }
    }

    func albumZoomAnchor(id: String, in grid: AlbumZoomGrid) -> some View {
        AlbumZoomSource(id: id, grid: grid, content: self, fitsContent: true)
    }

    @ViewBuilder
    func albumZoomSource(_ album: LocalAlbum, in grid: AlbumZoomGrid?, side: CGFloat) -> some View {
        if let grid {
            albumZoomAnchor(id: album.id, in: grid, side: side)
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
        private var caughtScroll = false
        private weak var touchView: UIView?
        private var link: CADisplayLink?

        override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
            guard start == nil, let touch = touches.first, touches.count == 1 else {
                return finish(moved: prepared)
            }
            start = touch.location(in: view)
            touchView = touch.view
            caughtScroll = scrolling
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
            caughtScroll = false
            touchView = nil
        }

        @objc private func tick() {
            frames += 1
            guard frames >= Self.stillFrames else { return }
            stopWatching()
            guard start != nil, farthest <= Self.stillSlop, !caughtScroll, !scrolling else { return }
            prepared = true
            onStill()
        }

        private var scrolling: Bool {
            Self.scrolls(touchView) || Self.scrolls(view)
        }

        private static func scrolls(_ view: UIView?) -> Bool {
            var scroll = (view as? UIScrollView) ?? view?.enclosingScrollView
            while let current = scroll {
                if current.isDecelerating || current.isDragging { return true }
                scroll = current.enclosingScrollView
            }
            return false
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
    var fitsContent = false

    func sizeThatFits(_ proposal: ProposedViewSize, uiView container: UIView, context: Context) -> CGSize? {
        guard fitsContent, let hosted = container.subviews.first else { return nil }
        let room = CGSize(width: proposal.width ?? .greatestFiniteMagnitude, height: proposal.height ?? .greatestFiniteMagnitude)
        return hosted.sizeThatFits(room)
    }

    func makeUIView(context: Context) -> UIView {
        let container = UIView()
        container.isUserInteractionEnabled = false
        container.clipsToBounds = !fitsContent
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
