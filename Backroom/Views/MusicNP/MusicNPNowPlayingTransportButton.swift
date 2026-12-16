import UIKit

@MainActor
protocol MusicNPNowPlayingTransportButtonSource: AnyObject {
    var transportIndicatorColor: UIColor { get }
}

@MainActor
protocol MusicNPCoreAnimationPackageView: UIView {
    func setTintColor(_ color: UIColor?)
}

struct MusicNPCAPackageDefinition {
}

@MainActor
final class MusicNPNowPlayingTransportButtonSources {
    static weak var shared: MusicNPNowPlayingTransportButtonSource?
}

@MainActor
class MusicNPNowPlayingTransportButton: UIButton {
    var packageView: MusicNPCoreAnimationPackageView?
    var packageDefinition: MusicNPCAPackageDefinition?
    var highlightIndicatorView: UIView?
    var highlightIndicatorWidthConstraint: NSLayoutConstraint?
    var wantsHihglightIndicator: Bool = true
    var highlightIndicatorWidth: CGFloat = 44.0

    // 0x10041c310
    override init(frame: CGRect) {
        super.init(frame: frame)
        let indicator = UIView()
        highlightIndicatorView = indicator
        indicator.translatesAutoresizingMaskIntoConstraints = false
        indicator.backgroundColor = MusicNPNowPlayingTransportButtonSources.shared?.transportIndicatorColor ?? .white
        indicator.alpha = 0
        indicator.transform = CGAffineTransform(scaleX: 1.4, y: 1.4)
        addSubview(indicator)
        let width = indicator.widthAnchor.constraint(equalToConstant: 44.0)
        highlightIndicatorWidthConstraint = width
        NSLayoutConstraint.activate([
            width,
            indicator.heightAnchor.constraint(equalTo: indicator.widthAnchor),
            indicator.centerXAnchor.constraint(equalTo: centerXAnchor),
            indicator.centerYAnchor.constraint(equalTo: centerYAnchor),
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // 0x10041c7b0
    override var isHighlighted: Bool {
        didSet { updateHighlightIndicator() }
    }

    // 0x10041c814
    private func updateHighlightIndicator() {
        guard let indicator = highlightIndicatorView else { return }
        if isHighlighted {
            UIView.animate(withDuration: 0.2, delay: 0, options: .allowUserInteraction, animations: {
                indicator.alpha = 1
                indicator.transform = .identity
            }, completion: nil)
        } else {
            UIView.animate(withDuration: 0.47, delay: 0, options: .allowUserInteraction, animations: {
                indicator.alpha = 0
                indicator.transform = CGAffineTransform(scaleX: 1.4, y: 1.4)
            }, completion: nil)
        }
    }

    // 0x1000331c8
    override var isEnabled: Bool {
        didSet {
            if oldValue != isEnabled { updateTint() }
        }
    }

    // 0x100039888
    override var intrinsicContentSize: CGSize {
        let size = super.intrinsicContentSize
        return CGSize(width: max(highlightIndicatorWidth, size.width),
                      height: max(highlightIndicatorWidth, size.height))
    }

    // 0x100046dd4
    override func layoutSubviews() {
        super.layoutSubviews()
        if let imageView = imageView {
            let rect = imageRect(forContentRect: contentRect(forBounds: bounds))
            imageView.bounds = CGRect(origin: imageView.bounds.origin, size: rect.size)
            imageView.center = CGPoint(x: rect.midX, y: rect.midY)
        }
        if let indicator = highlightIndicatorView {
            indicator.layer.cornerRadius = indicator.bounds.width * 0.5
        }
    }

    // 0x10003a2e4
    override func tintColorDidChange() {
        super.tintColorDidChange()
        updateTint()
    }

    // 0x10041cc80
    override func setImage(_ image: UIImage?, for state: UIControl.State) {
        super.setImage(image, for: state)
        updateTint()
    }

    // 0x10041cd00
    func updateTint() {
        var color: UIColor = tintColor
        if !isEnabled {
            color = color.withAlphaComponent(0.5)
        }
        imageView?.tintColor = color
        packageView?.setTintColor(color)
    }
}
