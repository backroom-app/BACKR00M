import UIKit

@MainActor
protocol MusicNPVolumeSliderSource: AnyObject {
    var volume: Float { get }
    var isVolumeControlAvailable: Bool { get }
    var volumeChanged: ((Float) -> Void)? { get set }
    func setVolume(_ value: Float)
}

@MainActor
protocol MusicNPVolumeSliderDisplayingDelegate: AnyObject {
    func volumeSliderWindowScene(_ slider: MusicNPVolumeSlider) -> UIWindowScene?
}

@MainActor
final class MusicNPVolumeSlider: UIView {
    var volumeController: (any MusicNPVolumeSliderSource)?
    var isTracking: Bool = false
    var ignoreAnimationForVolumeEvents: Bool = false
    var elapsedTrackColor: UIColor = .white
    var remainingTrackColor: UIColor = .clear
    var trackingColor: UIColor = .white
    var slider: UISlider = UISlider()
    var trackLayoutGuide: UILayoutGuide = UILayoutGuide()
    var volumeChangeHandler: (() -> Void)?
    weak var volumeDisplayingDelegate: (any MusicNPVolumeSliderDisplayingDelegate)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        commonInit()
    }

    private func commonInit() {
        slider.minimumValue = 0
        slider.maximumValue = 1
        slider.minimumTrackTintColor = elapsedTrackColor
        slider.maximumTrackTintColor = remainingTrackColor
        slider.translatesAutoresizingMaskIntoConstraints = false
        slider.addTarget(self, action: #selector(sliderDidChangeValue(_:)), for: .valueChanged)
        slider.addTarget(self, action: #selector(sliderTrackingBegan), for: .touchDown)
        slider.addTarget(self, action: #selector(sliderTrackingEnded), for: [.touchUpInside, .touchUpOutside, .touchCancel])
        addLayoutGuide(trackLayoutGuide)
        addSubview(slider)
        NSLayoutConstraint.activate([
            trackLayoutGuide.leadingAnchor.constraint(equalTo: leadingAnchor),
            trackLayoutGuide.trailingAnchor.constraint(equalTo: trailingAnchor),
            trackLayoutGuide.centerYAnchor.constraint(equalTo: centerYAnchor),
            slider.leadingAnchor.constraint(equalTo: trackLayoutGuide.leadingAnchor),
            slider.trailingAnchor.constraint(equalTo: trackLayoutGuide.trailingAnchor),
            slider.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }

    // 0x1008e527c
    var windowSceneForVolumeDisplay: UIWindowScene? {
        volumeDisplayingDelegate?.volumeSliderWindowScene(self) ?? window?.windowScene
    }

    var volumeAudioCategory: String { "Audio/Video" }

    var isOnScreenForVolumeDisplay: Bool { window != nil && !isHidden && alpha > 0 }

    var accessibilityCurrentValue: Float { slider.value }

    func accessibilityUpdateWithVolume(_ volume: Float) {
        slider.accessibilityValue = String(Int((volume * 100).rounded())) + "%"
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        guard window != nil, let controller = volumeController else { return }
        applyVolume(controller.volume, animated: false)
    }

    func volumeController(_ controller: any MusicNPVolumeSliderSource, volumeControlAvailableDidChange available: Bool) {
        slider.isEnabled = available
        applyVolume(controller.volume, animated: false)
    }

    func volumeController(_ controller: any MusicNPVolumeSliderSource, volumeValueDidChange value: Float) {
        guard !isTracking else { return }
        applyVolume(value, animated: !ignoreAnimationForVolumeEvents)
    }

    @objc func sliderDidChangeValue(_ sender: UISlider) {
        let value = min(max(sender.value, 0), 1)
        volumeController?.setVolume(value)
        accessibilityUpdateWithVolume(value)
        volumeChangeHandler?()
    }

    @objc private func sliderTrackingBegan() {
        isTracking = true
        slider.minimumTrackTintColor = trackingColor
    }

    @objc private func sliderTrackingEnded() {
        isTracking = false
        slider.minimumTrackTintColor = elapsedTrackColor
    }

    // 0x1008e527c
    func _sliderFluidInteractionWillBegin(_ interaction: Any, withLocation location: CGPoint) {
        sliderTrackingBegan()
    }

    func _sliderFluidInteractionWillContinue(_ interaction: Any, withLocation location: CGPoint) {
    }

    func _sliderFluidInteractionWillExtend(_ interaction: Any, insets: UIEdgeInsets) {
    }

    func _sliderFluidInteractionWillEnd(_ interaction: Any) {
        sliderTrackingEnded()
    }

    private func applyVolume(_ value: Float, animated: Bool) {
        slider.setValue(min(max(value, 0), 1), animated: animated)
        accessibilityUpdateWithVolume(value)
    }
}

@MainActor
final class MusicNPPlaybackVolumeSource: MusicNPVolumeSliderSource {
    private let coordinator: PlaybackCoordinator

    init(coordinator: PlaybackCoordinator) {
        self.coordinator = coordinator
    }

    var volume: Float { SystemVolume.current ?? coordinator.volume }

    var isVolumeControlAvailable: Bool { SystemVolume.current != nil }

    var volumeChanged: ((Float) -> Void)?

    func setVolume(_ value: Float) {
        coordinator.setVolume(value)
        volumeChanged?(SystemVolume.playerVolume(for: value))
    }
}
