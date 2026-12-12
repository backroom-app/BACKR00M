import UIKit

class TouchlessView: UIView {
    override init(frame: CGRect) {
        super.init(frame: frame)
        super.isUserInteractionEnabled = false
    }

    required init?(coder: NSCoder) { nil }

    override var isUserInteractionEnabled: Bool {
        get { false }
        set {}
    }

    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? { nil }
}
