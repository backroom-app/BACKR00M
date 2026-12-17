import UIKit

final class DockGlassView: UIVisualEffectView {
    init() {
        super.init(effect: UIGlassEffect(style: .clear))
    }

    func applyOverrides(_ backdrop: CALayer) {
        backdrop.setValue(0, forKeyPath: "filters.glassBackground.inputBlurRadius")
    }
}

final class DockRim {
    let effect = NSClassFromString("CASDFKeyFillHighlightEffect")
}
