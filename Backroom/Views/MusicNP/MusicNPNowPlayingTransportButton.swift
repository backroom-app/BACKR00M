import UIKit

@MainActor
protocol MusicNPNowPlayingTransportButtonSource: AnyObject {
    var transportIndicatorColor: UIColor { get }
}

@MainActor
final class MusicNPNowPlayingTransportButtonSources {
    static weak var shared: MusicNPNowPlayingTransportButtonSource?
}

@MainActor
class MusicNPNowPlayingTransportButton: MusicNPMPButton {
    var packageView: MusicNPCoreAnimationPackageView? {
        // 0x10003952c
        didSet {
            if let packageView, let oldValue, packageView == oldValue { return }
            if packageView == nil, oldValue == nil { return }
            if let oldValue, oldValue.superview == self {
                oldValue.removeFromSuperview()
            }
            if let packageView, packageView.superview != self {
                packageView.isUserInteractionEnabled = false
                addSubview(packageView)
                NSLayoutConstraint.activate([
                    packageView.leadingAnchor.constraint(equalTo: leadingAnchor),
                    packageView.trailingAnchor.constraint(equalTo: trailingAnchor),
                    packageView.topAnchor.constraint(equalTo: topAnchor),
                    packageView.bottomAnchor.constraint(equalTo: bottomAnchor),
                ])
            }
            updateTint()
        }
    }

    var packageDefinition: MusicNPCAPackageDefinition? {
        // 0x100033258
        didSet {
            guard let packageDefinition else {
                packageView = nil
                return
            }
            setImage(nil, for: .normal)
            let view = packageView ?? {
                let view = MusicNPCoreAnimationPackageView(definition: packageDefinition)
                view.translatesAutoresizingMaskIntoConstraints = false
                return view
            }()
            view.definition = packageDefinition
            view.transform = isHighlighted ? CGAffineTransform(scaleX: 0.8, y: 0.8) : .identity
            packageView = view
            updateTint()
        }
    }

    var highlightIndicatorView: UIView?
    var highlightIndicatorWidthConstraint: NSLayoutConstraint?
    var wantsHihglightIndicator: Bool = true
    var highlightIndicatorWidth: CGFloat = 44.0

    // 0x10041c310
    override init(frame: CGRect) {
        packageView = nil
        packageDefinition = nil
        super.init(frame: frame)
        let indicator = UIView()
        highlightIndicatorView = indicator
        indicator.translatesAutoresizingMaskIntoConstraints = false
        indicator.backgroundColor = UIColor.label
        indicator.alpha = 0
        indicator.transform = CGAffineTransform(scaleX: 1.4, y: 1.4)
        insertSubview(indicator, at: 0)
        let width = indicator.widthAnchor.constraint(equalToConstant: 44.0)
        highlightIndicatorWidthConstraint = width
        NSLayoutConstraint.activate([
            width,
            indicator.heightAnchor.constraint(equalTo: indicator.widthAnchor),
            indicator.centerXAnchor.constraint(equalTo: centerXAnchor),
            indicator.centerYAnchor.constraint(equalTo: centerYAnchor),
        ])
        imageView?.contentMode = .scaleAspectFit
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
        if isHighlighted {
            UIView.animate(withDuration: 0.2, delay: 0, options: .allowUserInteraction, animations: {
                self.applyHighlightedAppearance()
            }, completion: nil)
        } else {
            UIView.animate(withDuration: 0.47, delay: 0, options: .allowUserInteraction, animations: {
                self.applyUnhighlightedAppearance()
            }, completion: nil)
            UIView.animate(withDuration: 0.2, delay: 0, options: .allowUserInteraction, animations: {
                self.applyUnhighlightedIndicatorScale()
            }, completion: nil)
        }
    }

    // 0x10041ca40
    private func applyHighlightedAppearance() {
        imageView?.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
        packageView?.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
        guard let indicator = highlightIndicatorView else { fatalError() }
        indicator.alpha = isHovered ? 0 : 0.1
        indicator.transform = CGAffineTransform(scaleX: 1.2, y: 1.2)
    }

    // 0x10041cb78
    private func applyUnhighlightedAppearance() {
        imageView?.transform = .identity
        packageView?.transform = .identity
        guard let indicator = highlightIndicatorView else { fatalError() }
        indicator.alpha = 0
    }

    // 0x10041cc14
    private func applyUnhighlightedIndicatorScale() {
        guard let indicator = highlightIndicatorView else { fatalError() }
        indicator.transform = CGAffineTransform(scaleX: 1.4, y: 1.4)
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
        guard let indicator = highlightIndicatorView else { fatalError() }
        indicator.layer.cornerRadius = indicator.bounds.width * 0.5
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
        tintAdjustmentMode = isEnabled ? .automatic : .normal
        imageView?.tintColor = color
        packageView?.foregroundColor = color
    }
}
