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

    @discardableResult
    func cover<Page: View>(
        id: String,
        page: Page,
        onClosed: @escaping @MainActor () -> Void
    ) -> Bool {
        guard let from = probe?.navigationController ?? probe else {
            TouchLog.log("zoom cover presenter found=false")
            return false
        }
        let host = ZoomCoverHost(rootView: AnyView(EmptyView()))
        let closer = AlbumPageCloser(
            close: { [weak host] in host?.dismiss(animated: true) },
            follow: { [weak host] moved in host?.follow(moved) },
            release: { [weak host] closes in host?.release(closes: closes) }
        )
        host.rootView = AnyView(page.tint(nil).environment(\.albumPageCloser, closer))
        host.onClosed = onClosed
        let zoom = anchors[id]?.view?.window != nil
        host.grow = ZoomCoverGrow { [weak self] in self?.anchors[id]?.view }
        host.transitioningDelegate = host.grow
        host.modalPresentationStyle = .overFullScreen
        from.present(host, animated: true)
        return zoom
    }

    private func makeHost(_ album: LocalAlbum, nav: UINavigationController, builtBeforeOpen: Bool = false) -> AlbumPageHost {
        let id = album.id
        let title = album.title
        let page = LocalAlbumView(album: album)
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

@MainActor
final class AlbumPageActivity {
    private(set) var isShown = true
    var onResume: (@MainActor () -> Void)?

    func pause() {
        isShown = false
    }

    func resume() {
        guard !isShown else { return }
        isShown = true
        onResume?()
    }
}

@MainActor
final class AlbumPageRetirement {
    static let shared = AlbumPageRetirement()

    private static let quietSeconds: CFTimeInterval = 0.6
    private static let mostWaiting = 3

    private var pages: [UIViewController] = []
    private var lastActivity: CFTimeInterval = 0
    private var observer: CFRunLoopObserver?
    private weak var nav: UINavigationController?
    private let touches = TouchWatcher()

    func follow(_ nav: UINavigationController) {
        self.nav = nav
        noteActivity()
        if let window = nav.view.window, touches.view !== window {
            touches.view?.removeGestureRecognizer(touches)
            window.addGestureRecognizer(touches)
        }
    }

    func noteActivity() {
        lastActivity = CACurrentMediaTime()
    }

    func retire(_ page: UIViewController) {
        guard !pages.contains(where: { $0 === page }) else { return }
        pages.append(page)
        noteActivity()
        watchIdle()
    }

    private func watchIdle() {
        guard observer == nil else { return }
        let observer = CFRunLoopObserverCreateWithHandler(nil, CFRunLoopActivity.beforeWaiting.rawValue, true, 0) { [weak self] _, _ in
            MainActor.assumeIsolated { self?.idle() }
        }
        CFRunLoopAddObserver(CFRunLoopGetMain(), observer, .defaultMode)
        self.observer = observer
    }

    private func stopWatching() {
        guard let observer else { return }
        CFRunLoopObserverInvalidate(observer)
        self.observer = nil
    }

    private func idle() {
        guard !pages.isEmpty else { return stopWatching() }
        guard !touches.isDown, nav?.transitionCoordinator == nil else { return noteActivity() }
        let quiet = CACurrentMediaTime() - lastActivity >= Self.quietSeconds
        guard quiet || pages.count > Self.mostWaiting else { return }
        let page = pages.removeFirst()
        #if DEBUG
        TouchLog.log("album page released idle \((page as? AlbumPageHost)?.name ?? "") waiting \(pages.count)")
        #endif
        _ = page
        if pages.isEmpty { stopWatching() }
    }

    private final class TouchWatcher: UIGestureRecognizer {
        private(set) var isDown = false

        init() {
            super.init(target: nil, action: nil)
            cancelsTouchesInView = false
            delaysTouchesBegan = false
            delaysTouchesEnded = false
        }

        override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
            isDown = true
            AlbumPageRetirement.shared.noteActivity()
        }

        override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent) {
            settle(event)
        }

        override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent) {
            settle(event)
        }

        override func reset() {
            super.reset()
            isDown = false
        }

        override func canPrevent(_ preventedGestureRecognizer: UIGestureRecognizer) -> Bool { false }
        override func canBePrevented(by preventingGestureRecognizer: UIGestureRecognizer) -> Bool { false }

        private func settle(_ event: UIEvent) {
            let open = event.allTouches?.contains { $0.phase != .ended && $0.phase != .cancelled } ?? false
            guard !open else { return }
            isDown = false
            AlbumPageRetirement.shared.noteActivity()
            state = .failed
        }
    }
}

final class AlbumPageHost: UIHostingController<AnyView> {
    private static var landedBarHeight: CGFloat?
    private static var measuredBarHeight: (width: CGFloat, height: CGFloat)?

    var name = ""
    var drawGeneration = 0
    var activity: AlbumPageActivity?
    var onClosed: ((AlbumPageHost) -> Void)?
    private var reopening = false
    #if DEBUG
    private var behindInsets = UIEdgeInsets.zero
    private var layoutStartedAt: CFAbsoluteTime = 0
    #endif

    static func insetsInStack(_ nav: UINavigationController) -> UIEdgeInsets {
        let outer = nav.view.safeAreaInsets
        guard !nav.isNavigationBarHidden else { return outer }
        let barTop = max(outer.top, nav.navigationBar.frame.minY)
        let barHeight = landedBarHeight ?? inlineBarHeight(width: nav.view.bounds.width)
        return UIEdgeInsets(top: max(outer.top, barTop + barHeight), left: outer.left, bottom: outer.bottom, right: outer.right)
    }

    private static func inlineBarHeight(width: CGFloat) -> CGFloat {
        if let measured = measuredBarHeight, measured.width == width { return measured.height }
        let bar = UINavigationBar()
        bar.prefersLargeTitles = false
        let item = UINavigationItem(title: "")
        item.largeTitleDisplayMode = .never
        bar.items = [item]
        let height = bar.sizeThatFits(CGSize(width: width, height: .greatestFiniteMagnitude)).height
        measuredBarHeight = (width, height)
        return height
    }

    #if DEBUG
    private static func describe(_ insets: UIEdgeInsets, _ size: CGSize) -> String {
        String(format: "top %.1f bottom %.1f left %.1f right %.1f size %.0fx%.0f",
               insets.top, insets.bottom, insets.left, insets.right, size.width, size.height)
    }

    private static func insetsText(_ insets: UIEdgeInsets) -> String {
        String(format: "t%.1f b%.1f l%.1f r%.1f", insets.top, insets.bottom, insets.left, insets.right)
    }
    #endif

    func layOutBehind(_ nav: UINavigationController) {
        let outer = nav.view.safeAreaInsets
        let inner = Self.insetsInStack(nav)
        additionalSafeAreaInsets = UIEdgeInsets(top: max(0, inner.top - outer.top),
                                                left: max(0, inner.left - outer.left),
                                                bottom: max(0, inner.bottom - outer.bottom),
                                                right: max(0, inner.right - outer.right))
        view.frame = nav.view.bounds
        nav.view.insertSubview(view, at: 0)
        view.layoutIfNeeded()
        #if DEBUG
        behindInsets = view.safeAreaInsets
        TouchLog.log("album safe area behind \(Self.describe(view.safeAreaInsets, view.bounds.size))")
        #endif
        noteAlbumDraw("laid out behind")
        view.removeFromSuperview()
        additionalSafeAreaInsets = .zero
    }

    func prepareReopen() {
        reopening = true
        guard let list = Self.firstScrollView(in: view) else { return }
        let top = -list.adjustedContentInset.top
        guard list.contentOffset.y != top else { return }
        list.setContentOffset(CGPoint(x: list.contentOffset.x, y: top), animated: false)
    }

    private static func firstScrollView(in root: UIView) -> UIScrollView? {
        var queue = [root]
        while !queue.isEmpty {
            let next = queue.removeFirst()
            if let scroll = next as? UIScrollView { return scroll }
            queue.append(contentsOf: next.subviews)
        }
        return nil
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
        #if DEBUG
        AlbumOpenClock.willAppear()
        #endif
        setTakesTaps(true)
        activity?.resume()
    }

    private func yieldPageSwipesToBackEdge() {
        guard let nav = navigationController else { return }
        var edges: [UIGestureRecognizer] = nav.interactivePopGestureRecognizer.map { [$0] } ?? []
        var ancestor: UIView? = view
        while let current = ancestor {
            for gesture in current.gestureRecognizers ?? [] where gesture is UIScreenEdgePanGestureRecognizer && !edges.contains(gesture) {
                edges.append(gesture)
            }
            ancestor = current.superview
        }
        var swipes: [UIGestureRecognizer] = []
        var queue: [UIView] = [view]
        while !queue.isEmpty {
            let next = queue.removeFirst()
            swipes += (next.gestureRecognizers ?? []).filter { $0 is HorizontalPageSwipe.LostSwipeLoggingPan }
            queue.append(contentsOf: next.subviews)
        }
        for swipe in swipes {
            for edge in edges { swipe.require(toFail: edge) }
        }
        #if DEBUG
        TouchLog.log("album page \(name) page swipes \(swipes.count) wait for back edge swipes \(edges.count)")
        #endif
    }

    override func viewIsAppearing(_ animated: Bool) {
        super.viewIsAppearing(animated)
        noteAlbumDraw("host isAppearing")
        #if DEBUG
        let inStack = Self.describe(view.safeAreaInsets, view.bounds.size)
        noteAlbumDraw("safe area in stack \(inStack)")
        TouchLog.log("album safe area in stack \(inStack)")
        #endif
    }

    override func viewSafeAreaInsetsDidChange() {
        super.viewSafeAreaInsetsDidChange()
        guard navigationController != nil else { return }
        noteAlbumDraw("safe area changed in stack")
    }

    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        guard navigationController != nil else { return }
        noteAlbumDraw("layout start in stack")
        #if DEBUG
        layoutStartedAt = CFAbsoluteTimeGetCurrent()
        #endif
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        guard navigationController != nil else { return }
        noteAlbumDraw("layout done in stack")
        #if DEBUG
        if AlbumOpenClock.active, layoutStartedAt > 0 {
            TouchLog.log("album open stack relayout \(AlbumOpenClock.ms(layoutStartedAt))ms safe behind=\(Self.insetsText(behindInsets)) stack=\(Self.insetsText(view.safeAreaInsets))")
        }
        layoutStartedAt = 0
        #endif
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        noteAlbumDraw("host didAppear")
        #if DEBUG
        AlbumOpenClock.finished()
        #endif
        AlbumPageRetirement.shared.noteActivity()
        yieldPageSwipesToBackEdge()
        if let nav = navigationController, !nav.isNavigationBarHidden {
            let barTop = max(nav.view.safeAreaInsets.top, nav.navigationBar.frame.minY)
            Self.landedBarHeight = view.safeAreaInsets.top - barTop
        }
        if reopening {
            reopening = false
            noteAlbumArrived(generation: drawGeneration)
        }
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        noteAlbumDraw("old page gone \(name)")
        AlbumPageRetirement.shared.noteActivity()
        guard isMovingFromParent else { return }
        if let onClosed { onClosed(self) } else { AlbumPageRetirement.shared.retire(self) }
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        guard isMovingFromParent else { return }
        noteAlbumDraw("old page closing")
        view.endEditing(true)
        setTakesTaps(false)
        activity?.pause()
        transitionCoordinator?.notifyWhenInteractionChanges { [weak self] context in
            guard context.isCancelled else { return }
            self?.setTakesTaps(true)
            self?.activity?.resume()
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

final class ZoomCoverGrow: NSObject, UIViewControllerTransitioningDelegate, UIViewControllerAnimatedTransitioning {
    private let source: @MainActor () -> UIView?
    private var presenting = true

    init(source: @escaping @MainActor () -> UIView?) {
        self.source = source
    }

    func animationController(forPresented presented: UIViewController, presenting: UIViewController, source: UIViewController) -> UIViewControllerAnimatedTransitioning? {
        self.presenting = true
        return self
    }

    func animationController(forDismissed dismissed: UIViewController) -> UIViewControllerAnimatedTransitioning? {
        presenting = false
        return self
    }

    func transitionDuration(using transitionContext: UIViewControllerContextTransitioning?) -> TimeInterval { 0.42 }

    func animateTransition(using context: UIViewControllerContextTransitioning) {
        let key: UITransitionContextViewKey = presenting ? .to : .from
        guard let page = context.view(forKey: key) else {
            context.completeTransition(!context.transitionWasCancelled)
            return
        }
        if presenting {
            page.frame = context.finalFrame(for: context.viewController(forKey: .to)!)
            context.containerView.addSubview(page)
        }
        let shrunk = shrunkTransform(for: page, in: context.containerView)
        let opening = presenting
        if opening {
            page.transform = shrunk
            page.alpha = 0
        }
        let animator = UIViewPropertyAnimator(duration: transitionDuration(using: context), dampingRatio: opening ? 0.86 : 1)
        animator.addAnimations {
            page.transform = opening ? .identity : shrunk
            page.alpha = opening ? 1 : 0
        }
        animator.addCompletion { _ in
            page.transform = .identity
            if !opening { page.removeFromSuperview() }
            context.completeTransition(!context.transitionWasCancelled)
        }
        animator.startAnimation()
    }

    static func followTransform(moved: CGSize, width: CGFloat) -> CGAffineTransform {
        let progress = min(max(moved.width / max(width, 1), 0), 1)
        let scale = 1 - 0.3 * progress
        return CGAffineTransform(translationX: max(0, moved.width) * 0.7, y: moved.height * 0.4).scaledBy(x: scale, y: scale)
    }

    func shrunkTransform(for page: UIView, in container: UIView) -> CGAffineTransform {
        let bounds = page.bounds
        guard let anchor = source(), anchor.window != nil, bounds.width > 0, bounds.height > 0 else {
            return CGAffineTransform(scaleX: 0.9, y: 0.9)
        }
        let target = anchor.convert(anchor.bounds, to: container)
        let scale = max(target.width / bounds.width, target.height / bounds.height, 0.05)
        let center = CGPoint(x: page.frame.midX, y: page.frame.midY)
        return CGAffineTransform(translationX: target.midX - center.x, y: target.midY - center.y).scaledBy(x: scale, y: scale)
    }
}

final class ZoomCoverHost: UIHostingController<AnyView> {
    var onClosed: (@MainActor () -> Void)?
    var grow: ZoomCoverGrow?

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        guard isBeingDismissed else { return }
        view.endEditing(true)
    }

    func follow(_ moved: CGSize) {
        view.layer.cornerCurve = .continuous
        view.layer.cornerRadius = min(44, max(0, moved.width) * 0.3)
        view.layer.masksToBounds = true
        view.transform = ZoomCoverGrow.followTransform(moved: moved, width: view.bounds.width)
    }

    func release(closes: Bool) {
        guard closes else {
            let back = UIViewPropertyAnimator(duration: 0.35, dampingRatio: 0.85) {
                self.view.transform = .identity
                self.view.layer.cornerRadius = 0
            }
            back.addCompletion { _ in self.view.layer.masksToBounds = false }
            back.startAnimation()
            return
        }
        view.endEditing(true)
        let shrunk: CGAffineTransform
        if let grow, let container = view.superview {
            let current = view.transform
            view.transform = .identity
            shrunk = grow.shrunkTransform(for: view, in: container)
            view.transform = current
        } else {
            shrunk = CGAffineTransform(scaleX: 0.5, y: 0.5)
        }
        let away = UIViewPropertyAnimator(duration: 0.36, dampingRatio: 1) {
            self.view.transform = shrunk
            self.view.alpha = 0
        }
        away.addCompletion { _ in self.dismiss(animated: false) }
        away.startAnimation()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        TouchLog.log("zoom cover shown, page behind in window=\(presentingViewController?.view.window != nil)")
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        guard isBeingDismissed else { return }
        onClosed?()
        onClosed = nil
    }
}

struct AlbumPageCloser {
    let close: @MainActor () -> Void
    var follow: (@MainActor (CGSize) -> Void)?
    var release: (@MainActor (Bool) -> Void)?
}

extension EnvironmentValues {
    @Entry var albumPageNavigator: AlbumPageNavigator?
    @Entry var albumPageCloser: AlbumPageCloser?
    @Entry var albumPageActivity: AlbumPageActivity?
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

    var follows: Bool { closer?.follow != nil }

    @MainActor func follow(_ moved: CGSize) { closer?.follow?(moved) }

    @MainActor func release(closes: Bool) { closer?.release?(closes) }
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
    var fitsContent = false

    func sizeThatFits(_ proposal: ProposedViewSize, uiView container: UIView, context: Context) -> CGSize? {
        guard fitsContent, let hosted = container.subviews.first else { return nil }
        let room = CGSize(width: proposal.width ?? .greatestFiniteMagnitude, height: proposal.height ?? .greatestFiniteMagnitude)
        return hosted.sizeThatFits(room)
    }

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
