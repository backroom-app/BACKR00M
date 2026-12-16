import UIKit

@MainActor
func musicNPTimeFormatter(style: Int) -> NSObject {
    let type = (NSClassFromString("AVTimeFormatter") as? NSObject.Type) ?? NSObject.self
    let formatter = type.init()
    if formatter.responds(to: NSSelectorFromString("setStyle:")) {
        formatter.setValue(style, forKey: "style")
    }
    return formatter
}

@MainActor
func musicNPPreferredFont(forTextStyle style: UIFont.TextStyle, weight: UIFont.Weight) -> UIFont {
    let base = UIFont.preferredFont(forTextStyle: style)
    return UIFont.systemFont(ofSize: base.pointSize, weight: weight)
}

@MainActor
class MusicNPPlayerTimeControl: UIControl {
    static var trackLayoutGuideTop: CGFloat = 0
    static let tintNormal: UIColor = .white

    var scrubbingDidChangeHandler: ((Bool) -> Void)? = nil
    var timeDidChangeHandler: ((Double, Bool) -> Void)? = nil
    var elapsedTrackColor: UIColor = UIColor.white.withAlphaComponent(0.45)
    var remainingTrackColor: UIColor = UIColor.tertiaryLabel
    let slider: MusicNPSliderView = MusicNPSliderView()
    let elapsedTimeLabel: TimeLabel = MusicNPPlayerTimeControl.makeTimeLabel("ElapsedTimeLabel")
    let remainingTimeLabel: TimeLabel = MusicNPPlayerTimeControl.makeTimeLabel("RemainingTimeLabel")
    let liveLabel: UILabel = MusicNPPlayerTimeControl.makeLiveLabel()
    let liveTrack: LiveTrack = MusicNPPlayerTimeControl.makeLiveTrack()
    var trackingTintColor: UIColor = MusicNPPlayerTimeControl.tintNormal
    var liveLabelTextColor: UIColor = MusicNPPlayerTimeControl.tintNormal
    var timeLabelTextColor: UIColor? = nil
    var _tracking: Bool = false
    var backgroundObserver: NSObjectProtocol? = nil
    var foregroundObserver: NSObjectProtocol? = nil
    var scrubAnnouncementContinuation: AsyncStream<String>.Continuation? = nil
    var scrubAnnouncementTask: Task<Void, Never>? = nil
    var lastScrubbedSecond: Int? = nil
    let elapsedTimeFormatter: NSObject = musicNPTimeFormatter(style: 1)
    let remainingTimeFormatter: NSObject = musicNPTimeFormatter(style: 2)
    var timeLabelFont: UIFont? = nil
    var lazyStorageTimeObserver: MusicNPPlaybackTimeObserver? = nil

    // 0x100305170
    init() {
        super.init(frame: .zero)
        maximumContentSizeCategory = .accessibilityLarge
        tintColor = MusicNPPlayerTimeControl.tintNormal
        semanticContentAttribute = .playback
        slider.semanticContentAttribute = .playback
        addGestureRecognizer(slider.panRecognizer)
        slider.valueChangedHandler = { [weak self] value, flag in
            self?.fun_10030a134(value, flag)
        }
        slider.cancelledHandler = { [weak self] in
            self?.fun_10030a13c()
        }
        let (stream, continuation) = AsyncStream.makeStream(of: String.self, bufferingPolicy: .unbounded)
        scrubAnnouncementContinuation = continuation
        scrubAnnouncementTask = Task { @MainActor in
            await MusicNPPlayerTimeControl.scrubAnnouncementLoop(stream)
        }
        liveLabel.textColor = liveLabelTextColor
        let subviewsToAdd: [UIView] = [slider, elapsedTimeLabel, remainingTimeLabel, liveLabel, liveTrack]
        for view in subviewsToAdd {
            view.translatesAutoresizingMaskIntoConstraints = false
            addSubview(view)
        }
        let guide = slider.trackLayoutGuide
        NSLayoutConstraint.activate([
            liveLabel.centerXAnchor.constraint(equalTo: guide.centerXAnchor),
            liveLabel.centerYAnchor.constraint(equalTo: centerYAnchor),
            liveTrack.leadingAnchor.constraint(equalTo: leadingAnchor),
            liveTrack.trailingAnchor.constraint(equalTo: trailingAnchor),
            liveTrack.topAnchor.constraint(equalTo: guide.topAnchor),
            liveTrack.heightAnchor.constraint(equalTo: guide.heightAnchor),
            guide.topAnchor.constraint(equalTo: topAnchor, constant: MusicNPPlayerTimeControl.trackLayoutGuideTop),
            guide.leadingAnchor.constraint(equalTo: leadingAnchor),
            guide.trailingAnchor.constraint(equalTo: trailingAnchor),
            elapsedTimeLabel.leadingAnchor.constraint(equalTo: leadingAnchor),
            elapsedTimeLabel.firstBaselineAnchor.constraint(equalTo: slider.bottomAnchor, constant: 22),
            elapsedTimeLabel.bottomAnchor.constraint(equalTo: bottomAnchor),
            remainingTimeLabel.trailingAnchor.constraint(equalTo: trailingAnchor),
            remainingTimeLabel.firstBaselineAnchor.constraint(equalTo: slider.bottomAnchor, constant: 22),
            remainingTimeLabel.bottomAnchor.constraint(equalTo: bottomAnchor),
        ])
        fun_1003087cc()
        fun_1003085c4()
    }

    override init(frame: CGRect) {
        fatalError("init(frame:)")
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    isolated deinit {
        scrubAnnouncementTask?.cancel()
    }

    // 0x100309bf8
    static func makeTimeLabel(_ identifier: String) -> TimeLabel {
        let label = TimeLabel()
        label.accessibilityIdentifier = identifier
        return label
    }

    // 0x10030760c
    static func makeLiveLabel() -> UILabel {
        let label = UILabel()
        label.accessibilityIdentifier = "liveLabel"
        label.text = String(localized: "Live").localizedUppercase
        label.font = musicNPPreferredFont(forTextStyle: .footnote, weight: .bold)
        label.isHidden = true
        return label
    }

    // 0x100307808
    static func makeLiveTrack() -> LiveTrack {
        let track = LiveTrack()
        track.accessibilityIdentifier = "liveTrack"
        track.backgroundColor = LiveTrack.defaultBackgroundColor
        track.isHidden = true
        return track
    }

    // 0x100307b78
    override func layoutSubviews() {
        super.layoutSubviews()
        liveTrack.layer.cornerRadius = liveTrack.bounds.height * 0.5
        let labelWidth = liveLabel.bounds.width
        let trackWidth = max(liveTrack.bounds.width, 1.0)
        liveTrack.setErasedPercentage((labelWidth + 8.0) / trackWidth)
    }

    // 0x1003087cc
    func fun_1003087cc() {
        let size = UIFontMetrics.default.scaledValue(for: 12.0, compatibleWith: traitCollection)
        let font = UIFont.systemFont(ofSize: size, weight: .semibold)
        timeLabelFont = font
        elapsedTimeLabel.font = font
        remainingTimeLabel.font = timeLabelFont
        liveLabel.font = musicNPPreferredFont(forTextStyle: .footnote, weight: .bold)
        invalidateIntrinsicContentSize()
        setNeedsLayout()
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        fun_1003087cc()
    }

    // 0x100307f9c
    func fun_100307f9c() {
        var elapsedColor: UIColor? = nil
        if _tracking {
            elapsedColor = UIColor.label
        } else if timeLabelTextColor == nil {
            elapsedColor = tintColor
        }
        elapsedTimeLabel.textColor = elapsedColor
        var remainingColor: UIColor? = nil
        if _tracking {
            remainingColor = UIColor.label
        } else if timeLabelTextColor == nil {
            remainingColor = tintColor
        }
        remainingTimeLabel.textColor = remainingColor
    }

    override func tintColorDidChange() {
        super.tintColorDidChange()
        fun_100307f9c()
    }

    func updateTimeObserverAutomaticallyUpdates() {
        let value: Bool
        if superview == nil || alpha <= 0.0 || isHidden {
            value = false
        } else {
            value = !_tracking
        }
        timeObserver.automaticallyUpdates = value
    }

    // 0x100307914
    override var isHidden: Bool {
        get { super.isHidden }
        set {
            let old = super.isHidden
            super.isHidden = newValue
            if old != super.isHidden {
                updateTimeObserverAutomaticallyUpdates()
            }
        }
    }

    // 0x100307a94
    override var alpha: CGFloat {
        get { super.alpha }
        set {
            let old = super.alpha
            super.alpha = newValue
            if super.alpha != old {
                updateTimeObserverAutomaticallyUpdates()
            }
        }
    }

    // 0x100307d08
    override func didMoveToSuperview() {
        super.didMoveToSuperview()
        updateTimeObserverAutomaticallyUpdates()
    }
}

extension MusicNPPlayerTimeControl {
    @MainActor
    final class TimeLabel: UILabel {
        var multipliedTextColor: UIColor? = nil

        override init(frame: CGRect) {
            super.init(frame: frame)
        }

        required init?(coder: NSCoder) {
            super.init(coder: coder)
        }

        override var textColor: UIColor! {
            get { multipliedTextColor }
            set {
                multipliedTextColor = newValue
                applyMultipliedColor()
            }
        }

        // 0x10030a00c
        func applyMultipliedColor() {
            var cgColor: CGColor? = nil
            if let color = multipliedTextColor {
                cgColor = color.resolvedColor(with: traitCollection).cgColor
            }
            layer.setValue(cgColor, forKey: "contentsMultiplyColor")
        }

        // 0x10030994c
        override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
            super.traitCollectionDidChange(previousTraitCollection)
            applyMultipliedColor()
        }
    }

    @MainActor
    final class LiveTrack: UIView {
        static let defaultBackgroundColor: UIColor = .tertiaryLabel

        var erasedPercentage: CGFloat = 0.25
        var _backgroundColor: UIColor = LiveTrack.defaultBackgroundColor

        override class var layerClass: AnyClass { CAGradientLayer.self }

        override init(frame: CGRect) {
            super.init(frame: frame)
            guard let gradient = layer as? CAGradientLayer else { return }
            gradient.startPoint = CGPoint(x: 0.0, y: 0.5)
            gradient.endPoint = CGPoint(x: 1.0, y: 0.5)
            fun_1003094b0()
        }

        required init?(coder: NSCoder) {
            super.init(coder: coder)
            assertionFailure("Fatal error")
        }

        override var backgroundColor: UIColor? {
            get { _backgroundColor }
            set {
                let color = newValue ?? LiveTrack.defaultBackgroundColor
                if !color.isEqual(_backgroundColor) {
                    _backgroundColor = color
                    fun_1003094b0()
                }
            }
        }

        // 0x100309420
        func setErasedPercentage(_ percentage: CGFloat) {
            let old = erasedPercentage
            erasedPercentage = percentage
            if percentage >= 0.0 && percentage <= 1.0 {
                if abs(percentage - old) >= 0.0001 {
                    fun_1003094b0()
                }
            } else {
                erasedPercentage = max(min(percentage.isNaN ? 1.0 : percentage, 1.0), 0.0)
            }
        }

        // 0x1003094b0
        func fun_1003094b0() {
            guard let gradient = layer as? CAGradientLayer else { return }
            let half = erasedPercentage * 0.5
            gradient.colors = [
                _backgroundColor.cgColor,
                UIColor.clear.cgColor,
                UIColor.clear.cgColor,
                _backgroundColor.cgColor,
            ]
            gradient.locations = [
                NSNumber(value: 0.0),
                NSNumber(value: Double(0.5 - half)),
                NSNumber(value: Double(half + 0.5)),
                NSNumber(value: 1.0),
            ]
        }
    }
}
