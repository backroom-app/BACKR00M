import UIKit

@MainActor
protocol MusicNPQueueCellSource {
    var DAT_1014d3030: CGFloat { get }
    var DAT_1014d3038: CGFloat { get }
    var DAT_1014d3040: CGFloat { get }
    var DAT_1014d3048: CGFloat { get }
    var DAT_1014d3050: Bundle { get }
    var DAT_1014d2da0: UIColor { get }
    var DAT_1014d2da8: UIColor { get }
    var DAT_1014d2db0: UIColor { get }
    var explicitSymbol: String { get }
    var explicitAccessibilityLabel: String { get }
    func trait_10131a360(_ traits: UITraitCollection) -> Bool
    func trait_10131a380(_ traits: UITraitCollection) -> Bool
    var traitDefinition_10131a360: any UITraitDefinition.Type { get }
    var traitDefinition_10131a380: any UITraitDefinition.Type { get }
}

@MainActor
enum MusicNPQueueValues {
    static var source: (any MusicNPQueueCellSource)!
}

@MainActor
protocol MusicNPQueueArtworkSource: AnyObject {
    func apply(to view: UIView)
}

@MainActor
final class MusicNPQueueArtworkView: UIView {
    var artwork: (any MusicNPQueueArtworkSource)? {
        didSet { artwork?.apply(to: self) }
    }
}

@MainActor
final class MusicNPNowPlayingQueueCell: UICollectionViewCell {
    final class TextView: UITextView {
        var didLayoutSubviews: (() -> Void)?

        // 0x1005ec238
        override init(frame: CGRect, textContainer: NSTextContainer?) {
            didLayoutSubviews = nil
            super.init(frame: frame, textContainer: textContainer)
        }

        // 0x1005ec2c8
        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }

        // 0x1005ec1a0
        override func layoutSubviews() {
            super.layoutSubviews()
            if let didLayoutSubviews {
                didLayoutSubviews()
            }
        }
    }

    final class ArtworkContainerView: UIView {
        var cachingReference: AnyObject?
        var artwork: (any MusicNPQueueArtworkSource)?
        var badgeArtworkCatalog: (any MusicNPQueueArtworkSource)? {
            didSet { badgeArtworkCatalogDidSet() }
        }
        let artworkView: MusicNPQueueArtworkView
        var badgeArtworkView: MusicNPQueueArtworkView?

        // 0x1005eca64
        override init(frame: CGRect) {
            cachingReference = nil
            artwork = nil
            badgeArtworkCatalog = nil
            artworkView = MusicNPQueueArtworkView()
            badgeArtworkView = nil
            super.init(frame: frame)
            addSubview(artworkView)
        }

        // 0x1005ed370
        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }

        // 0x1005ecbe4
        override func layoutSubviews() {
            super.layoutSubviews()
            if badgeArtworkCatalog == nil {
                artworkView.frame = bounds
            } else {
                artworkView.frame = artworkView.frame
                if let badgeArtworkView {
                    badgeArtworkView.frame = badgeArtworkView.frame
                }
            }
        }

        // 0x1005ec50c
        func badgeArtworkCatalogDidSet() {
            if let catalog = badgeArtworkCatalog {
                if let badgeArtworkView {
                    badgeArtworkView.artwork = catalog
                } else {
                    let view = MusicNPQueueArtworkView()
                    view.artwork = catalog
                    addSubview(view)
                    badgeArtworkView = view
                    setNeedsLayout()
                }
                return
            }
            badgeArtworkView?.removeFromSuperview()
            badgeArtworkView = nil
            setNeedsLayout()
        }
    }

    var title: String? {
        didSet { titleDidSet() }
    }
    var subtitle: AttributedString? {
        didSet { subtitleDidSet() }
    }
    var artwork: (any MusicNPQueueArtworkSource)? {
        didSet { artworkDidSet() }
    }
    var badgeArtworkCatalog: (any MusicNPQueueArtworkSource)? {
        didSet { artworkContainerView.badgeArtworkCatalog = badgeArtworkCatalog }
    }
    var isExplicit: Bool = false {
        didSet { isExplicitDidSet(oldValue) }
    }
    var isDisabled: Bool = false
    var artworkCachingReference: AnyObject?
    var cachedExplicitBadgeLabelWidth: CGFloat = 0
    let artworkContainerView: ArtworkContainerView
    let titlesStackView: UIStackView
    let titleLabel: TextView
    let subtitleLabel: UILabel
    let explicitBadgeLabel: UILabel
    var lastSeenTitleLabelBounds: CGRect = .zero
    var lastSeenTitleText: NSAttributedString?
    var artworkContainerViewTopConstraint: NSLayoutConstraint?
    var artworkContainerViewCenterYConstraint: NSLayoutConstraint?
    var titlesStackViewTopConstraint: NSLayoutConstraint?
    var titlesStackViewCenterYConstraint: NSLayoutConstraint?
    var titlesStackViewTrailingConstraint: NSLayoutConstraint?

    // 0x1005ea030
    override init(frame: CGRect) {
        let values = MusicNPQueueValues.source!
        title = nil
        subtitle = nil
        artwork = nil
        badgeArtworkCatalog = nil
        artworkCachingReference = nil

        artworkContainerView = ArtworkContainerView()
        artworkContainerView.translatesAutoresizingMaskIntoConstraints = false
        artworkContainerView.accessibilityIdentifier = "NowPlayingQueueCell.artworkContainerView"
        titlesStackView = UIStackView()
        titlesStackView.translatesAutoresizingMaskIntoConstraints = false
        titleLabel = TextView(frame: .zero, textContainer: nil)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.accessibilityIdentifier = "NowPlayingQueueCell.titleLabel"
        subtitleLabel = UILabel()
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        subtitleLabel.accessibilityIdentifier = "NowPlayingQueueCell.subtitleLabel"
        explicitBadgeLabel = UILabel()
        explicitBadgeLabel.translatesAutoresizingMaskIntoConstraints = false
        explicitBadgeLabel.accessibilityIdentifier = "NowPlayingQueueCell.explicitBadgeLabel"

        super.init(frame: frame)

        titleLabel.didLayoutSubviews = { [weak self] in
            self?.layoutExplicitBadge()
        }
        layer.allowsGroupOpacity = false
        contentView.layer.allowsGroupBlending = false
        titlesStackView.layer.allowsGroupBlending = false

        titleLabel.isScrollEnabled = false
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.textContainerInset = .zero
        titleLabel.adjustsFontForContentSizeCategory = true
        titleLabel.textContainer.maximumNumberOfLines = 0
        titleLabel.textContainer.lineBreakMode = .byTruncatingTail
        titleLabel.backgroundColor = .clear
        titleLabel.textContainer.lineFragmentPadding = 0
        titleLabel.isUserInteractionEnabled = false

        explicitBadgeLabel.text = values.explicitSymbol
        explicitBadgeLabel.accessibilityLabel = values.explicitAccessibilityLabel
        explicitBadgeLabel.font = UIFont.preferredFont(forTextStyle: .body)
        explicitBadgeLabel.textColor = .secondaryLabel
        explicitBadgeLabel.isHidden = true
        cachedExplicitBadgeLabelWidth = explicitBadgeLabel.sizeThatFits(CGSize(width: CGFloat.infinity, height: CGFloat.infinity)).width

        titlesStackView.axis = .vertical
        titlesStackView.addArrangedSubview(titleLabel)
        titlesStackView.addArrangedSubview(subtitleLabel)
        contentView.addSubview(artworkContainerView)
        contentView.addSubview(titlesStackView)
        contentView.addSubview(explicitBadgeLabel)

        artworkContainerViewTopConstraint = artworkContainerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10.0)
        artworkContainerViewCenterYConstraint = artworkContainerView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        subtitleLabel.setContentCompressionResistancePriority(UILayoutPriority(1000.0), for: .vertical)
        titleLabel.setContentHuggingPriority(UILayoutPriority(1000.0), for: .vertical)
        titlesStackView.setContentHuggingPriority(UILayoutPriority(1000.0), for: .vertical)
        titlesStackViewTopConstraint = titlesStackView.firstBaselineAnchor.constraint(equalTo: artworkContainerView.bottomAnchor, constant: -3.0)
        titlesStackViewCenterYConstraint = titlesStackView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        let trailing = titlesStackView.trailingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.trailingAnchor)
        titlesStackViewTrailingConstraint = trailing

        NSLayoutConstraint.activate([
            artworkContainerView.heightAnchor.constraint(equalTo: artworkContainerView.widthAnchor),
            artworkContainerView.widthAnchor.constraint(equalToConstant: values.DAT_1014d3030),
            artworkContainerView.leadingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.leadingAnchor),
            titlesStackView.leadingAnchor.constraint(equalTo: artworkContainerView.leadingAnchor),
            titlesStackView.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -4.0),
            trailing,
            explicitBadgeLabel.topAnchor.constraint(equalTo: titleLabel.topAnchor),
            explicitBadgeLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
        ])

        updateForContentSizeCategory()

        registerForTraitChanges([UITraitPreferredContentSizeCategory.self]) { (self: MusicNPNowPlayingQueueCell, _) in
            self.updateForContentSizeCategory()
        }
        registerForTraitChanges([values.traitDefinition_10131a360]) { (self: MusicNPNowPlayingQueueCell, _) in
            self.updateSubtitle(isAccessibilityCategory: self.traitCollection.preferredContentSizeCategory.isAccessibilityCategory)
        }
    }

    // 0x1005ed008
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // 0x1005eaed8
    override func layoutSubviews() {
        super.layoutSubviews()
        layoutExplicitBadge()
    }

    // 0x1005e99f0
    func titleDidSet() {
        guard let title else {
            titleLabel.isHidden = true
            return
        }
        if let current = titleLabel.attributedText, current.string == title {
            return
        }
        let values = MusicNPQueueValues.source!
        let style = NSMutableParagraphStyle()
        style.firstLineHeadIndent = values.DAT_1014d3038
        style.baseWritingDirection = traitCollection.layoutDirection == .rightToLeft ? .rightToLeft : .leftToRight
        let font = UIFont(descriptor: UIFontDescriptor.preferredFontDescriptor(withTextStyle: .body).withSymbolicTraits(UIFontDescriptor.SymbolicTraits(rawValue: 0x100)) ?? UIFontDescriptor.preferredFontDescriptor(withTextStyle: .body), size: 0)
        titleLabel.attributedText = NSAttributedString(string: title, attributes: [
            .paragraphStyle: style,
            .font: font,
            .foregroundColor: UIColor.label,
        ])
        titleLabel.isHidden = false
    }

    // 0x1005eb8ec
    func updateSubtitle(isAccessibilityCategory: Bool) {
        guard let subtitle else {
            subtitleLabel.text = nil
            subtitleLabel.isHidden = true
            return
        }
        let values = MusicNPQueueValues.source!
        let usesHighlight = values.trait_10131a360(traitCollection)
        let color: UIColor = usesHighlight ? UIColor(white: 0.45, alpha: 1.0) : .secondaryLabel
        let style = NSMutableParagraphStyle()
        style.firstLineHeadIndent = isAccessibilityCategory ? 0 : values.DAT_1014d3038
        style.lineBreakMode = .byTruncatingTail
        style.baseWritingDirection = traitCollection.layoutDirection == .rightToLeft ? .rightToLeft : .leftToRight
        let text = NSMutableAttributedString(attributedString: NSAttributedString(subtitle))
        text.addAttributes([
            .paragraphStyle: style,
            .font: UIFont(descriptor: UIFontDescriptor.preferredFontDescriptor(withTextStyle: .footnote).withSymbolicTraits(UIFontDescriptor.SymbolicTraits(rawValue: 0x100)) ?? UIFontDescriptor.preferredFontDescriptor(withTextStyle: .footnote), size: 0),
            .foregroundColor: color,
        ], range: NSRange(location: 0, length: text.length))
        subtitleLabel.attributedText = text
        subtitleLabel.isHidden = false
        subtitleLabel.layer.compositingFilter = usesHighlight ? "plusL" : nil
    }

    func subtitleDidSet() {
        updateSubtitle(isAccessibilityCategory: traitCollection.preferredContentSizeCategory.isAccessibilityCategory)
    }

    // 0x1005e9f10
    func isExplicitDidSet(_ oldValue: Bool) {
        if oldValue == isExplicit {
            return
        }
        if !oldValue {
            explicitBadgeLabel.isHidden = false
            titlesStackViewTrailingConstraint!.constant = -(cachedExplicitBadgeLabelWidth + MusicNPQueueValues.source!.DAT_1014d3048)
        } else {
            explicitBadgeLabel.isHidden = true
            titlesStackViewTrailingConstraint!.constant = 0
        }
        setNeedsLayout()
    }

    // 0x1005e9e14
    func artworkDidSet() {
        artworkContainerView.artwork = artwork
        artworkContainerView.artworkView.artwork = artwork
    }

    // 0x1005eaf3c
    func updateForContentSizeCategory() {
        let traits = traitCollection
        let isAccessibilityCategory = traits.preferredContentSizeCategory.isAccessibilityCategory
        let lines = isAccessibilityCategory ? 3 : 1
        titleLabel.textContainer.maximumNumberOfLines = lines
        subtitleLabel.numberOfLines = lines
        titlesStackView.spacing = UIFontMetrics.default.scaledValue(for: 2.0, compatibleWith: traits)
        cachedExplicitBadgeLabelWidth = explicitBadgeLabel.sizeThatFits(CGSize(width: CGFloat.infinity, height: CGFloat.infinity)).width
        updateSubtitle(isAccessibilityCategory: isAccessibilityCategory)
        if !isAccessibilityCategory {
            NSLayoutConstraint.deactivate([artworkContainerViewTopConstraint!, titlesStackViewTopConstraint!])
            NSLayoutConstraint.activate([artworkContainerViewCenterYConstraint!, titlesStackViewCenterYConstraint!])
        } else {
            NSLayoutConstraint.deactivate([artworkContainerViewCenterYConstraint!, titlesStackViewCenterYConstraint!])
            NSLayoutConstraint.activate([artworkContainerViewTopConstraint!, titlesStackViewTopConstraint!])
        }
    }

    // 0x1005eb2a4
    func layoutExplicitBadge() {
        guard isExplicit else {
            return
        }
        var textChanged = false
        let current = titleLabel.attributedText
        if current == nil && lastSeenTitleText == nil {
            textChanged = false
        } else if let current, let last = lastSeenTitleText, current.isEqual(last) {
            textChanged = false
        } else {
            lastSeenTitleText = titleLabel.attributedText
            textChanged = true
        }
        if !lastSeenTitleLabelBounds.equalTo(titleLabel.bounds) {
            lastSeenTitleLabelBounds = titleLabel.bounds
        } else if !textChanged {
            return
        }
        var lastRect = CGRect.zero
        var found = false
        var firstLineOnly = false
        let layoutManager = titleLabel.layoutManager
        let glyphRange = NSRange(location: 0, length: layoutManager.numberOfGlyphs)
        layoutManager.enumerateLineFragments(forGlyphRange: glyphRange) { _, usedRect, _, _, _ in
            lastRect = usedRect
            found = true
        }
        firstLineOnly = false
        if found {
            let values = MusicNPQueueValues.source!
            let extra: CGFloat = firstLineOnly ? 0.0 : values.DAT_1014d3030 + values.DAT_1014d3040
            let tx = lastRect.maxX + values.DAT_1014d3048 + extra
            let ty = lastRect.maxY - explicitBadgeLabel.frame.height
            explicitBadgeLabel.transform = CGAffineTransform(translationX: tx, y: ty)
        }
    }
}
