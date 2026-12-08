import UIKit

final class SGRPreviewTint: UIView {
    var _plate: SGRPreviewPlate!
    var _glass: UIVisualEffectView!
    var _far: Double = 0
    var _color: UIColor!

    required init?(coder: NSCoder) { fatalError() }

    init(frame: CGRect, radius: Double, far: Double) {
        super.init(frame: frame)
        _far = far
        isUserInteractionEnabled = false
        layer.cornerRadius = radius
        layer.cornerCurve = CALayerCornerCurve.continuous
        clipsToBounds = true
        _plate = SGRPreviewPlate(frame: bounds)
        _plate.autoresizingMask = UIView.AutoresizingMask(rawValue: 0x12)
        (_plate.layer as? CAGradientLayer)?.startPoint = CGPoint.zero
        (_plate.layer as? CAGradientLayer)?.endPoint = CGPoint(x: 1.0, y: 1.0)
        addSubview(_plate)
        if #available(iOS 26.0, *) {
            if !UIAccessibility.isReduceTransparencyEnabled {
                _glass = UIVisualEffectView(frame: bounds)
                _glass.autoresizingMask = UIView.AutoresizingMask(rawValue: 0x12)
                _glass.overrideUserInterfaceStyle = .dark
                _glass.cornerConfiguration = .uniformCorners(radius: .fixed(radius))
                _glass.clipsToBounds = false
                addSubview(_glass)
            }
        }
    }

    func setColor(_ color: UIColor) {
        _color = color
        var hue: CGFloat = 0
        var saturation: CGFloat = 0
        var brightness: CGFloat = 0
        var alpha: CGFloat = 0
        let newColor: UIColor
        if color.getHue(&hue, saturation: &saturation, brightness: &brightness, alpha: &alpha) {
            newColor = UIColor(hue: hue, saturation: saturation, brightness: brightness * _far, alpha: alpha)
        } else {
            newColor = color
        }
        let colors = [color.cgColor, newColor.cgColor]
        (_plate.layer as? CAGradientLayer)?.colors = colors
        if #available(iOS 26.0, *) {
            if _glass != nil {
                let effect = UIGlassEffect(style: .clear)
                let tint = color.withAlphaComponent(0.35)
                effect.tintColor = tint
                _glass.effect = effect
            }
        }
    }

    func color() -> UIColor {
        return _color
    }
}
