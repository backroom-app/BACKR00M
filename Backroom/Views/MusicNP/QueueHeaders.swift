import UIKit
import ObjectiveC

@MainActor
protocol MusicNPQueuePlaySource {
    var name: String { get }
}

@MainActor
final class MusicNPQueueGradientView: UIView {
    override class var layerClass: AnyClass { CAGradientLayer.self }

    // 0x100453dfc
    func configureVertical(colors: [UIColor]) {
        guard let gradient = layer as? CAGradientLayer else { return }
        gradient.colors = colors.map { $0.cgColor }
        gradient.startPoint = CGPoint(x: 0.5, y: 0)
        gradient.endPoint = CGPoint(x: 0.5, y: 1)
    }
}

@MainActor
final class MusicNPNowPlayingQueueHeaderView: UICollectionReusableView {
    static let reuseIdentifier = "NowPlayingQueueHeaderView"

    enum QueueButtonState: UInt8 {
        case off = 0
        case on = 1
        case other = 2
    }

    let backdropView: MusicNPBackdropView
    let gradientView: MusicNPBackdropView
    let titleLabel: UILabel
    let subtitleButton: UIButton
    var subtitleButtonConfiguration: UIButton.Configuration
    var subtitleButtonConstraints: [NSLayoutConstraint] = []
    var buttonsStackView: UIStackView?
    var buttonsStackViewSpacerView: UIView?
    var autoPlayButtonState: UInt8 = 0
    let autoplayButton: UIButton
    var _clearButton: UIButton?
    var transitionsButtonState: UInt8 = 0
    var transitionStyle: Int
    let transitionButton: UIButton
    var title: String? {
        didSet { titleDidSet() }
    }
    var playSource: (any MusicNPQueuePlaySource)? {
        didSet { playSourceDidSet() }
    }
    var autoPlayButtonAction: (() -> Void)?
    var clearButtonAction: (() -> Void)?
    var transitionsButtonAction: (() -> Void)?
    var titleLabelTopConstraint: NSLayoutConstraint?
    var buttonsStackViewTrailingConstraint: NSLayoutConstraint?
    var titleLabelBottomAnchorConstraint: NSLayoutConstraint?
    var subtitleButtonBottomAnchorConstraint: NSLayoutConstraint?

    // 0x100614354
    override init(frame: CGRect) {
        backdropView = MusicNPBackdropView(frame: .zero)
        gradientView = MusicNPBackdropView(frame: .zero)
        subtitleButtonConstraints = []
        buttonsStackView = nil
        buttonsStackViewSpacerView = nil
        autoPlayButtonState = 0
        autoplayButton = UIButton()
        _clearButton = nil
        transitionsButtonState = 0
        transitionStyle = 0
        transitionButton = UIButton()
        title = nil
        playSource = nil
        autoPlayButtonAction = nil
        clearButtonAction = nil
        transitionsButtonAction = nil
        titleLabelTopConstraint = nil
        buttonsStackViewTrailingConstraint = nil
        titleLabelBottomAnchorConstraint = nil
        subtitleButtonBottomAnchorConstraint = nil
        gradientView.gradientMaskType = .top

        titleLabel = UILabel()
        titleLabel.accessibilityIdentifier = "NowPlayingQueueHeaderView.titleLabel"
        titleLabel.font = UIFont.preferredFont(forTextStyle: .headline)
        titleLabel.adjustsFontForContentSizeCategory = true
        titleLabel.maximumContentSizeCategory = .extraExtraExtraLarge
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.numberOfLines = 0
        titleLabel.setContentCompressionResistancePriority(UILayoutPriority(250.0), for: .horizontal)
        titleLabel.allowsDefaultTighteningForTruncation = true
        titleLabel.adjustsFontSizeToFitWidth = true

        var configuration = UIButton.Configuration.plain()
        configuration.contentInsets = .zero
        configuration.background = UIBackgroundConfiguration.clear()
        subtitleButtonConfiguration = configuration

        subtitleButton = UIButton(type: .system)
        subtitleButton.accessibilityIdentifier = "NowPlayingQueueHeaderView.subtitleButton"
        subtitleButton.clipsToBounds = true
        subtitleButton.configuration = configuration
        subtitleButton.translatesAutoresizingMaskIntoConstraints = false
        subtitleButton.titleLabel?.adjustsFontForContentSizeCategory = true
        subtitleButton.titleLabel?.font = UIFont.preferredFont(forTextStyle: .footnote)
        subtitleButton.titleLabel?.allowsDefaultTighteningForTruncation = true
        subtitleButton.titleLabel?.adjustsFontSizeToFitWidth = true
        subtitleButton.maximumContentSizeCategory = .extraExtraExtraLarge
        subtitleButton.setContentCompressionResistancePriority(UILayoutPriority(250.0), for: .horizontal)

        super.init(frame: frame)

        updateColors()

        if let titleFont = clearButton.titleLabel {
            titleFont.font = UIFont.systemFont(ofSize: titleLabel.font.pointSize, weight: .regular)
        }
        clearButton.translatesAutoresizingMaskIntoConstraints = false
        clearButton.setContentCompressionResistancePriority(UILayoutPriority(1000.0), for: .horizontal)
        clearButton.maximumContentSizeCategory = .extraExtraExtraLarge
        clearButton.isHidden = true

        autoplayButton.isHidden = true
        autoplayButton.addAction(UIAction { [weak self] _ in self?.autoPlayButtonAction?() }, for: .touchUpInside)
        autoplayButton.setNeedsUpdateConfiguration()
        transitionButton.isHidden = true
        transitionButton.addAction(UIAction { [weak self] _ in self?.transitionsButtonAction?() }, for: .touchUpInside)
        transitionButton.setNeedsUpdateConfiguration()

        let spacer = UIView()
        buttonsStackViewSpacerView = spacer
        let stack = UIStackView(arrangedSubviews: [clearButton, spacer, autoplayButton, transitionButton])
        buttonsStackView = stack
        stack.axis = .horizontal
        stack.alignment = .center
        stack.spacing = 12.0
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.layer.allowsGroupBlending = false
        clearButton.addAction(UIAction { [weak self] _ in self?.clearButtonAction?() }, for: .touchUpInside)

        layer.allowsGroupBlending = false
        backdropView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(backdropView)
        addSubview(gradientView)
        addSubview(stack)
        addSubview(titleLabel)

        titleLabelBottomAnchorConstraint = titleLabel.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -15.0)
        titleLabelBottomAnchorConstraint?.priority = UILayoutPriority(750.0)
        titleLabelBottomAnchorConstraint?.isActive = true
        titleLabelTopConstraint = titleLabel.topAnchor.constraint(equalTo: topAnchor, constant: 16.0)
        buttonsStackViewTrailingConstraint = stack.trailingAnchor.constraint(equalTo: layoutMarginsGuide.trailingAnchor, constant: subtitleButtonConfiguration.contentInsets.trailing)

        NSLayoutConstraint.activate([
            backdropView.topAnchor.constraint(equalTo: topAnchor),
            backdropView.leadingAnchor.constraint(equalTo: leadingAnchor),
            backdropView.trailingAnchor.constraint(equalTo: trailingAnchor),
            backdropView.bottomAnchor.constraint(equalTo: bottomAnchor),
            titleLabelTopConstraint!,
            titleLabel.leadingAnchor.constraint(equalTo: layoutMarginsGuide.leadingAnchor),
            titleLabel.trailingAnchor.constraint(equalTo: stack.leadingAnchor, constant: -10.0),
            buttonsStackViewTrailingConstraint!,
        ])
        NSLayoutConstraint.activate([
            clearButton.widthAnchor.constraint(greaterThanOrEqualToConstant: 72.0),
            clearButton.heightAnchor.constraint(equalToConstant: 38.0),
            stack.centerYAnchor.constraint(equalTo: centerYAnchor),
            autoplayButton.widthAnchor.constraint(greaterThanOrEqualToConstant: 72.0),
            autoplayButton.heightAnchor.constraint(equalTo: clearButton.heightAnchor),
        ])

        subtitleButton.addAction(UIAction { [weak self] _ in self?.subtitleButtonTapped() }, for: .touchUpInside)
        subtitleButtonConstraints = [
            subtitleButton.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 1.0),
            subtitleButton.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            subtitleButton.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
        ]
        subtitleButtonBottomAnchorConstraint = subtitleButton.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -11.0)

        updateColors()
    }

    // 0x100616b50
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var clearButton: UIButton {
        if let _clearButton {
            return _clearButton
        }
        let button = UIButton(type: .system)
        _clearButton = button
        return button
    }

    // 0x100612eb0
    func playSourceDidSet() {
        if playSource == nil {
            titleLabelTopConstraint?.constant = 16.0
            subtitleButton.removeFromSuperview()
            NSLayoutConstraint.deactivate(subtitleButtonConstraints)
            subtitleButtonBottomAnchorConstraint?.isActive = false
            titleLabelBottomAnchorConstraint?.isActive = true
        } else {
            titleLabelTopConstraint?.constant = 12.0
            // 0x100613134
            UIView.performWithoutAnimation {
                if subtitleButton.superview == nil {
                    addSubview(subtitleButton)
                    NSLayoutConstraint.activate(subtitleButtonConstraints)
                    subtitleButtonBottomAnchorConstraint?.isActive = true
                    titleLabelBottomAnchorConstraint?.isActive = false
                }
                subtitleButton.layoutIfNeeded()
            }
            updateSubtitle()
        }
    }

    // 0x10061323c
    func updateSubtitle() {
        guard let playSource else { return }
        let highlight = traitCollection[MusicNPMotionBackgroundTrait.self]
        let color = UIColor.secondaryLabel.withAlphaComponent(highlight ? 0.45 : 1.0)
        var container = AttributeContainer()
        container.font = UIFont.preferredFont(forTextStyle: .footnote)
        container.foregroundColor = color
        var configuration = subtitleButtonConfiguration
        configuration.attributedTitle = AttributedString(String(localized: "From \(playSource.name)"), attributes: container)
        configuration.titleLineBreakMode = .byTruncatingTail
        configuration.background.backgroundColor = .clear
        subtitleButtonConfiguration = configuration
        subtitleButton.configuration = configuration
        subtitleButton.isEnabled = false
    }

    // 0x100612dc4
    func titleDidSet() {
        titleLabel.text = title
        titleLabel.isHidden = title == nil
    }

    func subtitleButtonTapped() {
    }

    // 0x100616b78
    override func apply(_ layoutAttributes: UICollectionViewLayoutAttributes) {
        super.apply(layoutAttributes)
        clipsToBounds = (objc_getAssociatedObject(layoutAttributes, MusicNPNowPlayingQueueCompositionalLayout.headerAtTopKey) as? Bool) ?? false
    }

    // 0x100616bfc
    override func layoutSubviews() {
        super.layoutSubviews()
        gradientView.frame = CGRect(x: 0, y: bounds.maxY, width: bounds.width, height: 5.0)
    }

    // 0x100616df4
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        updateColors()
    }

    // 0x100616e60
    func updateColors() {
        let values = MusicNPQueueValues.source!
        let highlight = values.trait_10131a360(traitCollection)
        clearButton.tintColor = highlight ? UIColor.white.withAlphaComponent(0.45) : .label
        if traitCollection.userInterfaceIdiom.rawValue != 6 {
            backgroundColor = highlight ? nil : .systemBackground
        }
        autoplayButton.setNeedsUpdateConfiguration()
        transitionButton.setNeedsUpdateConfiguration()
        buttonsStackViewSpacerView?.isHidden = !values.trait_10131a380(traitCollection)
        let filter: String? = highlight ? "plusL" : nil
        for view in [transitionButton, autoplayButton, subtitleButton, clearButton] {
            view.layer.compositingFilter = filter
        }
    }
}

@MainActor
final class MusicNPNowPlayingHistoryHeaderView: UICollectionReusableView {
    static let reuseIdentifier = "NowPlayingHistoryHeaderView"

    var clearButton: UIButton?
    var sizeCategoryObserver: NSObjectProtocol?
    let gradientView: MusicNPBackdropView
    var clearButtonAction: (() -> Void)?
    private let titleLabel: UILabel

    // 0x10060c5d8
    override init(frame: CGRect) {
        clearButton = nil
        sizeCategoryObserver = nil
        gradientView = MusicNPBackdropView(frame: .zero)
        clearButtonAction = nil
        let label = UILabel()
        label.accessibilityIdentifier = "NowPlayingHistoryHeaderView.titleLabel"
        label.text = "History"
        label.font = UIFont.preferredFont(forTextStyle: .headline)
        label.adjustsFontForContentSizeCategory = true
        label.maximumContentSizeCategory = .extraExtraExtraLarge
        label.translatesAutoresizingMaskIntoConstraints = false
        label.numberOfLines = 1
        titleLabel = label
        super.init(frame: frame)

        var configuration = UIButton.Configuration.plain()
        configuration.title = "Clear"
        let button = UIButton(configuration: configuration, primaryAction: nil)
        button.accessibilityIdentifier = "NowPlayingHistoryHeaderView.clearButton"
        button.tintColor = .label
        clearButton = button
        button.titleLabel?.font = UIFont.systemFont(ofSize: label.font.pointSize, weight: .regular)
        button.maximumContentSizeCategory = .extraExtraExtraLarge
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setContentCompressionResistancePriority(UILayoutPriority(1000.0), for: .horizontal)
        let backdrop = MusicNPBackdropView(frame: .zero)
        backdrop.translatesAutoresizingMaskIntoConstraints = false
        button.addAction(UIAction { [weak self] _ in self?.clearButtonAction?() }, for: .touchUpInside)
        addSubview(backdrop)
        addSubview(label)
        addSubview(button)
        gradientView.gradientMaskType = .top
        addSubview(gradientView)
        NSLayoutConstraint.activate([
            backdrop.topAnchor.constraint(equalTo: topAnchor),
            backdrop.leadingAnchor.constraint(equalTo: leadingAnchor),
            backdrop.trailingAnchor.constraint(equalTo: trailingAnchor),
            backdrop.bottomAnchor.constraint(equalTo: bottomAnchor),
            label.centerYAnchor.constraint(equalTo: centerYAnchor),
            label.leadingAnchor.constraint(equalTo: layoutMarginsGuide.leadingAnchor),
            label.trailingAnchor.constraint(lessThanOrEqualTo: button.leadingAnchor, constant: -10.0),
            button.centerYAnchor.constraint(equalTo: centerYAnchor),
            button.trailingAnchor.constraint(equalTo: layoutMarginsGuide.trailingAnchor, constant: configuration.contentInsets.trailing),
        ])
        sizeCategoryObserver = NotificationCenter.default.addObserver(forName: UIContentSizeCategory.didChangeNotification, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.layoutIfNeeded() }
        }
    }

    // 0x10060d27c
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

@MainActor
final class MusicNPNowPlayingAutoPlayHeaderView: UICollectionReusableView {
    static let reuseIdentifier = "NowPlayingAutoPlayHeaderView"

    let backdropView: MusicNPBackdropView
    let bottomGradientView: MusicNPBackdropView
    let autoplayImageView: UIImageView
    let titleLabel: UILabel
    let subtitleLabel: UILabel

    // 0x10060d7f8
    override init(frame: CGRect) {
        backdropView = MusicNPBackdropView(frame: .zero)
        bottomGradientView = MusicNPBackdropView(frame: .zero)
        let title = UILabel()
        title.accessibilityIdentifier = "NowPlayingAutoPlayHeaderView.titleLabel"
        title.font = UIFont.preferredFont(forTextStyle: .headline)
        title.adjustsFontForContentSizeCategory = true
        title.maximumContentSizeCategory = .extraExtraExtraLarge
        title.translatesAutoresizingMaskIntoConstraints = false
        title.numberOfLines = 1
        title.text = "AutoPlay"
        titleLabel = title
        let subtitle = UILabel()
        subtitle.accessibilityIdentifier = "NowPlayingAutoPlayHeaderView.subtitleLabel"
        subtitle.font = UIFont.preferredFont(forTextStyle: .footnote)
        subtitle.adjustsFontForContentSizeCategory = true
        subtitle.maximumContentSizeCategory = .extraExtraExtraLarge
        subtitle.translatesAutoresizingMaskIntoConstraints = false
        subtitle.numberOfLines = 0
        subtitle.textColor = .secondaryLabel
        subtitleLabel = subtitle
        let symbol = UIImage(systemName: "infinity", withConfiguration: UIImage.SymbolConfiguration(pointSize: 15.0, weight: .bold))
        let imageView = UIImageView(image: symbol)
        imageView.accessibilityIdentifier = "NowPlayingAutoPlayHeaderView.autoplayImageView"
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.tintColor = .label
        imageView.contentMode = .center
        autoplayImageView = imageView
        super.init(frame: frame)

        layer.allowsGroupBlending = false
        bottomGradientView.gradientMaskType = .top
        addSubview(backdropView)
        addSubview(bottomGradientView)
        addSubview(title)
        addSubview(subtitle)
        addSubview(imageView)

        let bottom = subtitle.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -8.0)
        bottom.priority = UILayoutPriority(750.0)
        NSLayoutConstraint.activate([
            imageView.leadingAnchor.constraint(equalTo: layoutMarginsGuide.leadingAnchor),
            imageView.heightAnchor.constraint(equalTo: imageView.widthAnchor),
            imageView.centerYAnchor.constraint(equalTo: title.centerYAnchor),
            title.firstBaselineAnchor.constraint(equalTo: topAnchor, constant: 27.0),
            title.leadingAnchor.constraint(equalTo: imageView.trailingAnchor, constant: 2.0),
            title.trailingAnchor.constraint(equalTo: layoutMarginsGuide.trailingAnchor),
            subtitle.leadingAnchor.constraint(equalTo: layoutMarginsGuide.leadingAnchor),
            subtitle.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 1.0),
            subtitle.trailingAnchor.constraint(equalTo: title.trailingAnchor),
            bottom,
        ])
    }

    // 0x10060d27c
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

@MainActor
final class MusicNPNowPlayingAutoPlayButton: UIButton {
    var defaultColor: UIColor?
    var selectedColor: UIColor?

    // 0x100705500
    override init(frame: CGRect) {
        defaultColor = nil
        selectedColor = nil
        super.init(frame: frame)
        setImage(UIImage(systemName: "infinity", withConfiguration: UIImage.SymbolConfiguration(pointSize: 15.0, weight: .bold)), for: .normal)
        accessibilityIdentifier = "NowPlayingAutoPlayButton"
    }

    // 0x1007056a4
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // 0x10070584c
    func updateAppearance() {
        let values = MusicNPQueueValues.source!
        let radius: CGFloat
        if !values.trait_10131a360(traitCollection) {
            setImage(nil, for: .selected)
            tintColor = isSelected ? selectedColor : defaultColor
            backgroundColor = isSelected ? nil : .clear
            layer.cornerCurve = .continuous
            radius = 7.0
        } else {
            setImage(UIImage(named: "autoplay-highlighted", in: values.DAT_1014d3050, compatibleWith: nil), for: .selected)
            tintColor = isSelected ? values.DAT_1014d2da0 : values.DAT_1014d2da8
            backgroundColor = .clear
            radius = 0
        }
        layer.cornerRadius = radius
    }
}
