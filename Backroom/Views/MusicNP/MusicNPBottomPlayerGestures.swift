import UIKit

@MainActor protocol MusicNPBottomPlayerGesturesSource: AnyObject {
    var contextMenuHasNowPlayingItem: Bool { get }
    func contextMenu(at location: CGPoint) -> UIMenu?
    var interactionBackgroundColor: UIColor { get }
    var compositingFilterImageViews: [UIImageView?] { get }
}

@MainActor final class MusicNPPalettePresentationInteraction: NSObject, UIGestureRecognizerDelegate {
    let tapGestureRecognizer = UITapGestureRecognizer()
    let panGestureRecognizer = UIPanGestureRecognizer()
    var isEnabled = true
    private(set) var isOpening = false
    private(set) weak var view: UIView?

    override init() {
        super.init()
        tapGestureRecognizer.addTarget(self, action: #selector(tapGestureRecognized(_:)))
        panGestureRecognizer.addTarget(self, action: #selector(panGestureRecognized(_:)))
        tapGestureRecognizer.delegate = self
        panGestureRecognizer.delegate = self
        panGestureRecognizer.maximumNumberOfTouches = 1
        panGestureRecognizer.setValue(5.0, forKey: "hysteresis")
    }

    // 0x10007c0c8
    func willMove(to newView: UIView?) {
        if let old = view, old !== newView {
            old.removeGestureRecognizer(tapGestureRecognizer)
            old.removeGestureRecognizer(panGestureRecognizer)
        }
    }

    // 0x10007c460
    func didMove(to newView: UIView?) {
        guard let newView else { view = nil; return }
        if view !== newView { view = newView }
        newView.addGestureRecognizer(tapGestureRecognizer)
        newView.addGestureRecognizer(panGestureRecognizer)
    }

    func finishedOpening() {
        isOpening = false
    }

    // 0x1009a3b40
    @objc func tapGestureRecognized(_ recognizer: UITapGestureRecognizer) {
        if recognizer.state == .ended, !isOpening { open() }
    }

    // 0x1009a3bbc
    @objc func panGestureRecognized(_ recognizer: UIPanGestureRecognizer) {
        if recognizer.state == .began, !isOpening { open() }
    }

    private func open() {
        guard isEnabled else { return }
        isOpening = true
        MusicNPSession.shared.setOpen(true)
        isOpening = false
    }

    // 0x1009a43b8
    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        guard !isOpening else { return false }
        guard gestureRecognizer === panGestureRecognizer else { return true }
        let velocity = panGestureRecognizer.velocity(in: view)
        let epsilon = 2.220446049250313e-16
        if abs(velocity.y) <= epsilon || abs(velocity.y) <= 0.5 * abs(velocity.x) { return false }
        return velocity.y < 0
    }
}

extension MusicNPBottomPlayerViewController: UIGestureRecognizerDelegate, UIContextMenuInteractionDelegate {
    // 0x1002a3d68
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        guard let touchedView = touch.view else { return true }
        return !(touchedView is UIButton)
    }

    // 0x1002a3dcc
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        true
    }

    // 0x1002a4cf8
    func interaction(_ interaction: UIInteraction, didChangeWith context: UISpringLoadedInteractionContext) {
        applyInteractionState(context)
    }

    // 0x1002a6798
    func applyInteractionState(_ context: UISpringLoadedInteractionContext) {
        switch context.state {
        case .inactive:
            view.backgroundColor = .clear
        case .possible:
            view.backgroundColor = (self as? MusicNPBottomPlayerGesturesSource)?.interactionBackgroundColor
        case .activated:
            let animation = CABasicAnimation(keyPath: "backgroundColor")
            animation.fromValue = UIColor.clear.cgColor
            animation.duration = 0.1
            animation.autoreverses = true
            animation.repeatCount = 2
            view.layer.add(animation, forKey: "blink")
        default:
            view.backgroundColor = .clear
        }
    }

    // 0x1002a5a60
    func contextMenuInteraction(_ interaction: UIContextMenuInteraction, configurationForMenuAtLocation location: CGPoint) -> UIContextMenuConfiguration? {
        contextMenuConfiguration(at: location)
    }

    // 0x1002a7148
    func contextMenuConfiguration(at location: CGPoint) -> UIContextMenuConfiguration? {
        guard let source = self as? MusicNPBottomPlayerGesturesSource else { return nil }
        if view.hitTest(location, with: nil) is UIControl { return nil }
        guard source.contextMenuHasNowPlayingItem, let menu = source.contextMenu(at: location) else { return nil }
        return UIContextMenuConfiguration(identifier: nil, previewProvider: nil) { _ in menu }
    }

    // 0x100036860
    func updateCompositingFilters() {
        guard let source = self as? MusicNPBottomPlayerGesturesSource else { return }
        let filter = traitCollection.userInterfaceStyle == .dark ? "plusL" : "plusD"
        for imageView in source.compositingFilterImageViews {
            imageView?.layer.compositingFilter = filter
        }
    }
}

extension MusicNPBottomPlayerViewController {
    @MainActor final class RouteButtonWorkaround: NSObject, UIGestureRecognizerDelegate {
        // 0x1002a3dd4
        func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
            !(gestureRecognizer is UITapGestureRecognizer)
        }
    }
}
