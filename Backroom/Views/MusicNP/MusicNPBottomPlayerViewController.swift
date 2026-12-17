import UIKit
import Combine

@MainActor
protocol MusicNPBottomPlayerSource: AnyObject {
    var isMediaRemoteEnabled: Bool { get }
    func sizeClassValue() -> Int
    func sizeClassMargin(forWidth width: CGFloat) -> CGFloat
    var sharedListeningLabelGap: CGFloat { get }
    func shuffleType(for response: Any) -> UInt
    func repeatType(for response: Any) -> UInt
    func hasShuffleCommand(_ response: Any) -> Bool
    func hasRepeatCommand(_ response: Any) -> Bool
    func hasTracklist(_ response: Any) -> Bool
    func isSharedListeningSession(_ response: Any) -> Bool
    var leftButtonConfiguration: MusicNPTransportButtonConfiguration? { get }
    var middleButtonConfiguration: MusicNPTransportButtonConfiguration? { get }
    var rightButtonConfiguration: MusicNPTransportButtonConfiguration? { get }
    func contextMenuChildren(_ controller: MusicNPBottomPlayerViewController) -> [UIMenuElement]
    func didTapLyricsButton(_ controller: MusicNPBottomPlayerViewController)
    func didTapQueueButton(_ controller: MusicNPBottomPlayerViewController)
}

enum MusicNPBottomPlayerContentMode: UInt8 {
    case zero = 0
    case one = 1
    case two = 2
    case three = 3
}

@MainActor
final class MusicNPBottomPlayerView: UIView {
    // 0x1002a5c30
    override func sizeThatFits(_ size: CGSize) -> CGSize {
        let margin = MusicNPBottomPlayerViewController.source?.sizeClassMargin(forWidth: size.width) ?? 0
        let w = size.width - (margin + margin)
        let lower = max(400.0, w)
        let width = min(lower, 690.0)
        let height = min(size.height, 64.0)
        return CGSize(width: width, height: height)
    }
}

@MainActor
final class MusicNPBottomPlayerViewController: UIViewController {
    var artworkView: MusicNPNowPlayingContentView?
    var artworkFrame: CGRect = .zero
    var nowPlaying: Any?
    var playActivityFeature: Any?
    var autoMixTransitionInformation: Any?
    var prefersActionSliderAlternativeDidChangeObserver: Any?
    var invertColorsStatusDidChangeObserver: Any?
    var motionRestrictionsObserver: AnyObject?
    var videoArtworksObserver: AnyObject?
    var motionArtworkManager = MusicNPMotionArtworkManager()
    var nowPlayingPath: Any?
    var sharePlayTogetherParticipantsSubscription: AnyObject?
    var sharePlayTogetherSession: AnyObject?
    var lastKnownViewBounds: CGRect?
    var glissandoDataSource: Any?
    var glissCoordinator: Any?
    var routeButton: UIView?
    var mediaControls: Any?
    var nowPlayingItemStackView: MusicNPTrackTitleStackView?
    var routeLabel: UILabel?
    var skipButton: MusicNPNowPlayingTransportButton?
    var playPauseButton: MusicNPNowPlayingTransportButton?
    var reverseButton: MusicNPNowPlayingTransportButton?
    var sharedListeningParticipantsLabel: UILabel?
    var playerSubscriptions: Set<AnyCancellable> = []
    var shuffleButton = MusicNPNowPlayingShuffleButton(frame: .zero)
    var repeatButton = MusicNPNowPlayingRepeatButton(frame: .zero)
    var playbackCancellationGesture: UILongPressGestureRecognizer?
    var transportControlsController: Any?
    var reverseButtonConfiguration: MusicNPTransportButtonConfiguration?
    var playPauseButtonConfiguration: MusicNPTransportButtonConfiguration?
    var skipButtonConfiguration: MusicNPTransportButtonConfiguration?
    var contextMenuButton: UIButton?
    var lyricsButton: UIButton?
    var queueButton: UIButton?
    var trailingButtonsStackView: UIStackView?
    var cancellables: Set<AnyCancellable> = []
    var dragDropController: Any?
    var isPreviewing: Bool = false
    var isSharedListeningLoading: Bool = false
    var sharedListeningParticipantsCount: Int = 3
    var lastSpecifiedTabAccessoryEnvironment: Any?
    var contentMode: MusicNPBottomPlayerContentMode = .one
    var springLoadedInteraction: UISpringLoadedInteraction?
    var palettePresentationInteraction: MusicNPPalettePresentationInteraction?

    static var source: (any MusicNPBottomPlayerSource)?

    init() {
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }
}

extension CGRect {
    fileprivate func musicNPInset(by insets: NSDirectionalEdgeInsets, isRightToLeft: Bool) -> CGRect {
        let left = isRightToLeft ? insets.trailing : insets.leading
        let right = isRightToLeft ? insets.leading : insets.trailing
        return CGRect(x: minX + left, y: minY + insets.top,
                      width: width - left - right, height: height - insets.top - insets.bottom)
    }

    fileprivate func musicNPCenteredVertically(in view: UIView) -> CGRect {
        var r = self
        r.origin.y = view.bounds.midY - r.height / 2
        return r
    }

    fileprivate func musicNPCenteredVertically(inBounds bounds: CGRect, scale: CGFloat) -> CGRect {
        var r = self
        let y = bounds.minY + (bounds.height - r.height) / 2
        r.origin.y = scale > 0 ? (y * scale).rounded() / scale : y
        return r
    }

    fileprivate func musicNPApplyingLayoutDirection(in view: UIView) -> CGRect {
        guard view.effectiveUserInterfaceLayoutDirection == .rightToLeft else { return self }
        var r = self
        r.origin.x = view.bounds.maxX - (minX - view.bounds.minX) - width
        return r
    }
}

extension MusicNPBottomPlayerViewController {
    // 0x1002a39e0
    func updateLastKnownViewBounds(_ bounds: CGRect?) {
        let old = lastKnownViewBounds
        lastKnownViewBounds = bounds
        if bounds == nil {
            if old == nil { return }
        } else if let old = old, let bounds = bounds {
            if bounds.width == old.width && bounds.height == old.height { return }
        }
        updateContentMode()
        updateShuffleRepeatAndRoute()
        updateTrailingButtons()
    }

    // 0x10005e764
    func updateContentMode() {
        let viewBounds = view.bounds
        let hsc = view.traitCollection.horizontalSizeClass
        let value = Self.source?.sizeClassValue() ?? 0
        var mode: UInt8 = 1
        if value > 1 {
            if value == 3 {
                mode = hsc.rawValue > 1 ? 1 : 0
            } else if value == 2 && hsc == .regular {
                let scaled = UIFontMetrics(forTextStyle: .body).scaledValue(for: 64.0)
                let height = viewBounds.height
                if 64.0 <= scaled {
                    mode = scaled <= height ? 3 : 2
                } else {
                    mode = 64.0 <= height ? 3 : 2
                }
            }
        }
        let previous = contentMode.rawValue
        contentMode = MusicNPBottomPlayerContentMode(rawValue: mode) ?? .one
        if mode == previous { return }
        applyContentMode()
    }

    // 0x1002a324c
    func applyContentMode() {
        updateTransportButtons()
        updateNowPlayingItemStackViewAttributes()
        updateTrailingButtons()
        updateShuffleRepeatAndRoute()
        let large = contentMode.rawValue > 2
        view.maximumContentSizeCategory = large ? .accessibilityMedium : .extraExtraExtraLarge
        let vertical: CGFloat = large ? 8.0 : 3.0
        let horizontal: CGFloat = large ? 16.0 : 14.0
        view.directionalLayoutMargins = NSDirectionalEdgeInsets(top: vertical, leading: horizontal,
                                                                bottom: vertical, trailing: horizontal)
        view.setNeedsLayout()
    }

    // 0x1002a0dc0
    static let compactTitleFont = UIFont.preferredFont(forTextStyle: .footnote, weight: .semibold)

    // 0x1002a0d90
    static let largeTitleFont = UIFont.preferredFont(forTextStyle: .subheadline, weight: .medium)

    // 0x1002a0ddc
    static let compactSubtitleFont = UIFont.preferredFont(forTextStyle: .caption1)

    // 0x1002a0dac
    static let largeSubtitleFont = UIFont.preferredFont(forTextStyle: .subheadline)

    // 0x10005866c
    func updateNowPlayingItemStackViewAttributes() {
        let routeVisible = routeLabel.map { !$0.isHidden } ?? false
        let sharedVisible = sharedListeningParticipantsLabel.map { !$0.isHidden } ?? false
        if routeVisible || sharedVisible {
            makeNowPlayingItemStackView().subtitleAttributes.isHidden = true
        } else {
            makeNowPlayingItemStackView().subtitleAttributes.isHidden = traitCollection.preferredContentSizeCategory.isAccessibilityCategory
        }
        let stack = makeNowPlayingItemStackView()
        stack.titleAttributes.font = contentMode.rawValue < 3 ? Self.compactTitleFont : Self.largeTitleFont
        stack.subtitleAttributes.font = contentMode.rawValue < 3 ? Self.compactSubtitleFont : Self.largeSubtitleFont
        view.setNeedsLayout()
    }

    // 0x10003c808
    func updateTransportButtons() {
        reverseButtonConfiguration = nil
        playPauseButtonConfiguration = nil
        skipButtonConfiguration = nil
        guard let reverseButton else { return }
        reverseButton.alpha = contentMode.rawValue > 1 ? 1.0 : 0.0
        let isMediaRemoteEnabled = Self.source?.isMediaRemoteEnabled ?? false
        let showsRouteButton = isMediaRemoteEnabled && contentMode.rawValue < 2
        let hidesSkipButton = contentMode.rawValue == 0 ? true : showsRouteButton
        if let routeButton {
            routeButton.alpha = showsRouteButton ? 1.0 : 0.0
        }
        guard let skipButton else { return }
        skipButton.alpha = hidesSkipButton ? 0.0 : 1.0
        updateShuffleRepeatAndRoute()
        let disablesTransport: Bool
        var disabledPlayPauseIntent: MusicNPTransportControlsIntent = .play
        if isPreviewing, let response = nowPlaying, Self.source?.isSharedListeningSession(response) == true {
            disablesTransport = true
            disabledPlayPauseIntent = .pause
            disableTransportButton(reverseButton, systemImageName: "backward.fill", intent: .skip(-1))
        } else if isSharedListeningLoading {
            disablesTransport = true
            disableTransportButton(reverseButton, systemImageName: "backward.fill", intent: .skip(-1))
        } else if let configuration = Self.source?.leftButtonConfiguration {
            disablesTransport = false
            configureTransportButton(reverseButton, intent: configuration.intent)
            reverseButtonConfiguration = configuration
        } else {
            disablesTransport = false
            disableTransportButton(reverseButton, systemImageName: "backward.fill", intent: .skip(-1))
        }
        guard let playPauseButton else { return }
        if !disablesTransport, let configuration = Self.source?.middleButtonConfiguration {
            configureTransportButton(playPauseButton, intent: configuration.intent)
            playPauseButtonConfiguration = configuration
        } else {
            disableTransportButton(playPauseButton, systemImageName: disabledPlayPauseIntent.systemImageName, intent: disabledPlayPauseIntent)
            if disablesTransport {
                disableTransportButton(skipButton, systemImageName: "forward.fill", intent: .skip(1))
                return
            }
        }
        if let configuration = Self.source?.rightButtonConfiguration {
            configureTransportButton(skipButton, intent: configuration.intent)
            skipButtonConfiguration = configuration
        } else {
            disableTransportButton(skipButton, systemImageName: "forward.fill", intent: .skip(1))
        }
    }

    private func disableTransportButton(_ button: MusicNPNowPlayingTransportButton, systemImageName: String?, intent: MusicNPTransportControlsIntent) {
        button.isEnabled = false
        button.packageDefinition = nil
        let image = systemImageName.flatMap {
            UIImage.icon(systemName: $0, withConfiguration: transportSymbolConfiguration(for: intent))
        }
        button.setImage(image, for: .normal)
    }

    private func configureTransportButton(_ button: MusicNPNowPlayingTransportButton, intent: MusicNPTransportControlsIntent) {
        if let definition = transportPackageDefinition(for: intent) {
            button.packageDefinition = definition
        } else {
            button.packageDefinition = nil
            let image = intent.systemImageName.flatMap {
                UIImage.icon(systemName: $0, withConfiguration: transportSymbolConfiguration(for: intent))
            }
            button.setImage(image, for: .normal)
        }
        button.isEnabled = true
    }

    // 0x10068f150
    func transportPackageDefinition(for intent: MusicNPTransportControlsIntent) -> MusicNPCAPackageDefinition? {
        let mode = contentMode.rawValue
        switch intent {
        case .jump:
            return nil
        case .skip(let direction):
            let definition: MusicNPCAPackageDefinition
            if direction == -1 {
                definition = .skipBackward
            } else if direction == 1 {
                definition = .skipForward
            } else {
                return nil
            }
            if mode <= 2 {
                return definition.with(size: CGSize(width: 25.0, height: 14.0))
            }
            return definition.with(size: CGSize(width: 30.0, height: 17.0))
        case .play:
            if mode < 2 { return MusicNPCAPackageDefinition.play.with(size: CGSize(width: 16.0, height: 16.0)) }
            if mode == 2 { return MusicNPCAPackageDefinition.play.with(size: CGSize(width: 24.0, height: 24.0)) }
            return MusicNPCAPackageDefinition.play.with(size: CGSize(width: 30.0, height: 30.0))
        case .pause:
            if mode < 2 { return MusicNPCAPackageDefinition.pause.with(size: CGSize(width: 18.0, height: 18.0)) }
            if mode == 2 { return MusicNPCAPackageDefinition.pause.with(size: CGSize(width: 20.0, height: 20.0)) }
            return MusicNPCAPackageDefinition.pause.with(size: CGSize(width: 27.0, height: 27.0))
        case .stop:
            if mode < 2 { return MusicNPCAPackageDefinition.stop.with(size: CGSize(width: 16.0, height: 16.0)) }
            if mode == 2 { return MusicNPCAPackageDefinition.stop.with(size: CGSize(width: 20.0, height: 20.0)) }
            return MusicNPCAPackageDefinition.stop.with(size: CGSize(width: 27.0, height: 27.0))
        }
    }

    // 0x10068f3dc
    func transportSymbolConfiguration(for intent: MusicNPTransportControlsIntent) -> UIImage.SymbolConfiguration {
        let mode = contentMode.rawValue
        let style: UIFont.TextStyle
        let weight: UIImage.SymbolWeight
        let scale: UIImage.SymbolScale
        switch intent {
        case .jump, .skip:
            style = mode < 3 ? .body : .title3
            weight = .bold
            scale = .medium
        case .pause:
            if mode < 2 {
                style = .body
                weight = .bold
            } else {
                style = mode == 2 ? .title3 : .title2
                weight = .heavy
            }
            scale = .large
        case .play, .stop:
            if mode < 2 {
                style = .body
                weight = .bold
                scale = .medium
            } else {
                style = mode == 2 ? .title3 : .title2
                weight = .heavy
                scale = .large
            }
        }
        let pointSize = UIFontDescriptor.preferredFontDescriptor(withTextStyle: style, compatibleWith: traitCollection).pointSize
        return UIImage.SymbolConfiguration(pointSize: pointSize, weight: weight, scale: scale)
    }

    // 0x100033484
    func updateShuffleRepeatAndRoute() {
        if contentMode.rawValue < 2 {
            shuffleButton.alpha = 0
            repeatButton.alpha = 0
        } else if let response = nowPlaying, let source = Self.source, source.hasTracklist(response) {
            let width = view.bounds.width
            let shuffle = source.shuffleType(for: response)
            let oldShuffle = shuffleButton.shuffleType
            shuffleButton.shuffleType = shuffle
            if shuffle != oldShuffle { shuffleButton.updateAppearance() }
            let repeatValue = source.repeatType(for: response)
            let oldRepeat = repeatButton.repeatType
            repeatButton.repeatType = repeatValue
            if repeatValue != oldRepeat { repeatButton.updateAppearance() }
            let alpha: CGFloat = width > 594.0 ? 1.0 : 0.0
            shuffleButton.alpha = alpha
            repeatButton.alpha = alpha
            shuffleButton.isEnabled = source.hasShuffleCommand(response)
            repeatButton.isEnabled = source.hasRepeatCommand(response)
        }
        if Self.source?.isMediaRemoteEnabled == true, let route = routeButton, route.superview == nil {
            view.addSubview(route)
        }
    }

    // 0x100072284
    func updateTrailingButtons() {
        let width = view.bounds.width
        if let queue = queueButton {
            queue.alpha = 640.0 <= width ? 1.0 : 0.0
        }
        if let lyrics = lyricsButton {
            lyrics.alpha = 640.0 <= width ? 1.0 : 0.0
        }
        if let menu = contextMenuButton {
            menu.alpha = contentMode.rawValue < 2 ? 0.0 : 1.0
        }
        guard contentMode.rawValue > 1 else { return }
        let font = UIFont.preferredFont(forTextStyle: .body).withWeight(.semibold)
        let symbol = UIImage.SymbolConfiguration(font: font, scale: .large)
        if contextMenuButton == nil {
            var configuration = UIButton.Configuration.plain()
            configuration.baseForegroundColor = UIColor.label
            configuration.image = UIImage(systemName: "ellipsis")
            configuration.preferredSymbolConfigurationForImage = symbol
            let button = UIButton(configuration: configuration)
            button.isPointerInteractionEnabled = true
            button.isContextMenuInteractionEnabled = true
            button.showsMenuAsPrimaryAction = true
            button.layer.allowsGroupBlending = false
            button.menu = UIMenu(children: [UIDeferredMenuElement.uncached { [weak self] completion in
                guard let self else { completion([]); return }
                completion(Self.source?.contextMenuChildren(self) ?? [])
            }])
            button.showsMenuAsPrimaryAction = true
            view.addSubview(button)
            contextMenuButton = button
        }
        if lyricsButton == nil {
            var configuration = UIButton.Configuration.plain()
            configuration.baseForegroundColor = UIColor.label
            configuration.image = UIImage(systemName: "quote.bubble")
            configuration.preferredSymbolConfigurationForImage = symbol
            let button = UIButton(configuration: configuration)
            button.isPointerInteractionEnabled = true
            button.addAction(UIAction { [weak self] _ in
                guard let self else { return }
                Self.source?.didTapLyricsButton(self)
            }, for: .touchUpInside)
            button.layer.allowsGroupBlending = false
            view.addSubview(button)
            lyricsButton = button
        }
        if queueButton == nil {
            var configuration = UIButton.Configuration.plain()
            configuration.baseForegroundColor = UIColor.label
            configuration.image = UIImage(systemName: "list.bullet")
            configuration.preferredSymbolConfigurationForImage = symbol
            let button = UIButton(configuration: configuration)
            button.isPointerInteractionEnabled = true
            button.addAction(UIAction { [weak self] _ in
                guard let self else { return }
                Self.source?.didTapQueueButton(self)
            }, for: .touchUpInside)
            button.layer.allowsGroupBlending = false
            view.addSubview(button)
            queueButton = button
        }
    }

    // 0x10003a98c
    func layoutBottomPlayerSubviews() {
        let mode = contentMode.rawValue
        let isRTL = view.effectiveUserInterfaceLayoutDirection == .rightToLeft
        var rect = view.bounds.musicNPInset(by: view.directionalLayoutMargins, isRightToLeft: isRTL)

        var row: [UIView] = [shuffleButton]
        if let reverseButton { row.append(reverseButton) }
        if let playPauseButton { row.append(playPauseButton) }
        if let skipButton { row.append(skipButton) }
        row.append(repeatButton)

        var elementSize: CGFloat
        var advancesOrigin: Bool
        var anchorsToMaxX: Bool
        let mediaRemote = Self.source?.isMediaRemoteEnabled ?? false
        if !mediaRemote || mode > 1 {
            elementSize = mode < 2 ? 32.0 : 36.0
        } else {
            if let routeButton { row.append(routeButton) }
            elementSize = 32.0
        }
        if isRTL {
            anchorsToMaxX = false
            advancesOrigin = true
        } else {
            row.reverse()
            anchorsToMaxX = true
            advancesOrigin = false
        }

        let rowGap: CGFloat = mode > 1 ? 8.0 : 12.0
        for element in row {
            var size = elementSize
            if element === routeButton {
                size = element.sizeThatFits(rect.size).width
            }
            let x = anchorsToMaxX ? rect.maxX - size : rect.minX
            element.frame = CGRect(x: x, y: 0, width: size, height: size).musicNPCenteredVertically(in: view)
            if element.alpha > 0 {
                var step = size
                if element !== row.last { step = rowGap + size }
                rect.size.width -= step
                if advancesOrigin { rect.origin.x += step }
            }
        }

        if let skipButton, let playPauseButton, skipButton.alpha == 0 {
            let side: CGFloat = mode > 1 ? 36.0 : 32.0
            skipButton.frame = CGRect(x: playPauseButton.frame.maxX + rowGap, y: 0, width: side, height: side)
                .musicNPCenteredVertically(in: view)
        }

        let trailing: [UIButton] = [queueButton, lyricsButton, contextMenuButton]
            .compactMap { $0 }
            .filter { $0.alpha > 0 }
        for (index, button) in trailing.enumerated() {
            let side: CGFloat = mode < 3 ? 42.0 : 48.0
            let x = isRTL ? rect.minX : rect.maxX - side
            button.frame = CGRect(x: x, y: 0, width: side, height: side).musicNPCenteredVertically(in: view)
            let isLast = index == trailing.count - 1
            let advance: CGFloat = (isLast && mode <= 2) ? 42.0 : 48.0
            rect.size.width -= advance
            if isRTL { rect.origin.x += advance }
        }

        let verticalInset: CGFloat = mode > 2 ? 1.0 : 6.0
        let artworkGap: CGFloat = mode > 1 ? 10.0 : 2.0
        let side = rect.height - verticalInset * 2
        let artworkX = isRTL ? rect.maxX - artworkGap - side : rect.minX + artworkGap
        artworkFrame = CGRect(x: artworkX, y: verticalInset + rect.minY, width: side, height: side)
        if let artworkView, artworkView.superview === view {
            artworkView.frame = artworkFrame
        }
        if !isRTL { rect.origin.x += artworkGap + side }
        rect.size.width -= artworkGap + side

        let sharedVisible = sharedListeningParticipantsLabel.map { !$0.isHidden } ?? false
        let routeVisible = !(routeLabel?.isHidden ?? true)
        guard let stack = nowPlayingItemStackView else { return }
        if !routeVisible && !sharedVisible {
            stack.frame = rect
            return
        }

        let stackHeight = stack.intrinsicContentSize.height
        var labelsHeight: CGFloat = 0
        var labelX = rect.minX + 8.0
        var labelWidth = rect.width - 8.0
        let gap = Self.source?.sharedListeningLabelGap ?? 0

        var sharedSize = CGSize.zero
        if let shared = sharedListeningParticipantsLabel, !shared.isHidden {
            sharedSize = shared.sizeThatFits(CGSize(width: rect.width, height: shared.intrinsicContentSize.height))
            labelsHeight = max(labelsHeight, sharedSize.height)
            labelWidth -= sharedSize.width + gap
            labelX += sharedSize.width + gap
        }
        var routeSize = CGSize.zero
        if let label = routeLabel, !label.isHidden {
            routeSize = label.sizeThatFits(CGSize(width: rect.width, height: label.intrinsicContentSize.height))
            labelsHeight = max(labelsHeight, routeSize.height)
        }

        let total = CGRect(x: rect.minX, y: 0, width: rect.width, height: stackHeight + labelsHeight)
            .musicNPCenteredVertically(in: view)
        let scale = traitCollection.displayScale
        let band = CGRect(x: total.minX, y: total.minY, width: total.width, height: labelsHeight)

        if let shared = sharedListeningParticipantsLabel, !shared.isHidden {
            let x = isRTL ? rect.maxX - sharedSize.width - 8.0 : rect.minX + 8.0
            shared.frame = CGRect(x: x, y: band.minY, width: sharedSize.width, height: sharedSize.height)
                .musicNPCenteredVertically(inBounds: band, scale: scale)
        }
        if let label = routeLabel, !label.isHidden {
            let ltr = CGRect(x: labelX, y: band.minY, width: min(routeSize.width, max(labelWidth, 0)), height: routeSize.height)
            label.frame = ltr.musicNPApplyingLayoutDirection(in: view)
                .musicNPCenteredVertically(inBounds: band, scale: scale)
        }
        stack.frame = CGRect(x: total.minX, y: total.minY + labelsHeight, width: rect.width, height: stackHeight)
    }
}

private extension UIFont {
    func withWeight(_ weight: UIFont.Weight) -> UIFont {
        UIFont.systemFont(ofSize: pointSize, weight: weight)
    }
}
