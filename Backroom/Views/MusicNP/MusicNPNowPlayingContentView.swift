import UIKit
import AVFoundation
import MediaPlayer
import ObjectiveC
import os

struct MusicNPNowPlayingContentViewMode: Equatable, Sendable {
    var rawValue: UInt16

    var kind: UInt16 { rawValue >> 14 }
    var flag0: Bool { rawValue & 1 != 0 }
    var flag8: Bool { rawValue & 0x100 != 0 }

    static let initial = MusicNPNowPlayingContentViewMode(rawValue: 1)
}

enum MusicNPSquareMotionPresence: Sendable {
    case none
    case absent
    case present
}

@MainActor
protocol MusicNPNowPlayingContentVideoContext: AnyObject {
    var isReadyForDisplay: Bool { get }
    var videoBounds: CGRect { get }
    var videoGravity: AVLayerVideoGravity { get }
    var playerView: UIView? { get }
    var playerLayer: AVPlayerLayer? { get }
}

@MainActor
protocol MusicNPNowPlayingContentMotionData: AnyObject {
    var squareMotionPresence: MusicNPSquareMotionPresence { get }
    var keyframeData: MusicNPMotionKeyframeData? { get }
}

@MainActor
protocol MusicNPNowPlayingContentSource: AnyObject {
    func isFeatureEnabled(_ key: Int) -> Bool
    func boolTrait(_ traitCollection: UITraitCollection) -> UInt8
}

@MainActor
final class MusicNPNowPlayingContentDefaultSource: MusicNPNowPlayingContentSource {
    static let shared = MusicNPNowPlayingContentDefaultSource()
    func isFeatureEnabled(_ key: Int) -> Bool { false }
    func boolTrait(_ traitCollection: UITraitCollection) -> UInt8 { 0 }
}

@MainActor
final class MusicNPSquareMotionState {
    var traitValue: UInt8 = 0
    var isExpanded: Bool = false
    var isPlaying: Bool = false
}

struct MusicNPShadow {
    var color: UIColor
    var opacity: CGFloat
    var radius: CGFloat
    var offset: CGPoint
    var spread: CGFloat

    static let none = MusicNPShadow(color: .clear, opacity: 0, radius: 0, offset: .zero, spread: 0)
}

@MainActor
protocol MusicNPNowPlayingContentArtwork: AnyObject {
    var imageDidChangeHandler: (() -> Void)? { get set }
    var cornerRadius: CGFloat { get set }
    func fittingImageSize(_ size: CGSize) -> CGSize
    var shouldDisplayPlaceholder: Bool { get }
}

typealias MusicNPNowPlayingContentArtworkView = MusicNPArtworkView

extension MusicNPArtworkView: MusicNPNowPlayingContentArtwork {
    var cornerRadius: CGFloat {
        get { max(effectiveRadius(corner: .topLeft), imageView.effectiveRadius(corner: .topLeft)) }
        set { typedConfiguration.decoration.cornerConfiguration = .corners(radius: .fixed(Double(newValue))) }
    }
}

@MainActor
class MusicNPNowPlayingContentView: UIView {
    var mode: MusicNPNowPlayingContentViewMode = .initial
    var videoContext: (any MusicNPNowPlayingContentVideoContext)?
    var artworkDidChangeHandler: (() -> Void)?
    var artworkCachingReference: AnyObject?
    var layoutHandler: ((MusicNPNowPlayingContentView) -> Void)?
    var pauseArtworkUpdates: Bool = false
    var updateConfigurationTask: Task<Void, Never>?
    var _internalCatalog: AnyObject?
    let artworkView: MusicNPArtworkView
    let containerView: UIView
    var lastSeenBounds: CGRect = .zero
    var squareMotionSnapshot: UIView? {
        didSet {
            if oldValue != squareMotionSnapshot { oldValue?.removeFromSuperview() } // 0x100773bfc
        }
    }
    var squareMotionKeyframeView: UIView? {
        didSet {
            if oldValue != squareMotionKeyframeView { oldValue?.removeFromSuperview() } // 0x100773bfc
        }
    }
    var motionAnimationDuration: Double = 0.15
    var isBeingDonated: Bool = false
    var windowSize: CGSize?
    var squareMotionContainer: AnyObject?
    var squareMotionContainerView: UIView?
    let squareMotionState: MusicNPSquareMotionState
    var isSquareMotionSizeTransitioning: Bool = false
    var nowPlayingShouldShowMotionBackground: Bool = false
    var motionData: (any MusicNPNowPlayingContentMotionData)?
    var needsSquareMotionUpdate: Bool = false
    var freezeSquareMotion: Bool = false
    var morphingMotionSnapshot: UIView?
    var playerPath: AnyObject?
    var deferArtworkUpdates: Bool = false

    var source: any MusicNPNowPlayingContentSource = MusicNPSources.playerContent

    private static let log = Logger(subsystem: "com.apple.Music", category: "NowPlayingContentView")

    // 0x100060bc4
    override init(frame: CGRect) {
        artworkView = MusicNPArtworkView(configuration: MusicNPArtwork())
        containerView = UIView()
        squareMotionState = MusicNPSquareMotionState()
        super.init(frame: frame)
        isUserInteractionEnabled = false
        accessibilityIdentifier = "NowPlayingContentView.artworkView"
        artworkView.clipsToBounds = true
        artworkView.imageDidChangeHandler = { [weak self] in
            self?.artworkDidChangeHandler?()
        }
        layer.allowsGroupOpacity = false
        layer.allowsGroupBlending = false
        containerView.addSubview(artworkView)
        containerView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(containerView)
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: topAnchor),
            containerView.bottomAnchor.constraint(equalTo: bottomAnchor),
            containerView.leftAnchor.constraint(equalTo: leftAnchor),
            containerView.rightAnchor.constraint(equalTo: rightAnchor)
        ])
        updateCornerConfiguration()
        squareMotionState.traitValue = source.boolTrait(traitCollection)
    }

    // 0x100774d78
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // 0x1000452b0
    override func layoutSubviews() {
        super.layoutSubviews()
        performLayout()
    }

    // 0x10005f84c
    override func didMoveToWindow() {
        super.didMoveToWindow()
        updateWindowSize()
    }

    // 0x100036e48
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        if let previous = previousTraitCollection,
           traitCollection.userInterfaceStyle == previous.userInterfaceStyle,
           source.boolTrait(traitCollection) == source.boolTrait(previous) {
            return
        }
        setNeedsLayout()
        squareMotionState.traitValue = source.boolTrait(traitCollection)
    }

    // 0x100774da0
    @objc(_shouldAnimatePropertyWithKey:)
    func musicNPShouldAnimateProperty(withKey key: String?) -> Bool {
        let selector = NSSelectorFromString("_shouldAnimatePropertyWithKey:")
        var result = false
        if let superclass = class_getSuperclass(MusicNPNowPlayingContentView.self),
           let method = class_getInstanceMethod(superclass, selector) {
            typealias Function = @convention(c) (AnyObject, Selector, NSString?) -> Bool
            let function = unsafeBitCast(method_getImplementation(method), to: Function.self)
            result = function(self, selector, key as NSString?)
        }
        if result { return true }
        return key?.hasPrefix("shadow") ?? false
    }

    var accessibilityPlayerVideoLayer: AVPlayerLayer? {
        videoContext?.playerLayer
    }

    // 0x10005fc9c
    func updateWindowSize() {
        guard let window = window else { return }
        let current = windowSize
        let newSize = window.bounds.size
        if let current = current, current.width == newSize.width, current.height == newSize.height {
            return
        }
        windowSize = window.bounds.size
    }

    // 0x10004716c
    func updateCornerConfiguration() {
        var radius: CGFloat
        switch mode.kind {
        case 0:
            radius = traitCollection.horizontalSizeClass == .regular ? 7.0 : 5.5
        case 1:
            if mode.flag0 && mode.flag8 {
                radius = Self.layoutFlag(source.boolTrait(traitCollection)) ? 10.0 : 0.0
            } else {
                radius = 10.0
            }
        default:
            radius = mode.rawValue == 0x8000 ? 10.0 : 0.0
        }
        let corners = UICornerConfiguration.corners(radius: .fixed(Double(radius)))
        var configuration = artworkView.typedConfiguration
        configuration.decoration.cornerConfiguration = corners
        artworkView.typedConfiguration = configuration
        videoContext?.playerView?.cornerConfiguration = corners
        squareMotionKeyframeView?.cornerConfiguration = corners
        if mode.rawValue & 0xc100 == 0x4100 {
            containerView.clipsToBounds = false
        }
        if !nowPlayingShouldShowMotionBackground, let snapshot = morphingMotionSnapshot, radius > 0 {
            snapshot.layer.cornerRadius = radius
            snapshot.layer.cornerCurve = .continuous
        }
    }

    var shownArtworkURL: URL?

    func setArtwork(_ url: URL?) {
        if shownArtworkURL == url, artworkView.typedConfiguration.content != nil || url == nil { return } // guess
        shownArtworkURL = url
        var configuration = artworkView.typedConfiguration
        configuration.placeholder = Self.artworkPlaceholder(mode: mode, playerPath: playerPath) // 0x1000477b8
        guard let url else {
            configuration.content = nil // 0x100047afc
            artworkView.typedConfiguration = configuration
            return
        }
        artworkView.typedConfiguration = configuration
        Task { @MainActor [weak self] in // guess: Backroom's ArtworkLoader resolves the saved cover path and hands MediaPlayer a static catalog
            let image = await ArtworkLoader.uiImage(from: url)
            guard let self, self.shownArtworkURL == url, let image else { return }
            var configuration = self.artworkView.typedConfiguration
            configuration.content = MusicNPArtwork.Content(image: image, background: nil) // 0x100047afc
            self.artworkView.typedConfiguration = configuration
        }
    }

    // 0x100068ccc
    static let miniPlayerArtworkPlaceholder = MusicNPArtwork.Placeholder(
        background: .secondarySystemFill,
        tint: .secondaryLabel,
        image: systemImage(named: "music"),
        symbolConfiguration: UIImage.SymbolConfiguration(weight: .light),
        imageScaleFactor: 0.46,
        imageAlpha: 1.0
    )

    // 0x100ced0f8
    static let nowPlayingArtworkPlaceholder = MusicNPArtwork.Placeholder(
        background: UIColor.black.withAlphaComponent(0.1),
        tint: UIColor.white.withAlphaComponent(0.12),
        image: systemImage(named: "music"),
        symbolConfiguration: UIImage.SymbolConfiguration(weight: .light),
        imageScaleFactor: 0.46,
        imageAlpha: 1.0
    )

    static func systemImage(named name: String) -> UIImage? {
        let image: AnyObject = UIImage.self
        return image.perform(NSSelectorFromString("_systemImageNamed:"), with: name)?.takeUnretainedValue() as? UIImage
    }

    // 0x100047cc8
    static func artworkPlaceholder(mode: MusicNPNowPlayingContentViewMode, playerPath: AnyObject?) -> MusicNPArtwork.Placeholder {
        var placeholder: MusicNPArtwork.Placeholder
        switch mode.kind {
        case 0:
            placeholder = mode.flag8 ? nowPlayingArtworkPlaceholder : miniPlayerArtworkPlaceholder
        case 1:
            placeholder = nowPlayingArtworkPlaceholder
        default:
            placeholder = nowPlayingArtworkPlaceholder
            if mode.rawValue != 0x8000 {
                placeholder.background = .black
            }
        }
        guard let playerPath = playerPath as? NSObject,
              let route = playerPath.value(forKey: "route") as? NSObject,
              !((route.value(forKey: "isDeviceRoute") as? Bool) ?? false) else {
            return placeholder
        }
        return routeArtworkPlaceholder(route: route, placeholder: placeholder)
    }

    // 0x100ced38c
    static func routeArtworkPlaceholder(route: NSObject, placeholder: MusicNPArtwork.Placeholder) -> MusicNPArtwork.Placeholder {
        let routingController: AnyObject? = NSClassFromString("MPAVRoutingController")
        let image = routingController?.perform(NSSelectorFromString("_symbolImageForRoute:"), with: route)?.takeUnretainedValue() as? UIImage
        let color: UIColor
        if let tint = placeholder.tint {
            if UIColor.secondaryLabel == tint {
                color = .label
            } else if UIColor.tertiaryLabel == tint {
                color = .secondaryLabel
            } else if UIColor.quaternaryLabel == tint {
                color = .tertiaryLabel
            } else {
                color = tint
            }
        } else {
            color = .tertiaryLabel
        }
        let symbolConfiguration = placeholder.symbolConfiguration?.applying(UIImage.SymbolConfiguration(hierarchicalColor: color))
        return MusicNPArtwork.Placeholder(
            background: placeholder.background,
            tint: placeholder.tint,
            image: image,
            symbolConfiguration: symbolConfiguration,
            imageScaleFactor: 0.5,
            imageAlpha: placeholder.imageAlpha
        )
    }

    // 0x10069c590
    static func layoutFlag(_ value: UInt8) -> Bool {
        (value & 0xfe) == 2
    }

    // 0x1000469ac
    static func shadow(mode: MusicNPNowPlayingContentViewMode, traitCollection: UITraitCollection) -> MusicNPShadow {
        switch mode.kind {
        case 0:
            if !mode.flag0 { return .none }
            let opacity: CGFloat = traitCollection.userInterfaceStyle == .dark ? 0.4 : 0.18
            return MusicNPShadow(color: .black, opacity: opacity, radius: 15.0, offset: CGPoint(x: 0, y: 15.0), spread: 0)
        case 1:
            if mode.flag0 {
                return MusicNPShadow(color: .black, opacity: 0.45, radius: 24.0, offset: CGPoint(x: 0, y: 12.0), spread: 0)
            }
            return MusicNPShadow(color: .black, opacity: 0.12, radius: 8.0, offset: CGPoint(x: 0, y: 4.0), spread: 0)
        default:
            if mode.rawValue != 0x8000 { return .none }
            return MusicNPShadow(color: .black, opacity: 0.18, radius: 15.0, offset: CGPoint(x: 0, y: 15.0), spread: 0)
        }
    }

    // 0x100046b80
    static func shadowOffsetSum(_ value: CGFloat, _ extra: CGFloat) -> CGFloat {
        value + extra
    }

    private static func aspectFit(_ size: CGSize, in bounds: CGRect, scale: CGFloat) -> CGRect {
        guard size.width > 0, size.height > 0, bounds.width > 0, bounds.height > 0 else { return .zero }
        let factor = min(bounds.width / size.width, bounds.height / size.height)
        let fitted = CGSize(width: size.width * factor, height: size.height * factor)
        return CGRect(origin: bounds.origin, size: fitted)
    }

    private static func centered(_ rect: CGRect, in bounds: CGRect, scale: CGFloat) -> CGRect {
        var result = rect
        result.origin.x = bounds.minX + (bounds.width - rect.width) / 2
        result.origin.y = bounds.minY + (bounds.height - rect.height) / 2
        return result
    }

    private func applyShadow(_ shadow: MusicNPShadow) {
        layer.shadowColor = shadow.color.cgColor
        layer.shadowOpacity = Float(shadow.opacity)
        layer.shadowRadius = shadow.radius
        layer.shadowOffset = CGSize(width: shadow.offset.x, height: shadow.offset.y)
    }

    // 0x1000452f8
    func performLayout() {
        layoutHandler?(self)

        let window = self.window
        windowSize = window?.bounds.size

        let bounds = self.bounds
        let scale = traitCollection.displayScale
        if !bounds.equalTo(lastSeenBounds), !pauseArtworkUpdates {
            updateCornerConfiguration()
            lastSeenBounds = self.bounds
        }

        let proposed = bounds.size
        var size = artworkView.sizeThatFits(proposed)
        if size.width == 0 && size.height == 0 {
            size = proposed
        }

        var videoReady = false
        var videoRect = CGRect.zero
        if let context = videoContext {
            videoReady = context.isReadyForDisplay
            let videoBounds = context.videoBounds
            if videoBounds.width <= 0 || videoBounds.height <= 0 {
                Self.log.log("NowPlayingContentView video NOT READY (invalid bounds)")
                videoReady = false
            } else {
                let fit = Self.aspectFit(videoBounds.size, in: bounds, scale: scale)
                let ratioWidth = videoBounds.width > 0 ? fit.width / videoBounds.width : 0
                let ratioHeight = videoBounds.height > 0 ? fit.height / videoBounds.height : 0
                videoRect = fit.insetBy(dx: ratioWidth * -10.0, dy: ratioHeight * -10.0)
            }
        }
        _ = videoRect

        var fitted = Self.aspectFit(size, in: bounds, scale: scale)
        var centeredRect = Self.centered(fitted, in: bounds, scale: scale)
        let shadow = Self.shadow(mode: mode, traitCollection: traitCollection)

        var fitSize = fitted.size
        switch mode.kind {
        case 0:
            break
        case 1:
            squareMotionState.isPlaying = mode.flag0
            if !mode.flag0 {
                let factor = squareMotionPausedScale()
                fitSize = CGSize(width: fitSize.width * factor, height: fitSize.height * factor)
                fitted = CGRect(origin: fitted.origin, size: fitSize)
                centeredRect = Self.centered(fitted, in: bounds, scale: scale)
            }
        default:
            if mode.rawValue == 0x8000 {
                break
            }
            if let gravity = videoContext?.videoGravity, gravity == .resize {
                break
            }
            if videoContext?.videoGravity != nil {
                videoReady = true
            }
        }

        let fittingSize = artworkView.fittingImageSize(fitSize)
        var artworkRect = Self.centered(CGRect(origin: .zero, size: fittingSize), in: bounds, scale: scale)
        artworkRect = artworkRect.integral(scale: scale)
        let pathRect = centeredRect.integral(scale: scale)

        Self.log.info("NowPlayingContentView VideoContext=\(String(describing: self.videoContext), privacy: .public), .mode=\(self.mode.rawValue, privacy: .public) => videoReady=\(videoReady, privacy: .public)")

        var artworkFrame = artworkRect
        if nowPlayingShouldShowMotionBackground && mode.rawValue & 0xc100 == 0x4000 {
            let width = artworkView.frame.width
            if pauseArtworkUpdates {
                if artworkView.superview === containerView {
                    artworkView.frame = CGRect(x: 0, y: 0, width: width, height: width)
                }
            } else {
                artworkView.frame = CGRect(x: 0, y: 0, width: width, height: width)
            }
        } else {
            artworkView.frame = artworkFrame
        }
        artworkFrame = artworkView.frame

        var placeholderOrMotion = false
        let isPad = traitCollection.userInterfaceIdiom == .pad
        if !isPad || source.isFeatureEnabled(13) {
            if let motion = motionData {
                switch motion.squareMotionPresence {
                case .present:
                    placeholderOrMotion = true
                case .absent:
                    break
                case .none:
                    if let view = squareMotionContainerView {
                        let scaled = Self.centered(CGRect(origin: .zero, size: artworkFrame.size), in: bounds, scale: scale)
                        view.frame = scaled
                    }
                }
            }
        }
        let showsPlaceholder = artworkView.shouldDisplayPlaceholder

        if let playerView = videoContext?.playerView, playerView.superview === self {
            playerView.frame = artworkRect
            playerView.clipsToBounds = true
            playerView.isHidden = !videoReady
            containerView.isHidden = videoReady
        } else {
            containerView.isHidden = false
        }

        var applied = shadow
        if showsPlaceholder { applied.opacity = 0 }
        applyShadow(applied)
        layer.shadowPath = UIBezierPath(roundedRect: pathRect, cornerRadius: 6.0).cgPath
        _ = placeholderOrMotion
    }
}

private extension CGRect {
    func integral(scale: CGFloat) -> CGRect {
        guard scale > 0 else { return self }
        let minX = (origin.x * scale).rounded(.down) / scale
        let minY = (origin.y * scale).rounded(.down) / scale
        let maxX = ((origin.x + width) * scale).rounded(.up) / scale
        let maxY = ((origin.y + height) * scale).rounded(.up) / scale
        return CGRect(x: minX, y: minY, width: maxX - minX, height: maxY - minY)
    }
}

extension MusicNPNowPlayingContentView {
    // 0x1007714c8
    func squareMotionSizeTransitionWillBegin(mode: UInt8) {
        isSquareMotionSizeTransitioning = true
        squareMotionState.isExpanded = false
        let makesSnapshot: Bool
        switch mode {
        case 1...3:
            updateSquareMotionKeyframeView()
            installSquareMotionKeyframeView()
            makesSnapshot = false
        case 0:
            updateSquareMotionKeyframeView()
            installSquareMotionKeyframeView()
            makesSnapshot = true
        default:
            makesSnapshot = true
        }
        if makesSnapshot, traitCollection.userInterfaceIdiom != .pad || source.isFeatureEnabled(13) {
            updateSquareMotionSnapshot()
            installSquareMotionSnapshot()
        }
        squareMotionContainerView?.alpha = 0
        squareMotionKeyframeView?.alpha = 1
    }

    // 0x100772bd4
    func updateSquareMotionKeyframeView() {
        guard let motionData, let keyframeData = motionData.keyframeData else { return }
        guard case .square(let image) = keyframeData else { return }
        squareMotionKeyframeView = nil
        squareMotionKeyframeView = UIImageView(image: image)
        squareMotionKeyframeView?.clipsToBounds = true
        squareMotionKeyframeView?.frame = artworkView.bounds
    }

    // 0x100772d98
    func installSquareMotionKeyframeView() {
        guard let keyframe = squareMotionKeyframeView else { return }
        keyframe.alpha = 0
        let decoration = artworkView.typedConfiguration.decoration
        keyframe.cornerConfiguration = decoration.cornerConfiguration ?? .musicNP_none
        keyframe.musicNP_setBorder(decoration.border)
        keyframe.translatesAutoresizingMaskIntoConstraints = false
        artworkView.addSubview(keyframe)
        NSLayoutConstraint.activate([
            keyframe.topAnchor.constraint(equalTo: artworkView.topAnchor),
            keyframe.bottomAnchor.constraint(equalTo: artworkView.bottomAnchor),
            keyframe.leftAnchor.constraint(equalTo: artworkView.leftAnchor),
            keyframe.rightAnchor.constraint(equalTo: artworkView.rightAnchor),
        ])
    }

    // 0x100772808
    func updateSquareMotionSnapshot() {
        guard let container = squareMotionContainerView else { return }
        var rect = container.bounds
        if !squareMotionState.isPlaying {
            let scale = squareMotionPausedScale()
            let inset = rect.width * ((1 - scale) * 0.5)
            rect = CGRect(x: inset, y: inset, width: rect.width * scale, height: rect.height * scale)
        }
        squareMotionSnapshot = container.resizableSnapshotView(from: rect, afterScreenUpdates: false, withCapInsets: .zero)
    }

    // 0x100772938
    func installSquareMotionSnapshot() {
        guard let snapshot = squareMotionSnapshot, snapshot.superview == nil else { return }
        snapshot.translatesAutoresizingMaskIntoConstraints = false
        artworkView.addSubview(snapshot)
        NSLayoutConstraint.activate([
            snapshot.topAnchor.constraint(equalTo: artworkView.topAnchor),
            snapshot.bottomAnchor.constraint(equalTo: artworkView.bottomAnchor),
            snapshot.leftAnchor.constraint(equalTo: artworkView.leftAnchor),
            snapshot.rightAnchor.constraint(equalTo: artworkView.rightAnchor),
        ])
    }

    // 0x100771664
    func squareMotionSizeTransitionDidEnd() {
        isSquareMotionSizeTransitioning = false
        squareMotionContainerView?.alpha = 1
        if traitCollection.userInterfaceIdiom == .pad, !source.isFeatureEnabled(0) {
            artworkView.isHidden = false
        }
    }
}

enum MusicNPCubicSpring {
    static func timingParameters(mass: Double, stiffness: Double, damping: Double) -> UITimingCurveProvider? {
        guard let cls: AnyClass = NSClassFromString("MPCubicSpringTimingParameters") else { return nil }
        let initSelector = NSSelectorFromString("initWithMass:stiffness:damping:initialVelocity:")
        guard let object = allocate(cls), let method = class_getInstanceMethod(cls, initSelector) else { return nil }
        let function = unsafeBitCast(method_getImplementation(method), to: (@convention(c) (Unmanaged<AnyObject>, Selector, Double, Double, Double, CGVector) -> Unmanaged<AnyObject>?).self)
        return function(object, initSelector, mass, stiffness, damping, .zero)?.takeRetainedValue() as? UITimingCurveProvider
    }

    static func setSpringCubicTimingParameters(_ cubic: UICubicTimingParameters, on parameters: UITimingCurveProvider) {
        let selector = NSSelectorFromString("setSpringCubicTimingParameters:")
        guard let object = parameters as AnyObject?, object.responds(to: selector) else { return }
        _ = object.perform(selector, with: cubic)
    }

    static func animator(duration: Double, timingParameters: UITimingCurveProvider) -> UIViewPropertyAnimator? {
        guard let cls: AnyClass = NSClassFromString("MPCubicSpringAnimator") else { return nil }
        let initSelector = NSSelectorFromString("initWithDuration:timingParameters:")
        guard let object = allocate(cls), let method = class_getInstanceMethod(cls, initSelector) else { return nil }
        let function = unsafeBitCast(method_getImplementation(method), to: (@convention(c) (Unmanaged<AnyObject>, Selector, Double, AnyObject) -> Unmanaged<AnyObject>?).self)
        return function(object, initSelector, duration, timingParameters as AnyObject)?.takeRetainedValue() as? UIViewPropertyAnimator
    }

    private static func allocate(_ cls: AnyClass) -> Unmanaged<AnyObject>? {
        let selector = NSSelectorFromString("alloc")
        guard let method = class_getClassMethod(cls, selector) else { return nil }
        let function = unsafeBitCast(method_getImplementation(method), to: (@convention(c) (AnyClass, Selector) -> Unmanaged<AnyObject>?).self)
        return function(cls, selector)
    }
}

extension MusicNPNowPlayingContentView {
    // 0x10006c420
    func squareMotionPausedScale() -> CGFloat {
        source.boolTrait(traitCollection) == 1 ? 0.95 : 0.73
    }

    // 0x1001b40ac
    func musicNP_showArtworkIfNeeded() {
        let kind = mode.rawValue >> 14
        guard kind == 0 || (kind == 2 && mode.rawValue == 0x8000) else { return }
        if traitCollection.userInterfaceIdiom == .pad && !source.isFeatureEnabled(0xd) { return }
        squareMotionContainerView?.removeFromSuperview()
        artworkView.isHidden = false
    }

    // 0x1001b40ac
    func musicNP_applyMode(_ newMode: MusicNPNowPlayingContentViewMode) {
        let old = mode.rawValue
        let new = newMode.rawValue
        mode = newMode
        let same: Bool
        switch (new >> 14) & 3 {
        case 0:
            same = old < 0x4000 && (old ^ new) & 0x0101 == 0
        case 1:
            same = old & 0xc000 == 0x4000 && (old ^ new) & 0x0101 == 0
        default:
            same = new == 0x8000 ? old == 0x8000 : old == 0x8001
        }
        if !same {
            updateCornerConfiguration()
            musicNP_showArtworkIfNeeded()
            setNeedsLayout()
        }
        layoutIfNeeded()
    }

    // 0x1001b3a10
    func musicNP_updateSquareMotionMode(playing: Bool, flag8: Bool, nowPlayingShouldShowMotionBackground: Bool) {
        let newMode = MusicNPNowPlayingContentViewMode(rawValue: (flag8 ? 0x100 : 0) | (playing ? 1 : 0) | 0x4000)
        let old = mode.rawValue
        guard old & 0xc000 == 0x4000 else {
            mode = newMode
            updateCornerConfiguration()
            musicNP_showArtworkIfNeeded()
            setNeedsLayout()
            return
        }
        let playingChanged = playing != (old & 1 != 0)
        let flagChanged = flag8 != (old & 0x100 != 0)
        if !playingChanged && !flagChanged { return }
        if !playingChanged {
            mode = newMode
            updateCornerConfiguration()
            musicNP_showArtworkIfNeeded()
            setNeedsLayout()
            setNeedsLayout()
            return
        }
        containerView.clipsToBounds = nowPlayingShouldShowMotionBackground
        var spring = MusicNPCubicSpring.timingParameters(mass: 2.0, stiffness: 500.0, damping: 1000.0)
        let cubic = UICubicTimingParameters(controlPoint1: CGPoint(x: 0.1878, y: 0.0023), controlPoint2: CGPoint(x: 0.5399, y: 0.9629))
        if old & 1 == 0 {
            if playing {
                spring = MusicNPCubicSpring.timingParameters(mass: 2.0, stiffness: 300.0, damping: 28.0)
            }
        } else if !playing {
            spring = MusicNPCubicSpring.timingParameters(mass: 5.0, stiffness: 500.0, damping: 1000.0)
            if let spring {
                MusicNPCubicSpring.setSpringCubicTimingParameters(cubic, on: spring)
            }
        }
        if let spring, let animator = MusicNPCubicSpring.animator(duration: 0, timingParameters: spring) {
            animator.addAnimations { [weak self] in
                self?.musicNP_applyMode(newMode)
            }
            animator.isInterruptible = false
            animator.startAnimation()
        }
        let current = mode.rawValue
        mode = newMode
        if current & 0xc000 == 0x4000 && (current ^ newMode.rawValue) & 0x0101 == 0 {
            return
        }
        updateCornerConfiguration()
        musicNP_showArtworkIfNeeded()
        setNeedsLayout()
    }
}
