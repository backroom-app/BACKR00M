import SwiftUI
import UIKit
import QuartzCore

// 0x1cdf47494, 0x1e635f058
let global_1e635f058 = NowPlayingCustomArtworkBackgroundEffectConfiguration.Blur(
    maxRadius: 60,
    top: fn_1cdf46e40(1),
    left: fn_1cdf46e40(1),
    bottom: fn_1cdf46e40(1),
    right: fn_1cdf46e40(1)
)

// 0x1cdf48114, 0x1e635f078, 0x1e635f120
let global_1e635f078 = NowPlayingCustomArtworkBackgroundEffectConfiguration.Scrim(
    color: fn_1cdf47710(),
    intensityCurve: .linear,
    top: .init(startInset: 0, length: .init(value: .toEdge), isHidden: false, usesLegibilityFilter: false),
    left: .init(startInset: 0, length: .init(value: .toEdge), isHidden: false, usesLegibilityFilter: false),
    bottom: .init(startInset: 0, length: .init(value: .toEdge), isHidden: false, usesLegibilityFilter: false),
    right: .init(startInset: 0, length: .init(value: .toEdge), isHidden: false, usesLegibilityFilter: false)
)

// 0x1ee69e240
let global_1ee69e240: [String] = ["position", "bounds", "colors", "locations", "startPoint", "endPoint"]

// 0x1cdf44364, 0x1e635efb0, 0x1ee69e2c0
let global_1e635efb0: [String] = global_1ee69e240 + ["opacity"]

// 0x1ce24cb9c
final class NowPlayingCustomArtworkBackgroundLayer: CALayer {
    var artworkLayer: CALayer? {
        didSet { fn_1ce1c5ab4() }
    }
    var effectConfiguration = NowPlayingCustomArtworkBackgroundEffectConfiguration(blur: global_1e635f058, scrim: global_1e635f078, replica: global_1e635f098)
    var layoutRegion: CGRect = .zero
    let replicatorContainer = CALayer()
    let replicatorLayer = NowPlayingCustomArtworkBackgroundReplicatorLayer()
    let effectLayer = NowPlayingCustomArtworkBackgroundEffectLayer()
    var lastLaidOutBounds: CGRect?

    // 0x1ce1c6280, 0x1ce1c662c
    override init() {
        super.init()
    }

    // 0x1ce1c66c4, 0x1ce1c69ec
    override init(layer: Any) {
        super.init(layer: layer)
    }

    // 0x1ce1c6a78, 0x1ce1c6d88
    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    // 0x1ce1c5ab4
    func fn_1ce1c5ab4() {
        if let artworkLayer {
            if replicatorContainer.superlayer == nil {
                addSublayer(replicatorContainer)
                addSublayer(effectLayer)
                replicatorContainer.addSublayer(replicatorLayer)
                replicatorContainer.masksToBounds = true
            }
            replicatorLayer.fn_1cdfe9708(artworkLayer)
            replicatorContainer.isHidden = false
            effectLayer.isHidden = false
        } else {
            replicatorContainer.isHidden = true
            effectLayer.isHidden = true
        }
    }

    // 0x1ce1c6184, 0x1ce1c6238
    override func layoutSublayers() {
        super.layoutSublayers()
        if let lastLaidOutBounds, bounds.equalTo(lastLaidOutBounds) { return }
        lastLaidOutBounds = bounds
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        fn_1ce1c5c80(nil)
        CATransaction.commit()
    }

    // 0x1ce1c5c80
    func fn_1ce1c5c80(_ animation: CABasicAnimation?) {
        let region = layoutRegion
        let horizontalMinScale = effectConfiguration.replica.horizontal.minScale
        let boundsWidth = bounds.width
        let regionWidth = region.width
        let leading = region.minX / regionWidth
        let trailing = (boundsWidth - (regionWidth + region.minX)) / regionWidth
        let horizontalNeeded = leading <= trailing ? trailing : leading
        let horizontalClamped = horizontalNeeded <= horizontalMinScale ? horizontalMinScale : horizontalNeeded
        let horizontalScale: CGFloat = regionWidth > 0 ? horizontalClamped : 1
        let verticalMinScale = effectConfiguration.replica.vertical.minScale
        let boundsHeight = bounds.height
        let regionHeight = region.height
        let above = region.minY / regionHeight
        let below = (boundsHeight - (regionHeight + region.minY)) / regionHeight
        let verticalNeeded = above <= below ? below : above
        let verticalClamped = verticalNeeded <= verticalMinScale ? verticalMinScale : verticalNeeded
        let verticalScale: CGFloat = regionHeight > 0 ? verticalClamped : 1
        let replicator = replicatorLayer
        replicator.pendingLayoutAnimation = animation
        replicator.fn_1cdf4333c(animation, ["bounds"])   // 0x1ee6ba550
        replicator.bounds = CGRect(x: 0, y: 0, width: region.width, height: region.height)
        replicator.fn_1cdfe9804(animation, CGPoint(x: region.midX, y: region.midY))
        replicator.horizontalReplicaScale = horizontalScale
        replicator.setNeedsLayout()
        replicator.verticalReplicaScale = verticalScale
        replicator.setNeedsLayout()
        replicator.setNeedsLayout()
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        replicatorContainer.frame = bounds
        effectLayer.frame = bounds
        CATransaction.commit()
        let artworkRect = replicator.frame
        let blur = effectConfiguration.blur
        let scrim = effectConfiguration.scrim
        effectLayer.artworkRect = artworkRect
        effectLayer.blurConfiguration = blur
        effectLayer.scrimConfiguration = scrim
        if effectLayer.blurLayer.superlayer == nil {
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            effectLayer.fn_1cdf42b84()
            CATransaction.commit()
        }
        effectLayer.fn_1cdf40ad4(animation)
        effectLayer.fn_1cdf41404(animation)
    }
}

// 0x1ce23dd30
final class NowPlayingCustomArtworkBackgroundReplicatorLayer: CAReplicatorLayer {
    var horizontalReplicaScale: CGFloat = 1
    var verticalReplicaScale: CGFloat = 2
    let topReplicator = CAReplicatorLayer()
    let horizontalReplicator = CAReplicatorLayer()
    let bottomReplicator = CAReplicatorLayer()
    var layer: CALayer?
    var pendingLayoutAnimation: CABasicAnimation?

    // 0x1cdfe9f8c, 0x1cdfea05c
    override init() {
        super.init()
    }

    // 0x1cdfea080, 0x1cdfea194
    override init(layer: Any) {
        super.init(layer: layer)
    }

    // 0x1cdfea2e0
    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    // 0x1cdfe9708
    func fn_1cdfe9708(_ layer: CALayer) {
        if let current = self.layer, current === layer { return }
        if topReplicator.superlayer == nil {
            addSublayer(topReplicator)
            topReplicator.addSublayer(horizontalReplicator)
            horizontalReplicator.addSublayer(bottomReplicator)
        }
        self.layer?.removeFromSuperlayer()
        bottomReplicator.addSublayer(layer)
        self.layer = layer
        setNeedsLayout()
    }

    // 0x1cdfe9b3c, 0x1cdfe9e48
    override func layoutSublayers() {
        super.layoutSublayers()
        guard let layer else {
            pendingLayoutAnimation = nil
            return
        }
        let animation = pendingLayoutAnimation
        fn_1cdf4333c(animation, ["instanceTransform"])   // 0x1ee6a4da8
        topReplicator.fn_1cdf4333c(animation, ["instanceTransform"])   // 0x1ee6a4dd8
        horizontalReplicator.fn_1cdf4333c(animation, ["instanceTransform"])   // 0x1ee6a4e08
        bottomReplicator.fn_1cdf4333c(animation, ["instanceTransform"])   // 0x1ee6a4e38
        layer.fn_1cdf4333c(animation, ["position", "bounds"])   // 0x1ee6a4e68
        layer.frame = bounds
        instanceCount = 2
        instanceTransform = CATransform3DMakeTranslation(bounds.width * (horizontalReplicaScale + 1), 0, 0)
        topReplicator.instanceCount = 2
        topReplicator.instanceTransform = CATransform3DMakeTranslation(0, -((verticalReplicaScale + 1) * bounds.height), 0)
        horizontalReplicator.instanceCount = 2
        horizontalReplicator.instanceTransform = CATransform3DScale(CATransform3DIdentity, -horizontalReplicaScale, 1, 1)
        bottomReplicator.instanceCount = 2
        var bottomTransform = CATransform3DMakeTranslation(0, bounds.height, 0)
        bottomTransform = CATransform3DScale(bottomTransform, 1, -verticalReplicaScale, 1)
        bottomTransform = CATransform3DTranslate(bottomTransform, 0, -bounds.height, 0)
        bottomReplicator.instanceTransform = bottomTransform
        pendingLayoutAnimation = nil
    }
}

extension CALayer {
    // 0x1cdf4333c
    func fn_1cdf4333c(_ animation: CABasicAnimation?, _ keyPaths: [String]) {
        var actions: [String: any CAAction] = [:]
        for keyPath in keyPaths {
            if let animation {
                if let copy = animation.copy() as? CABasicAnimation {
                    copy.keyPath = keyPath
                    actions[keyPath] = copy
                }
            } else {
                actions[keyPath] = NSNull()
                removeAnimation(forKey: keyPath)
            }
        }
        self.actions = actions
    }

    // 0x1cdfe9804
    func fn_1cdfe9804(_ animation: CABasicAnimation?, _ position: CGPoint) {
        if let animation, let spring = animation as? CASpringAnimation {
            let oldPosition = self.position
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            self.position = position
            CATransaction.commit()
            if let copy = spring.copy() as? CASpringAnimation {
                copy.keyPath = "position"
                copy.isAdditive = true
                copy.fromValue = NSValue(cgPoint: CGPoint(x: oldPosition.x - position.x, y: oldPosition.y - position.y))
                copy.toValue = NSValue(cgPoint: .zero)
                var key = "additivePosition-"
                key.append(UUID().description)
                add(copy, forKey: key)
            }
        } else {
            fn_1cdfe9e90()
            fn_1cdf4333c(animation, ["position"])   // 0x1ee6a4ea8
            self.position = position
        }
    }

    // 0x1cdfe9e90
    func fn_1cdfe9e90() {
        for key in animationKeys() ?? [] where key.hasPrefix("additivePosition-") {
            removeAnimation(forKey: key)
        }
    }
}

// 0x1cdf43718
func fn_1cdf43718(_ elements: [CGColor]) -> [Any] {
    var result: [Any] = []
    result.reserveCapacity(elements.count)
    for element in elements {
        result.append(element)
    }
    return result
}

// 0x1cdf45d10
func fn_1cdf45d10(_ intensityCurve: UnitCurve, _ maxIntensity: CGFloat) -> ([CGColor], [NSNumber]) {
    let count = intensityCurve == .linear ? 2 : 16
    var colors: [CGColor] = []
    var locations: [NSNumber] = []
    for index in 0..<count {
        let location = Double(index) / Double(count - 1)
        let alpha = maxIntensity * intensityCurve.value(at: location)
        colors.append(UIColor(white: 0, alpha: alpha).cgColor)
        locations.append(NSNumber(value: location))
    }
    return (colors, locations)
}

// 0x1cdf45f48
func fn_1cdf45f48(_ color: UIColor, _ intensityCurve: UnitCurve) -> ([CGColor], [NSNumber]) {
    let baseAlpha = color.cgColor.alpha
    let count = intensityCurve == .linear ? 2 : 16
    var colors: [CGColor] = []
    var locations: [NSNumber] = []
    for index in 0..<count {
        let location = Double(index) / Double(count - 1)
        colors.append(color.withAlphaComponent(baseAlpha * intensityCurve.value(at: location)).cgColor)
        locations.append(NSNumber(value: location))
    }
    return (colors, locations)
}

// 0x1cdf46290
func fn_1cdf46290() -> CAFilter {
    let filter = CAFilter(type: kCAFilterVariableBlur)
    filter.name = "variableBlur"
    filter.setValue("NowPlayingCustomArtworkBackgroundRadiusMap", forKey: "inputSourceSublayerName")
    filter.setValue(true, forKey: "inputNormalizeEdges")
    filter.setValue(true, forKey: "inputDither")
    filter.setValue(0, forKey: "inputRadius")
    return filter
}

// 0x1ce238cf4
fileprivate struct BlurEdgeInputs {
    var startPoint: CGFloat
    var distance: CGFloat
    var viewExtent: CGFloat
    var towardsOrigin: Bool
    var intensityCurve: UnitCurve
    var maxIntensity: CGFloat
}

// 0x1ce238d24
fileprivate struct EdgeRampInputs {
    var size: CGSize
    var left: BlurEdgeInputs
    var right: BlurEdgeInputs
    var top: BlurEdgeInputs
    var bottom: BlurEdgeInputs
}

// 0x1ce238c58
fileprivate final class ScrimLayer: CAGradientLayer {
    var usesLegibilityFilter = false {
        didSet {
            if usesLegibilityFilter != oldValue {
                filters = usesLegibilityFilter ? [legibilityFilter] : []
            }
        }
    }

    // 0x1cdf443b8
    lazy var legibilityFilter: CAFilter = {
        let saturation = CAColorMatrixMakeSaturation(2.4)
        let filter = CAFilter(type: kCAFilterVibrantColorMatrix)
        let base = CAColorMatrix(
            m11: 0.3, m12: 0, m13: 0, m14: 0, m15: 0.0651,
            m21: 0, m22: 0.3, m23: 0, m24: 0, m25: 0.0651,
            m31: 0, m32: 0, m33: 0.3, m34: 0, m35: 0.0651,
            m41: 0, m42: 0, m43: 0, m44: 1, m45: 0
        )   // 0x1ce1ed280
        let matrix = CAColorMatrixConcat(base, saturation)
        filter.setValue(NSValue(caColorMatrix: matrix), forKey: "inputColorMatrix")
        return filter
    }()

    // 0x1cdf444f4
    override init() {
        super.init()
    }

    // 0x1cdf4454c
    override init(layer: Any) {
        super.init(layer: layer)
    }

    // 0x1cdf44604
    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }
}

// 0x1ce238c8c
fileprivate final class EdgeRampField: CALayer {
    let leftRamp = CAGradientLayer()
    let rightRamp = CAGradientLayer()
    let topRamp = CAGradientLayer()
    let bottomRamp = CAGradientLayer()

    // 0x1cdf446c8, 0x1cdf447cc
    override init() {
        super.init()
        addSublayer(leftRamp)
        addSublayer(rightRamp)
        addSublayer(topRamp)
        addSublayer(bottomRamp)
    }

    // 0x1cdf447f0, 0x1cdf448e4
    override init(layer: Any) {
        super.init(layer: layer)
    }

    // 0x1cdf44a3c
    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    // 0x1cdf44a64
    func fn_1cdf44a64(_ inputs: EdgeRampInputs, _ animation: CABasicAnimation?) {
        let size = inputs.size
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        frame = CGRect(x: 0, y: 0, width: size.width, height: size.height)
        CATransaction.commit()

        let left = inputs.left
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        leftRamp.frame = CGRect(x: 0, y: 0, width: size.width, height: size.height)
        CATransaction.commit()
        let leftExtent = left.viewExtent
        if leftExtent > 0 {
            leftRamp.fn_1cdf4333c(leftRamp.isHidden ? nil : animation, global_1ee69e240)
            leftRamp.isHidden = false
            let ramps = fn_1cdf45d10(left.intensityCurve, left.maxIntensity)
            leftRamp.colors = fn_1cdf43718(ramps.0)
            leftRamp.locations = ramps.1
            let start = left.startPoint / leftExtent
            let delta = left.distance <= 0.5 ? 0.5 / leftExtent : left.distance / leftExtent
            let end = left.towardsOrigin ? start - delta : start + delta
            leftRamp.startPoint = CGPoint(x: start, y: 0.5)
            leftRamp.endPoint = CGPoint(x: end, y: 0.5)
        } else {
            leftRamp.isHidden = true
        }

        let right = inputs.right
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        rightRamp.frame = CGRect(x: 0, y: 0, width: size.width, height: size.height)
        CATransaction.commit()
        let rightExtent = right.viewExtent
        if rightExtent > 0 {
            rightRamp.fn_1cdf4333c(rightRamp.isHidden ? nil : animation, global_1ee69e240)
            rightRamp.isHidden = false
            let ramps = fn_1cdf45d10(right.intensityCurve, right.maxIntensity)
            rightRamp.colors = fn_1cdf43718(ramps.0)
            rightRamp.locations = ramps.1
            let start = right.startPoint / rightExtent
            let delta = right.distance <= 0.5 ? 0.5 / rightExtent : right.distance / rightExtent
            let end = right.towardsOrigin ? start - delta : start + delta
            rightRamp.startPoint = CGPoint(x: start, y: 0.5)
            rightRamp.endPoint = CGPoint(x: end, y: 0.5)
        } else {
            rightRamp.isHidden = true
        }

        let top = inputs.top
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        topRamp.frame = CGRect(x: 0, y: 0, width: size.width, height: size.height)
        CATransaction.commit()
        let topExtent = top.viewExtent
        if topExtent > 0 {
            topRamp.fn_1cdf4333c(topRamp.isHidden ? nil : animation, global_1ee69e240)
            topRamp.isHidden = false
            let ramps = fn_1cdf45d10(top.intensityCurve, top.maxIntensity)
            topRamp.colors = fn_1cdf43718(ramps.0)
            topRamp.locations = ramps.1
            let start = top.startPoint / topExtent
            let delta = top.distance <= 0.5 ? 0.5 / topExtent : top.distance / topExtent
            let end = top.towardsOrigin ? start - delta : start + delta
            topRamp.startPoint = CGPoint(x: 0.5, y: start)
            topRamp.endPoint = CGPoint(x: 0.5, y: end)
        } else {
            topRamp.isHidden = true
        }

        let bottom = inputs.bottom
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        bottomRamp.frame = CGRect(x: 0, y: 0, width: size.width, height: size.height)
        CATransaction.commit()
        let bottomExtent = bottom.viewExtent
        if bottomExtent > 0 {
            bottomRamp.fn_1cdf4333c(bottomRamp.isHidden ? nil : animation, global_1ee69e240)
            bottomRamp.isHidden = false
            let ramps = fn_1cdf45d10(bottom.intensityCurve, bottom.maxIntensity)
            bottomRamp.colors = fn_1cdf43718(ramps.0)
            bottomRamp.locations = ramps.1
            let start = bottom.startPoint / bottomExtent
            let delta = bottom.distance <= 0.5 ? 0.5 / bottomExtent : bottom.distance / bottomExtent
            let end = bottom.towardsOrigin ? start - delta : start + delta
            bottomRamp.startPoint = CGPoint(x: 0.5, y: start)
            bottomRamp.endPoint = CGPoint(x: 0.5, y: end)
        } else {
            bottomRamp.isHidden = true
        }
    }
}

// 0x1ce238cc0
extension NowPlayingCustomArtworkBackgroundEffectLayer {
fileprivate final class BlurLayer: CABackdropLayer {
    let radiusMap = EdgeRampField()
    let opacityMask = EdgeRampField()

    // 0x1cdf451f4, 0x1cdf453a4
    override init() {
        super.init()
        scale = 0.5
        allowsInPlaceFiltering = true
        radiusMap.name = "NowPlayingCustomArtworkBackgroundRadiusMap"
        radiusMap.shouldRasterize = true
        radiusMap.rasterizationScale = 1
        addSublayer(radiusMap)
        mask = opacityMask
        filters = [fn_1cdf46290()]
    }

    // 0x1cdf453c8
    override init(layer: Any) {
        super.init(layer: layer)
    }

    // 0x1cdf45550
    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    // 0x1cdf4301c
    func fn_1cdf4301c(_ radiusInputs: EdgeRampInputs, _ opacityInputs: EdgeRampInputs, _ maxRadius: CGFloat, _ animation: CABasicAnimation?) {
        radiusMap.fn_1cdf44a64(radiusInputs, animation)
        opacityMask.fn_1cdf44a64(opacityInputs, animation)
        let keyPath = "filters.variableBlur.inputRadius"
        if let animation, let copy = animation.copy() as? CABasicAnimation {
            let fromValue: CGFloat?
            if let current = value(forKeyPath: keyPath), let radius = current as? CGFloat {
                if radius != maxRadius {
                    fromValue = radius
                } else {
                    return
                }
            } else {
                fromValue = nil
            }
            copy.keyPath = keyPath
            copy.fromValue = fromValue.map { NSNumber(value: Double($0)) }
            copy.toValue = NSNumber(value: Double(maxRadius))
            add(copy, forKey: keyPath)
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            setValue(maxRadius, forKeyPath: keyPath)
            CATransaction.commit()
        } else {
            removeAnimation(forKey: keyPath)
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            setValue(maxRadius, forKeyPath: keyPath)
            CATransaction.commit()
        }
    }
}
}

// 0x1ce238c18
final class NowPlayingCustomArtworkBackgroundEffectLayer: CALayer {
    var artworkRect: CGRect = .zero
    var blurConfiguration = global_1e635f058
    var scrimConfiguration = global_1e635f078
    fileprivate let blurLayer = BlurLayer()
    fileprivate let leftScrim = ScrimLayer()
    fileprivate let rightScrim = ScrimLayer()
    fileprivate let topScrim = ScrimLayer()
    fileprivate let bottomScrim = ScrimLayer()
    fileprivate let topLeftCornerScrim = ScrimLayer()
    fileprivate let topRightCornerScrim = ScrimLayer()
    fileprivate let bottomLeftCornerScrim = ScrimLayer()
    fileprivate let bottomRightCornerScrim = ScrimLayer()
    var lastLaidOutBounds: CGRect?

    // 0x1cdf439b8, 0x1cdf43bf0
    override init() {
        super.init()
    }

    // 0x1cdf43c14, 0x1cdf43e90
    override init(layer: Any) {
        super.init(layer: layer)
    }

    // 0x1cdf4410c
    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    // 0x1cdf40988, 0x1cdf40a8c
    override func layoutSublayers() {
        super.layoutSublayers()
        if let lastLaidOutBounds, bounds.equalTo(lastLaidOutBounds) { return }
        lastLaidOutBounds = bounds
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        if blurLayer.superlayer == nil {
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            fn_1cdf42b84()
            CATransaction.commit()
        }
        fn_1cdf40ad4(nil)
        fn_1cdf41404(nil)
        CATransaction.commit()
    }

    // 0x1cdf42b84
    func fn_1cdf42b84() {
        addSublayer(blurLayer)
        addSublayer(leftScrim)
        addSublayer(rightScrim)
        addSublayer(topScrim)
        addSublayer(bottomScrim)
        addSublayer(topLeftCornerScrim)
        addSublayer(topRightCornerScrim)
        addSublayer(bottomLeftCornerScrim)
        addSublayer(bottomRightCornerScrim)
        for corner in [topLeftCornerScrim, topRightCornerScrim, bottomLeftCornerScrim, bottomRightCornerScrim] {
            corner.type = .radial
        }
        for scrim in [leftScrim, rightScrim, topScrim, bottomScrim, topLeftCornerScrim, topRightCornerScrim, bottomLeftCornerScrim, bottomRightCornerScrim] {
            scrim.opacity = 0
        }
        setNeedsLayout()
        layoutIfNeeded()
    }

    // 0x1cdf40ad4
    func fn_1cdf40ad4(_ animation: CABasicAnimation?) {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        blurLayer.frame = bounds
        CATransaction.commit()
        let blur = blurConfiguration

        let leftStart = artworkRect.minX + blur.left.startInset
        let leftExtent = bounds.width
        let leftDistance: CGFloat = switch blur.left.length.value {
        case .toEdge: leftStart
        case .length(let length): length
        }
        let left = BlurEdgeInputs(startPoint: leftStart, distance: leftDistance, viewExtent: leftExtent, towardsOrigin: true, intensityCurve: blur.left.intensityCurve, maxIntensity: blur.left.maxIntensity)

        let rightStart = artworkRect.maxX - blur.right.startInset
        let rightExtent = bounds.width
        let rightDistance: CGFloat = switch blur.right.length.value {
        case .toEdge: rightExtent - rightStart
        case .length(let length): length
        }
        let right = BlurEdgeInputs(startPoint: rightStart, distance: rightDistance, viewExtent: rightExtent, towardsOrigin: false, intensityCurve: blur.right.intensityCurve, maxIntensity: blur.right.maxIntensity)

        let topStart = artworkRect.minY + blur.top.startInset
        let topExtent = bounds.height
        let topDistance: CGFloat = switch blur.top.length.value {
        case .toEdge: topStart
        case .length(let length): length
        }
        let top = BlurEdgeInputs(startPoint: topStart, distance: topDistance, viewExtent: topExtent, towardsOrigin: true, intensityCurve: blur.top.intensityCurve, maxIntensity: blur.top.maxIntensity)

        let bottomStart = artworkRect.maxY - blur.bottom.startInset
        let bottomExtent = bounds.height
        let bottomDistance: CGFloat = switch blur.bottom.length.value {
        case .toEdge: bottomExtent - bottomStart
        case .length(let length): length
        }
        let bottom = BlurEdgeInputs(startPoint: bottomStart, distance: bottomDistance, viewExtent: bottomExtent, towardsOrigin: false, intensityCurve: blur.bottom.intensityCurve, maxIntensity: blur.bottom.maxIntensity)

        let radiusInputs = EdgeRampInputs(size: bounds.size, left: left, right: right, top: top, bottom: bottom)

        var opacityLeft = left
        opacityLeft.distance = CGFloat.minimum(leftDistance, 20)
        opacityLeft.intensityCurve = .linear
        opacityLeft.maxIntensity = 1
        var opacityRight = right
        opacityRight.distance = CGFloat.minimum(rightDistance, 20)
        opacityRight.intensityCurve = .linear
        opacityRight.maxIntensity = 1
        var opacityTop = top
        opacityTop.distance = CGFloat.minimum(topDistance, 20)
        opacityTop.intensityCurve = .linear
        opacityTop.maxIntensity = 1
        var opacityBottom = bottom
        opacityBottom.distance = CGFloat.minimum(bottomDistance, 20)
        opacityBottom.intensityCurve = .linear
        opacityBottom.maxIntensity = 1
        let opacityInputs = EdgeRampInputs(size: bounds.size, left: opacityLeft, right: opacityRight, top: opacityTop, bottom: opacityBottom)

        blurLayer.fn_1cdf4301c(radiusInputs, opacityInputs, blur.maxRadius, animation)
    }

    // 0x1cdf41404
    func fn_1cdf41404(_ animation: CABasicAnimation?) {
        let scrim = scrimConfiguration
        let color = UIColor(scrim.color)
        let ramps = fn_1cdf45f48(color, scrim.intensityCurve)

        let left = scrim.left
        let leftStart = artworkRect.minX + left.startInset
        let leftDistance: CGFloat = switch left.length.value {
        case .toEdge: leftStart
        case .length(let length): length
        }
        let right = scrim.right
        let rightStart = artworkRect.maxX - right.startInset
        let rightDistance: CGFloat = switch right.length.value {
        case .toEdge: bounds.width - rightStart
        case .length(let length): length
        }
        let top = scrim.top
        let topStart = artworkRect.minY + top.startInset
        let topDistance: CGFloat = switch top.length.value {
        case .toEdge: topStart
        case .length(let length): length
        }
        let bottom = scrim.bottom
        let bottomStart = artworkRect.maxY - bottom.startInset
        let bottomDistance: CGFloat = switch bottom.length.value {
        case .toEdge: bounds.height - bottomStart
        case .length(let length): length
        }
        let topEdge: CGFloat = top.isHidden ? 0 : topStart
        let bottomEdge: CGFloat = bottom.isHidden ? bounds.height : bottomStart
        let verticalSpan = bottomEdge - topEdge
        let leftEdge: CGFloat = left.isHidden ? 0 : leftStart
        let rightEdge: CGFloat = right.isHidden ? bounds.width : rightStart

        let leftWidth = bounds.width
        let sideHeight: CGFloat = verticalSpan <= 0 ? 0 : verticalSpan
        leftScrim.fn_1cdf4333c(animation, global_1e635efb0)
        leftScrim.opacity = left.isHidden ? 0 : 1
        leftScrim.usesLegibilityFilter = left.usesLegibilityFilter
        leftScrim.frame = CGRect(x: leftStart - leftWidth, y: topEdge, width: leftWidth, height: sideHeight)
        if leftDistance > 0, leftWidth > 0 {
            let fraction = (leftWidth < leftDistance ? leftWidth : leftDistance) / leftWidth
            leftScrim.startPoint = CGPoint(x: 1, y: 0.5)
            leftScrim.endPoint = CGPoint(x: 1 - fraction, y: 0.5)
            leftScrim.colors = fn_1cdf43718(ramps.0)
            leftScrim.locations = ramps.1
        } else {
            leftScrim.startPoint = CGPoint(x: 0, y: 0)
            leftScrim.endPoint = CGPoint(x: 1, y: 1)
            leftScrim.colors = [color.cgColor, color.cgColor]
            leftScrim.locations = [0, 1]
        }

        let rightWidth = bounds.width
        rightScrim.fn_1cdf4333c(animation, global_1e635efb0)
        rightScrim.opacity = right.isHidden ? 0 : 1
        rightScrim.usesLegibilityFilter = right.usesLegibilityFilter
        let horizontalSpan = rightEdge - leftEdge
        rightScrim.frame = CGRect(x: rightStart, y: topEdge, width: rightWidth, height: sideHeight)
        if rightDistance > 0, rightWidth > 0 {
            let fraction = (rightWidth < rightDistance ? rightWidth : rightDistance) / rightWidth
            rightScrim.startPoint = CGPoint(x: 0, y: 0.5)
            rightScrim.endPoint = CGPoint(x: fraction, y: 0.5)
            rightScrim.colors = fn_1cdf43718(ramps.0)
            rightScrim.locations = ramps.1
        } else {
            rightScrim.startPoint = CGPoint(x: 0, y: 0)
            rightScrim.endPoint = CGPoint(x: 1, y: 1)
            rightScrim.colors = [color.cgColor, color.cgColor]
            rightScrim.locations = [0, 1]
        }

        let topHeight = bounds.height
        let sideWidth: CGFloat = horizontalSpan <= 0 ? 0 : horizontalSpan
        topScrim.fn_1cdf4333c(animation, global_1e635efb0)
        let topOpacity: Float = top.isHidden ? 0 : 1
        topScrim.opacity = topOpacity
        topScrim.usesLegibilityFilter = top.usesLegibilityFilter
        topScrim.frame = CGRect(x: leftEdge, y: topStart - topHeight, width: sideWidth, height: topHeight)
        if topDistance > 0, topHeight > 0 {
            let fraction = (topHeight < topDistance ? topHeight : topDistance) / topHeight
            topScrim.startPoint = CGPoint(x: 0.5, y: 1)
            topScrim.endPoint = CGPoint(x: 0.5, y: 1 - fraction)
            topScrim.colors = fn_1cdf43718(ramps.0)
            topScrim.locations = ramps.1
        } else {
            topScrim.startPoint = CGPoint(x: 0, y: 0)
            topScrim.endPoint = CGPoint(x: 1, y: 1)
            topScrim.colors = [color.cgColor, color.cgColor]
            topScrim.locations = [0, 1]
        }

        let bottomHeight = bounds.height
        bottomScrim.fn_1cdf4333c(animation, global_1e635efb0)
        let bottomOpacity: Float = bottom.isHidden ? 0 : 1
        bottomScrim.opacity = bottomOpacity
        bottomScrim.usesLegibilityFilter = bottom.usesLegibilityFilter
        bottomScrim.frame = CGRect(x: leftEdge, y: bottomStart, width: sideWidth, height: bottomHeight)
        if bottomDistance > 0, bottomHeight > 0 {
            let fraction = (bottomHeight < bottomDistance ? bottomHeight : bottomDistance) / bottomHeight
            bottomScrim.startPoint = CGPoint(x: 0.5, y: 0)
            bottomScrim.endPoint = CGPoint(x: 0.5, y: fraction)
            bottomScrim.colors = fn_1cdf43718(ramps.0)
            bottomScrim.locations = ramps.1
        } else {
            bottomScrim.startPoint = CGPoint(x: 0, y: 0)
            bottomScrim.endPoint = CGPoint(x: 1, y: 1)
            bottomScrim.colors = [color.cgColor, color.cgColor]
            bottomScrim.locations = [0, 1]
        }

        let topLeftWidth = bounds.width
        let topLeftHeight = bounds.height
        topLeftCornerScrim.fn_1cdf4333c(animation, global_1e635efb0)
        topLeftCornerScrim.opacity = left.isHidden ? 0 : topOpacity
        topLeftCornerScrim.frame = CGRect(x: leftStart - topLeftWidth, y: topStart - topLeftHeight, width: topLeftWidth, height: topLeftHeight)
        topLeftCornerScrim.usesLegibilityFilter = left.usesLegibilityFilter || top.usesLegibilityFilter
        topLeftCornerScrim.startPoint = CGPoint(x: 1, y: 1)
        let topLeftX: CGFloat = topLeftWidth > 0 ? (topLeftWidth < leftDistance ? topLeftWidth : leftDistance) / topLeftWidth : 0
        let topLeftY: CGFloat = topLeftHeight > 0 ? (topLeftHeight < topDistance ? topLeftHeight : topDistance) / topLeftHeight : 0
        topLeftCornerScrim.endPoint = CGPoint(x: 1 - topLeftX, y: 1 - topLeftY)
        topLeftCornerScrim.colors = fn_1cdf43718(ramps.0)
        topLeftCornerScrim.locations = ramps.1

        let topRightWidth = bounds.width
        let topRightHeight = bounds.height
        topRightCornerScrim.fn_1cdf4333c(animation, global_1e635efb0)
        topRightCornerScrim.opacity = right.isHidden ? 0 : topOpacity
        topRightCornerScrim.frame = CGRect(x: rightStart, y: topStart - topRightHeight, width: topRightWidth, height: topRightHeight)
        topRightCornerScrim.usesLegibilityFilter = right.usesLegibilityFilter || top.usesLegibilityFilter
        topRightCornerScrim.startPoint = CGPoint(x: 0, y: 1)
        let topRightX: CGFloat = topRightWidth > 0 ? (topRightWidth < rightDistance ? topRightWidth : rightDistance) / topRightWidth : 0
        let topRightY: CGFloat = topRightHeight > 0 ? (topRightHeight < topDistance ? topRightHeight : topDistance) / topRightHeight : 0
        topRightCornerScrim.endPoint = CGPoint(x: topRightX, y: 1 - topRightY)
        topRightCornerScrim.colors = fn_1cdf43718(ramps.0)
        topRightCornerScrim.locations = ramps.1

        let bottomLeftWidth = bounds.width
        let bottomLeftHeight = bounds.height
        bottomLeftCornerScrim.fn_1cdf4333c(animation, global_1e635efb0)
        bottomLeftCornerScrim.opacity = left.isHidden ? 0 : bottomOpacity
        bottomLeftCornerScrim.frame = CGRect(x: leftStart - bottomLeftWidth, y: bottomStart, width: bottomLeftWidth, height: bottomLeftHeight)
        bottomLeftCornerScrim.usesLegibilityFilter = left.usesLegibilityFilter || bottom.usesLegibilityFilter
        bottomLeftCornerScrim.startPoint = CGPoint(x: 1, y: 0)
        let bottomLeftX: CGFloat = bottomLeftWidth > 0 ? (bottomLeftWidth < leftDistance ? bottomLeftWidth : leftDistance) / bottomLeftWidth : 0
        let bottomLeftY: CGFloat = bottomLeftHeight > 0 ? (bottomLeftHeight < bottomDistance ? bottomLeftHeight : bottomDistance) / bottomLeftHeight : 0
        bottomLeftCornerScrim.endPoint = CGPoint(x: 1 - bottomLeftX, y: bottomLeftY)
        bottomLeftCornerScrim.colors = fn_1cdf43718(ramps.0)
        bottomLeftCornerScrim.locations = ramps.1

        let bottomRightWidth = bounds.width
        let bottomRightHeight = bounds.height
        bottomRightCornerScrim.fn_1cdf4333c(animation, global_1e635efb0)
        bottomRightCornerScrim.opacity = right.isHidden ? 0 : bottomOpacity
        bottomRightCornerScrim.frame = CGRect(x: rightStart, y: bottomStart, width: bottomRightWidth, height: bottomRightHeight)
        bottomRightCornerScrim.usesLegibilityFilter = right.usesLegibilityFilter || bottom.usesLegibilityFilter
        bottomRightCornerScrim.startPoint = CGPoint(x: 0, y: 0)
        let bottomRightX: CGFloat = bottomRightWidth > 0 ? (bottomRightWidth < rightDistance ? bottomRightWidth : rightDistance) / bottomRightWidth : 0
        let bottomRightY: CGFloat = bottomRightHeight > 0 ? (bottomRightHeight < bottomDistance ? bottomRightHeight : bottomDistance) / bottomRightHeight : 0
        bottomRightCornerScrim.endPoint = CGPoint(x: bottomRightX, y: bottomRightY)
        bottomRightCornerScrim.colors = fn_1cdf43718(ramps.0)
        bottomRightCornerScrim.locations = ramps.1
    }
}
