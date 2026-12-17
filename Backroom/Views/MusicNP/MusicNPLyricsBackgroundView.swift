import AVFoundation
import Combine
import MetalKit
import UIKit

final class MusicNPMetalContext {
    let type: UnsafeRawPointer
    let value: UnsafeMutableRawPointer

    private init(type: UnsafeRawPointer) {
        self.type = type
        value = .allocate(byteCount: max(MusicNPValueSize(type), 1), alignment: 16)
    }

    deinit {
        MusicNPValueDestroy(value, type)
        value.deallocate()
    }

    static func type() -> UnsafeRawPointer? {
        PrivateSymbol.metalContextMetadata.resolved({ MusicNPTypeMetadata($0) }, absent: nil)
    }

    static var shared: MusicNPMetalContext? {
        guard MusicNPBackdrop.isPresent, let type = type(),
              let shared = PrivateSymbol.metalContextShared.resolved({ UnsafeRawPointer($0) }, absent: nil) else { return nil }
        let optional = UnsafeMutableRawPointer.allocate(byteCount: MusicNPValueSize(type) + 16, alignment: 16)
        defer { optional.deallocate() }
        MusicNPCallStaticIndirect(shared, optional)
        guard MusicNPValueEnumTagSinglePayload(optional, 1, type) != 1 else { return nil }
        let context = MusicNPMetalContext(type: type)
        MusicNPValueInitializeWithTake(context.value, optional, type)
        return context
    }

    static func taking(_ fill: (UnsafeMutableRawPointer) -> Void) -> MusicNPMetalContext? {
        guard let type = type() else { return nil }
        let context = MusicNPMetalContext(type: type)
        fill(context.value)
        return context
    }

    func copiedValue() -> UnsafeMutableRawPointer {
        let copy = UnsafeMutableRawPointer.allocate(byteCount: max(MusicNPValueSize(type), 1), alignment: 16)
        MusicNPValueInitializeWithCopy(copy, value, type)
        return copy
    }

    var device: (any MTLDevice)? {
        PrivateSymbol.metalContextDevice.resolved({ getter in
            MusicNPCallObjectGetter(getter, value).map { Unmanaged<AnyObject>.fromOpaque($0).takeRetainedValue() as? any MTLDevice } ?? nil
        }, absent: nil)
    }

    var supportsBGRA10: Bool {
        PrivateSymbol.metalContextSupportsBGRA10.resolved({ MusicNPCallBoolGetter($0, value) }, absent: false)
    }
}

enum MusicNPBackdrop {
    static let symbols: [PrivateSymbol] = [
        .metalContextMetadata, .metalContextShared, .metalContextDevice, .metalContextSupportsBGRA10,
        .backdropViewConfigurationMetadata, .backdropPerformanceConcessions, .compositeRendererMetadata,
        .compositeRendererInit, .compositeRendererSetObserver, .compositeRendererSetPlaceholderColor,
        .compositeRendererSetFramebufferPixelFormat, .compositeRendererCrossfadeDuration,
        .compositeRendererSetCrossfadeDuration, .compositeRendererIsBehindLyrics, .compositeRendererSetIsBehindLyrics,
        .compositeRendererSpectrumAnalysis, .compositeRendererPreferredFramesPerSecond,
        .compositeRendererContext, .compositeRendererSetImage, .spectrumAnalysisSetDelayCount,
    ]

    static var isPresent: Bool { symbols.allSatisfy(\.isPresent) }

    static var performanceConcessions: (preferredFramesPerSecond: Int, transitionPreferredFramesPerSecond: Int, blurDownsample: Int) {
        let concessions = PrivateSymbol.backdropPerformanceConcessions.resolved({ MusicNPCallStaticTriple($0) },
                                                                               absent: MusicNPPerformanceConcessions(preferredFramesPerSecond: 60, transitionPreferredFramesPerSecond: 60, blurDownsample: 1))
        return (concessions.preferredFramesPerSecond, concessions.transitionPreferredFramesPerSecond, concessions.blurDownsample)
    }
}

@MainActor
struct MusicNPCompositeRenderer {
    let object: NSObject

    init(object: NSObject) {
        self.object = object
    }

    init?(context: MusicNPMetalContext, configuration: Void?) {
        guard let configurationType = PrivateSymbol.backdropViewConfigurationMetadata.resolved({ MusicNPTypeMetadata($0) }, absent: nil),
              let rendererClass = PrivateSymbol.compositeRendererMetadata.resolved({ MusicNPTypeMetadata($0) }, absent: nil),
              let initializer = PrivateSymbol.compositeRendererInit.resolved({ UnsafeRawPointer($0) }, absent: nil) else { return nil }
        let contextValue = context.copiedValue()
        defer { contextValue.deallocate() }
        let configurationValue = UnsafeMutableRawPointer.allocate(byteCount: MusicNPValueSize(configurationType) + 16, alignment: 16)
        defer { configurationValue.deallocate() }
        MusicNPValueStoreEnumTagSinglePayload(configurationValue, 1, 1, configurationType)
        guard let allocated = MusicNPAllocWithZone(rendererClass),
              let created = MusicNPCallInitializer(initializer, contextValue, configurationValue, allocated) else { return nil }
        object = Unmanaged<NSObject>.fromOpaque(created).takeRetainedValue()
    }

    private func call<Result>(_ symbol: PrivateSymbol, absent: Result, _ body: (UnsafeRawPointer, UnsafeMutableRawPointer) -> Result) -> Result {
        withExtendedLifetime(object) {
            symbol.resolved({ body(UnsafeRawPointer($0), Unmanaged.passUnretained(object).toOpaque()) }, absent: absent)
        }
    }

    var delegate: (any MTKViewDelegate)? { object as? any MTKViewDelegate }

    func setObserver(_ observer: MusicNPLyricsBackgroundView) {
        call(.compositeRendererSetObserver, absent: ()) {
            MusicNPCallExistentialSetter($0, Unmanaged.passRetained(observer).toOpaque(), MusicNPBackdropObserverWitnessTable(), $1)
        }
    }

    func setPlaceholderColor(_ color: UIColor, animated: Bool) {
        withExtendedLifetime(color) {
            call(.compositeRendererSetPlaceholderColor, absent: ()) {
                MusicNPCallObjectBool($0, Unmanaged.passUnretained(color).toOpaque(), animated, $1)
            }
        }
    }

    func setImage(_ image: UIImage?, animated: Bool) {
        withExtendedLifetime(image) {
            call(.compositeRendererSetImage, absent: ()) {
                MusicNPCallObjectBool($0, image.map { Unmanaged.passUnretained($0).toOpaque() }, animated, $1)
            }
        }
    }

    func setFramebufferPixelFormat(_ format: MTLPixelFormat) {
        call(.compositeRendererSetFramebufferPixelFormat, absent: ()) { MusicNPCallIntSetter($0, Int(bitPattern: format.rawValue), $1) }
    }

    var crossfadeDuration: Float {
        get { call(.compositeRendererCrossfadeDuration, absent: 0) { MusicNPCallFloatGetter($0, $1) } }
        nonmutating set { call(.compositeRendererSetCrossfadeDuration, absent: ()) { MusicNPCallFloatSetter($0, newValue, $1) } }
    }

    var isBehindLyrics: Bool {
        get { call(.compositeRendererIsBehindLyrics, absent: false) { MusicNPCallBoolGetter($0, $1) } }
        nonmutating set { call(.compositeRendererSetIsBehindLyrics, absent: ()) { MusicNPCallBoolSetter($0, newValue, $1) } }
    }

    var context: MusicNPMetalContext? {
        call(.compositeRendererContext, absent: nil) { getter, receiver in
            MusicNPMetalContext.taking { MusicNPCallIndirectGetter(getter, $0, receiver) }
        }
    }

    func preferredFramesPerSecond(for device: any MTLDevice) -> Int {
        withExtendedLifetime(device) {
            call(.compositeRendererPreferredFramesPerSecond, absent: 60) {
                MusicNPCallObjectToInt($0, Unmanaged.passUnretained(device as AnyObject).toOpaque(), $1)
            }
        }
    }

    func setSpectrumDelayCount(_ delayCount: Int) {
        guard let analysis = call(.compositeRendererSpectrumAnalysis, absent: nil, { MusicNPCallObjectGetter($0, $1) }) else { return }
        PrivateSymbol.spectrumAnalysisSetDelayCount.resolved({ MusicNPCallIntSetter($0, delayCount, analysis) }, absent: ())
        Unmanaged<AnyObject>.fromOpaque(analysis).release()
    }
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

    var renderer: MusicNPCompositeRenderer?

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
        playerPathSubscription = Self.routePublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] route in
                // 0x10043e8b0
                MainActor.assumeIsolated {
                    self?.updateDelay(isLowLatencyRoute: route)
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

    // 0x100ccf824
    static let supportsHighFrameRateLyricsBackground: Bool = {
        typealias ProductType = @convention(c) () -> UInt32
        guard let productType = PrivateSymbol.mobileGestaltProductType.resolved({ unsafeBitCast($0, to: ProductType.self) }, absent: nil) else { return false }
        return ![0x30eb0f9f, 0x553ac326, 0x669eebc5, 0x89cccc92, 0xd9472b31, 0xc1468187, 0x0d9dc786, 0x1df0f251, 0x80ac7ae0, 0x875c4129].contains(productType())
    }()

    // Backroom glue: Apple's publisher is Player.$path mapped to MPCPlayerPath.route.isLowLatencyRoute; Backroom has no MPCPlayerPath, so the audio session's real route stands in (AirPlay is the only route that is not low latency)
    static var routePublisher: AnyPublisher<Bool?, Never> {
        NotificationCenter.default
            .publisher(for: AVAudioSession.routeChangeNotification)
            .map { _ in () }
            .prepend(())
            .map { _ -> Bool? in
                let outputs = AVAudioSession.sharedInstance().currentRoute.outputs
                if outputs.isEmpty { return nil }
                return !outputs.contains { $0.portType == .airPlay }
            }
            .eraseToAnyPublisher()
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
        if Self.supportsHighFrameRateLyricsBackground {
            framesPerSecond = window?.screen.maximumFramesPerSecond ?? 60
            if renderer?.isBehindLyrics == true {
                framesPerSecond = min(framesPerSecond, 120)
            } else {
                framesPerSecond = min(framesPerSecond, 60)
            }
        } else {
            framesPerSecond = MusicNPBackdrop.performanceConcessions.preferredFramesPerSecond
        }
        metalView.preferredFramesPerSecond = framesPerSecond
    }

    // 0x10043f1b0
    func setupMetal() {
        guard metalView == nil else { return }
        guard let context = MusicNPMetalContext.shared else { return }
        let metalView = MTKView(frame: bounds, device: context.device)
        metalView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        if metalView.layer.responds(to: NSSelectorFromString("setAllowsDisplayCompositing:")) {
            metalView.layer.setValue(false, forKey: "allowsDisplayCompositing")
        }
        metalView.enableSetNeedsDisplay = isPaused
        if context.supportsBGRA10 && Self.hasExtendedColorDisplay {
            metalView.colorPixelFormat = .bgra10_xr
        }
        guard let renderer = MusicNPCompositeRenderer(context: context, configuration: nil) else { return }
        renderer.setObserver(self)
        renderer.setPlaceholderColor(.systemGray, animated: false)
        renderer.setFramebufferPixelFormat(metalView.colorPixelFormat)
        metalView.delegate = renderer.delegate
        defaultDuration = renderer.crossfadeDuration
        self.metalView = metalView
        self.renderer = renderer
        addSubview(metalView)
    }

    // 0x10043f5f0
    func updateDelay(isLowLatencyRoute: Bool?) {
        let delayCount = isLowLatencyRoute == true ? 7 : 10
        renderer?.setSpectrumDelayCount(delayCount)
    }

    // 0x10043f690
    @objc(didChangeStateWithRenderer:)
    func didChangeState(renderer: NSObject) {
        guard let metalView else { return }
        let renderer = MusicNPCompositeRenderer(object: renderer)
        guard let device = renderer.context?.device else { return }
        var framesPerSecond = renderer.preferredFramesPerSecond(for: device)
        if self.renderer?.isBehindLyrics == true {
            framesPerSecond = min(framesPerSecond, 120)
        } else {
            framesPerSecond = min(framesPerSecond, 60)
        }
        metalView.preferredFramesPerSecond = framesPerSecond
    }
}
