import Observation
import UIKit

@MainActor
final class MusicNPSliderView: UIView {
    enum Specs {
        static let barHeight: CGFloat = 7.0
        static let expandedTransform = CGAffineTransform(scaleX: 1.0, y: 1.5)
    }

    let panRecognizer = UILongPressGestureRecognizer()
    let trackLayoutGuide = UILayoutGuide()
    var valueChangedHandler: ((Double, Bool) -> Void)? = nil
    var cancelledHandler: (() -> Void)? = nil
    var elapsedTrackColor: UIColor = .white { didSet { elapsedTrack.backgroundColor = elapsedTrackColor } }
    var remainingTrackColor: UIColor = .tertiaryLabel { didSet { remainingTrack.backgroundColor = remainingTrackColor } }
    private(set) var value: Double = 0.0
    private let remainingTrack = UIView()
    private let elapsedTrack = UIView()
    private var trackingStartValue: Double = 0.0
    private var trackingStartX: CGFloat = 0.0

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = true
        remainingTrack.backgroundColor = remainingTrackColor
        elapsedTrack.backgroundColor = elapsedTrackColor
        remainingTrack.clipsToBounds = true
        remainingTrack.addSubview(elapsedTrack)
        addSubview(remainingTrack)
        addLayoutGuide(trackLayoutGuide)
        NSLayoutConstraint.activate([
            trackLayoutGuide.leadingAnchor.constraint(equalTo: leadingAnchor),
            trackLayoutGuide.trailingAnchor.constraint(equalTo: trailingAnchor),
            trackLayoutGuide.topAnchor.constraint(equalTo: topAnchor),
            trackLayoutGuide.heightAnchor.constraint(equalToConstant: Specs.barHeight),
            heightAnchor.constraint(equalToConstant: Specs.barHeight),
        ])
        panRecognizer.minimumPressDuration = 0.0
        panRecognizer.addTarget(self, action: #selector(handlePan(_:)))
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let frame = trackLayoutGuide.layoutFrame
        remainingTrack.frame = frame
        remainingTrack.layer.cornerRadius = frame.height * 0.5
        let width = frame.width * CGFloat(value)
        let rect = CGRect(x: 0.0, y: 0.0, width: width, height: frame.height)
        elapsedTrack.frame = effectiveUserInterfaceLayoutDirection == .rightToLeft
            ? CGRect(x: frame.width - width, y: 0.0, width: width, height: frame.height)
            : rect
    }

    func setValue(_ newValue: Double, animated: Bool) {
        value = min(max(newValue.isNaN ? 0.0 : newValue, 0.0), 1.0)
        setNeedsLayout()
        if animated { layoutIfNeeded() }
    }

    @objc private func handlePan(_ recognizer: UILongPressGestureRecognizer) {
        let x = recognizer.location(in: self).x
        let width = max(bounds.width, 1.0)
        let direction: CGFloat = effectiveUserInterfaceLayoutDirection == .rightToLeft ? -1.0 : 1.0
        switch recognizer.state {
        case .began:
            trackingStartValue = value
            trackingStartX = x
            valueChangedHandler?(value, true)
        case .changed:
            setValue(trackingStartValue + Double((x - trackingStartX) * direction / width), animated: false)
            valueChangedHandler?(value, true)
        case .ended:
            valueChangedHandler?(value, false)
        case .cancelled, .failed:
            setValue(trackingStartValue, animated: false)
            cancelledHandler?()
        default:
            break
        }
    }
}

extension MusicNPPlayerTimeControl {
    // 0x10030893c
    var timeObserver: MusicNPPlaybackTimeObserver {
        if let observer = lazyStorageTimeObserver { return observer }
        let observer = MusicNPPlaybackTimeObserver(name: "PlayerTimeControl", view: self)
        lazyStorageTimeObserver = observer
        return observer
    }

    var timeObserverDuration: Double {
        timeObserver.duration
    }

    // 0x10030a134
    func fun_10030a134(_ value: Double, _ tracking: Bool) {
        fun_10030655c(value, tracking)
    }

    // 0x10030a13c
    func fun_10030a13c() {
        guard _tracking else { return }
        _tracking = false
        fun_100307f9c()
        slider.layoutIfNeeded()
        slider.transform = .identity
        scrubbingDidChangeHandler?(false)
        lastScrubbedSecond = nil
        fun_1003085c4()
    }

    // 0x10030655c
    func fun_10030655c(_ fraction: Double, _ tracking: Bool) {
        let duration = timeObserverDuration
        let seconds = fraction * duration
        if let timeDidChangeHandler {
            timeDidChangeHandler(seconds, tracking)
        } else if !tracking && _tracking {
            timeObserver.seek(to: seconds)
        }
        fun_1003080bc(seconds, duration - seconds)
        if tracking != _tracking {
            _tracking = tracking
            fun_100307f9c()
            slider.layoutIfNeeded()
            slider.transform = tracking ? MusicNPSliderView.Specs.expandedTransform : .identity
            scrubbingDidChangeHandler?(tracking)
            updateTimeObserverAutomaticallyUpdates()
        }
        if !tracking || !UIAccessibility.isVoiceOverRunning {
            lastScrubbedSecond = nil
        } else {
            guard seconds.isFinite, seconds > -9.223372036854778e+18, seconds < 9.223372036854776e+18 else { return }
            let second = Int(seconds)
            if lastScrubbedSecond != second {
                lastScrubbedSecond = second
                scrubAnnouncementContinuation?.yield(accessibilityValue ?? "")
            }
        }
    }

    // 0x1003085c4
    func fun_1003085c4() {
        let observer = timeObserver
        let fraction: Double = withObservationTracking {
            _tracking ? slider.value : (observer.effectiveElapsedTime ?? 0.0)
        } onChange: { [weak self] in
            Task { @MainActor [weak self] in
                self?.fun_1003085c4()
            }
        }
        let duration = observer.duration
        let elapsed = Double(Int(fraction * duration))
        let remaining = max(duration - elapsed, 0.0)
        if !_tracking {
            slider.setValue(fraction, animated: false)
        }
        fun_1003080bc(elapsed, remaining)
        updateTimeObserverAutomaticallyUpdates()
    }

    // 0x1003080bc
    func fun_1003080bc(_ elapsed: Double, _ remaining: Double) {
        let isLive = timeObserver.isLiveContent
        liveLabel.isHidden = !isLive
        liveTrack.isHidden = !isLive
        elapsedTimeLabel.isHidden = isLive
        remainingTimeLabel.isHidden = isLive
        elapsedTimeLabel.text = MusicNPPlayerTimeControl.timeString(elapsedTimeFormatter, elapsed, negative: false)
        remainingTimeLabel.text = MusicNPPlayerTimeControl.timeString(remainingTimeFormatter, remaining, negative: true)
        accessibilityValue = elapsedTimeLabel.text
    }

    static func timeString(_ formatter: NSObject, _ seconds: Double, negative: Bool) -> String {
        let text = SongLength.clock(seconds)
        return negative ? "-" + text : text
    }

    static func scrubAnnouncementLoop(_ stream: AsyncStream<String>) async {
        for await announcement in stream {
            UIAccessibility.post(notification: .announcement, argument: announcement)
        }
    }
}
