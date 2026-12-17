import UIKit

final class DockGlassView: UIVisualEffectView {
    init() {
        super.init(effect: UIGlassEffect(style: .clear))
    }

    func applyOverrides(_ backdrop: CALayer) {
        backdrop.setValue(0, forKeyPath: "filters.glassBackground.inputBlurRadius")
        backdrop.setValue(6, forKeyPath: "filters.glassBackground.inputInnerRefractionHeight")
    }
}

final class DockRim {
    let effect = NSClassFromString("CASDFKeyFillHighlightEffect")
}
