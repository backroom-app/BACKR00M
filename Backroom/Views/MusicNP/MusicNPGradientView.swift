import UIKit

struct MusicNPGradient: Equatable {
    var kind: CAGradientLayerType
    var colors: [UIColor]?
    var locations: [CGFloat]?
    var interpolations: [CAMediaTimingFunction]?
    var startPoint: CGPoint
    var endPoint: CGPoint

    // 0x100d96bd4
    init(
        kind: CAGradientLayerType,
        colors: [UIColor]?,
        locations: [CGFloat]?,
        interpolations: [CAMediaTimingFunction]?,
        startPoint: CGPoint,
        endPoint: CGPoint
    ) {
        self.kind = kind
        self.colors = colors
        self.locations = locations
        self.interpolations = interpolations
        self.startPoint = startPoint
        self.endPoint = endPoint
    }

    // 0x100d97ce4
    mutating func flip() {
        swap(&startPoint, &endPoint)
    }

    // 0x100d97cf0
    func flipped() -> MusicNPGradient {
        var gradient = self
        gradient.flip()
        return gradient
    }

    // 0x100d97d44
    static func == (lhs: MusicNPGradient, rhs: MusicNPGradient) -> Bool {
        lhs.kind == rhs.kind
            && lhs.colors == rhs.colors
            && lhs.locations == rhs.locations
            && lhs.interpolations == rhs.interpolations
            && lhs.startPoint == rhs.startPoint
            && lhs.endPoint == rhs.endPoint
    }
}

@MainActor
final class MusicNPGradientView: UIView {
    var typedConfiguration: MusicNPGradient {
        // 0x100d97234
        didSet {
            if oldValue != typedConfiguration {
                apply(typedConfiguration)
            }
        }
    }

    // 0x100d97144
    override class var layerClass: AnyClass {
        CAGradientLayer.self
    }

    // 0x100d96fb4
    init(configuration: MusicNPGradient) {
        typedConfiguration = configuration
        super.init(frame: .zero)
        apply(configuration)
    }

    // 0x100d970e8
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // 0x100d96ca8
    private func apply(_ configuration: MusicNPGradient) {
        guard let gradientLayer = layer as? CAGradientLayer else { return }
        gradientLayer.type = configuration.kind
        gradientLayer.locations = configuration.locations?.map { NSNumber(value: Double($0)) }
        if gradientLayer.responds(to: NSSelectorFromString("setInterpolations:")) {
            gradientLayer.setValue(configuration.interpolations, forKey: "interpolations")
        }
        gradientLayer.colors = configuration.colors?.map(\.cgColor)
        gradientLayer.startPoint = configuration.startPoint
        gradientLayer.endPoint = configuration.endPoint
    }
}
