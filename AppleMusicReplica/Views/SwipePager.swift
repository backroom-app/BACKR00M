import SwiftUI

struct PagerProgress: Equatable {
    var neighbor: Int?
    var fraction: CGFloat = 0
}

private final class PagerHeight {
    var fraction: CGFloat = 0
    var reported: PagerProgress?
}

struct SwipePager<Page: View>: View {
    let count: Int
    @Binding var page: Int
    var enabled = true
    var onProgress: (PagerProgress) -> Void = { _ in }
    @ViewBuilder let content: (Int) -> Page

    @State private var height = PagerHeight()
    @State private var heightDriver = FrameDriver()
    @State private var swipe = PageSwipeState()

    private var neighborIndex: Int? { swipe.neighbor }

    private var builtPages: [Int] {
        guard count > 0 else { return [] }
        return Array(max(0, page - 1)...min(count - 1, page + 1))
    }

    private func swipeChanged(_ dx: CGFloat) {
        guard enabled else { return }
        if !swipe.dragging { PageSwipeHaptic.prepare() }
        if swipe.grab(dx: dx, index: page, count: count, onLand: land) { PageSwipeHaptic.fire() }
        heightDriver.stop()
        setHeight(swipe.drag.pageWidth > 0 ? min(1, abs(swipe.drag.dragX) / swipe.drag.pageWidth) : 0)
    }

    private func setHeight(_ fraction: CGFloat) {
        height.fraction = fraction
        report()
    }

    private func report() {
        let progress = PagerProgress(neighbor: swipe.neighbor, fraction: height.fraction)
        guard progress != height.reported else { return }
        height.reported = progress
        onProgress(progress)
    }

    private func land(_ target: Int) {
        heightDriver.stop()
        page = target
        setHeight(0)
    }

    private func swipeEnded(_ velocity: CGFloat) {
        guard swipe.dragging else { return }
        let index = page
        let (target, haptic) = swipe.release(velocity: velocity, index: index, count: count, onLand: land)
        if haptic { PageSwipeHaptic.fire() }
        heightDriver.run(from: height.fraction, to: target == index ? 0 : 1, duration: target == index ? 0.3 : 0.2) { setHeight($0) }
    }

    var body: some View {
        ZStack {
            ForEach(builtPages, id: \.self) { index in
                content(index)
                    .allowsHitTesting(index == page)
                    .pageSwipeShift(swipe, side: CGFloat(index - page))
            }
        }
        .clipShape(SidesOnlyClip())
        .pageSwipe(pageCount: count, onChanged: swipeChanged, onEnded: swipeEnded)
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { swipe.drag.pageWidth = $0 }
        .onChange(of: neighborIndex, initial: true) { report() }
        .onDisappear { heightDriver.stop(); swipe.stop() }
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

    func stop() { driver.stop() }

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

    func body(content: Content) -> some View {
        content.offset(x: state.drag.dragX + side * state.drag.pageWidth)
    }
}

extension View {
    func pageSwipeShift(_ state: PageSwipeState, side: CGFloat = 0) -> some View {
        modifier(PageSwipeShift(state: state, side: side))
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
        generator.impactOccurred(intensity: 0.5)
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

    @objc private func tick() {
        let t = min(1, (CACurrentMediaTime() - start) / duration)
        let eased = curve(t)
        onFrame?(from + (to - from) * CGFloat(eased))
        if t >= 1 { stop() }
    }
}
