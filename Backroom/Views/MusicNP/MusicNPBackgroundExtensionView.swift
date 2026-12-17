import UIKit

final class MusicNPBackgroundExtensionView: UIView {
    let contentView: UIView
    let effectsView: MusicNPBackgroundExtensionEffectsView

    // 0x100605eac
    init(contentView: UIView) {
        self.contentView = contentView
        effectsView = MusicNPBackgroundExtensionEffectsView(referenceView: contentView)
        super.init(frame: contentView.frame)
        addSubview(contentView)
        addSubview(effectsView)
    }

    // 0x100605810
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // 0x10060586c
    override func layoutSubviews() {
        super.layoutSubviews()
        effectsView.frame = bounds
    }
}

final class MusicNPBackgroundExtensionEffectsView: UIView {
    let referenceView: UIView

    // 0x10132c740
    static let mirrorOffsets: [(Int, Int)] = [(-1, -1), (0, -1), (1, -1), (-1, 0), (1, 0), (-1, 1), (0, 1), (1, 1)]

    init(referenceView: UIView) {
        self.referenceView = referenceView
        super.init(frame: referenceView.frame)
    }

    // 0x100605978
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // 0x1006059d4
    override func layoutSublayers(of layer: CALayer) {
        super.layoutSublayers(of: layer)
        guard layer == self.layer else { return }
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        let referenceLayer = referenceView.layer
        referenceLayer.shouldRasterize = true
        referenceLayer.rasterizationScale = traitCollection.displayScale
        for (x, y) in Self.mirrorOffsets {
            guard let portal = (NSClassFromString("CAPortalLayer") as? CALayer.Type)?.init() else { continue }
            portal.name = "Portal-" + "(x=\(x), y=\(y))"
            layer.insertSublayer(portal, at: 0)
            _ = portal.perform(NSSelectorFromString("setSourceLayer:"), with: referenceLayer)
            let frame = referenceView.frame
            portal.frame = CGRect(x: frame.minX + frame.width * CGFloat(x) - CGFloat(x),
                                  y: frame.minY + frame.height * CGFloat(y) - CGFloat(y),
                                  width: frame.width, height: frame.height)
            portal.setAffineTransform(CGAffineTransform.identity.scaledBy(x: x == 0 ? 1 : -1, y: y == 0 ? 1 : -1))
        }
        CATransaction.commit()
    }
}
