import SwiftUI
import UIKit

/// Horizontal-only page swipe as a real UIKit pan (Now Playing's skip swipe
/// works the same way). It begins only when the drag is clearly horizontal,
/// and `cancelsTouchesInView` then cancels the touch in whatever row the
/// finger started on, so a swipe never ends as a tap. Vertical drags fail it
/// immediately and the scroll view scrolls as usual.
extension View {
    func pageSwipe(pageCount: Int, rowsSwipe: Bool = false, onVertical: ((CGFloat, CGFloat) -> Void)? = nil,
                   onChanged: @escaping (CGFloat) -> Void, onEnded: @escaping (CGFloat) -> Void) -> some View {
        contentShape(Rectangle())
            .gesture(HorizontalPageSwipe(pageCount: pageCount, rowsSwipe: rowsSwipe, onVertical: onVertical, onChanged: onChanged, onEnded: onEnded))
    }
}

struct HorizontalPageSwipe: UIGestureRecognizerRepresentable {
    let pageCount: Int
    var rowsSwipe = false
    var onVertical: ((CGFloat, CGFloat) -> Void)?
    let onChanged: (CGFloat) -> Void
    let onEnded: (CGFloat) -> Void

    func makeCoordinator(converter: CoordinateSpaceConverter) -> Coordinator { Coordinator() }

    func makeUIGestureRecognizer(context: Context) -> UIPanGestureRecognizer {
        let pan = LostSwipeLoggingPan()
        pan.cancelsTouchesInView = true
        pan.delegate = context.coordinator
        context.coordinator.pageCount = pageCount
        context.coordinator.rowsSwipe = rowsSwipe
        context.coordinator.anyDirection = onVertical != nil
        return pan
    }

    func updateUIGestureRecognizer(_ pan: UIPanGestureRecognizer, context: Context) {
        context.coordinator.pageCount = pageCount
        context.coordinator.rowsSwipe = rowsSwipe
        context.coordinator.anyDirection = onVertical != nil
    }

    func handleUIGestureRecognizerAction(_ pan: UIPanGestureRecognizer, context: Context) {
        switch pan.state {
        case .began:
            TouchLog.log("page swipe action began")
            onVertical?(pan.translation(in: pan.view).y, pan.velocity(in: pan.view).y)
            onChanged(pan.translation(in: pan.view).x)
        case .changed:
            onVertical?(pan.translation(in: pan.view).y, pan.velocity(in: pan.view).y)
            onChanged(pan.translation(in: pan.view).x)
        case .ended:
            onVertical?(pan.translation(in: pan.view).y, pan.velocity(in: pan.view).y)
            onEnded(pan.velocity(in: pan.view).x)
        case .cancelled, .failed:
            TouchLog.log("page swipe \(pan.state == .failed ? "failed" : "cancelled")")
            onEnded(0)
        default: break
        }
    }

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        var pageCount = 0
        var rowsSwipe = false
        var anyDirection = false

        func gestureRecognizerShouldBegin(_ gesture: UIGestureRecognizer) -> Bool {
            guard pageCount > 1, !ReorderLock.held else { return false }
            guard !anyDirection, let pan = gesture as? UIPanGestureRecognizer else { return true }
            let v = pan.velocity(in: pan.view)
            let onRow = rowsSwipe && startsOnRow(pan)
            let inScroller = abs(v.x) > abs(v.y) && startsInSidewaysScroller(pan, vx: v.x)
            let began = !inScroller && PageSwipeStart.pagerTakes(vx: v.x, vy: v.y, onRowWithTrailingActions: onRow)
            TouchLog.log("page swipe \(began ? "began" : "refused") row=\(onRow) scroller=\(inScroller) vx=\(Int(v.x)) vy=\(Int(v.y))")
            return began
        }

        private func startsInSidewaysScroller(_ pan: UIPanGestureRecognizer, vx: CGFloat) -> Bool {
            guard let top = pan.view else { return false }
            var node = top.hitTest(pan.location(in: top), with: nil)
            while let current = node, current !== top {
                if let scroller = current as? UIScrollView,
                   PageSwipeStart.innerScrollerTakes(vx: vx, offset: scroller.contentOffset.x,
                                                     content: scroller.contentSize.width, visible: scroller.bounds.width,
                                                     leading: scroller.adjustedContentInset.left,
                                                     trailing: scroller.adjustedContentInset.right) {
                    return true
                }
                node = current.superview
            }
            return false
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
                if last != .zero, abs(dx) >= 30, abs(dx) > abs(dy) {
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
