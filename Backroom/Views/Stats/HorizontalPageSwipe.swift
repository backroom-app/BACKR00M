import SwiftUI
import UIKit

/// Page swipe along one axis as a real UIKit pan (Now Playing's skip swipe
/// works the same way). It begins only when the drag clearly runs along the
/// axis, and `cancelsTouchesInView` then cancels the touch in whatever row the
/// finger started on, so a swipe never ends as a tap. Drags across the axis
/// fail it immediately and the scroll view scrolls as usual.
extension View {
    func pageSwipe(pageCount: Int, axis: Axis = .horizontal, rowsSwipe: Bool = false, catching: (@MainActor () -> Bool)? = nil,
                   hasPage: (@MainActor (CGFloat) -> Bool)? = nil, onVertical: ((CGFloat, CGFloat) -> Void)? = nil,
                   onChanged: @escaping (CGFloat) -> Void, onEnded: @escaping (CGFloat) -> Void) -> some View {
        contentShape(Rectangle())
            .gesture(HorizontalPageSwipe(pageCount: pageCount, axis: axis, rowsSwipe: rowsSwipe, catching: catching, hasPage: hasPage, onVertical: onVertical, onChanged: onChanged, onEnded: onEnded))
    }
}

struct HorizontalPageSwipe: UIGestureRecognizerRepresentable {
    let pageCount: Int
    var axis: Axis = .horizontal
    var rowsSwipe = false
    var catching: (@MainActor () -> Bool)?
    var hasPage: (@MainActor (CGFloat) -> Bool)?
    var onVertical: ((CGFloat, CGFloat) -> Void)?
    let onChanged: (CGFloat) -> Void
    let onEnded: (CGFloat) -> Void

    func makeCoordinator(converter: CoordinateSpaceConverter) -> Coordinator { Coordinator() }

    func makeUIGestureRecognizer(context: Context) -> UIPanGestureRecognizer {
        let pan = LostSwipeLoggingPan()
        pan.axis = axis
        pan.cancelsTouchesInView = true
        pan.delegate = context.coordinator
        configure(context.coordinator)
        return pan
    }

    func updateUIGestureRecognizer(_ pan: UIPanGestureRecognizer, context: Context) {
        configure(context.coordinator)
    }

    private func configure(_ coordinator: Coordinator) {
        coordinator.pageCount = pageCount
        coordinator.axis = axis
        coordinator.rowsSwipe = rowsSwipe
        coordinator.catching = catching
        coordinator.hasPage = hasPage
        coordinator.anyDirection = onVertical != nil
    }

    func handleUIGestureRecognizerAction(_ pan: UIPanGestureRecognizer, context: Context) {
        let moved = pan.translation(in: pan.view)
        let speed = pan.velocity(in: pan.view)
        switch pan.state {
        case .began:
            TouchLog.log("page swipe action began")
            onVertical?(moved.y, speed.y)
            onChanged(PageSwipeStart.along(axis, moved))
        case .changed:
            onVertical?(moved.y, speed.y)
            onChanged(PageSwipeStart.along(axis, moved))
        case .ended:
            onVertical?(moved.y, speed.y)
            onEnded(PageSwipeStart.along(axis, speed))
        case .cancelled, .failed:
            TouchLog.log("page swipe \(pan.state == .failed ? "failed" : "cancelled")")
            onEnded(0)
        default: break
        }
    }

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        var pageCount = 0
        var axis: Axis = .horizontal
        var rowsSwipe = false
        var catching: (@MainActor () -> Bool)?
        var hasPage: (@MainActor (CGFloat) -> Bool)?
        var anyDirection = false

        func gestureRecognizerShouldBegin(_ gesture: UIGestureRecognizer) -> Bool {
            guard pageCount > 1, !ReorderLock.held else { return false }
            guard !anyDirection, let pan = gesture as? UIPanGestureRecognizer else { return true }
            let v = pan.velocity(in: pan.view)
            let along = PageSwipeStart.along(axis, v)
            let across = PageSwipeStart.across(axis, v)
            let caught = catching?() ?? false
            let leads = caught || (hasPage?(along) ?? true)
            let onRow = rowsSwipe && startsOnRow(pan)
            let inScroller = !caught && abs(along) > abs(across) && startsInScroller(pan, speed: along)
            let began = leads && !inScroller && PageSwipeStart.pagerTakes(along: along, across: across, onRowWithTrailingActions: onRow)
            TouchLog.log("page swipe \(axis == .vertical ? "up-down " : "")\(began ? "began" : "refused") row=\(onRow) scroller=\(inScroller) caught=\(caught) page=\(leads) vx=\(Int(v.x)) vy=\(Int(v.y))")
            return began
        }

        private func startsInScroller(_ pan: UIPanGestureRecognizer, speed: CGFloat) -> Bool {
            guard let top = pan.view else { return false }
            var node = top.hitTest(pan.location(in: top), with: nil)
            while let current = node, current !== top {
                if let scroller = current as? UIScrollView, scrollerTakes(scroller, speed: speed) { return true }
                node = current.superview
            }
            return false
        }

        private func scrollerTakes(_ scroller: UIScrollView, speed: CGFloat) -> Bool {
            let inset = scroller.adjustedContentInset
            if axis == .vertical {
                return PageSwipeStart.innerScrollerTakes(speed: speed, offset: scroller.contentOffset.y,
                                                         content: scroller.contentSize.height, visible: scroller.bounds.height,
                                                         leading: inset.top, trailing: inset.bottom)
            }
            return PageSwipeStart.innerScrollerTakes(speed: speed, offset: scroller.contentOffset.x,
                                                     content: scroller.contentSize.width, visible: scroller.bounds.width,
                                                     leading: inset.left, trailing: inset.right)
        }

        private func startsOnRow(_ pan: UIPanGestureRecognizer) -> Bool {
            guard let view = pan.view else { return false }
            return PageSwipeStart.onRowWithTrailingActions(
                view.hitTest(pan.location(in: view), with: nil), top: view, parent: { $0.superview },
                isRow: { $0 is UICollectionViewCell || $0 is UITableViewCell },
                hasActions: { TrailingSwipeMarker.View.isInside($0) })
        }

        func gestureRecognizer(_ gesture: UIGestureRecognizer,
                               shouldBeRequiredToFailBy other: UIGestureRecognizer) -> Bool {
            other is UIPanGestureRecognizer && (anyDirection || other.view is UIScrollView)
        }
    }

    final class LostSwipeLoggingPan: UIPanGestureRecognizer {
        var axis: Axis = .horizontal
        private var start: CGPoint?
        private var last: CGPoint = .zero
        private var began = false

        override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
            if start == nil, let view, let touch = touches.first { start = touch.location(in: view) }
            super.touchesBegan(touches, with: event)
        }

        override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent) {
            if let view, let touch = touches.first { last = touch.location(in: view) }
            super.touchesMoved(touches, with: event)
            if state == .began || state == .changed { began = true }
        }

        override func reset() {
            if let start, !began {
                let dx = last.x - start.x, dy = last.y - start.y
                let moved = CGPoint(x: dx, y: dy)
                let along = PageSwipeStart.along(axis, moved), across = PageSwipeStart.across(axis, moved)
                if last != .zero, abs(along) >= 30, abs(along) > abs(across) {
                    TouchLog.log("page swipe lost dx=\(Int(dx)) dy=\(Int(dy)) from (\(Int(start.x)), \(Int(start.y))) state=\(state.rawValue)")
                }
            }
            start = nil
            last = .zero
            began = false
            super.reset()
        }
    }
}
