import UIKit

enum MusicNPLayoutType: UInt8 {
    case compact = 0
    case compactExtended = 1
    case regular = 2
    case regularExtended = 3
}

enum MusicNPLayoutConstants {
    static let grabberOffsetTable: [Double] = [32.0, 38.0, 78.0, 52.0]
    static let maxSlack: Double = 16
    static let minSlack: Double = 5
    static let queueBottomContentInsetExtra: Double = 64.0
    static let overrideLeadingMargin: Double = 38.0
    static let topConstantLayout1: Double = 65.0
    static let lyricsSideConstant: Double = 8.0

    // 0x1006b0bd8
    static func classify(width: Double, height: Double) -> MusicNPLayoutType {
        if width < 852.0 || 600.0 < height || width / height < 2.0 {
            if 1.25 <= width / height {
                return height < 669.0 ? .compactExtended : .regularExtended
            }
            if width <= height && width > 600.0 && height >= 1000.0 {
                return .regular
            }
            return .compact
        }
        return .compactExtended
    }
}

@MainActor
struct MusicNPQueueLayoutTarget {
    var setBottomContentInset: (CGFloat) -> Void
    var setOverrideLeadingMargin: (CGFloat?) -> Void
    var itemConstraints: [NSLayoutConstraint]
    var backdropConstraints: [NSLayoutConstraint]
    var bottomConstraint: NSLayoutConstraint
}

@MainActor
struct MusicNPLyricsLayoutTarget {
    var setLayoutFlag: (Bool) -> Void
    var setOverrideLeadingMargin: (CGFloat?) -> Void
    var setContainerSize: (CGSize) -> Void
    var setSyncedLyricsInset: (CGFloat) -> Void
    var itemConstraints: [NSLayoutConstraint]
}

@MainActor
enum MusicNPLayoutModeTarget {
    case queue(MusicNPQueueLayoutTarget)
    case lyrics(MusicNPLyricsLayoutTarget)
    case regular
}

@MainActor
protocol MusicNPNowPlayingLayoutSource: AnyObject {
    var layoutType: MusicNPLayoutType { get set }
    var finalSizeIsSet: Bool { get }
    var didAppearOnce: Bool { get }
    var didViewAppear: Bool { get }
    var isAnimatingDismissal: Bool { get }
    var previousFrame: CGRect { get set }
    var layoutModeTarget: MusicNPLayoutModeTarget { get }
    var queueLayoutUsesAlternatePath: Bool { get }
    var lyricsLayoutUsesAlternatePath: Bool { get }
    var controlsGrabberFrame: CGRect { get }
    var controlsViewFrame: CGRect { get }
    var controlsContentLayoutGuideHeight: CGFloat { get }
    var controlsMode: UInt8 { get }
    var controlsArtworkViewExists: Bool { get }
    var isMotionLayoutFeatureEnabled: Bool { get }
    var morphingMotionContainerIsVisible: Bool { get }

    func cancelArtworkTransition()
    func prepareLayoutTypeChange()
    func setControlsCurrentLayoutType(_ type: MusicNPLayoutType) -> MusicNPLayoutType
    func controlsLayoutTypeDidChange(from old: MusicNPLayoutType)
    func applyStyle(animated: Bool)
    func updateMotionBackground()
    func pauseBackdropAnimation(_ pause: Bool)
    func removeMorphingContainerAndRefreshArtwork()
    func removeSquareMotionContainerAndShowArtwork()
    func applyAlternateQueueLayout()
    func applyAlternateLyricsLayout()
    func applyFullScreenLayout()
}

extension MusicNPNowPlayingViewController {
    private var layoutSource: (any MusicNPNowPlayingLayoutSource)? {
        self as? any MusicNPNowPlayingLayoutSource
    }

    // 0x1006b18c0
    func stableLayoutSize(fallback: CGSize) -> CGSize {
        guard let source = layoutSource else { return fallback }
        if source.finalSizeIsSet || source.didAppearOnce {
            if let window = view.window, isBeingDismissed || isMovingFromParent {
                return window.frame.size
            }
            return view.frame.size
        }
        return fallback
    }

    // 0x1006b19a8
    func applyQueueLayoutConstants(_ target: MusicNPQueueLayoutTarget) {
        guard let source = layoutSource else { return }
        let maxSlack = MusicNPLayoutConstants.maxSlack
        let minSlack = MusicNPLayoutConstants.minSlack
        let safeTop: CGFloat
        if !isBeingDismissed && !isMovingFromParent {
            safeTop = view.safeAreaInsets.top
        } else if let window = view.window {
            safeTop = window.safeAreaInsets.top
        } else {
            safeTop = 0
        }
        let type = source.layoutType
        let offset = MusicNPLayoutConstants.grabberOffsetTable[Int(type.rawValue)]
        var slack = ((Double(safeTop) + offset) - Double(source.controlsGrabberFrame.maxY)) - minSlack
        if maxSlack <= slack { slack = maxSlack }

        var top = 0.0
        var leading = 0.0
        var bottom = 0.0
        var trailing = 0.0
        var topConstant = 0.0
        var bottomOffset = 0.0
        if type.rawValue < 2 {
            topConstant = 16.0
            bottomOffset = 0.0
        } else if type == .regular {
            topConstant = 16.0
            bottomOffset = 4.0
        } else {
            leading = 8.0
            bottomOffset = 28.0
            trailing = 42.0
            topConstant = 0.0
        }
        top = 0.0
        bottom = 0.0

        target.setBottomContentInset(CGFloat(slack + MusicNPLayoutConstants.queueBottomContentInsetExtra))
        target.setOverrideLeadingMargin(type == .compactExtended ? CGFloat(MusicNPLayoutConstants.overrideLeadingMargin) : nil)

        for constraint in target.itemConstraints {
            switch constraint.firstAttribute.rawValue {
            case 3:
                constraint.constant = CGFloat(type == .regularExtended ? topConstant : -slack)
            case 4:
                constraint.constant = CGFloat(-bottomOffset)
            case 6:
                constraint.constant = CGFloat(trailing)
            case 5:
                constraint.constant = CGFloat(-leading)
            default:
                break
            }
        }

        let hasInsets = top != 0 || leading != 0 || bottom != 0 || trailing != 0
        let backdropTrailing = hasInsets ? -trailing : 0.0
        let backdropLeading = hasInsets ? leading : 0.0
        for constraint in target.backdropConstraints {
            switch constraint.firstAttribute.rawValue {
            case 3:
                constraint.constant = CGFloat(type == .regularExtended ? 0.0 : slack)
            case 5:
                constraint.constant = CGFloat(backdropLeading)
            case 6:
                constraint.constant = CGFloat(backdropTrailing)
            default:
                break
            }
        }
        target.bottomConstraint.constant = CGFloat(type == .regularExtended ? 0.0 : slack)
    }

    // 0x1006b2948
    func applyLayoutTypeChange(from old: MusicNPLayoutType) {
        guard let source = layoutSource else { return }
        let type = source.layoutType
        if type == old { return }
        source.prepareLayoutTypeChange()
        let previous = source.setControlsCurrentLayoutType(type)
        source.controlsLayoutTypeDidChange(from: previous)
        switch source.layoutModeTarget {
        case .queue(let target):
            if !source.queueLayoutUsesAlternatePath {
                source.applyAlternateQueueLayout()
            } else {
                applyQueueLayoutConstants(target)
            }
        case .lyrics(let target):
            if !source.lyricsLayoutUsesAlternatePath {
                source.applyAlternateLyricsLayout()
            } else {
                let topConstant = type == .compactExtended ? MusicNPLayoutConstants.topConstantLayout1 : 0.0
                let side = type.rawValue < 3 ? 0.0 : MusicNPLayoutConstants.lyricsSideConstant
                target.setLayoutFlag(type.rawValue > 2)
                target.setOverrideLeadingMargin(type == .compactExtended ? CGFloat(MusicNPLayoutConstants.overrideLeadingMargin) : nil)
                for constraint in target.itemConstraints {
                    switch constraint.firstAttribute.rawValue {
                    case 3:
                        constraint.constant = CGFloat(topConstant)
                    case 6:
                        constraint.constant = CGFloat(side)
                    case 5:
                        constraint.constant = CGFloat(-side)
                    default:
                        break
                    }
                }
            }
        case .regular:
            if type != .regularExtended { return }
            if let scene = view.window?.windowScene, scene.activationState == .foregroundActive {
                return
            }
            source.applyFullScreenLayout()
        }
    }

    // 0x1006b0bd8
    func layoutSubviewsClassification() {
        guard let source = layoutSource else { return }
        let frame = view.frame
        if frame == source.previousFrame { return }
        let oldType = source.layoutType
        source.cancelArtworkTransition()

        let size = stableLayoutSize(fallback: frame.size)
        let newType = MusicNPLayoutConstants.classify(width: Double(size.width), height: Double(size.height))
        let previousType = source.layoutType
        source.layoutType = newType
        applyLayoutTypeChange(from: previousType)

        var needsMotionUpdate = false
        if source.layoutType != oldType {
            source.applyStyle(animated: true)
            let current = source.layoutType
            if source.isMotionLayoutFeatureEnabled {
                if (current.rawValue & 0xfd) == 1 || (oldType.rawValue & 0xfd) == 1 {
                    needsMotionUpdate = true
                }
            } else if current == .compactExtended || oldType == .compactExtended {
                needsMotionUpdate = true
            }
            if needsMotionUpdate {
                source.updateMotionBackground()
            }
        }

        switch source.layoutModeTarget {
        case .queue(let target):
            applyQueueLayoutConstants(target)
        case .lyrics(let target):
            target.setContainerSize(frame.size)
            target.setSyncedLyricsInset(source.controlsViewFrame.height - source.controlsContentLayoutGuideHeight)
        case .regular:
            break
        }

        if source.controlsMode &- 1 < 2 && source.morphingMotionContainerIsVisible {
            source.pauseBackdropAnimation(true)
            if !source.isMotionLayoutFeatureEnabled {
                source.removeMorphingContainerAndRefreshArtwork()
            } else if source.controlsArtworkViewExists {
                if traitCollection.userInterfaceIdiom != .pad || source.isMotionLayoutFeatureEnabled {
                    source.removeSquareMotionContainerAndShowArtwork()
                }
            }
        }

        source.previousFrame = view.frame
    }
}
