import UIKit

struct MusicNPTrackMetadata {
    enum StringKind {
        case none
        case text(String)

        var string: String? {
            if case .text(let value) = self { return value }
            return nil
        }
    }

    var title: StringKind
    var subtitle: StringKind

    static let notDefined = MusicNPTrackMetadata(title: .none, subtitle: .none)
}

@MainActor
protocol MusicNPTrackTitleStackViewTransitioning: AnyObject {
    func coordinatedLabels() -> (title: MusicNPTrackTitleStackViewLabel, subtitle: MusicNPTrackTitleStackViewLabel?)?
}

@MainActor
final class MusicNPTrackTitleStackViewLabel {
    struct Attributes {
        struct Marquee {
            var isEnabled: Bool
            var contentGap: CGFloat
            var fadeInsets: NSDirectionalEdgeInsets
        }

        struct Action {
            var primary: (() -> Void)?
            var menu: UIMenu?
            var disabledColor: UIColor?
        }

        var font: UIFont
        var color: UIColor
        var isHidden: Bool
        var marquee: Marquee
        var action: Action?
    }

    var attributes: Attributes
    var text: MusicNPTrackMetadata.StringKind = .none {
        didSet {
            guard oldValue.string != text.string else { return }
            updateContent()
        }
    }
    var lineOutsets: UIEdgeInsets = .zero
    let view: UIView
    var contentViewKind: Int = 0

    init(attributes: Attributes) {
        self.attributes = attributes
        let label = UILabel()
        label.font = attributes.font
        label.textColor = attributes.color
        if attributes.marquee.isEnabled {
            self.view = MusicNPMarqueeView(contentView: label, contentGap: attributes.marquee.contentGap, fadeEdgeInsets: attributes.marquee.fadeInsets)
        } else {
            self.view = label
        }
    }

    // 0x100db1e08
    func updateContent() {
        if let button = view as? UIButton {
            var configuration = button.configuration ?? .plain()
            configuration.title = text.string
            button.configuration = configuration
        } else if let marquee = view as? MusicNPMarqueeView {
            marquee.contentView.text = text.string
        } else if let label = view as? UILabel {
            label.text = text.string
        }
        view.invalidateIntrinsicContentSize()
    }
}

// guess
@MainActor
final class MusicNPMarqueeView: UIView {
    let contentView: UILabel
    var contentGap: CGFloat
    var fadeEdgeInsets: NSDirectionalEdgeInsets

    init(contentView: UILabel, contentGap: CGFloat, fadeEdgeInsets: NSDirectionalEdgeInsets) {
        self.contentView = contentView
        self.contentGap = contentGap
        self.fadeEdgeInsets = fadeEdgeInsets
        super.init(frame: .zero)
        clipsToBounds = true
        addSubview(contentView)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override var intrinsicContentSize: CGSize {
        let size = contentView.intrinsicContentSize
        return CGSize(width: size.width + fadeEdgeInsets.leading + fadeEdgeInsets.trailing, height: size.height)
    }

    override func sizeThatFits(_ size: CGSize) -> CGSize {
        let fit = contentView.sizeThatFits(CGSize(width: CGFloat.greatestFiniteMagnitude, height: size.height))
        return CGSize(width: min(size.width, fit.width + fadeEdgeInsets.leading + fadeEdgeInsets.trailing), height: fit.height)
    }

    override func invalidateIntrinsicContentSize() {
        super.invalidateIntrinsicContentSize()
        setNeedsLayout()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let fit = contentView.sizeThatFits(CGSize(width: CGFloat.greatestFiniteMagnitude, height: bounds.height))
        let y = (bounds.height - fit.height) / 2.0
        let x = effectiveUserInterfaceLayoutDirection == .rightToLeft
            ? bounds.width - fadeEdgeInsets.leading - fit.width
            : fadeEdgeInsets.leading
        contentView.frame = CGRect(x: x, y: y, width: fit.width, height: fit.height)
    }
}

@MainActor
class MusicNPTrackTitleStackView: UIView {
    typealias Label = MusicNPTrackTitleStackViewLabel

    var metadata: MusicNPTrackMetadata = .notDefined
    var debugIdentifier: String?
    var titleAttributes: Label.Attributes = MusicNPTrackTitleStackView.titleAttributesDefault()
    var subtitleAttributes: Label.Attributes = MusicNPTrackTitleStackView.subtitleAttributesDefault()
    var ___lazy_storage___containerView: UIView?
    var ___lazy_storage___titleLabel: Label?
    var ___lazy_storage___subtitleLabel: Label?
    var fadingGradientLayer: CAGradientLayer? {
        didSet {
            if oldValue !== fadingGradientLayer {
                oldValue?.removeFromSuperlayer()
            }
            if let layer = fadingGradientLayer, layer.superlayer !== self.layer {
                self.layer.addSublayer(layer)
            }
        }
    }
    var transition: MusicNPTrackTitleStackViewTransitioning?

    var containerView: UIView {
        if let view = ___lazy_storage___containerView { return view }
        let view = UIView()
        addSubview(view)
        ___lazy_storage___containerView = view
        return view
    }

    var titleLabel: Label {
        if let label = ___lazy_storage___titleLabel { return label }
        let label = Label(attributes: titleAttributes)
        ___lazy_storage___titleLabel = label
        return label
    }

    var subtitleLabel: Label {
        if let label = ___lazy_storage___subtitleLabel { return label }
        let label = Label(attributes: subtitleAttributes)
        ___lazy_storage___subtitleLabel = label
        return label
    }

    // 0x100dac6d8
    init() {
        super.init(frame: CGRect(x: 0, y: 0, width: 0, height: 0))
        _ = titleLabel
        _ = subtitleLabel
    }

    init(titleAttributes: Label.Attributes, subtitleAttributes: Label.Attributes) {
        self.titleAttributes = titleAttributes
        self.subtitleAttributes = subtitleAttributes
        super.init(frame: CGRect(x: 0, y: 0, width: 0, height: 0))
        _ = titleLabel
        _ = subtitleLabel
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // 0x100ce5f2c
    static func titleAttributesDefault() -> Label.Attributes {
        Label.Attributes(
            font: UIFont.preferredFont(forTextStyle: .subheadline),
            color: UIColor.label,
            isHidden: false,
            marquee: .init(isEnabled: false, contentGap: 32.0, fadeInsets: .zero),
            action: nil)
    }

    // 0x100ce6020
    static func subtitleAttributesDefault() -> Label.Attributes {
        Label.Attributes(
            font: UIFont.preferredFont(forTextStyle: .footnote),
            color: UIColor.secondaryLabel,
            isHidden: false,
            marquee: .init(isEnabled: false, contentGap: 32.0, fadeInsets: .zero),
            action: nil)
    }

    func musicNP_height(of label: Label, attributes: Label.Attributes, in size: CGSize) -> CGFloat {
        if attributes.isHidden { return 0.0 }
        var height: CGFloat
        if size.height <= 0.0 || size.height == CGFloat.greatestFiniteMagnitude {
            height = label.view.intrinsicContentSize.height
        } else {
            height = label.view.sizeThatFits(size).height
        }
        height += label.lineOutsets.top + label.lineOutsets.bottom
        if 0.0 < height {
            height += attributes.font.ascender
        }
        if 0.0 < height {
            height -= attributes.font.descender
        }
        return height
    }

    // 0x10003db28
    override func layoutSubviews() {
        super.layoutSubviews()
        let size = bounds.size
        let width = bounds.width
        var height = musicNP_height(of: titleLabel, attributes: titleAttributes, in: size)
            + musicNP_height(of: subtitleLabel, attributes: subtitleAttributes, in: size)
        if let transition = transition, let labels = transition.coordinatedLabels() {
            let first = musicNP_height(of: labels.title, attributes: titleAttributes, in: size)
            var second: CGFloat = 0.0
            if let other = labels.subtitle {
                second = musicNP_height(of: other, attributes: subtitleAttributes, in: size)
            }
            height = max(first + second, height)
        }
        let stack = CGRect(x: 0, y: (bounds.height - height) / 2.0, width: width, height: height)
        let container = containerView
        container.frame = Self.musicNP_applyingLayoutDirection(stack, in: self)
        if let transition = transition {
            musicNP_layoutLabels(duringTransition: transition, in: bounds)
        } else {
            musicNP_placeLabels(in: bounds, offset: .zero, title: titleLabel, subtitle: subtitleLabel)
        }
        musicNP_updateFadingGradient()
    }

    // 0x10003ef40
    @discardableResult
    func musicNP_placeLabels(in rect: CGRect, offset: UIOffset, title: Label, subtitle: Label?) -> UIView {
        let titleOutsetBottom = title.lineOutsets.bottom
        var titleHeight: CGFloat = 0.0
        if !titleAttributes.isHidden {
            let fit = Self.musicNP_fitHeight(title.view, in: rect.size)
            titleHeight = fit + (title.lineOutsets.top + title.lineOutsets.bottom)
        }
        let width = rect.width
        var subtitleOutsetTop: CGFloat
        var subtitleRect: CGRect
        var subtitleHeight: CGFloat
        var subtitleWidth: CGFloat
        if let subtitle = subtitle {
            subtitleOutsetTop = subtitle.lineOutsets.top
            subtitleHeight = 0.0
            if !subtitleAttributes.isHidden {
                let fit = Self.musicNP_fitHeight(subtitle.view, in: rect.size)
                subtitleHeight = fit + (subtitle.lineOutsets.top + subtitle.lineOutsets.bottom)
            }
            subtitleWidth = rect.width
            subtitleRect = CGRect(x: 0, y: 0, width: subtitleWidth, height: subtitleHeight)
        } else if !subtitleAttributes.isHidden {
            let existing = self.subtitleLabel
            subtitleOutsetTop = existing.lineOutsets.top
            subtitleRect = existing.view.musicNP_untransformedFrame
            subtitleHeight = subtitleRect.height
            subtitleWidth = subtitleRect.width
        } else {
            subtitleOutsetTop = UIEdgeInsets.zero.top
            subtitleRect = .zero
            subtitleHeight = 0.0
            subtitleWidth = 0.0
        }
        let total = (titleHeight + subtitleHeight) - (titleOutsetBottom + subtitleOutsetTop)
        var stack = CGRect(x: 0, y: (bounds.height - total) / 2.0, width: width, height: total)
        stack = Self.musicNP_applyingLayoutDirection(stack, in: self)
        stack = stack.offsetBy(dx: offset.horizontal, dy: offset.vertical)
        let container = containerView
        let titleRect = CGRect(x: 0, y: stack.minY, width: width, height: titleHeight)
        var titleFrame = convert(titleRect, to: container)
        titleFrame = Self.musicNP_applyingLayoutDirection(titleFrame, in: container)
        titleFrame = titleFrame.offsetBy(dx: offset.horizontal, dy: offset.vertical)
        title.view.musicNP_untransformedFrame = titleFrame
        if subtitle != nil {
            let y = titleRect.maxY - (titleOutsetBottom + subtitleOutsetTop)
            let placed = CGRect(x: subtitleRect.minX, y: y, width: subtitleWidth, height: subtitleHeight)
            var subtitleFrame = convert(placed, to: container)
            subtitleFrame = Self.musicNP_applyingLayoutDirection(subtitleFrame, in: container)
            subtitleFrame = subtitleFrame.offsetBy(dx: offset.horizontal, dy: offset.vertical)
            subtitle?.view.musicNP_untransformedFrame = subtitleFrame
        }
        if title.view.superview !== container {
            container.addSubview(title.view)
        }
        if let subtitle = subtitle, subtitle.view.superview !== container {
            container.addSubview(subtitle.view)
        }
        return title.view
    }

    static func musicNP_fitHeight(_ view: UIView, in size: CGSize) -> CGFloat {
        if size.height <= 0.0 || size.height == CGFloat.greatestFiniteMagnitude {
            return view.intrinsicContentSize.height
        }
        return view.sizeThatFits(size).height
    }

    static func musicNP_applyingLayoutDirection(_ rect: CGRect, in view: UIView) -> CGRect {
        guard view.effectiveUserInterfaceLayoutDirection == .rightToLeft else { return rect }
        return CGRect(x: view.bounds.width - rect.maxX, y: rect.minY, width: rect.width, height: rect.height)
    }

    // 0x100040630
    func musicNP_updateFadingGradient() {
        if transition != nil {
            let wasEnabled = !CATransaction.disableActions()
            CATransaction.setDisableActions(true)
            let layer: CAGradientLayer
            if let existing = fadingGradientLayer {
                layer = existing
            } else {
                let created = CAGradientLayer()
                created.colors = [
                    UIColor.black.cgColor,
                    UIColor.clear.cgColor,
                    UIColor.clear.cgColor,
                    UIColor.black.cgColor,
                ]
                created.compositingFilter = "destOut"
                fadingGradientLayer = created
                layer = created
            }
            let fade = min(titleAttributes.marquee.fadeInsets.leading, subtitleAttributes.marquee.fadeInsets.leading)
            let width = bounds.width
            layer.locations = [
                NSNumber(value: 0.0),
                NSNumber(value: Double(fade / width)),
                NSNumber(value: Double(1.0 - fade / width)),
                NSNumber(value: 1.0),
            ]
            layer.startPoint = CGPoint(x: 0, y: 0.5)
            layer.endPoint = CGPoint(x: 1.0, y: 0.5)
            layer.bounds = bounds
            layer.position = CGPoint(x: bounds.midX, y: bounds.midY)
            CATransaction.setDisableActions(!wasEnabled)
            return
        }
        fadingGradientLayer?.removeFromSuperlayer()
        fadingGradientLayer = nil
    }

    // 0x100daca90
    func setMetadata(_ newValue: MusicNPTrackMetadata) {
        metadata = newValue
        titleLabel.text = newValue.title
        subtitleLabel.text = newValue.subtitle
    }

    // 0x100db06d4
    func adopt(_ newValue: MusicNPTrackMetadata, from transition: MusicNPTrackTitleStackViewTransitioning?) {
        metadata = newValue
        if transition == nil {
            titleLabel.text = newValue.title
            subtitleLabel.text = newValue.subtitle
            setNeedsLayout()
        }
    }

    // 0x100dadf88
    override var intrinsicContentSize: CGSize {
        var titleHeight: CGFloat = 0.0
        var subtitleHeight: CGFloat = 0.0
        if !titleAttributes.isHidden {
            titleHeight = Self.musicNP_fitHeight(titleLabel.view, in: .zero)
        }
        if !subtitleAttributes.isHidden {
            subtitleHeight = Self.musicNP_fitHeight(subtitleLabel.view, in: .zero)
        }
        return CGSize(width: UIView.noIntrinsicMetric, height: max(subtitleHeight, titleHeight))
    }
}

extension UIView {
    var musicNP_untransformedFrame: CGRect {
        get {
            CGRect(x: center.x - bounds.width / 2.0, y: center.y - bounds.height / 2.0,
                   width: bounds.width, height: bounds.height)
        }
        set {
            bounds = CGRect(origin: bounds.origin, size: CGSize(width: max(newValue.width, 0), height: max(newValue.height, 0)))
            center = CGPoint(x: newValue.midX, y: newValue.midY)
        }
    }
}
