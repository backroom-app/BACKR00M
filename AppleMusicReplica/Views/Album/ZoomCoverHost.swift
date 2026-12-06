import SwiftUI
import UIKit

@MainActor
final class ZoomCoverGrow {
    private let source: @MainActor () -> UIView?

    init(source: @escaping @MainActor () -> UIView?) {
        self.source = source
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
    var onClosing: (@MainActor () -> Void)?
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
        view.transform = ZoomCoverGrow.followTransform(moved: moved, width: view.bounds.width)
    }

    func release(closes: Bool) {
        guard closes else {
            UIViewPropertyAnimator(duration: 0.35, dampingRatio: 0.85) {
                self.view.transform = .identity
            }.startAnimation()
            return
        }
        view.endEditing(true)
        onClosing?()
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
