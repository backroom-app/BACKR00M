import SwiftUI
import UIKit
import os
import Combine

@MainActor
protocol MusicNPNowPlayingArtworkViewSource: AnyObject {
    var keyframeImage: UIImage? { get }
    var videoArtworkURL: URL? { get }
}

struct MusicNPCustomArtworkBackgroundAnimation {
    var animation: CABasicAnimation?
}

@MainActor
protocol MusicNPCustomArtworkBackgroundView: UIView {
    func setStatic(_ staticImage: UIImage, videoURL: URL?, maximumMotionSize: CGSize)
    func update(effectConfiguration: NowPlayingCustomArtworkBackgroundEffectConfiguration, layoutRegion: CGRect, animation: MusicNPCustomArtworkBackgroundAnimation?)
}

@MainActor
enum MusicNPCustomArtworkBackgroundFactory {
    static var make: () -> any MusicNPCustomArtworkBackgroundView = {
        fatalError("MusicNPCustomArtworkBackgroundFactory.make is not set")
    }
}

struct MusicNPNowPlayingArtworkViewState {
    var kind: UInt8 = 0
    var variant: UInt8 = 0
    var allowsMotion: Bool = false
}

struct MusicNPNowPlayingArtworkViewContent {
    var tall: any MusicNPNowPlayingArtworkViewSource
    var square: (any MusicNPNowPlayingArtworkViewSource)?
}

@MainActor
final class MusicNPNowPlayingArtworkViewAccessibilityBinding {
    nonisolated(unsafe) private var tokens: [NSObjectProtocol] = []

    init(notifications: [Notification.Name], configuration: @escaping @MainActor () -> Void) {
        for name in notifications {
            tokens.append(NotificationCenter.default.addObserver(forName: name, object: nil, queue: .main) { _ in
                MainActor.assumeIsolated { configuration() }
            })
        }
        configuration()
    }

    deinit {
        for token in tokens { NotificationCenter.default.removeObserver(token) }
    }
}

@MainActor
final class MusicNPNowPlayingArtworkView: UIView {
    var accessibilityBinding: MusicNPNowPlayingArtworkViewAccessibilityBinding?
    var state = MusicNPNowPlayingArtworkViewState()
    var availableMotionData: [AnyHashable: any MusicNPNowPlayingArtworkViewSource] = [:]
    var onActiveStateChanged: (() -> Void)?
    var isActive = false
    var artworkFrame: CGRect = .zero
    var artworkAvailableArea: CGRect = .zero
    var nextLayoutAnimation: MusicNPCustomArtworkBackgroundAnimation?
    var lastPushedRegion: CGRect?
    var effectsInvalidated = false
    var content: MusicNPNowPlayingArtworkViewContent?
    var pendingTallKeyframeObserver: AnyCancellable?
    var pendingSquareKeyframeObserver: AnyCancellable?
    var fullBleedArtwork: (any MusicNPCustomArtworkBackgroundView)?
    var artworkScale: CGFloat = 1.0

    static let logger = Logger(subsystem: "Music", category: "NowPlayingArtworkView")

    // 0x1006f2e48
    init() {
        super.init(frame: .zero)
        isUserInteractionEnabled = false
        registerForTraitChanges([UITraitAccessibilityContrast.self]) { (view: MusicNPNowPlayingArtworkView, _) in
            view.effectsInvalidated = true
            view.setNeedsLayout()
        }
        accessibilityBinding = MusicNPNowPlayingArtworkViewAccessibilityBinding(
            notifications: [
                UIAccessibility.reduceMotionStatusDidChangeNotification,
                UIAccessibility.invertColorsStatusDidChangeNotification
            ]
        ) { [weak self] in
            self?.effectsInvalidated = true
            self?.setNeedsLayout()
        }
    }

    override init(frame: CGRect) {
        fatalError("init(frame:) has not been implemented")
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override var bounds: CGRect {
        get { super.bounds }
        set {
            let old = super.bounds
            super.bounds = newValue
            if !newValue.equalTo(old) { effectsInvalidated = true }
        }
    }

    // 0x1006f4598
    override func layoutSubviews() {
        super.layoutSubviews()
        let displayScale = traitCollection.displayScale

        guard let content else {
            if fullBleedArtwork != nil {
                Self.logger.log("clearing background view")
                fullBleedArtwork?.removeFromSuperview()
                fullBleedArtwork = nil
            }
            lastPushedRegion = nil
            return
        }

        let available = artworkAvailableArea
        var boxHeight = available.width * 4.0 / 3.0
        if available.height / 0.45754 <= boxHeight {
            boxHeight = available.height / 0.45754
        }
        var tallScale = boxHeight
        if state.kind != 1 {
            tallScale = super.bounds.height
            if boxHeight <= tallScale { tallScale = boxHeight }
        }
        let tallAxes: UIAxis = available.height <= tallScale ? .horizontal : [.horizontal, .vertical]
        let tallRect = CGRect(x: 0, y: 0, width: 2048, height: 2732).centering(along: tallAxes, bounds: available, scale: tallScale)
        let squareSide = min(available.height, available.width)
        let squareRect = CGRect(x: 0, y: 0, width: 1, height: 1).centering(along: [.horizontal, .vertical], bounds: available, scale: squareSide)

        var overflow = tallRect.maxY - available.maxY
        if overflow < 0 { overflow = 0 }
        overflow += tallRect.height * -0.3764599999999999
        if overflow < 0 { overflow = 0 }
        let shift = overflow.roundedToScale(displayScale)
        let limit = (tallRect.height * 0.166).roundedToScale(displayScale)

        let chosen: CGRect
        let motion: any MusicNPNowPlayingArtworkViewSource
        if shift <= limit || content.square == nil {
            chosen = tallRect.offsetBy(dx: 0, dy: -shift)
            motion = content.tall
        } else {
            chosen = squareRect
            motion = content.square!
        }

        let keyframe: UIImage
        if let image = motion.keyframeImage {
            keyframe = image
        } else {
            Self.logger.error("keyframe missing, falling back to blank image")
            keyframe = UIImage()
        }

        if fullBleedArtwork == nil {
            Self.logger.log("creating background view")
            let background = MusicNPCustomArtworkBackgroundFactory.make()
            background.isUserInteractionEnabled = false
            background.frame = super.bounds
            background.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            addSubview(background)
            fullBleedArtwork = background
            lastPushedRegion = nil
        }

        fullBleedArtwork?.setStatic(keyframe, videoURL: motion.videoArtworkURL, maximumMotionSize: chosen.size)

        let layoutRegion = chosen.centering(along: [.horizontal, .vertical], bounds: chosen, scale: chosen.height * artworkScale)

        let animation = nextLayoutAnimation
        nextLayoutAnimation = nil

        if lastPushedRegion == nil || !layoutRegion.equalTo(lastPushedRegion!) || effectsInvalidated {
            let configuration = effectConfiguration(for: chosen)
            fullBleedArtwork?.update(effectConfiguration: configuration, layoutRegion: layoutRegion, animation: animation)
            lastPushedRegion = layoutRegion
            effectsInvalidated = false
        }
    }

    // 0x1006f53e0
    func effectConfiguration(for region: CGRect) -> NowPlayingCustomArtworkBackgroundEffectConfiguration {
        typealias Configuration = NowPlayingCustomArtworkBackgroundEffectConfiguration
        let bounds = super.bounds
        let available = artworkAvailableArea
        let easeIn = UnitCurve.easeIn
        let easeInOut = UnitCurve.easeInOut

        let scrimOpacity: Double = (state.variant == 3 || state.variant == 4) ? 0.6 : 0.4
        let scrimColor = Color.black.opacity(scrimOpacity)

        let unit: CGFloat = region.height <= region.width ? 8.0 : (50.0 / 2048.0) * region.width

        func blurEdge(_ startInset: CGFloat, _ length: Configuration.EffectLength) -> Configuration.Blur.Edge {
            Configuration.Blur.Edge(startInset: startInset, length: length, intensityCurve: easeIn, maxIntensity: 0.9)
        }
        func scrimEdge(_ startInset: CGFloat, _ length: CGFloat) -> Configuration.Scrim.Edge {
            Configuration.Scrim.Edge(startInset: startInset, length: .init(value: .length(length)), isHidden: false, usesLegibilityFilter: false)
        }
        func extra(_ length: CGFloat) -> CGFloat {
            let at = easeIn.inverse.value(at: 0.15)
            if 0.0 < 1.0 - at { return at * (length / (1.0 - at)) }
            return 0
        }

        let baseEdge = blurEdge(unit, .init(value: .toEdge))
        let noBlur = fn_1cdf46e40(0)
        let blur = Configuration.Blur(
            maxRadius: 60,
            top: region.minY > bounds.minY ? baseEdge : noBlur,
            left: region.minX > bounds.minX ? baseEdge : noBlur,
            bottom: bounds.maxY > region.maxY ? baseEdge : noBlur,
            right: bounds.maxX > region.maxX ? baseEdge : noBlur
        )
        let noScrim = fn_1cdf47918()
        let scrim = Configuration.Scrim(color: scrimColor, intensityCurve: easeInOut, top: noScrim, left: noScrim, bottom: noScrim, right: noScrim)
        let replica = Configuration.Replica(horizontal: .init(minScale: 4.2), vertical: .init(minScale: 2.5))
        var configuration = Configuration(blur: blur, scrim: scrim, replica: replica)

        let fourUnits = unit * 4.0

        var bottomBlurInset = region.maxY - (available.maxY - unit)
        if bottomBlurInset < 0 { bottomBlurInset = 0 }
        var bottomBlurRest = (available.maxY + bounds.maxY) * 0.5 - region.maxY
        if bottomBlurRest < 0 { bottomBlurRest = 0 }
        let bottomBlur = blurEdge(bottomBlurInset, .init(value: .length(bottomBlurInset + bottomBlurRest)))

        var bottomScrimInset = region.maxY - (available.maxY - fourUnits)
        if bottomScrimInset < 0 { bottomScrimInset = 0 }
        var bottomScrimRest = (available.maxY + bounds.maxY) * 0.5 - region.maxY
        if bottomScrimRest < 0 { bottomScrimRest = 0 }
        let bottomScrimExtra = extra(bottomScrimRest + bottomScrimInset)
        let bottomScrim = scrimEdge(bottomScrimInset + bottomScrimExtra, bottomScrimRest + bottomScrimInset + bottomScrimExtra)

        let rightBlur = blurEdge(unit, .init(value: .length(unit + (bounds.maxX - region.maxX) * 0.25)))

        let rightScrimLength = fourUnits + (bounds.maxX - region.maxX) / 3.0
        let rightScrimExtra = extra(rightScrimLength)
        let rightScrim = scrimEdge(fourUnits + rightScrimExtra, rightScrimLength + rightScrimExtra)

        let container = superview?.bounds ?? bounds

        func sideScrims(right: Bool, left: Bool) {
            let inset = unit + unit
            if right {
                let length = inset + (bounds.maxX - region.maxX)
                let more = extra(length)
                configuration.scrim.right = scrimEdge(inset + more, length + more)
            }
            if left {
                let length = inset + (region.minX - bounds.minX)
                let more = extra(length)
                configuration.scrim.left = scrimEdge(inset + more, length + more)
            }
        }

        func bottomMidTail() {
            var inset = region.maxY - (available.maxY - unit)
            if inset < 0 { inset = 0 }
            var rest = (available.maxY + bounds.maxY) * 0.5 - region.maxY
            if rest < 0 { rest = 0 }
            configuration.blur.bottom = blurEdge(inset, .init(value: .length(inset + rest)))
            var scrimInset = region.maxY - (available.maxY - fourUnits)
            var scrimRest = (available.maxY * 3.0 + bounds.maxY) * 0.25 - region.maxY
            if scrimRest < 0 { scrimRest = 0 }
            if scrimInset < 0 { scrimInset = 0 }
            let more = extra(scrimRest + scrimInset)
            configuration.scrim.bottom = scrimEdge(scrimInset + more, scrimRest + scrimInset + more)
        }

        switch state.kind {
        case 0:
            configuration.blur.bottom = bottomBlur
            configuration.scrim.bottom = bottomScrim
        case 1:
            configuration.blur.right = rightBlur
            configuration.scrim.right = rightScrim
            if container.maxY > available.maxY {
                var inset = region.maxY - (available.maxY - unit)
                if inset < 0 { inset = 0 }
                var rest = bounds.maxY - region.maxY
                if rest < 0 { rest = 0 }
                configuration.blur.bottom = blurEdge(inset, .init(value: .length(inset + rest)))
                let more = extra(rest + inset)
                configuration.scrim.bottom = scrimEdge(inset + more, rest + inset + more)
            }
        case 2:
            sideScrims(right: available.maxX < container.maxX, left: container.minX < available.minX)
            configuration.blur.bottom = bottomBlur
            configuration.scrim.bottom = bottomScrim
        default:
            if state.variant == 0 {
                sideScrims(right: true, left: true)
            } else {
                configuration.blur.right = rightBlur
                configuration.scrim.right = rightScrim
                configuration.scrim.left = Configuration.Scrim.Edge(
                    startInset: 0,
                    length: .init(value: .length((bounds.maxX - region.maxX) / 3.0)),
                    isHidden: false,
                    usesLegibilityFilter: false
                )
            }
            if container.maxY > available.maxY {
                bottomMidTail()
            }
        }
        return configuration
    }
}

extension CGRect {
    fileprivate func centering(along axes: UIAxis, bounds: CGRect, scale: CGFloat) -> CGRect {
        let ratio = height == 0 ? 1 : width / height
        let size = CGSize(width: scale * ratio, height: scale)
        var origin = self.origin
        if axes.contains(.horizontal) { origin.x = bounds.midX - size.width / 2 }
        if axes.contains(.vertical) { origin.y = bounds.midY - size.height / 2 }
        return CGRect(origin: origin, size: size)
    }
}

extension CGFloat {
    fileprivate func roundedToScale(_ scale: CGFloat) -> CGFloat {
        scale > 0 ? (self * scale).rounded() / scale : self.rounded()
    }
}
