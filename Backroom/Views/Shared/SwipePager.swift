import SwiftUI
import TipKit

struct PagerProgress: Equatable {
    var neighbor: Int?
    var fraction: CGFloat = 0

    func blend(on page: Int, _ value: (Int) -> CGFloat) -> CGFloat {
        let here = value(page)
        guard let neighbor else { return here }
        return here + (value(neighbor) - here) * fraction
    }
}

private final class PagerHeight {
    var fraction: CGFloat = 0
    var reported: PagerProgress?
}

final class PagerGate {
    var open = true
}

struct SwipePager<Page: View>: View {
    let count: Int
    @Binding var page: Int
    var axis: Axis = .horizontal
    var enabled = true
    var dots = false
    var cards = false
    var background: ((Int) -> AnyView)? = nil
    var onProgress: (PagerProgress) -> Void = { _ in }
    var onSlide: (PageTitleSwipe.Slide) -> Void = { _ in }
    @ViewBuilder let content: (Int) -> Page

    @State private var height = PagerHeight()
    @State private var heightDriver = FrameDriver()
    @State private var swipe = PageSwipeState()
    @State private var shown = PagerProgress()
    @State private var pageHeight: CGFloat = 0
    @State private var gate = PagerGate()

    private var neighborIndex: Int? { swipe.neighbor }

    private var builtPages: [Int] {
        PagerPages.built(around: page, count: count)
    }

    private var shownPage: Int {
        PagerPages.shown(page, count: count)
    }

    private func swipeChanged(_ dx: CGFloat) {
        guard enabled, swipe.dragging || gate.open else { return }
        if !swipe.dragging { PageSwipeHaptic.prepare() }
        if swipe.grab(dx: dx, index: page, count: count, onLand: land) { PageSwipeHaptic.fire() }
        heightDriver.stop()
        setHeight(swipe.drag.pageWidth > 0 ? min(1, abs(swipe.drag.dragX) / swipe.drag.pageWidth) : 0)
        slide()
    }

    private func slide() {
        onSlide(PageTitleSwipe.Slide(neighbor: swipe.neighbor, drag: swipe.drag))
    }

    private func setHeight(_ fraction: CGFloat) {
        height.fraction = fraction
        report()
    }

    private func report() {
        let progress = PagerProgress(neighbor: swipe.neighbor, fraction: height.fraction)
        guard progress != height.reported else { return }
        height.reported = progress
        if background != nil { shown = progress }
        onProgress(progress)
    }

    private func land(_ target: Int) {
        heightDriver.stop()
        page = target
        setHeight(0)
    }

    private func hasPage(toward speed: CGFloat) -> Bool {
        PageSwipeStart.hasPage(toward: speed, index: page, count: count)
    }

    private func swipeEnded(_ velocity: CGFloat) {
        guard swipe.dragging else { return }
        let index = page
        let (target, haptic) = swipe.release(velocity: velocity, index: index, count: count,
                                             onFrame: slide, onLand: land)
        if haptic { PageSwipeHaptic.fire() }
        heightDriver.run(from: height.fraction, to: target == index ? 0 : 1, duration: target == index ? 0.3 : 0.2) { setHeight($0) }
    }

    private func holdMidSwipeForCapture() {
        #if DEBUG
        let share = Double(ProcessInfo.processInfo.environment["AMR_HOLD_PAGER"] ?? "") ?? 0
        guard cards, share > 0, !swipe.dragging, swipe.drag.pageWidth > 0 else { return }
        swipeChanged(-swipe.drag.pageWidth * share)
        #endif
    }

    var body: some View {
        ZStack {
            ForEach(builtPages, id: \.self) { index in
                if cards {
                    content(index)
                        .environment(\.pagerShowsPage, index == shownPage)
                        .environment(\.pagerDrawsBackground, background != nil)
                        .environment(\.pagerGate, gate)
                        .allowsHitTesting(index == shownPage)
                        .modifier(PageCard(drag: swipe.drag, side: CGFloat(index - shownPage), height: pageHeight,
                                           towardPage: swipe.neighbor != nil))
                } else {
                    content(index)
                        .scrollBounceBehavior(axis == .vertical ? .basedOnSize : .automatic, axes: .vertical)
                        .allowsHitTesting(index == shownPage)
                        .pageSwipeShift(swipe, side: CGFloat(index - shownPage), axis: axis)
                }
            }
        }
        .clipShape(SidesOnlyClip())
        .background {
            if let background, count > 0 {
                ZStack {
                    background(shownPage)
                    if let neighbor = shown.neighbor, (0..<count).contains(neighbor) {
                        background(neighbor).opacity(shown.fraction)
                    }
                }
                .ignoresSafeArea()
            }
        }
        .tabBarFollowsShownPage(page)
        .pageSwipe(pageCount: count, axis: axis, rowsSwipe: cards, catching: { swipe.sliding }, hasPage: axis == .vertical ? { hasPage(toward: $0) } : nil,
                   onChanged: swipeChanged, onEnded: swipeEnded)
        .overlay {
            if dots && count > 1 { StatsPageDots(count: count, index: page, swipe: swipe) }
        }
        .onGeometryChange(for: CGSize.self) { [axis = axis] proxy in
            CGSize(width: PageSwipeShift.length(along: axis, size: proxy.size, insets: proxy.safeAreaInsets), height: proxy.size.height)
        } action: {
            swipe.drag.pageWidth = $0.width
            pageHeight = $0.height
            holdMidSwipeForCapture()
        }
        .onChange(of: neighborIndex, initial: true) { report() }
        .onDisappear { heightDriver.finish(); swipe.finishSlide() }
    }
}

@MainActor
final class PageSlideDriver {
    private var link: CADisplayLink?
    private var onFrame: ((Date) -> Bool)?
    private var done: (() -> Void)?

    func run(onFrame: @escaping (Date) -> Bool, done: @escaping () -> Void) {
        stop()
        self.onFrame = onFrame
        self.done = done
        let link = CADisplayLink(target: self, selector: #selector(tick))
        link.add(to: .main, forMode: .common)
        self.link = link
    }

    func stop() {
        link?.invalidate()
        link = nil
        onFrame = nil
        done = nil
    }

    func finish() {
        guard let step = onFrame else { return }
        let completion = done
        stop()
        _ = step(.distantFuture)
        completion?()
    }

    @objc private func tick() {
        guard let onFrame, onFrame(Date()) else { return }
        let finish = done
        stop()
        finish?()
    }
}

@MainActor @Observable
final class PageSwipeState {
    var drag = PageSwipeDrag()
    private(set) var neighbor: Int?
    private(set) var pending: Int?
    @ObservationIgnored private let driver = PageSlideDriver()

    var dragging: Bool { drag.dragging }

    var sliding: Bool { drag.sliding(at: Date()) }

    func finishSlide() { driver.finish() }

    func grab(dx: CGFloat, index: Int, count: Int, onLand: (Int) -> Void) -> Bool {
        var index = index
        if !drag.dragging {
            driver.stop()
            if let target = drag.catchLanding() {
                var instant = Transaction()
                instant.disablesAnimations = true
                withTransaction(instant) { onLand(target) }
                index = target
            }
        }
        let haptic = drag.changed(dx, index: index, count: count)
        publish(index: index, count: count)
        return haptic
    }

    func release(velocity: CGFloat, index: Int, count: Int,
                 onFrame: @escaping () -> Void = {}, onLand: @escaping (Int) -> Void) -> (target: Int, haptic: Bool) {
        let result = drag.ended(velocity: velocity, index: index, count: count)
        let target = result.target
        publish(index: index, count: count)
        driver.run { [weak self] now in
            guard let self else { return true }
            drag.dragX = drag.slideOffset(at: now)
            onFrame()
            return !drag.sliding(at: now)
        } done: { [weak self] in
            guard let self else { return }
            var instant = Transaction()
            instant.disablesAnimations = true
            withTransaction(instant) {
                var current = index
                if target == index {
                    drag.settled()
                } else if drag.landed(target) {
                    current = target
                    onLand(target)
                }
                publish(index: current, count: count)
                onFrame()
            }
        }
        return result
    }

    private func publish(index: Int, count: Int) {
        let next = drag.neighbor(of: index, count: count)
        if next != neighbor { neighbor = next }
        if drag.pending != pending { pending = drag.pending }
    }
}

struct PageSwipeShift: ViewModifier {
    let state: PageSwipeState
    var side: CGFloat = 0
    var axis: Axis = .horizontal

    nonisolated static func length(along axis: Axis, size: CGSize, insets: EdgeInsets) -> CGFloat {
        axis == .horizontal ? size.width : size.height + insets.top + insets.bottom
    }

    func body(content: Content) -> some View {
        let shift = state.drag.dragX + side * state.drag.pageWidth
        content.offset(x: axis == .horizontal ? shift : 0, y: axis == .vertical ? shift : 0)
    }
}

extension View {
    func pageSwipeShift(_ state: PageSwipeState, side: CGFloat = 0, axis: Axis = .horizontal) -> some View {
        modifier(PageSwipeShift(state: state, side: side, axis: axis))
    }
}

extension EnvironmentValues {
    @Entry var pagerShowsPage = true
    @Entry var pagerDrawsBackground = false
    @Entry var pagerGate: PagerGate? = nil
}

struct PageCard: ViewModifier {
    let drag: PageSwipeDrag
    let side: CGFloat
    var height: CGFloat = 0
    var towardPage = true

    static let scale: CGFloat = 0.71
    static let gap: CGFloat = Design.Shared.pageCardGap
    static let shrinkAt: CGFloat = 0.08

    static func shrink(progress: CGFloat) -> CGFloat {
        let fromRest = min(abs(progress), abs(1 - abs(progress)))
        return min(1, fromRest / shrinkAt)
    }

    static func revealedHeight(screen: CGFloat, moving: Bool) -> CGFloat? {
        guard moving, screen > 0 else { return nil }
        return screen / scale
    }

    func body(content: Content) -> some View {
        let width = drag.pageWidth
        let progress = width > 0 ? drag.dragX / width : 0
        let shrink = towardPage ? Self.shrink(progress: progress) : 0
        let spacing = width * (1 - shrink) + (width * Self.scale + Self.gap) * shrink
        let tall = Self.revealedHeight(screen: height, moving: drag.dragging || drag.dragX != 0)
        content
            .frame(height: tall)
            .frame(height: tall == nil ? nil : height, alignment: .top)
            .clipShape(SidesOnlyClip())
            .scaleEffect(1 - (1 - Self.scale) * shrink)
            .offset(x: (progress + side) * spacing)
    }
}

struct SidesOnlyClip: Shape {
    func path(in rect: CGRect) -> Path {
        Path(rect.insetBy(dx: 0, dy: -10_000))
    }
}

@MainActor
enum PageSwipeHaptic {
    private static let generator = UIImpactFeedbackGenerator(style: .soft)
    private static let ticker = UIImpactFeedbackGenerator(style: .rigid)

    static func prepare() {
        generator.prepare()
        ticker.prepare()
    }

    static func fire() {
        generator.impactOccurred(intensity: 0.75)
        generator.prepare()
    }

    static func tick() {
        ticker.impactOccurred(intensity: 0.8)
        ticker.prepare()
    }
}

final class FrameDriver {
    private var link: CADisplayLink?
    private var from: CGFloat = 0
    private var to: CGFloat = 0
    private var start: CFTimeInterval = 0
    private var duration: CFTimeInterval = 1
    private var onFrame: ((CGFloat) -> Void)?
    private var curve: (Double) -> Double = FrameDriver.easeOut

    static func easeOut(_ t: Double) -> Double { 1 - pow(1 - t, 3) }

    func run(from: CGFloat, to: CGFloat, duration: CFTimeInterval,
             curve: @escaping (Double) -> Double = FrameDriver.easeOut,
             onFrame: @escaping (CGFloat) -> Void) {
        stop()
        self.curve = curve
        self.from = from
        self.to = to
        self.duration = duration
        self.onFrame = onFrame
        start = CACurrentMediaTime()
        let link = CADisplayLink(target: self, selector: #selector(tick))
        link.add(to: .main, forMode: .common)
        self.link = link
    }

    func stop() {
        link?.invalidate()
        link = nil
        onFrame = nil
    }

    func finish() {
        guard link != nil, let step = onFrame else { return }
        let end = to
        stop()
        step(end)
    }

    @objc private func tick() {
        let t = min(1, (CACurrentMediaTime() - start) / duration)
        let eased = curve(t)
        onFrame?(from + (to - from) * CGFloat(eased))
        if t >= 1 { stop() }
    }
}

final class PageTitleSwipe: ObservableObject, @unchecked Sendable {
    struct Slide {
        var neighbor: Int?
        var progress: CGFloat
        var pageWidth: CGFloat

        init(neighbor: Int?, drag: PageSwipeDrag) {
            self.neighbor = neighbor
            pageWidth = drag.pageWidth
            progress = drag.pageWidth > 0 ? max(-1, min(1, drag.dragX / drag.pageWidth)) : 0
        }
    }

    static let stats = PageTitleSwipe()
    static let library = PageTitleSwipe()

    @Published var progress: CGFloat = 0
    @Published var neighborTitle: String?
    var pageWidth: CGFloat = 390

    func follow(_ slide: Slide, title: (Int) -> String) {
        let next = slide.neighbor.map(title)
        if neighborTitle != next { neighborTitle = next }
        if slide.pageWidth > 0 { pageWidth = slide.pageWidth }
        if progress != slide.progress { progress = slide.progress }
    }
}

struct SlidingPageTitle: View {
    @ObservedObject var swipe: PageTitleSwipe
    let title: String
    var tip: (any Tip)?
    @State private var originX: CGFloat = 16
    private static let edgeFade: CGFloat = Design.Shared.slidingTitleEdgeFade

    var body: some View {
        let travel = swipe.pageWidth
        let x = swipe.progress * travel
        let edge = Color.black.opacity(1 - min(1, Double(abs(swipe.progress)) * 10))
        titleText(title)
            .anchoredTip(tip)
            .offset(x: x)
            .overlay(alignment: .leading) {
                if let neighbor = swipe.neighborTitle, swipe.progress != 0 {
                    titleText(neighbor)
                        .fixedSize()
                        .offset(x: x + (swipe.progress < 0 ? travel : -travel))
                }
            }
        .frame(maxWidth: .infinity, alignment: .leading)
        .mask(alignment: .leading) {
            HStack(spacing: 0) {
                LinearGradient(colors: [edge, .black], startPoint: .leading, endPoint: .trailing)
                    .frame(width: Self.edgeFade)
                Color.black
                LinearGradient(colors: [.black, edge], startPoint: .leading, endPoint: .trailing)
                    .frame(width: Self.edgeFade)
            }
            .frame(width: swipe.pageWidth)
            .offset(x: -originX)
        }
        .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).minX } action: { originX = $0 }
        .transaction(value: title) { $0.animation = nil }
    }

    private func titleText(_ text: String) -> some View { PageTitleText(text: text) }
}

struct PageTitleText: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.largeTitle.bold())
            .foregroundStyle(.white)
            .fixedSize()
    }
}

extension View {
    func tabBarFollowsShownPage(_ page: Int) -> some View {
        background(ShownPageScrollTracker(page: page))
    }

    func holdsListSidesWhileSliding() -> some View {
        background(SlidingListSides())
    }
}

private struct SlidingListSides: UIViewRepresentable {
    func makeUIView(context: Context) -> Probe { Probe() }

    func updateUIView(_ view: Probe, context: Context) {}

    final class Probe: UIView {
        override init(frame: CGRect) {
            super.init(frame: frame)
            isUserInteractionEnabled = false
        }

        required init?(coder: NSCoder) { nil }

        override func didMoveToWindow() {
            super.didMoveToWindow()
            setNeedsLayout()
        }

        override func layoutSubviews() {
            super.layoutSubviews()
            guard window != nil, let list = enclosingScrollView, list.preservesSuperviewLayoutMargins,
                  list.insetsLayoutMarginsFromSafeArea, let side = Self.systemSide(of: list) else { return }
            let kept = list.layoutMargins
            let safe = list.safeAreaInsets
            let held = BottomStack.slidingListMargins(
                kept: BottomStack.Margins(top: kept.top, left: kept.left, bottom: kept.bottom, right: kept.right),
                safe: BottomStack.Margins(top: safe.top, left: safe.left, bottom: safe.bottom, right: safe.right),
                side: side)
            list.preservesSuperviewLayoutMargins = false
            list.layoutMargins = UIEdgeInsets(top: held.top, left: held.left, bottom: held.bottom, right: held.right)
        }

        private static func systemSide(of view: UIView) -> CGFloat? {
            var responder: UIResponder? = view
            while let next = responder?.next {
                if let controller = next as? UIViewController { return controller.systemMinimumLayoutMargins.leading }
                responder = next
            }
            return nil
        }
    }
}

private struct ShownPageScrollTracker: UIViewRepresentable {
    let page: Int

    func makeUIView(context: Context) -> TrackerView { TrackerView() }

    func updateUIView(_ view: TrackerView, context: Context) {
        view.page = page
    }

    final class TrackerView: UIView {
        var page = -1 { didSet { if page != oldValue { setNeedsLayout() } } }
        private weak var applied: UIScrollView?

        override init(frame: CGRect) {
            super.init(frame: frame)
            isUserInteractionEnabled = false
        }

        required init?(coder: NSCoder) { nil }

        override func didMoveToWindow() {
            super.didMoveToWindow()
            setNeedsLayout()
        }

        override func layoutSubviews() {
            super.layoutSubviews()
            apply()
        }

        private var owner: UIViewController? {
            var responder: UIResponder? = self
            while let next = responder?.next {
                if let controller = next as? UIViewController { return controller }
                responder = next
            }
            return nil
        }

        private func apply() {
            guard let window, let owner, let root = owner.view else { return }
            let screen = window.bounds
            var best: UIScrollView?
            var bestArea: CGFloat = 0
            var stack: [UIView] = [root]
            while let view = stack.popLast() {
                if let scroll = view as? UIScrollView, !scroll.isHidden {
                    let frame = scroll.convert(scroll.bounds, to: window)
                    let visible = frame.intersection(screen)
                    let area = visible.isNull ? 0 : visible.width * visible.height
                    if area > bestArea { best = scroll; bestArea = area }
                    continue
                }
                stack.append(contentsOf: view.subviews)
            }
            guard let best, best !== applied else { return }
            applied = best
            for edge in [NSDirectionalRectEdge.top, .bottom] {
                owner.setContentScrollView(best, for: edge)
                owner.navigationController?.setContentScrollView(best, for: edge)
                owner.navigationController?.topViewController?.setContentScrollView(best, for: edge)
            }
        }
    }
}
