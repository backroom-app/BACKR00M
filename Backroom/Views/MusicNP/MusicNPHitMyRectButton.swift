import UIKit

@MainActor
class MusicNPHitMyRectButton: UIButton {
    enum HitRectAdjustment {
        case minimumSize(CGSize)
        case insets(UIEdgeInsets)
    }

    var hitRectAdjustment: HitRectAdjustment?

    // 0x100d9cce8
    override init(frame: CGRect) {
        hitRectAdjustment = nil
        super.init(frame: frame)
    }

    // 0x100d9cd74
    required init?(coder: NSCoder) {
        hitRectAdjustment = nil
        super.init(coder: coder)
    }

    // 0x100d9c7a8
    @objc func hitRect() -> CGRect {
        var rect = CGRect.zero
        let selector = NSSelectorFromString("hitRect")
        if let superclass = class_getSuperclass(MusicNPHitMyRectButton.self),
           let method = class_getInstanceMethod(superclass, selector) {
            typealias Function = @convention(c) (AnyObject, Selector) -> CGRect
            let function = unsafeBitCast(method_getImplementation(method), to: Function.self)
            rect = function(self, selector)
        }
        switch hitRectAdjustment {
        case nil:
            return rect
        case .minimumSize(let minimumSize):
            let width = max(minimumSize.width, rect.width)
            let height = max(minimumSize.height, rect.height)
            let vertical = (height - rect.height) * -0.5
            let horizontal = (width - rect.width) * -0.5
            return rect.inset(by: UIEdgeInsets(top: vertical, left: horizontal, bottom: vertical, right: horizontal))
        case .insets(let insets):
            return rect.inset(by: insets)
        }
    }

    // 0x100d9c9f0
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        if UIViewIgnoresTouchEvents(self) {
            return nil
        }
        return self.point(inside: point, with: event) ? self : nil
    }

    // 0x100d9cac0
    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        hitRect().contains(point)
    }

    // 0x100d9cb28
    override var accessibilityTraits: UIAccessibilityTraits {
        get { super.accessibilityTraits.union(.button) }
        // 0x100d9cbd8
        set { super.accessibilityTraits = newValue }
    }
}
