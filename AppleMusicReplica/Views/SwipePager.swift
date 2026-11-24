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
    @State private var pageWidth: CGFloat = 390
    @State private var dragX: CGFloat = 0
    @State private var dragging = false
    @State private var armed = false
    @State private var hapticFired = false
    @State private var pendingPage: Int?
    @State private var heldNeighbor: Int?
    @State private var dragBase: CGFloat = 0
    @State private var slide = PageSlide()
    @State private var slideDirection: CGFloat = 0
    @State private var caught = PageSwipeCatch.none
    @State private var rawDx: CGFloat = 0
    @State private var openingDx: CGFloat = 0
    private static var armHaptic: UIImpactFeedbackGenerator { PagerHaptic.shared }

    private var neighborIndex: Int? {
        if let pendingPage { return pendingPage }
        guard dragX != 0 else { return heldNeighbor }
        let index = page + (dragX < 0 ? 1 : -1)
        return (0..<count).contains(index) ? index : nil
    }

    private func fireArmHaptic() {
        guard !hapticFired else { return }
        hapticFired = true
        Self.armHaptic.impactOccurred(intensity: 0.5)
        Self.armHaptic.prepare()
    }

    private func swipeChanged(_ dx: CGFloat) {
        guard enabled else { return }
        if !dragging {
            dragging = true
            hapticFired = false
            Self.armHaptic.prepare()
            let now = Date()
            caught = pendingPage != nil ? .sliding : (slide.moving(at: now) ? .settling : .none)
            dragBase = caught == .none ? 0 : slide.offset(at: now)
            pendingPage = nil
            slide = PageSlide()
            heldNeighbor = nil
        }
        rawDx = dx
        if openingDx == 0 { openingDx = dx }
        let total = dragBase + dx
        let canMove = total < 0 ? page < count - 1 : page > 0
        dragX = canMove ? total : total / 4
        heightDriver.stop()
        heightProgress = pageWidth > 0 ? min(1, abs(dragX) / pageWidth) : 0
        let armAt = pageWidth * 0.15
        if canMove, !armed, abs(total) >= armAt {
            armed = true
            fireArmHaptic()
        } else if armed, abs(total) < armAt * 0.6 {
            armed = false
        }
    }

    private func swipeEnded(_ velocity: CGFloat) {
        guard dragging else { return }
        defer { dragging = false; armed = false; caught = .none; hapticFired = false }
        let index = page
        let target = PageSwipeLanding.target(index: index, count: count, dragX: dragX, velocity: velocity,
                                             armed: armed, caught: caught, rawDx: rawDx, slideDirection: slideDirection,
                                             openingDx: openingDx)
        openingDx = 0
        guard target != index else {
            heldNeighbor = neighborIndex
            heightDriver.run(from: heightProgress, to: 0, duration: 0.3) { heightProgress = $0 }
            slide = PageSlide(from: dragX, to: 0, start: Date())
            withAnimation(PageSwipeLanding.settle) {
                dragX = 0
            } completion: {
                if dragX == 0 { heldNeighbor = nil }
            }
            return
        }
        fireArmHaptic()
        let direction: CGFloat = target > index ? -1 : 1
        pendingPage = target
        slide = PageSlide(from: dragX, to: direction * pageWidth, start: Date(), landsPage: true)
        slideDirection = direction
        heightDriver.run(from: heightProgress, to: 1, duration: 0.2) { heightProgress = $0 }
        withAnimation(PageSwipeLanding.slide) {
            dragX = direction * pageWidth
        } completion: {
            guard pendingPage == target else { return }
            pendingPage = nil
            var instant = Transaction()
            instant.disablesAnimations = true
            heightDriver.stop()
            withTransaction(instant) {
                page = target
                dragX = 0
                heightProgress = 0
            }
        }
    }

    var body: some View {
        ZStack {
            content(page)
                .offset(x: dragX)
            if let neighbor = neighborIndex {
                content(neighbor)
                    .allowsHitTesting(false)
                    .offset(x: dragX + (neighbor > page ? 1 : -1) * pageWidth)
            }
        }
        .clipped()
        .gesture(HorizontalPageSwipe(onChanged: swipeChanged, onEnded: swipeEnded))
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { pageWidth = $0 }
        .onChange(of: PagerProgress(neighbor: neighborIndex, fraction: heightProgress), initial: true) { _, progress in
            onProgress(progress)
        }
        .onDisappear { heightDriver.stop() }
    }
}

@MainActor
private enum PagerHaptic {
    static let shared = UIImpactFeedbackGenerator(style: .soft)
}

final class FrameDriver {
    private var link: CADisplayLink?
    private var from: CGFloat = 0
    private var to: CGFloat = 0
    private var start: CFTimeInterval = 0
    private var duration: CFTimeInterval = 1
    private var onFrame: ((CGFloat) -> Void)?

    func run(from: CGFloat, to: CGFloat, duration: CFTimeInterval, onFrame: @escaping (CGFloat) -> Void) {
        stop()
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
        let eased = 1 - pow(1 - t, 3)
        onFrame?(from + (to - from) * CGFloat(eased))
        if t >= 1 { stop() }
    }
}
