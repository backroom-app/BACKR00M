import UIKit
import CoreText
import ObjectiveC

struct MusicNPTrackMetadata {
    enum StringKind: Equatable {
        case none
        case text(String)
        case attributed(AttributedString)

        var string: String? {
            switch self {
            case .none: return nil
            case .text(let value): return value
            case .attributed(let value): return String(value.characters[...])
            }
        }
    }

    var title: StringKind
    var subtitle: StringKind
    var isSystemMusic: Bool = false // 0x1001cc608

    static let notDefined = MusicNPTrackMetadata(title: .none, subtitle: .none)
}

@MainActor
protocol MusicNPTrackTitleStackViewTransitioning: AnyObject {
    func coordinatedLabels(for view: MusicNPTrackTitleStackView) -> (title: MusicNPTrackTitleStackViewLabel, subtitle: MusicNPTrackTitleStackViewLabel?)?
}

@MainActor
final class MusicNPTrackTitleStackViewLabel {
    struct Attributes: Equatable {
        struct Marquee: Equatable {
            var isEnabled: Bool
            var contentGap: CGFloat
            var fadeInsets: NSDirectionalEdgeInsets
        }

        struct Action: Equatable {
            var primary: UIAction?
            var menu: UIMenu?
            var disabledColor: UIColor?
        }

        var font: UIFont
        var color: UIColor
        var isHidden: Bool
        var marquee: Marquee
        var action: Action?
    }

    enum ContentViewKind: Equatable {
        case label(UILabel)
        case button(UIButton)

        var view: UIView {
            switch self {
            case .label(let label): return label
            case .button(let button): return button
            }
        }
    }

    let view: MusicNPMarqueeView
    // 0x100db2e40
    var contentViewKind: ContentViewKind {
        didSet {
            guard oldValue != contentViewKind else { return }
            oldValue.view.removeFromSuperview()
            let content = contentViewKind.view
            if content.superview != view.contentView {
                view.contentView.addSubview(content)
                content.frame = view.contentView.bounds
                content.autoresizingMask = [.flexibleWidth, .flexibleHeight]
                view.setViewForContentSize(content)
            }
        }
    }
    var lineOutsets: UIEdgeInsets = .zero
    // 0x1000576ec
    var attributes: Attributes {
        didSet {
            guard oldValue != attributes else { return }
            if (oldValue.action == nil) != (attributes.action == nil) {
                contentViewKind = Self.makeContentView(attributes: attributes)
            }
            applyAttributes(oldValue)
            if case .attributed = text {
                updateContent()
            }
        }
    }

    // 0x100db1b64
    var text: MusicNPTrackMetadata.StringKind = .none {
        didSet {
            guard oldValue != text else { return }
            updateContent()
            updateLineOutsets()
        }
    }

    // 0x100db3bb8
    init(text: MusicNPTrackMetadata.StringKind = .none, attributes: Attributes, animationReferenceView: UIView? = nil) {
        self.attributes = attributes
        view = MusicNPMarqueeView(frame: .zero)
        contentViewKind = Self.makeContentView(attributes: attributes)
        self.text = text
        view.setAnimationReferenceView(animationReferenceView)
        applyAttributes(nil)
        updateContent()
        let content = contentViewKind.view
        if content.superview != view.contentView {
            view.contentView.addSubview(content)
            content.frame = view.contentView.bounds
            content.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            view.setViewForContentSize(content)
        }
    }

    // 0x100db3840
    static func makeContentView(attributes: Attributes) -> ContentViewKind {
        guard attributes.action != nil else {
            let label = UILabel()
            label.backgroundColor = .clear
            label.numberOfLines = 1
            label.adjustsFontForContentSizeCategory = true
            label.musicNP_setWantsContentAwareTypesettingLanguage(true)
            return .label(label)
        }
        var configuration = UIButton.Configuration.plain()
        configuration.contentInsets = .zero
        configuration.titleAlignment = .leading
        var background = UIBackgroundConfiguration.clear()
        background.backgroundColor = .clear
        configuration.background = background
        let button = UIButton(configuration: configuration)
        button.contentHorizontalAlignment = .leading
        button.titleLabel?.musicNP_setWantsContentAwareTypesettingLanguage(true)
        return .button(button)
    }

    // 0x100db12fc
    func applyAttributes(_ old: Attributes?) {
        switch contentViewKind {
        case .button(let button):
            if let previous = old?.action?.primary, previous !== attributes.action?.primary {
                button.removeAction(previous, for: .primaryActionTriggered)
            }
            var configuration = button.configuration ?? .plain()
            configuration.baseForegroundColor = attributes.color
            if let action = attributes.action, let disabledColor = action.disabledColor, action.primary == nil, action.menu == nil {
                configuration.baseForegroundColor = disabledColor
            }
            let font = attributes.font
            configuration.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
                var outgoing = incoming
                outgoing.font = font
                return outgoing
            }
            if let primary = attributes.action?.primary {
                button.addAction(primary, for: .primaryActionTriggered)
            }
            if let menu = attributes.action?.menu {
                button.showsMenuAsPrimaryAction = attributes.action?.primary == nil
                button.menu = menu
                button.musicNP_setShowsMenuFromSource(false)
            }
            button.configuration = configuration
        case .label(let label):
            label.font = attributes.font
            label.textColor = attributes.color
        }
        if old?.font != attributes.font {
            updateLineOutsets()
        }
        view.setContentGap(attributes.marquee.contentGap)
        view.setMarqueeEnabled(attributes.marquee.isEnabled)
        let fade = attributes.marquee.fadeInsets
        let rightToLeft = view.effectiveUserInterfaceLayoutDirection == .rightToLeft
        view.setFadeEdgeInsets(UIEdgeInsets(
            top: fade.top,
            left: rightToLeft ? fade.trailing : fade.leading,
            bottom: fade.bottom,
            right: rightToLeft ? fade.leading : fade.trailing
        ))
        view.isHidden = attributes.isHidden
        view.invalidateIntrinsicContentSize()
    }

    // 0x100db1e08
    func updateContent() {
        let string = text.string
        switch contentViewKind {
        case .button(let button):
            var configuration = button.configuration ?? .plain()
            switch text {
            case .none:
                configuration.title = nil
                configuration.attributedTitle = nil
            case .text(let value):
                configuration.title = value
            case .attributed(let value):
                configuration.attributedTitle = value
            }
            button.configuration = configuration
        case .label(let label):
            switch text {
            case .none:
                label.text = nil
                label.attributedText = nil
            case .text(let value):
                label.text = value
            case .attributed(let value):
                label.attributedText = NSAttributedString(value)
            }
        }
        view.setAnimationDirection(string.map { MusicNPPrivateUIKit.isNaturallyRTL($0) ? 1 : 0 } ?? 0)
        view.invalidateIntrinsicContentSize()
    }

    // 0x100db2a7c
    func updateLineOutsets() {
        guard let string = text.string, Self.containsExcessiveHeightCharacters(string) else {
            lineOutsets = .zero
            return
        }
        var left: CGFloat = 0
        var top: CGFloat = 0
        var right: CGFloat = 0
        var bottom: CGFloat = 0
        _ = MusicNPPrivateUIKit.fontGetLanguageAwareOutsets(attributes.font as CTFont, &left, &top, &right, &bottom)
        lineOutsets = UIEdgeInsets(top: top, left: left, bottom: bottom, right: right)
    }

    // 0x100e0cd60
    static func containsExcessiveHeightCharacters(_ string: String) -> Bool {
        var set = MusicNPPrivateUIKit.fontCopySystemUIFontExcessiveLineHeightCharacterSet().takeRetainedValue() as CharacterSet
        set.remove(charactersIn: "\u{e7}\u{c7}")
        return string.rangeOfCharacter(from: set) != nil
    }
}

extension UIView {
    func musicNP_setWantsContentAwareTypesettingLanguage(_ value: Bool) {
        let selector = NSSelectorFromString("_setWantsContentAwareTypesettingLanguage:")
        guard responds(to: selector), let method = class_getInstanceMethod(type(of: self), selector) else { return }
        let function = unsafeBitCast(method_getImplementation(method), to: (@convention(c) (AnyObject, Selector, Bool) -> Void).self)
        function(self, selector, value)
    }
}

extension UIButton {
    func musicNP_setShowsMenuFromSource(_ value: Bool) {
        let selector = NSSelectorFromString("setShowsMenuFromSource:")
        guard responds(to: selector), let method = class_getInstanceMethod(type(of: self), selector) else { return }
        let function = unsafeBitCast(method_getImplementation(method), to: (@convention(c) (AnyObject, Selector, Bool) -> Void).self)
        function(self, selector, value)
    }
}

@MainActor
class MusicNPTrackTitleStackView: UIView {
    typealias Label = MusicNPTrackTitleStackViewLabel

    var metadata: MusicNPTrackMetadata = .notDefined
    var debugIdentifier: String?
    // 0x10005c8ac
    var titleAttributes: Label.Attributes = MusicNPTrackTitleStackView.titleAttributesDefault() {
        didSet {
            if let coordinated = (transition as? MusicNPGlissTransition)?.coordinated(for: self) {
                for label in [coordinated.origin.title, coordinated.destination?.title].compactMap({ $0 }) {
                    label.attributes = titleAttributes
                    musicNP_updateMarquee(label, marquee: titleAttributes.marquee)
                }
            }
            titleLabel.attributes = titleAttributes
            musicNP_updateMarquee(___lazy_storage___titleLabel, marquee: titleAttributes.marquee)
            setNeedsLayout()
        }
    }
    // 0x100057dd4
    var subtitleAttributes: Label.Attributes = MusicNPTrackTitleStackView.subtitleAttributesDefault() {
        didSet {
            if let coordinated = (transition as? MusicNPGlissTransition)?.coordinated(for: self) {
                for label in [coordinated.origin.subtitle, coordinated.destination?.subtitle].compactMap({ $0 }) {
                    label.attributes = subtitleAttributes
                    musicNP_updateMarquee(label, marquee: subtitleAttributes.marquee)
                }
            }
            subtitleLabel.attributes = subtitleAttributes
            musicNP_updateMarquee(___lazy_storage___subtitleLabel, marquee: subtitleAttributes.marquee)
            setNeedsLayout()
        }
    }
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

    // 0x10003edfc
    var containerView: UIView {
        if let view = ___lazy_storage___containerView { return view }
        let view = UIView(frame: bounds)
        view.backgroundColor = .clear
        addSubview(view)
        ___lazy_storage___containerView = view
        return view
    }

    var titleLabel: Label {
        if let label = ___lazy_storage___titleLabel { return label }
        let label = Label(text: metadata.title, attributes: titleAttributes, animationReferenceView: self) // 0x10003d834
        ___lazy_storage___titleLabel = label
        return label
    }

    var subtitleLabel: Label {
        if let label = ___lazy_storage___subtitleLabel { return label }
        let label = Label(text: metadata.subtitle, attributes: subtitleAttributes, animationReferenceView: self) // 0x10003ec20
        ___lazy_storage___subtitleLabel = label
        return label
    }

    // 0x100dac6d8
    init() {
        super.init(frame: CGRect(x: 0, y: 0, width: 0, height: 0))
        titleLabel.view.addCoordinatedMarqueeView(subtitleLabel.view)
    }

    init(titleAttributes: Label.Attributes, subtitleAttributes: Label.Attributes) {
        self.titleAttributes = titleAttributes
        self.subtitleAttributes = subtitleAttributes
        super.init(frame: CGRect(x: 0, y: 0, width: 0, height: 0))
        titleLabel.view.addCoordinatedMarqueeView(subtitleLabel.view)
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
        if let transition = transition, let labels = transition.coordinatedLabels(for: self) {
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
        var title = CGSize.zero
        var subtitle = CGSize.zero
        if !titleAttributes.isHidden {
            title = titleLabel.view.intrinsicContentSize
        }
        if !subtitleAttributes.isHidden {
            subtitle = subtitleLabel.view.intrinsicContentSize
        }
        return CGSize(width: max(title.width, subtitle.width), height: title.height + subtitle.height)
    }

    // 0x100dae1d0
    override func sizeThatFits(_ size: CGSize) -> CGSize {
        intrinsicContentSize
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
