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
    var modeFlag: Bool = false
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
    func fittingImageSize(in size: CGSize) -> CGSize
    var shouldDisplayPlaceholder: Bool { get }
}

@MainActor
final class MusicNPNowPlayingContentArtworkView: UIView, MusicNPNowPlayingContentArtwork {
    var imageDidChangeHandler: (() -> Void)?
    var cornerRadius: CGFloat = 0 {
        didSet {
            layer.cornerRadius = cornerRadius
            layer.cornerCurve = .continuous
        }
    }
    let imageView = UIImageView()
    let placeholderView = UIImageView()
    var hasArtworkCatalog = false
    var artworkURL: URL?
    var loadTask: Task<Void, Never>?

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .systemGray5
        placeholderView.contentMode = .center
        placeholderView.tintColor = .systemGray
        addSubview(placeholderView)
        imageView.contentMode = .scaleAspectFill
        addSubview(imageView)
    }

    required init?(coder: NSCoder) { fatalError() }

    // guess
    override func layoutSubviews() {
        super.layoutSubviews()
        imageView.frame = bounds
        placeholderView.frame = bounds
        let configuration = UIImage.SymbolConfiguration(pointSize: bounds.height * 0.4, weight: .regular)
        placeholderView.image = UIImage.icon(systemName: "music.note", withConfiguration: configuration)
        placeholderView.isHidden = imageView.image != nil
    }

    // guess
    func setArtwork(_ url: URL?) {
        hasArtworkCatalog = true
        guard url != artworkURL || imageView.image == nil else { return }
        artworkURL = url
        loadTask?.cancel()
        imageView.image = nil
        placeholderView.isHidden = false
        imageDidChangeHandler?()
        guard let url else { return }
        loadTask = Task { @MainActor [weak self] in
            let image = await ArtworkLoader.uiImage(from: url)
            guard let self, !Task.isCancelled, self.artworkURL == url else { return }
            self.imageView.image = image
            self.placeholderView.isHidden = image != nil
            self.imageDidChangeHandler?()
        }
    }

    func fittingImageSize(in size: CGSize) -> CGSize { size }

    var shouldDisplayPlaceholder: Bool { imageView.image == nil && hasArtworkCatalog }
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
    let artworkView: UIView & MusicNPNowPlayingContentArtwork
    let containerView: UIView
    var lastSeenBounds: CGRect = .zero
    var squareMotionSnapshot: UIView?
    var squareMotionKeyframeView: UIView?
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
        artworkView = MusicNPNowPlayingContentArtworkView()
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
        artworkView.cornerRadius = radius
        if let view = videoContext?.playerView {
            view.layer.cornerRadius = radius
            view.layer.cornerCurve = .continuous
        }
        if let view = squareMotionKeyframeView {
            view.layer.cornerRadius = radius
            view.layer.cornerCurve = .continuous
        }
        if mode.rawValue & 0xc100 == 0x4100 {
            containerView.clipsToBounds = false
        }
        if !nowPlayingShouldShowMotionBackground, let snapshot = morphingMotionSnapshot, radius > 0 {
            snapshot.layer.cornerRadius = radius
            snapshot.layer.cornerCurve = .continuous
        }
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
            let opacity: CGFloat = traitCollection.userInterfaceStyle == .dark ? 0.18 : 0.18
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
            squareMotionState.modeFlag = mode.flag0
            if !mode.flag0 {
                let factor: CGFloat = source.boolTrait(traitCollection) == 0 ? 1 : 1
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

        let fittingSize = artworkView.fittingImageSize(in: fitSize)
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
        // guess
        squareMotionState.modeFlag = false
        squareMotionContainerView?.alpha = 0
        squareMotionKeyframeView?.alpha = 1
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
