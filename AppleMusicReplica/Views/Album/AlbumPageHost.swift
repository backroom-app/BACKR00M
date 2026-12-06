import SwiftUI
import UIKit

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
