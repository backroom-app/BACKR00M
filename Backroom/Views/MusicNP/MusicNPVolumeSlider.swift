import AVFoundation
import Combine
import ObjectiveC
import UIKit

@MainActor
protocol MusicNPVolumeSliderSource: AnyObject {
    var volume: Float { get }
    var isVolumeControlAvailable: Bool { get }
    var volumeChanged: ((Float) -> Void)? { get set }
    var volumeAudioCategory: String? { get }
    func setVolume(_ value: Float)
}

extension MusicNPVolumeSliderSource {
    var volumeAudioCategory: String? { nil }

    var volumeValue: Float { volume }

    func setVolume(_ volume: Float, withNotificationDelay delay: Float) {
        setVolume(volume)
    }

    func setVolumeValue(_ volume: Float) {
        setVolume(volume)
    }
}

@MainActor
protocol MusicNPVolumeSliderDisplayingDelegate: AnyObject {
    var isVolumeSliderObscured: Bool { get } // guess
}

extension MusicNPVolumeSliderDisplayingDelegate {
    var isVolumeSliderObscured: Bool { false } // guess
}

@MainActor
protocol MusicNPVolumeControllerDelegate: AnyObject {
    func volumeController(_ volumeController: MusicNPVolumeController, volumeControlAvailableDidChange available: Bool)
    func volumeController(_ volumeController: MusicNPVolumeController, volumeValueDidChange volume: Float)
}

@MainActor
final class MusicNPVolumeControllerSystemDataSource {
    var volumeAudioCategory: String? { "Audio/Video" }
}

@MainActor
final class MusicNPVolumeController: MusicNPVolumeSliderSource {
    let dataSource: MusicNPVolumeControllerSystemDataSource
    weak var delegate: (any MusicNPVolumeControllerDelegate)?
    var volumeChanged: ((Float) -> Void)?
    private var volumeObservation: AnyCancellable?
    private var systemVolumeObservation: NSKeyValueObservation?

    init(dataSource: MusicNPVolumeControllerSystemDataSource) {
        self.dataSource = dataSource
        volumeObservation = MusicNPSession.shared.player?.$volume
            .dropFirst()
            .removeDuplicates()
            .sink { [weak self] _ in
                MainActor.assumeIsolated { self?.updateVolumeValue() }
            }
        systemVolumeObservation = AVAudioSession.sharedInstance().observe(\.outputVolume) { [weak self] _, _ in // guess
            Task { @MainActor in self?.updateVolumeValue() }
        }
    }

    var isVolumeControlAvailable: Bool { true }

    var volume: Float {
        if SystemVolume.current != nil {
            return AVAudioSession.sharedInstance().outputVolume // guess
        }
        return MusicNPSession.shared.player?.volume ?? 1.0
    }

    var volumeAudioCategory: String? { dataSource.volumeAudioCategory }

    func setVolume(_ value: Float) {
        MusicNPSession.shared.player?.setVolume(value)
        volumeChanged?(SystemVolume.playerVolume(for: value))
    }

    func updateVolumeValue() {
        delegate?.volumeController(self, volumeValueDidChange: volume)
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

extension UIColor {
    enum MusicNPMusicTint {
        // 0x100cfd6a4
        static let normal = UIColor { traitCollection in
            let style = traitCollection.userInterfaceStyle
            let contrast = traitCollection.accessibilityContrast
            if style == .dark {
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

@_silgen_name("_os_feature_enabled_impl")
private func musicNPVolume_os_feature_enabled_impl(_ domain: UnsafePointer<UInt8>, _ feature: UnsafePointer<UInt8>) -> Bool

@MainActor
final class MusicNPVolumeSlider: UIView, MusicNPVolumeControllerDelegate {
    var volumeController: any MusicNPVolumeSliderSource
    var isTracking: Bool
    var ignoreAnimationForVolumeEvents: Bool
    var elapsedTrackColor: UIColor { didSet { updateTrackColors() } } // guess
    var remainingTrackColor: UIColor { didSet { updateTrackColors() } } // guess
    var trackingColor: UIColor { didSet { updateTrackColors() } } // guess
    var slider: MusicNPSlider
    let trackLayoutGuide: UILayoutGuide
    // 0x1008e45b8
    var route: NSObject? {
        didSet {
            guard oldValue != route else { return }
            let dataSource = MusicNPVolumeControllerSystemDataSource() // guess
            ignoreAnimationForVolumeEvents = true
            let controller = MusicNPVolumeController(dataSource: dataSource)
            volumeController = controller
            controller.delegate = self
            controller.updateVolumeValue()
            updateVolume(animated: false)
        }
    }
    var volumeChangeHandler: (() -> Void)?
    weak var volumeDisplayingDelegate: (any MusicNPVolumeSliderDisplayingDelegate)?

    // 0x100dccb4c
    static let expandedBarHeight: CGFloat = 16.0
    // 0x100dcccec
    static let stretchLimit: CGFloat = 12.0

    private static let objcConformances: Void = {
        for name in ["_UISliderFluidInteractionDelegate", "MPVolumeDisplaying"] {
            if let proto = objc_getProtocol(name) {
                class_addProtocol(MusicNPVolumeSlider.self, proto)
            }
        }
    }()

    // 0x1008e46f8
    override init(frame: CGRect) {
        volumeController = MusicNPVolumeController(dataSource: MusicNPVolumeControllerSystemDataSource())
        isTracking = false
        ignoreAnimationForVolumeEvents = false
        elapsedTrackColor = UIColor.white
        remainingTrackColor = UIColor.systemFill
        trackingColor = UIColor.MusicNPMusicTint.normal
        let slider = MusicNPSlider()
        slider.translatesAutoresizingMaskIntoConstraints = false
        self.slider = slider
        trackLayoutGuide = UILayoutGuide()
        route = nil
        volumeChangeHandler = nil
        volumeDisplayingDelegate = nil
        _ = Self.objcConformances
        super.init(frame: frame)
        (volumeController as? MusicNPVolumeController)?.delegate = self
        updateVolume(animated: false)
        if let configuration = (NSClassFromString("_UISliderFluidConfiguration") as? NSObject.Type)?.init() {
            _ = configuration.perform(NSSelectorFromString("setDelegate:"), with: self)
            Self.musicNP_setCGFloat(Self.expandedBarHeight / MusicNPSliderView.Specs.barHeight, selector: "setExpansionFactor:", on: configuration)
            Self.musicNP_setCGFloat(Self.stretchLimit, selector: "setStretchLimit:", on: configuration)
            if slider.responds(to: NSSelectorFromString("_setSliderConfiguration:")) {
                _ = slider.perform(NSSelectorFromString("_setSliderConfiguration:"), with: configuration)
            }
        }
        slider.minimumValue = 0.0
        slider.maximumValue = 1.0
        let newVolumeControls = musicNPVolume_os_feature_enabled_impl(
            StaticString("MediaControls").utf8Start, StaticString("newVolumeControls").utf8Start)
        Self.musicNP_setInt(newVolumeControls ? 111 : 110, selector: "_setSliderStyle:", on: slider)
        slider.minimumValueImage = UIImage(systemName: "speaker.fill", withConfiguration: UIImage.SymbolConfiguration(pointSize: 14.0))
        slider.maximumValueImage = UIImage(systemName: "speaker.3.fill", withConfiguration: UIImage.SymbolConfiguration(pointSize: 14.0))
        slider.addTarget(self, action: #selector(sliderDidChangeValue(_:)), for: .valueChanged)
        addSubview(slider)
        addLayoutGuide(trackLayoutGuide)
        NSLayoutConstraint.activate([
            slider.leadingAnchor.constraint(equalTo: leadingAnchor),
            slider.trailingAnchor.constraint(equalTo: trailingAnchor),
            slider.topAnchor.constraint(equalTo: topAnchor),
            slider.bottomAnchor.constraint(equalTo: bottomAnchor),
            trackLayoutGuide.leadingAnchor.constraint(equalTo: leadingAnchor),
            trackLayoutGuide.trailingAnchor.constraint(equalTo: trailingAnchor),
            trackLayoutGuide.centerYAnchor.constraint(equalTo: centerYAnchor),
            trackLayoutGuide.heightAnchor.constraint(equalToConstant: MusicNPSliderView.Specs.barHeight),
        ])
    }

    // 0x1008e5b94
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // 0x1008e4e3c
    override func didMoveToWindow() {
        super.didMoveToWindow()
        guard let hud = Self.musicNP_volumeHUDController() else { return }
        if window == nil {
            _ = hud.perform(NSSelectorFromString("removeVolumeDisplay:"), with: self)
        } else {
            _ = hud.perform(NSSelectorFromString("addVolumeDisplay:"), with: self)
        }
    }

    // 0x1008e4f28
    func updateVolume(animated: Bool) {
        var animated = animated
        let available = volumeController.isVolumeControlAvailable
        let volume = volumeController.volumeValue
        let difference = abs(slider.value - volume)
        if ignoreAnimationForVolumeEvents {
            if difference > Float.ulpOfOne {
                animated = false
                ignoreAnimationForVolumeEvents = false
                slider.setValue(volume, animated: animated)
            }
        } else if difference > Float.ulpOfOne {
            slider.setValue(volume, animated: animated)
        }
        slider.isEnabled = available
        Self.musicNP_setMinimumTrackVisible(available, withDuration: 0.0, on: slider)
    }

    // 0x1008e4ff8
    @objc func sliderDidChangeValue(_ sender: UISlider) {
        volumeController.setVolume(sender.value, withNotificationDelay: 1.0)
        volumeChangeHandler?()
    }

    // 0x1008e5108
    func updateTrackColors() {
        slider.minimumTrackTintColor = isTracking ? trackingColor : elapsedTrackColor
        slider.maximumTrackTintColor = remainingTrackColor
    }

    // 0x1008e52a0
    func volumeController(_ volumeController: MusicNPVolumeController, volumeControlAvailableDidChange available: Bool) {
        updateVolume(animated: true)
    }

    // 0x1008e5d34
    func volumeController(_ volumeController: MusicNPVolumeController, volumeValueDidChange volume: Float) {
        guard !slider.isTracking else { return }
        updateVolume(animated: true)
        volumeChangeHandler?()
    }

    // 0x1008e5368
    @objc var windowSceneForVolumeDisplay: UIWindowScene? {
        window?.windowScene
    }

    // 0x1008e53d0
    @objc var volumeAudioCategory: String {
        volumeController.volumeAudioCategory ?? ""
    }

    // 0x1008e54a0
    @objc var isOnScreenForVolumeDisplay: Bool {
        if isHidden || alpha <= 0.0 { return false }
        guard let delegate = volumeDisplayingDelegate else { return true }
        return !delegate.isVolumeSliderObscured
    }

    // 0x1008e5db4
    @objc(_sliderFluidInteractionWillBegin:withLocation:)
    func _sliderFluidInteractionWillBegin(_ interaction: AnyObject, withLocation location: CGPoint) {
        isTracking = true
        var mass = 1.0
        var stiffness = 288.0
        var damping = 26.5
        if let volumeChangeHandler {
            volumeChangeHandler()
            if !isTracking {
                mass = 2.0
                stiffness = 500.0
                damping = 40.0
            }
        }
        Self.musicNP_animateUsingSpring(mass: mass, stiffness: stiffness, damping: damping) { [self] in
            // 0x1008e5518
            transform = MusicNPSliderView.Specs.expandedTransform
            slider.tintColor = UIColor.label
            updateTrackColors()
        }
    }

    // 0x1008e5618
    @objc(_sliderFluidInteractionWillContinue:withLocation:)
    func _sliderFluidInteractionWillContinue(_ interaction: AnyObject, withLocation location: CGPoint) {
        volumeChangeHandler?()
    }

    // 0x1008e56bc
    @objc(_sliderFluidInteractionWillExtend:insets:)
    func _sliderFluidInteractionWillExtend(_ interaction: AnyObject, insets: UIEdgeInsets) {
        volumeChangeHandler?()
    }

    // 0x1008e5760
    @objc(_sliderFluidInteractionWillEnd:)
    func _sliderFluidInteractionWillEnd(_ interaction: AnyObject) {
        isTracking = false
        volumeController.setVolume(slider.value, withNotificationDelay: 1.0)
        volumeChangeHandler?()
        let tracking = isTracking
        Self.musicNP_animateUsingSpring(
            mass: tracking ? 1.0 : 2.0,
            stiffness: tracking ? 288.0 : 500.0,
            damping: tracking ? 26.5 : 40.0
        ) { [self] in
            // 0x1008e5938
            transform = .identity
            slider.tintColor = nil
            updateTrackColors()
        }
    }

    // 0x1008e59f8
    @objc var accessibilityCurrentValue: Float {
        slider.value
    }

    // 0x1008e5a08
    @objc func accessibilityUpdateWithVolume(_ volume: Float) {
        volumeController.setVolumeValue(volume)
    }

    private static func musicNP_volumeHUDController() -> NSObject? {
        guard let hudClass = NSClassFromString("MPVolumeHUDController") as? NSObject.Type else { return nil }
        let selector = NSSelectorFromString("sharedInstance")
        guard hudClass.responds(to: selector) else { return nil }
        return hudClass.perform(selector)?.takeUnretainedValue() as? NSObject
    }

    private static func musicNP_setCGFloat(_ value: CGFloat, selector name: String, on object: NSObject) {
        let selector = NSSelectorFromString(name)
        guard object.responds(to: selector) else { return }
        typealias Setter = @convention(c) (AnyObject, Selector, CGFloat) -> Void
        unsafeBitCast(object.method(for: selector), to: Setter.self)(object, selector, value)
    }

    private static func musicNP_setInt(_ value: Int, selector name: String, on object: NSObject) {
        let selector = NSSelectorFromString(name)
        guard object.responds(to: selector) else { return }
        typealias Setter = @convention(c) (AnyObject, Selector, Int) -> Void
        unsafeBitCast(object.method(for: selector), to: Setter.self)(object, selector, value)
    }

    private static func musicNP_setMinimumTrackVisible(_ visible: Bool, withDuration duration: Double, on slider: UISlider) {
        let selector = NSSelectorFromString("_setMinimumTrackVisible:withDuration:")
        guard slider.responds(to: selector) else { return }
        typealias Setter = @convention(c) (AnyObject, Selector, Bool, Double) -> Void
        unsafeBitCast(slider.method(for: selector), to: Setter.self)(slider, selector, visible, duration)
    }

    private static func musicNP_animateUsingSpring(mass: Double, stiffness: Double, damping: Double, animations: @escaping @MainActor () -> Void) {
        let selector = NSSelectorFromString("_animateUsingSpringWithDuration:delay:options:mass:stiffness:damping:initialVelocity:animations:completion:")
        let block: @convention(block) () -> Void = { MainActor.assumeIsolated { animations() } }
        guard let metaclass = object_getClass(UIView.self), class_respondsToSelector(metaclass, selector),
              let implementation = class_getMethodImplementation(metaclass, selector) else {
            UIView.animate(withDuration: 1.0, delay: 0.0, options: [.allowUserInteraction], animations: block) // guess
            return
        }
        typealias Animate = @convention(c) (AnyObject, Selector, Double, Double, UInt, Double, Double, Double, Double, @convention(block) () -> Void, (@convention(block) (Bool) -> Void)?) -> Void
        unsafeBitCast(implementation, to: Animate.self)(UIView.self, selector, 1.0, 0.0, UIView.AnimationOptions.allowUserInteraction.rawValue, mass, stiffness, damping, 0.0, block, nil)
    }
}
