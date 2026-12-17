import UIKit

@MainActor
class MusicNPPassthroughView: UIView {
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let hit = super.hitTest(point, with: event)
        return hit === self ? nil : hit
    }
}

@MainActor
final class MusicNPBackdropView: MusicNPPassthroughView {
    enum GradientMaskType: UInt8 {
        case none = 0
        case top = 1
        case bottom = 2
    }

    enum Group {
        case nowPlaying
    }

    var group: Group = .nowPlaying

    var gradientMaskType: GradientMaskType = .none {
        didSet {
            if oldValue != gradientMaskType {
                applyGradientMaskType()
            }
        }
    }

    var gradientLayer: CAGradientLayer?

    var overlayView: MusicNPPassthroughView = MusicNPPassthroughView()

    var isEnabled: Bool = true

    // 0x100482d88
    override class var layerClass: AnyClass {
        CABackdropLayer.self
    }

    // 0x10048284c
    override init(frame: CGRect) {
        gradientMaskType = .none
        gradientLayer = nil
        overlayView = MusicNPPassthroughView()
        isEnabled = true
        super.init(frame: .zero)
        addSubview(overlayView)
        guard let backdropLayer = layer as? CABackdropLayer else { return }
        if traitCollection.userInterfaceIdiom.rawValue == 6 {
            backdropLayer.backgroundColor = UIColor.black.cgColor
        } else {
            backdropLayer.groupName = "nowPlaying"
        }
    }

    required init?(coder: NSCoder) {
        gradientMaskType = .none
        gradientLayer = nil
        overlayView = MusicNPPassthroughView()
        isEnabled = true
        super.init(coder: coder)
        addSubview(overlayView)
        guard let backdropLayer = layer as? CABackdropLayer else { return }
        if traitCollection.userInterfaceIdiom.rawValue == 6 {
            backdropLayer.backgroundColor = UIColor.black.cgColor
        } else {
            backdropLayer.groupName = "nowPlaying"
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        overlayView.frame = bounds
        gradientLayer?.frame = bounds
    }

    // 0x100482468
    private func applyGradientMaskType() {
        let clear = UIColor.black.withAlphaComponent(0).cgColor
        let black = UIColor.black.cgColor
        switch gradientMaskType {
        case .none:
            gradientLayer = nil
        case .top:
            let gradient = CAGradientLayer()
            applyTimingFunctions(to: gradient)
            gradient.colors = [black, clear]
            gradientLayer = gradient
        case .bottom:
            let gradient = CAGradientLayer()
            applyTimingFunctions(to: gradient)
            gradient.colors = [clear, black]
            gradientLayer = gradient
        }
        layer.mask = gradientLayer
        gradientLayer?.frame = bounds
    }

    private func applyTimingFunctions(to gradient: CAGradientLayer) {
        let function = CAMediaTimingFunction(controlPoints: 0, 0.2, 1, 0.8)
        let selector = NSSelectorFromString("setTimingFunctions:")
        if gradient.responds(to: selector) {
            gradient.setValue([function], forKey: "timingFunctions")
        }
    }
}
