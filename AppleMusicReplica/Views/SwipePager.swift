import SwiftUI

struct PagerProgress: Equatable {
    var neighbor: Int?
    var fraction: CGFloat = 0
}

struct SwipePager<Page: View>: View {
    let count: Int
    @Binding var page: Int
    var enabled = true
    var onProgress: (PagerProgress) -> Void = { _ in }
    @ViewBuilder let content: (Int) -> Page

    @State private var heightProgress: CGFloat = 0
    @State private var heightDriver = FrameDriver()
    @State private var drag = PageSwipeDrag()
    @State private var slider = PageSlideDriver()

    private var neighborIndex: Int? { drag.neighbor(of: page, count: count) }

    private func swipeChanged(_ dx: CGFloat) {
        guard enabled else { return }
        if !drag.dragging { PageSwipeHaptic.prepare() }
        if PageSwipeMotion.grab($drag, driver: slider, dx: dx, index: page, count: count, onLand: land) { PageSwipeHaptic.fire() }
        heightDriver.stop()
        heightProgress = drag.pageWidth > 0 ? min(1, abs(drag.dragX) / drag.pageWidth) : 0
    }

    private func land(_ target: Int) {
        heightDriver.stop()
        page = target
        heightProgress = 0
    }

    private func swipeEnded(_ velocity: CGFloat) {
        guard drag.dragging else { return }
        let index = page
        let (target, haptic) = PageSwipeMotion.release($drag, driver: slider, velocity: velocity, index: index,
                                                       count: count, onLand: land)
        if haptic { PageSwipeHaptic.fire() }
        heightDriver.run(from: heightProgress, to: target == index ? 0 : 1, duration: target == index ? 0.3 : 0.2) { heightProgress = $0 }
    }

    var body: some View {
        ZStack {
            content(page)
                .offset(x: drag.dragX)
            if let neighbor = neighborIndex {
                content(neighbor)
                    .allowsHitTesting(false)
                    .offset(x: drag.dragX + (neighbor > page ? 1 : -1) * drag.pageWidth)
            }
        }
        .clipShape(SidesOnlyClip())
        .pageSwipe(pageCount: count, onChanged: swipeChanged, onEnded: swipeEnded)
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { drag.pageWidth = $0 }
        .onChange(of: PagerProgress(neighbor: neighborIndex, fraction: heightProgress), initial: true) { _, progress in
            onProgress(progress)
        }
        .onDisappear { heightDriver.stop(); slider.stop() }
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

@MainActor
enum PageSwipeMotion {
    /// `onLand`: a touch caught a page still sliding in; it is now the current page.
    static func grab(_ drag: Binding<PageSwipeDrag>, driver: PageSlideDriver, dx: CGFloat, index: Int, count: Int,
                     onLand: (Int) -> Void) -> Bool {
        var index = index
        if !drag.wrappedValue.dragging {
            driver.stop()
            if let target = drag.wrappedValue.catchLanding() {
                var instant = Transaction()
                instant.disablesAnimations = true
                withTransaction(instant) { onLand(target) }
                index = target
            }
        }
        return drag.wrappedValue.changed(dx, index: index, count: count)
    }

    static func release(_ drag: Binding<PageSwipeDrag>, driver: PageSlideDriver, velocity: CGFloat, index: Int, count: Int,
                        onFrame: @escaping () -> Void = {}, onLand: @escaping (Int) -> Void) -> (target: Int, haptic: Bool) {
        let result = drag.wrappedValue.ended(velocity: velocity, index: index, count: count)
        let target = result.target
        driver.run { now in
            drag.wrappedValue.dragX = drag.wrappedValue.slideOffset(at: now)
            onFrame()
            return !drag.wrappedValue.sliding(at: now)
        } done: {
            var instant = Transaction()
            instant.disablesAnimations = true
            withTransaction(instant) {
                if target == index {
                    drag.wrappedValue.settled()
                } else if drag.wrappedValue.landed(target) {
                    onLand(target)
                }
                onFrame()
            }
        }
        return result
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
        generator.impactOccurred(intensity: 1)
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
