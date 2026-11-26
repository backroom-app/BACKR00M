import SwiftUI
import UIKit

extension View {
    func pullDownToOpen(distance: CGFloat, _ onPull: @escaping () -> Void) -> some View {
        background(PullDownProbe(distance: distance, onPull: onPull))
    }
}

private struct PullDownProbe: UIViewRepresentable {
    let distance: CGFloat
    let onPull: () -> Void

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> ProbeView {
        let view = ProbeView()
        view.isUserInteractionEnabled = false
        view.coordinator = context.coordinator
        return view
    }

    func updateUIView(_ view: ProbeView, context: Context) {
        context.coordinator.distance = distance
        context.coordinator.onPull = onPull
    }

    final class ProbeView: UIView {
        weak var coordinator: Coordinator?

        override func didMoveToWindow() {
            super.didMoveToWindow()
            if let scroll = enclosingScrollView { coordinator?.attach(scroll) }
        }
    }

    @MainActor
    final class Coordinator: NSObject {
        var distance: CGFloat = 60
        var onPull: () -> Void = {}
        private weak var scroll: UIScrollView?
        private var offsetWatch: NSKeyValueObservation?
        private var startedAtTop = false
        private var fired = false

        func attach(_ scrollView: UIScrollView) {
            guard scroll !== scrollView else { return }
            scroll = scrollView
            scrollView.panGestureRecognizer.addTarget(self, action: #selector(pan(_:)))
            offsetWatch = scrollView.observe(\UIScrollView.contentOffset, options: [.new]) { [weak self] view, _ in
                MainActor.assumeIsolated { self?.holdTop(view) }
            }
            holdTop(scrollView)
        }

        private func atTop(_ view: UIScrollView) -> Bool {
            view.contentOffset.y <= -view.adjustedContentInset.top + 0.5
        }

        private func holdTop(_ view: UIScrollView) {
            let bounce = !atTop(view)
            if view.bounces != bounce { view.bounces = bounce }
        }

        @objc private func pan(_ gesture: UIPanGestureRecognizer) {
            guard let view = scroll else { return }
            switch gesture.state {
            case .began:
                startedAtTop = atTop(view)
                fired = false
            case .changed:
                guard startedAtTop, !fired, atTop(view), gesture.translation(in: view).y > distance else { return }
                fired = true
                TouchLog.log("library pull to search")
                onPull()
            default:
                break
            }
        }
    }
}

extension UIView {
    var enclosingScrollView: UIScrollView? {
        var candidate = superview
        while let view = candidate, !(view is UIScrollView) { candidate = view.superview }
        return candidate as? UIScrollView
    }
}
