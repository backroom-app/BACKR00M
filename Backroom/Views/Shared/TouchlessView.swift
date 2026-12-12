import SwiftUI
import UIKit

protocol TouchlessRepresentable: UIViewRepresentable where UIViewType: TouchlessView {}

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
