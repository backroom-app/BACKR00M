import UIKit
import AVKit

@MainActor
protocol MusicNPRouteControlSource: AnyObject {
    func makeRoutePicker() -> AVRoutePickerView
}

@MainActor
final class MusicNPNowPlayingRouteSharePlayTogetherControl: UIView {
    enum Style {
        case routeOnly
    }

    static let DAT_1014d2b90: CGFloat = 32
    static let DAT_1014d2b98: CGFloat = 0
    static let DAT_1014d2ba0: CGFloat = 0

    let routeButton: AVRoutePickerView
    var style: Style = .routeOnly
    var isBadgeVisible: Bool = false
    let containerView: UIStackView
    let routeButtonContainerView: UIView
    let badgeView: UIView
    var inactiveStyleConstraints: [NSLayoutConstraint] = []
    var activeStyleConstraints: [NSLayoutConstraint] = []
    var routeOnlyStyleConstraints: [NSLayoutConstraint] = []
    var lastSeenBounds: CGRect = .zero

    // 0x10048d71c
    override init(frame: CGRect) {
        let picker = AVRoutePickerView(frame: .zero)
        picker.activeTintColor = .white
        picker.tintColor = .white
        picker.backgroundColor = .clear
        picker.prioritizesVideoDevices = false
        picker.translatesAutoresizingMaskIntoConstraints = false
        routeButton = picker

        let stack = UIStackView()
        stack.translatesAutoresizingMaskIntoConstraints = false
        containerView = stack
        routeButtonContainerView = UIView()
        badgeView = UIView()

        super.init(frame: frame)

        layer.allowsGroupBlending = false
        containerView.axis = .horizontal
        containerView.distribution = .fill
        containerView.alignment = .fill
        containerView.spacing = 0
        containerView.clipsToBounds = true
        containerView.addArrangedSubview(routeButtonContainerView)
        addSubview(containerView)
        addSubview(badgeView)
        badgeView.isHidden = true
        badgeView.backgroundColor = tintColor
        badgeView.cornerConfiguration = .corners(radius: .fixed(Self.DAT_1014d2b90 * 0.5))
        routeButton.maximumContentSizeCategory = .large
        routeButtonContainerView.addSubview(routeButton)

        routeOnlyStyleConstraints = [
            routeButton.leadingAnchor.constraint(equalTo: routeButtonContainerView.leadingAnchor),
            routeButton.trailingAnchor.constraint(equalTo: routeButtonContainerView.trailingAnchor),
        ]

        NSLayoutConstraint.activate([
            containerView.leadingAnchor.constraint(equalTo: leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: trailingAnchor),
            containerView.topAnchor.constraint(equalTo: topAnchor),
            containerView.bottomAnchor.constraint(equalTo: bottomAnchor),
            routeButton.centerYAnchor.constraint(equalTo: routeButtonContainerView.centerYAnchor),
            routeButton.centerXAnchor.constraint(equalTo: routeButtonContainerView.centerXAnchor),
        ] + routeOnlyStyleConstraints)
        applyStyle()
    }

    required init?(coder: NSCoder) { nil }

    func applyStyle() {
        invalidateIntrinsicContentSize()
        routeButton.isHidden = false
    }

    // 0x10048d508
    override var intrinsicContentSize: CGSize {
        switch style {
        case .routeOnly:
            return routeButton.intrinsicContentSize
        }
    }

    // 0x10048e734
    override func layoutSubviews() {
        super.layoutSubviews()
        if !bounds.equalTo(lastSeenBounds) {
            applyStyle()
            lastSeenBounds = bounds
        }
    }

    // 0x10048ed48
    override func sizeThatFits(_ size: CGSize) -> CGSize {
        switch style {
        case .routeOnly:
            let fitted = routeButton.sizeThatFits(size)
            return CGSize(width: fitted.width, height: size.height)
        }
    }

    // 0x10048e808
    func hitRect() -> CGRect {
        let frame = routeButton.convert(routeButton.bounds, to: self)
        return bounds.union(frame)
    }

    // 0x10048e8b4
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        if case .routeOnly = style, isUserInteractionEnabled, !isHidden, alpha > 0.01,
           hitRect().contains(point) {
            let converted = convert(point, to: routeButton)
            if let hit = routeButton.hitTest(converted, with: event) { return hit }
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
