import SwiftUI
import UIKit

protocol TouchlessRepresentable: UIViewRepresentable where UIViewType: TouchlessView {}

protocol TouchlessControllerRepresentable: UIViewControllerRepresentable where UIViewControllerType: TouchlessController {}

class TouchlessView: UIView {
    override init(frame: CGRect) {
        super.init(frame: frame)
        super.isUserInteractionEnabled = false
    }

    required init?(coder: NSCoder) { nil }

    override final var isUserInteractionEnabled: Bool {
        get { false }
        set {}
    }

    override final func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? { nil }
}

class TouchlessController: UIViewController {
    override final func loadView() {
        super.view = TouchlessView(frame: .zero)
    }

    @available(*, unavailable, message: "a TouchlessController's view is always its TouchlessView")
    override final var view: UIView! {
        get { super.view }
        set {
            if let touchless = newValue as? TouchlessView { super.view = touchless }
        }
    }
}
