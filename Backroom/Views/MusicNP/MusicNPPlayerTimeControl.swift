import Observation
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
func musicNPSetLayoutDebuggingIdentifier(_ view: UIView, _ identifier: String) {
    if view.responds(to: NSSelectorFromString("_setLayoutDebuggingIdentifier:")) {
        view.setValue(identifier, forKey: "layoutDebuggingIdentifier")
    }
}

@objc protocol MusicNPAVTimeFormatter {
    @objc optional func stringFromSeconds(_ seconds: Double) -> String?
}

@MainActor
class MusicNPPlayerTimeControl: UIControl {
    // 0x100305150
    static var trackLayoutGuideTop: CGFloat = 10.0

    // 0x1005c4418
    static let tintNormal: UIColor = .tertiaryLabel

    var scrubbingDidChangeHandler: ((Bool) -> Void)? = nil
    var timeDidChangeHandler: ((Double, Bool) -> Void)? = nil
    var elapsedTrackColor: UIColor = UIColor.white.withAlphaComponent(0.45) {
        didSet { slider.elapsedTrackColor = elapsedTrackColor }
    }
    // 0x100309c1c
    var remainingTrackColor: UIColor = .systemFill {
        didSet {
            slider.remainingTrackColor = remainingTrackColor
            liveTrack.backgroundColor = remainingTrackColor
        }
    }
    let slider: MusicNPSliderView = MusicNPSliderView()
    let elapsedTimeLabel: TimeLabel = MusicNPPlayerTimeControl.makeTimeLabel("ElapsedTimeLabel")
    let remainingTimeLabel: TimeLabel = MusicNPPlayerTimeControl.makeTimeLabel("RemainingTimeLabel")
    let liveLabel: UILabel = MusicNPPlayerTimeControl.makeLiveLabel()
    let liveTrack: LiveTrack = MusicNPPlayerTimeControl.makeLiveTrack()
    var trackingTintColor: UIColor = UIColor.MusicTint.normal {
        didSet {
            slider.trackingColor = trackingTintColor
            fun_100307f9c()
        }
    }
    var liveLabelTextColor: UIColor = UIColor.MusicTint.normal {
        didSet { liveLabel.textColor = liveLabelTextColor }
    }
    var timeLabelTextColor: UIColor? = nil {
        didSet { fun_100307f9c() }
    }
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
        // 0x10030a134
        slider.valueChangedHandler = { [weak self] value, tracking in
            self?.fun_10030655c(value, tracking)
        }
        // 0x10030a13c
        slider.cancelledHandler = { [weak self] in
            self?.fun_100306a40()
        }
        // 0x100306b7c
        let stream = AsyncStream(String.self, bufferingPolicy: .unbounded) { continuation in
            self.scrubAnnouncementContinuation = continuation
        }
        // 0x100306cb8
        scrubAnnouncementTask = Task { @MainActor in
            await MusicNPPlayerTimeControl.fun_100306e54(stream)
        }
        liveLabel.textColor = liveLabelTextColor
        let subviewsToAdd: [UIView] = [slider, elapsedTimeLabel, remainingTimeLabel, liveLabel, liveTrack]
        for view in subviewsToAdd {
            view.translatesAutoresizingMaskIntoConstraints = false
            addSubview(view)
        }
        let guide = slider.trackLayoutGuide
        NSLayoutConstraint.activate([
            liveLabel.centerYAnchor.constraint(equalTo: guide.centerYAnchor),
            liveLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            liveTrack.leadingAnchor.constraint(equalTo: leadingAnchor),
            liveTrack.trailingAnchor.constraint(equalTo: trailingAnchor),
            liveTrack.topAnchor.constraint(equalTo: guide.topAnchor),
            liveTrack.heightAnchor.constraint(equalTo: guide.heightAnchor),
            guide.topAnchor.constraint(equalTo: topAnchor, constant: MusicNPPlayerTimeControl.trackLayoutGuideTop),
            guide.leadingAnchor.constraint(equalTo: leadingAnchor),
            guide.trailingAnchor.constraint(equalTo: trailingAnchor),
            elapsedTimeLabel.leadingAnchor.constraint(equalTo: leadingAnchor),
            elapsedTimeLabel.firstBaselineAnchor.constraint(equalTo: slider.bottomAnchor, constant: 22.0),
            elapsedTimeLabel.bottomAnchor.constraint(equalTo: bottomAnchor),
            remainingTimeLabel.trailingAnchor.constraint(equalTo: trailingAnchor),
            remainingTimeLabel.firstBaselineAnchor.constraint(equalTo: slider.bottomAnchor, constant: 22.0),
            remainingTimeLabel.bottomAnchor.constraint(equalTo: bottomAnchor),
        ])
        fun_1003087cc()
        fun_100308a28()
        fun_1003085c4()
    }

    override init(frame: CGRect) {
        fatalError("init(frame:)")
    }

    // 0x100309cf8
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // 0x10030732c
    isolated deinit {
        scrubAnnouncementTask?.cancel()
    }

    static func makeTimeLabel(_ identifier: String) -> TimeLabel {
        let label = TimeLabel()
        musicNPSetLayoutDebuggingIdentifier(label, identifier)
        return label
    }

    // 0x10030760c
    static func makeLiveLabel() -> UILabel {
        let label = UILabel()
        musicNPSetLayoutDebuggingIdentifier(label, "liveLabel")
        label.text = String(localized: "Live").localizedUppercase
        label.font = musicNPPreferredFont(forTextStyle: .footnote, weight: .bold)
        label.isHidden = true
        return label
    }

    // 0x100307808
    static func makeLiveTrack() -> LiveTrack {
        let track = LiveTrack()
        musicNPSetLayoutDebuggingIdentifier(track, "liveTrack")
        track.backgroundColor = .systemFill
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
        let font = UIFont.monospacedDigitSystemFont(ofSize: size, weight: .semibold)
        timeLabelFont = font
        elapsedTimeLabel.font = font
        remainingTimeLabel.font = timeLabelFont
        liveLabel.font = musicNPPreferredFont(forTextStyle: .footnote, weight: .bold)
        invalidateIntrinsicContentSize()
        setNeedsUpdateConstraints()
        setNeedsLayout()
    }

    // 0x100307c94
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        fun_1003087cc()
    }

    // 0x100307f9c
    func fun_100307f9c() {
        elapsedTimeLabel.textColor = _tracking ? UIColor.label : (timeLabelTextColor ?? tintColor)
        remainingTimeLabel.textColor = _tracking ? UIColor.label : (timeLabelTextColor ?? tintColor)
    }

    // 0x100307df8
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

    // 0x100307ea4
    override var isEnabled: Bool {
        get { super.isEnabled }
        set {
            let old = super.isEnabled
            super.isEnabled = newValue
            if old != super.isEnabled {
                slider.isEnabled = super.isEnabled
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

        // 0x100309a98
        override init(frame: CGRect) {
            super.init(frame: frame)
        }

        required init?(coder: NSCoder) {
            super.init(coder: coder)
        }

        override var textColor: UIColor! {
            get { multipliedTextColor }
            set { applyMultipliedColor(newValue) }
        }

        // 0x10030a00c
        func applyMultipliedColor(_ color: UIColor?) {
            multipliedTextColor = color
            var cgColor: CGColor? = nil
            if let multipliedTextColor {
                cgColor = multipliedTextColor.resolvedColor(with: traitCollection).cgColor
            }
            layer.setValue(cgColor, forKey: "contentsMultiplyColor")
        }

        // 0x10030994c
        override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
            super.traitCollectionDidChange(previousTraitCollection)
            var cgColor: CGColor? = nil
            if let multipliedTextColor {
                cgColor = multipliedTextColor.resolvedColor(with: traitCollection).cgColor
            }
            layer.setValue(cgColor, forKey: "contentsMultiplyColor")
        }
    }

    @MainActor
    final class LiveTrack: UIView {
        var erasedPercentage: CGFloat = 0.25
        var _backgroundColor: UIColor = .systemFill

        override class var layerClass: AnyClass { CAGradientLayer.self }

        // 0x100309120
        override init(frame: CGRect) {
            super.init(frame: frame)
            guard let gradient = layer as? CAGradientLayer else { return }
            gradient.startPoint = CGPoint(x: 0.0, y: 0.5)
            gradient.endPoint = CGPoint(x: 1.0, y: 0.5)
            fun_1003094b0()
        }

        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }

        // 0x10030934c
        override var backgroundColor: UIColor? {
            get { _backgroundColor }
            set {
                let old = _backgroundColor
                _backgroundColor = newValue ?? .systemFill
                if !_backgroundColor.isEqual(old) {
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
