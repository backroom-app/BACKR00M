import UIKit
import UIKit.UIGestureRecognizerSubclass

@MainActor
final class MusicNPSliderView: UIView {
    enum Specs {
        // 0x100dccab4
        static let barHeight: CGFloat = 7.0
        // 0x100dccb4c
        static let expandedBarHeight: CGFloat = 16.0
        // 0x100dccbe4
        static let expandedTransform = CGAffineTransform(scaleX: 1.05, y: 1.05)
        // 0x100dcccec
        static let stretchLimit: CGFloat = 12.0
        // 0x100dccd84
        static let escapeHeight: CGFloat = 180.0
        // 0x100dcce1c
        @MainActor static let glowTimingFunction = CAMediaTimingFunction(controlPoints: 0.33, 0.0, 0.67, 1.0)
        // 0x100dcce68
        static let snapWidth: CGFloat = 1.0 / 100.0
    }

    final class PanGestureRecognizer: UIPanGestureRecognizer {
        // 0x100dcc900
        override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
            super.touchesBegan(touches, with: event)
            state = .began
        }
    }

    let stackView = UIStackView()
    let elapsedTrack = UIView()
    let remainingTrack = UIView()
    var timeMark: UIView? = nil
    var timeMarkOffsetConstraint: NSLayoutConstraint? = nil
    var elapsedTrackGlow: UIView? = nil
    var elapsedTrackWidthConstraint: NSLayoutConstraint? = nil
    var trackHeightConstraint: NSLayoutConstraint? = nil
    let feedbackGenerator = UIImpactFeedbackGenerator(style: .light)
    var startingWidth: CGFloat? = nil
    var lastSeenBounds: CGRect = .zero
    lazy var panRecognizer: UIPanGestureRecognizer = PanGestureRecognizer(target: self, action: #selector(panGestureRecognized(_:)))
    let trackLayoutGuide = UILayoutGuide()
    // 0x100dcd318
    var elapsedTrackColor: UIColor = .white { didSet { fun_100dcf37c() } }
    // 0x100dcd318
    var remainingTrackColor: UIColor = .systemFill { didSet { fun_100dcf37c() } }
    // 0x100dcd318
    var trackingColor: UIColor = UIColor.MusicTint.normal { didSet { fun_100dcf37c() } }
    var value: CGFloat = 0.0
    // 0x100dcd4b0
    var isEnabled: Bool = true { didSet { panRecognizer.isEnabled = isEnabled } }
    var isTracking: Bool = false
    // 0x100dcd688
    var transitionSafeStartDownbeat: CGFloat? = nil {
        didSet {
            if oldValue != transitionSafeStartDownbeat {
                fun_100dcfa80()
            }
            if let transitionSafeStartDownbeat, let timeMarkOffsetConstraint {
                timeMarkOffsetConstraint.constant = transitionSafeStartDownbeat * bounds.width
            }
        }
    }
    var valueChangedHandler: ((CGFloat, Bool) -> Void)? = nil
    var cancelledHandler: (() -> Void)? = nil

    // 0x100dcdc00
    override var semanticContentAttribute: UISemanticContentAttribute {
        get { super.semanticContentAttribute }
        set {
            super.semanticContentAttribute = newValue
            stackView.semanticContentAttribute = semanticContentAttribute
        }
    }

    // 0x100dcdc64
    override init(frame: CGRect) {
        super.init(frame: frame)
        stackView.translatesAutoresizingMaskIntoConstraints = false
        elapsedTrack.translatesAutoresizingMaskIntoConstraints = false
        remainingTrack.translatesAutoresizingMaskIntoConstraints = false
        if panRecognizer.responds(to: NSSelectorFromString("_setRequiresSystemGesturesToFail:")) {
            panRecognizer.setValue(false, forKey: "requiresSystemGesturesToFail")
        }
        addGestureRecognizer(panRecognizer)
        addLayoutGuide(trackLayoutGuide)
        isExclusiveTouch = true
        stackView.addArrangedSubview(elapsedTrack)
        stackView.addArrangedSubview(remainingTrack)
        stackView.axis = .horizontal
        stackView.cornerConfiguration = .corners(radius: .fixed(Specs.barHeight * 0.5))
        stackView.layer.masksToBounds = true
        addSubview(stackView)
        let widthConstraint = elapsedTrack.widthAnchor.constraint(equalToConstant: 0.0)
        elapsedTrackWidthConstraint = widthConstraint
        let heightConstraint = stackView.heightAnchor.constraint(equalToConstant: Specs.barHeight)
        trackHeightConstraint = heightConstraint
        NSLayoutConstraint.activate([
            widthConstraint,
            heightConstraint,
            stackView.leadingAnchor.constraint(equalTo: leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: trailingAnchor),
            stackView.topAnchor.constraint(equalTo: topAnchor),
            stackView.bottomAnchor.constraint(equalTo: bottomAnchor),
            stackView.centerYAnchor.constraint(equalTo: centerYAnchor),
            trackLayoutGuide.leadingAnchor.constraint(equalTo: leadingAnchor),
            trackLayoutGuide.trailingAnchor.constraint(equalTo: trailingAnchor),
            trackLayoutGuide.centerYAnchor.constraint(equalTo: centerYAnchor),
            trackLayoutGuide.heightAnchor.constraint(equalToConstant: Specs.barHeight),
        ])
        // guess
        fun_100dcf37c()
    }

    // 0x100dd01fc
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // 0x100dce5ac
    override func layoutSubviews() {
        super.layoutSubviews()
        if bounds != lastSeenBounds {
            elapsedTrackWidthConstraint?.constant = bounds.width * value
            lastSeenBounds = bounds
        }
    }

    // 0x100dce6d4
    func setValue(_ newValue: CGFloat, animated: Bool) {
        var lower = newValue
        if lower < 0.0 { lower = 0.0 }
        let clamped = lower <= 1.0 ? lower : 1.0
        guard clamped != value else { return }
        elapsedTrackWidthConstraint?.constant = clamped * bounds.width
        fun_100dcf460()
        if animated {
            // 0x100dcfdd4
            UIView.animate(withDuration: max(abs(value - clamped) * 0.25, 0.1), delay: 0.0, options: [.beginFromCurrentState], animations: {
                self.value = clamped
                self.layoutIfNeeded()
            }, completion: nil)
        } else {
            value = clamped
            layoutIfNeeded()
        }
    }

    // 0x100dce8c0
    @objc func panGestureRecognized(_ recognizer: UIPanGestureRecognizer) {
        switch recognizer.state {
        case .began:
            startingWidth = elapsedTrackWidthConstraint?.constant
            guard !isTracking else { return }
            isTracking = true
            UIView._animateUsingSpring(withDuration: 1.0, delay: 0.0, options: .allowUserInteraction, mass: 1.0, stiffness: 288.0, damping: 26.5, initialVelocity: 0.0, animations: {
                self.fun_100dcf120(true) {
                    self.valueChangedHandler?(self.value, true)
                }
            }, completion: nil)
        case .changed:
            guard isTracking, let startingWidth else { return }
            let translation = recognizer.translation(in: self)
            if abs(translation.y) < Specs.escapeHeight {
                let dx = effectiveUserInterfaceLayoutDirection == .rightToLeft ? -translation.x : translation.x
                let width = max(min(startingWidth + dx, bounds.width), 0.0)
                var newValue = min(max(width / bounds.width, 0.0), 1.0)
                var snapped = false
                if fun_100028a44(), let downbeat = transitionSafeStartDownbeat {
                    let low = downbeat - Specs.snapWidth
                    let high = downbeat + Specs.snapWidth
                    snapped = low <= newValue && newValue <= high
                    if newValue >= low {
                        newValue = newValue <= high ? downbeat : newValue
                    }
                }
                if newValue != value && (newValue == 0.0 || newValue == 1.0 || snapped) {
                    feedbackGenerator.impactOccurred()
                }
                setValue(newValue, animated: false)
                valueChangedHandler?(value, true)
            } else {
                panRecognizer.state = .cancelled
            }
        case .ended:
            guard isTracking else { return }
            isTracking = false
            UIView._animateUsingSpring(withDuration: 1.0, delay: 0.0, options: .allowUserInteraction, mass: 2.0, stiffness: 500.0, damping: 40.0, initialVelocity: 0.0, animations: {
                self.fun_100dcf120(false) {
                    self.valueChangedHandler?(self.value, false)
                }
            }, completion: nil)
        case .cancelled:
            guard isTracking else { return }
            isTracking = false
            UIView._animateUsingSpring(withDuration: 1.0, delay: 0.0, options: .allowUserInteraction, mass: 2.0, stiffness: 500.0, damping: 40.0, initialVelocity: 0.0, animations: {
                self.fun_100dcf120(false) {
                    self.cancelledHandler?()
                }
            }, completion: nil)
        default:
            break
        }
    }

    // 0x100dcf120
    func fun_100dcf120(_ expanded: Bool, _ handler: () -> Void) {
        let height = expanded ? Specs.expandedBarHeight : Specs.barHeight
        trackHeightConstraint?.constant = height
        stackView.cornerConfiguration = .corners(radius: .fixed(height * 0.5))
        timeMark?.alpha = expanded ? 1.0 : 0.0
        handler()
        fun_100dcf37c()
        fun_100dcf460()
        layoutIfNeeded()
    }

    // 0x100dcf37c
    func fun_100dcf37c() {
        elapsedTrack.backgroundColor = isTracking ? trackingColor : elapsedTrackColor
        remainingTrack.backgroundColor = remainingTrackColor
    }

    // 0x100dcf460
    func fun_100dcf460() {
        guard let elapsedTrackGlow else { return }
        let height = trackHeightConstraint?.constant ?? 0.0
        let radius = height * 0.5
        let width = elapsedTrackWidthConstraint?.constant ?? 0.0
        let trackWidth = stackView.frame.width
        let endCenterX = trackWidth - radius
        let path = UIBezierPath(arcCenter: CGPoint(x: radius, y: radius), radius: radius, startAngle: .pi / 2.0, endAngle: 3.0 * .pi / 2.0, clockwise: true)
        if width <= endCenterX {
            path.addLine(to: CGPoint(x: width, y: 0.0))
            path.addLine(to: CGPoint(x: width, y: height))
        } else if width >= trackWidth {
            path.addLine(to: CGPoint(x: endCenterX, y: 0.0))
            path.addArc(withCenter: CGPoint(x: endCenterX, y: radius), radius: radius, startAngle: 3.0 * .pi / 2.0, endAngle: .pi / 2.0, clockwise: true)
        } else {
            let distance = radius - (trackWidth - width)
            let angle = acos(distance / radius)
            let sweep = .pi / 2.0 - angle
            let chord = 2.0 * sqrt(radius * radius - distance * distance)
            path.addLine(to: CGPoint(x: endCenterX, y: 0.0))
            path.addArc(withCenter: CGPoint(x: endCenterX, y: radius), radius: radius, startAngle: 3.0 * .pi / 2.0, endAngle: sweep + 3.0 * .pi / 2.0, clockwise: true)
            let current = path.currentPoint
            path.addLine(to: CGPoint(x: current.x, y: current.y + chord))
            path.addArc(withCenter: CGPoint(x: endCenterX, y: radius), radius: radius, startAngle: .pi / 2.0 - sweep, endAngle: .pi / 2.0, clockwise: true)
        }
        path.close()
        elapsedTrackGlow.layer.shadowPath = path.cgPath
    }

    // 0x100dcf6e0
    func addGlowIfNeeded() {
        guard elapsedTrackGlow == nil else { return }
        let glow = UIView()
        glow.translatesAutoresizingMaskIntoConstraints = false
        glow.layer.shadowColor = UIColor.white.cgColor
        glow.layer.shadowOpacity = 0.0
        glow.layer.shadowOffset = .zero
        glow.layer.shadowRadius = 4.0
        elapsedTrackGlow = glow
        addSubview(glow)
        fun_100dcf460()
        // 0x100dcfff0
        UIView.animate(withTimingFunction: Specs.glowTimingFunction, duration: 0.65, delay: 0.0, options: [], animations: {
            glow.layer.shadowOpacity = 0.45
        }, completion: nil)
    }

    // 0x100dcf91c
    func removeGlowIfNeeded() {
        guard let glow = elapsedTrackGlow else { return }
        // 0x100dd007c
        UIView.animate(withTimingFunction: Specs.glowTimingFunction, duration: 0.65, delay: 0.0, options: [], animations: {
            glow.layer.shadowOpacity = 0.0
        }, completion: { _ in
            // 0x100dd00c8
            self.elapsedTrackGlow = nil
        })
    }

    // 0x100dcfa80
    func fun_100dcfa80() {
        guard fun_100028a44() else { return }
        guard let downbeat = transitionSafeStartDownbeat else {
            timeMark?.removeFromSuperview()
            timeMark = nil
            timeMarkOffsetConstraint = nil
            return
        }
        guard timeMark == nil else { return }
        let mark = UIView()
        mark.translatesAutoresizingMaskIntoConstraints = false
        mark.backgroundColor = .black
        mark.layer.compositingFilter = "destOut"
        mark.alpha = isTracking ? 1.0 : 0.0
        addSubview(mark)
        timeMark = mark
        let offset = mark.leadingAnchor.constraint(equalTo: stackView.leadingAnchor, constant: downbeat * bounds.width)
        timeMarkOffsetConstraint = offset
        NSLayoutConstraint.activate([
            mark.widthAnchor.constraint(equalToConstant: 2.0),
            mark.heightAnchor.constraint(equalTo: stackView.heightAnchor),
            offset,
        ])
    }

    // 0x100028a44
    func fun_100028a44() -> Bool {
        let domain: StaticString = "Music"
        let feature: StaticString = "jafar"
        return os_feature_enabled_impl(domain.utf8Start, feature.utf8Start)
    }
}

extension UIColor {
    fileprivate enum MusicTint {
        // 0x100cfd6a4
        static let normal = UIColor { traitCollection in
            let contrast = traitCollection.accessibilityContrast
            if traitCollection.userInterfaceStyle == .dark {
                if contrast == .high {
                    return UIColor(red: 250.0 / 255.0, green: 88.0 / 255.0, blue: 106.0 / 255.0, alpha: 1.0)
                }
                return UIColor(red: 250.0 / 255.0, green: 45.0 / 255.0, blue: 72.0 / 255.0, alpha: 1.0)
            }
            if contrast == .high {
                return UIColor(red: 204.0 / 255.0, green: 0.0, blue: 20.0 / 255.0, alpha: 1.0)
            }
            return UIColor(red: 250.0 / 255.0, green: 35.0 / 255.0, blue: 59.0 / 255.0, alpha: 1.0)
        }
    }
}

extension UIView {
    // 0x100e042c4
    fileprivate static func animate(withTimingFunction timingFunction: CAMediaTimingFunction, duration: TimeInterval, delay: TimeInterval, options: UIView.AnimationOptions, animations: @escaping () -> Void, completion: ((Bool) -> Void)?) {
        CATransaction.begin()
        CATransaction.setAnimationTimingFunction(timingFunction)
        UIView.animate(withDuration: duration, delay: delay, options: options, animations: animations, completion: completion)
        CATransaction.commit()
    }
}
