import AVFoundation
import Combine
import MetalKit
import UIKit

@MainActor
@MainActor
protocol MusicNPBackdropRenderer: AnyObject, MTKViewDelegate { // guess
    var device: any MTLDevice { get }
    var isBehindLyrics: Bool { get }
    var crossfadeDuration: Float { get set }
    var spectrumDelayCount: Int { get set }
    func preferredFramesPerSecond(for device: any MTLDevice) -> Int
    func setImage(_ image: UIImage?, animated: Bool)
}

@MainActor
final class MusicNPLyricsBackgroundView: UIView {
    var metalView: MTKView?

    // 0x10043e298
    lazy var gradientView: MusicNPGradientView? = {
        MusicNPGradientView(
            configuration: MusicNPGradient(
                kind: .axial,
                colors: [UIColor(white: 0, alpha: 0), UIColor(white: 0, alpha: 1)],
                locations: nil,
                interpolations: nil,
                startPoint: CGPoint(x: 0.5, y: 0.5),
                endPoint: CGPoint(x: 0.5, y: 1)))
    }()

    var renderer: (any MusicNPBackdropRenderer)?

    var playerPathSubscription: AnyCancellable?

    var isPaused: Bool = true {
        didSet {
            metalView?.isPaused = isPaused
            metalView?.enableSetNeedsDisplay = isPaused
        }
    }

    var resetDurationTask: Task<Void, Never>?

    var crossfadeDuration: Float? {
        didSet {
            guard let renderer, let crossfadeDuration, crossfadeDuration != oldValue else { return }
            renderer.crossfadeDuration = crossfadeDuration
        }
    }

    var defaultDuration: Float?

    // 0x10043e3b0
    override init(frame: CGRect) {
        metalView = nil
        renderer = nil
        playerPathSubscription = nil
        isPaused = true
        resetDurationTask = nil
        crossfadeDuration = nil
        defaultDuration = nil
        super.init(frame: frame)
        setupMetal()
        playerPathSubscription = NotificationCenter.default // guess
            .publisher(for: AVAudioSession.routeChangeNotification) // guess
            .map { _ in () } // guess
            .prepend(()) // guess
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                // 0x10043e8b0
                MainActor.assumeIsolated {
                    self?.updateDelay(isLowLatencyRoute: Self.currentRouteIsLowLatency) // guess
                }
            }
        guard let gradientView else { return }
        gradientView.frame = bounds
        gradientView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        gradientView.alpha = 0.4
        addSubview(gradientView)
    }

    convenience init() {
        self.init(frame: .zero)
    }

    // 0x10043e944
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    static var currentRouteIsLowLatency: Bool? { // guess
        let outputs = AVAudioSession.sharedInstance().currentRoute.outputs // guess
        if outputs.isEmpty { return nil } // guess
        return !outputs.contains { $0.portType == .airPlay } // guess
    }

    // 0x100ccfa48
    static let hasExtendedColorDisplay: Bool = {
        typealias CurrentDevice = @convention(c) () -> Unmanaged<AnyObject>?
        typealias HasExtendedColorDisplay = @convention(c) (AnyObject) -> Bool
        guard let currentDevice = PrivateSymbol.mobileGestaltCurrentDevice.resolved({ unsafeBitCast($0, to: CurrentDevice.self) }, absent: nil),
              let hasExtendedColorDisplay = PrivateSymbol.mobileGestaltHasExtendedColorDisplay.resolved({ unsafeBitCast($0, to: HasExtendedColorDisplay.self) }, absent: nil),
              let device = currentDevice()?.takeUnretainedValue() else { return false }
        return hasExtendedColorDisplay(device)
    }()

    // 0x10043e978
    func setImage(_ image: UIImage?, animated: Bool, duration: Double, skipsDuration: Bool) {
        if !skipsDuration {
            crossfadeDuration = Float(duration * 2)
            let task = Task { @MainActor [weak self] in
                // 0x10043ecf8
                try? await Task.sleep(nanoseconds: UInt64(max(duration, 0) * 1_000_000_000))
                guard !Task.isCancelled, let self else { return }
                self.crossfadeDuration = self.defaultDuration
            }
            resetDurationTask?.cancel()
            resetDurationTask = task
        }
        renderer?.setImage(image, animated: animated)
        if isPaused {
            metalView?.setNeedsDisplay()
        }
    }

    // 0x10043f054
    override func didMoveToWindow() {
        super.didMoveToWindow()
        guard let metalView else { return }
        var framesPerSecond: Int
        if MusicNPNowPlayingViewController.source?.supportsHighFrameRateLyricsBackground ?? false {
            framesPerSecond = window?.screen.maximumFramesPerSecond ?? 60
            if renderer?.isBehindLyrics == true {
                framesPerSecond = min(framesPerSecond, 120)
            } else {
                framesPerSecond = min(framesPerSecond, 60)
            }
        } else {
            framesPerSecond = 60 // guess
        }
        metalView.preferredFramesPerSecond = framesPerSecond
    }

    // 0x10043f1b0
    func setupMetal() {
        guard metalView == nil else { return }
        guard let renderer = Self.makeRenderer() else { return } // guess
        let metalView = MTKView(frame: bounds, device: renderer.device)
        metalView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        if metalView.layer.responds(to: NSSelectorFromString("setAllowsDisplayCompositing:")) {
            metalView.layer.setValue(false, forKey: "allowsDisplayCompositing")
        }
        metalView.enableSetNeedsDisplay = isPaused
        if Self.hasExtendedColorDisplay {
            metalView.colorPixelFormat = .bgra10_xr
        }
        metalView.delegate = renderer
        defaultDuration = renderer.crossfadeDuration
        self.metalView = metalView
        self.renderer = renderer
        addSubview(metalView)
    }

    static func makeRenderer() -> (any MusicNPBackdropRenderer)? { // guess
        nil // guess
    }

    // 0x10043f5f0
    func updateDelay(isLowLatencyRoute: Bool?) {
        let delayCount = isLowLatencyRoute == true ? 7 : 10
        renderer?.spectrumDelayCount = delayCount
    }

    // 0x10043f690
    func didChangeState(renderer: any MusicNPBackdropRenderer) {
        guard let metalView else { return }
        var framesPerSecond = renderer.preferredFramesPerSecond(for: renderer.device)
        if self.renderer?.isBehindLyrics == true {
            framesPerSecond = min(framesPerSecond, 120)
        } else {
            framesPerSecond = min(framesPerSecond, 60)
        }
        metalView.preferredFramesPerSecond = framesPerSecond
    }
}
