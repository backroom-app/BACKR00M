import UIKit

@MainActor
final class MusicNPNowPlayingRouteSharePlayTogetherControl: UIView {
    enum Style {
        case active(Int)
        case routeOnly
        case inactive
    }

    // 0x10048cdcc
    static let DAT_1014d2b80: CGFloat = 12
    // 0x10048cdf0
    static let DAT_1014d2b88: CGFloat = 3
    // 0x10048ce14
    static let DAT_1014d2b90: CGFloat = 8
    // 0x10048ce38
    static let DAT_1014d2b98: CGFloat = 6
    // 0x10048ce5c
    static let DAT_1014d2ba0: CGFloat = 10

    // 0x10048d050
    static let DAT_101436db0: CGFloat = 2

    // 0x10048ce80
    static let DAT_1014d2bb0 = UIColor { traits in
        traits.accessibilityContrast == .high ? UIColor.MusicNPMusicTint.normal : UIColor.secondaryLabel
    }

    // 0x10048cf0c
    static let DAT_1014d2ba8 = UIColor { traits in
        traits.accessibilityContrast == .high ? UIColor.MusicNPMusicTint.normal : UIColor.label
    }

    let routeButton: MPRouteButton
    let sharePlayTogetherButton: UIButton
    var style: Style = .routeOnly
    var isBadgeVisible: Bool = false
    let containerView: UIStackView
    let routeButtonContainerView: UIView
    let sharePlayTogetherButtonContainerView: UIView
    let badgeView: UIView
    var inactiveStyleConstraints: [NSLayoutConstraint] = []
    var activeStyleConstraints: [NSLayoutConstraint] = []
    var routeOnlyStyleConstraints: [NSLayoutConstraint] = []
    var lastSeenBounds: CGRect = .zero

    // 0x10048d71c
    override init(frame: CGRect) {
        let route = MPRouteButton()
        route.translatesAutoresizingMaskIntoConstraints = false
        routeButton = route

        let sharePlay = UIButton()
        sharePlay.translatesAutoresizingMaskIntoConstraints = false
        sharePlayTogetherButton = sharePlay

        let stack = UIStackView()
        stack.translatesAutoresizingMaskIntoConstraints = false
        containerView = stack
        routeButtonContainerView = UIView()
        sharePlayTogetherButtonContainerView = UIView()
        badgeView = UIView()

        super.init(frame: frame)

        layer.allowsGroupBlending = false
        containerView.axis = .horizontal
        containerView.distribution = .fillEqually
        containerView.alignment = .fill
        containerView.spacing = 1
        containerView.clipsToBounds = true
        containerView.addArrangedSubview(routeButtonContainerView)
        containerView.addArrangedSubview(sharePlayTogetherButtonContainerView)
        addSubview(containerView)
        addSubview(badgeView)
        badgeView.isHidden = true
        badgeView.backgroundColor = UIColor.MusicNPMusicTint.normal
        badgeView.cornerConfiguration = .corners(radius: .fixed(Self.DAT_1014d2b90 * 0.5))
        routeButton.minimumContentSizeCategory = .large
        routeButton.maximumContentSizeCategory = .large
        routeButtonContainerView.addSubview(routeButton)
        sharePlayTogetherButtonContainerView.addSubview(sharePlayTogetherButton)
        sharePlayTogetherButton.configurationUpdateHandler = { [weak self] button in
            self?.updateSharePlayTogetherButtonConfiguration(button)
        }

        inactiveStyleConstraints = [
            sharePlayTogetherButton.centerXAnchor.constraint(equalTo: sharePlayTogetherButtonContainerView.centerXAnchor),
        ]
        activeStyleConstraints = [
            sharePlayTogetherButton.leadingAnchor.constraint(equalTo: sharePlayTogetherButtonContainerView.leadingAnchor, constant: Self.DAT_1014d2b98),
            sharePlayTogetherButton.trailingAnchor.constraint(equalTo: sharePlayTogetherButtonContainerView.trailingAnchor, constant: -Self.DAT_1014d2ba0),
        ]
        routeOnlyStyleConstraints = [
            routeButton.leadingAnchor.constraint(equalTo: routeButtonContainerView.leadingAnchor),
            routeButton.trailingAnchor.constraint(equalTo: routeButtonContainerView.trailingAnchor),
        ]

        NSLayoutConstraint.activate([
            containerView.leadingAnchor.constraint(equalTo: leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: trailingAnchor),
            containerView.topAnchor.constraint(equalTo: topAnchor),
            containerView.bottomAnchor.constraint(equalTo: bottomAnchor),
            routeButton.centerXAnchor.constraint(equalTo: routeButtonContainerView.centerXAnchor),
            routeButton.centerYAnchor.constraint(equalTo: routeButtonContainerView.centerYAnchor),
            sharePlayTogetherButton.centerYAnchor.constraint(equalTo: sharePlayTogetherButtonContainerView.centerYAnchor),
        ] + routeOnlyStyleConstraints)
        applyStyle()
    }

    // 0x10048f010
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // 0x10048d074
    func applyStyle() {
        let toDeactivate: [NSLayoutConstraint]
        let alsoDeactivate: [NSLayoutConstraint]
        let toActivate: [NSLayoutConstraint]
        let symbolConfiguration = UIImage.SymbolConfiguration(textStyle: .subheadline)
            .applying(UIImage.SymbolConfiguration(weight: .bold))
        switch style {
        case .routeOnly:
            sharePlayTogetherButtonContainerView.isHidden = true
            routeButtonContainerView.backgroundColor = .clear
            routeButton.preferredSymbolConfiguration = UIImage.SymbolConfiguration(textStyle: .title3)
                .applying(UIImage.SymbolConfiguration(weight: .semibold))
            containerView.cornerConfiguration = .corners(radius: .fixed(0))
            toDeactivate = activeStyleConstraints
            alsoDeactivate = inactiveStyleConstraints
            toActivate = routeOnlyStyleConstraints
        case .inactive:
            sharePlayTogetherButtonContainerView.isHidden = false
            sharePlayTogetherButtonContainerView.backgroundColor = .quaternarySystemFill
            routeButtonContainerView.backgroundColor = sharePlayTogetherButtonContainerView.backgroundColor
            routeButton.preferredSymbolConfiguration = symbolConfiguration
            containerView.cornerConfiguration = .capsule()
            toDeactivate = activeStyleConstraints
            alsoDeactivate = routeOnlyStyleConstraints
            toActivate = inactiveStyleConstraints
        case .active:
            sharePlayTogetherButtonContainerView.isHidden = false
            sharePlayTogetherButtonContainerView.backgroundColor = .tertiarySystemFill
            routeButtonContainerView.backgroundColor = sharePlayTogetherButtonContainerView.backgroundColor
            routeButton.preferredSymbolConfiguration = symbolConfiguration
            containerView.cornerConfiguration = .capsule()
            toDeactivate = inactiveStyleConstraints
            alsoDeactivate = routeOnlyStyleConstraints
            toActivate = activeStyleConstraints
        }
        NSLayoutConstraint.deactivate(toDeactivate)
        NSLayoutConstraint.deactivate(alsoDeactivate)
        NSLayoutConstraint.activate(toActivate)
        sharePlayTogetherButton.setNeedsUpdateConfiguration()
        invalidateIntrinsicContentSize()
    }

    // 0x10048e148
    func updateSharePlayTogetherButtonConfiguration(_ button: UIButton) {
        var configuration = UIButton.Configuration.plain()
        configuration.background.backgroundColor = .clear
        let base = UIImage.SymbolConfiguration(pointSize: 12)
            .applying(UIImage.SymbolConfiguration(weight: .bold))
        let color: UIColor
        switch style {
        case .routeOnly, .inactive:
            configuration.title = nil
            color = Self.DAT_1014d2bb0
        case .active(let count):
            if count > 0 {
                configuration.title = String.localizedStringWithFormat("%ld", count)
            } else {
                configuration.title = nil
            }
            color = Self.DAT_1014d2ba8
        }
        configuration.preferredSymbolConfigurationForImage = base
            .applying(UIImage.SymbolConfiguration(hierarchicalColor: color))
        configuration.image = UIImage(systemName: "shareplay")
        configuration.baseForegroundColor = .label
        configuration.imagePadding = 3
        configuration.contentInsets = .zero
        configuration.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
            var outgoing = incoming
            outgoing.font = Self.roundedHeavyFont(ofSize: 13)
            return outgoing
        }
        button.configuration = configuration
    }

    static func roundedHeavyFont(ofSize size: CGFloat) -> UIFont? {
        let selector = NSSelectorFromString("systemFontOfSize:weight:design:")
        guard let method = class_getClassMethod(UIFont.self, selector) else { return nil }
        typealias Function = @convention(c) (AnyClass, Selector, CGFloat, CGFloat, NSString) -> UIFont?
        let function = unsafeBitCast(method_getImplementation(method), to: Function.self)
        return function(UIFont.self, selector, size, UIFont.Weight.heavy.rawValue, UIFontDescriptor.SystemDesign.rounded.rawValue as NSString)
    }

    // 0x10048ea90
    func updateBadgeMask() {
        guard isBadgeVisible else {
            containerView.layer.mask = nil
            badgeView.isHidden = true
            return
        }
        let shape = CAShapeLayer()
        let path = CGMutablePath()
        let ellipse = CGRect(
            x: bounds.maxX - Self.DAT_1014d2b80 + Self.DAT_1014d2b88,
            y: -Self.DAT_1014d2b88,
            width: Self.DAT_1014d2b80,
            height: Self.DAT_1014d2b80
        )
        path.addEllipse(in: ellipse)
        path.addRect(CGRect(
            x: 0,
            y: -Self.DAT_1014d2b88,
            width: Self.DAT_1014d2b88 + bounds.width,
            height: Self.DAT_1014d2b88 + bounds.height
        ))
        shape.path = path
        shape.fillRule = .evenOdd
        containerView.layer.mask = shape
        badgeView.isHidden = false
        badgeView.center = CGPoint(x: ellipse.midX, y: ellipse.midY)
        let frame = badgeView.frame
        badgeView.frame = CGRect(x: frame.minX, y: frame.minY, width: Self.DAT_1014d2b90, height: Self.DAT_1014d2b90)
    }

    // 0x10048d508
    override var intrinsicContentSize: CGSize {
        switch style {
        case .routeOnly:
            return routeButton.intrinsicContentSize
        case .inactive:
            return CGSize(width: 97, height: 32)
        case .active:
            return CGSize(width: UIView.noIntrinsicMetric, height: UIView.noIntrinsicMetric)
        }
    }

    // 0x10048d57c
    func sourceRect(of view: UIView, inScreen: Bool) -> CGRect {
        var rect: CGRect
        if inScreen {
            guard let window else { return .null }
            let coordinateSpace = window.screen.coordinateSpace
            rect = convert(view.frame, to: coordinateSpace)
            if let superview {
                rect.origin.y = superview.convert(frame.origin, to: coordinateSpace).y
            }
        } else {
            rect = view.bounds
            rect.origin.y = view.convert(frame.origin, from: superview).y
        }
        rect.origin.y -= Self.DAT_101436db0
        return rect
    }

    // 0x10048e734
    override func layoutSubviews() {
        super.layoutSubviews()
        if !bounds.equalTo(lastSeenBounds) {
            if isBadgeVisible {
                updateBadgeMask()
            }
            applyStyle()
            lastSeenBounds = bounds
        }
    }

    // 0x10048ed48
    override func sizeThatFits(_ size: CGSize) -> CGSize {
        switch style {
        case .routeOnly:
            return routeButton.sizeThatFits(size)
        case .inactive:
            return CGSize(width: 97, height: 32)
        case .active:
            let width = sharePlayTogetherButton.sizeThatFits(size).width
            let half = width + (Self.DAT_1014d2b98 + Self.DAT_1014d2ba0)
            return CGSize(width: half + half + containerView.spacing, height: 32)
        }
    }

    // 0x10048e808
    func hitRect() -> CGRect {
        bounds.inset(by: routeButton.hitRectInsets)
    }

    // 0x10048e8b4
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        if case .routeOnly = style, !UIViewIgnoresTouchEvents(self), self.point(inside: point, with: event) {
            return routeButton
        }
        return super.hitTest(point, with: event)
    }

    // 0x10048e9bc
    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        if case .routeOnly = style {
            return hitRect().contains(point)
        }
        return super.point(inside: point, with: event)
    }
}
