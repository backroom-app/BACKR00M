import UIKit

@MainActor
protocol MusicNPControlsLayoutSource: AnyObject {
    func controlsSafeAreaBarRegions(of view: UIView) -> (top: CGRect, bottom: CGRect)
    func controlsLayoutFrames(specs: MusicNPNowPlayingControlsSpecs, controls: MusicNPMusicNowPlayingControlsViewController) -> MusicNPNowPlayingControlsLayoutFrames?
    func controlsContentLayoutGuideDidChange(_ guide: UILayoutGuide, controls: MusicNPMusicNowPlayingControlsViewController)
    func controlsDidApplyLayout(controls: MusicNPMusicNowPlayingControlsViewController)
    func controlsCollapsedModeDidChange(controls: MusicNPMusicNowPlayingControlsViewController)
    func controlsSplaweArtworkEnabled() -> Bool
    func controlsSetSplaweArtwork(artworkFrame: CGRect, artworkAvailableArea: CGRect, controls: MusicNPMusicNowPlayingControlsViewController)
    func controlsTitleColor(_ traits: UITraitCollection) -> UIColor?
    func controlsSubtitleColor() -> UIColor?
}

struct MusicNPNowPlayingControlsSpecs: Equatable {
    var values: [CGFloat]
    var titleFont: UIFont
    var subtitleFont: UIFont

    subscript(_ index: Int) -> CGFloat { values[index] }

    static let DAT_10110d660: [CGFloat] = [32.0, 38.0, 78.0, 52.0]

    static func seconds(_ value: Int) -> CGFloat { CGFloat(value) }

    static func preferredFont(_ style: UIFont.TextStyle, maximumContentSizeCategory: UIContentSizeCategory, traits: UITraitCollection) -> UIFont {
        let current = traits.preferredContentSizeCategory
        let category = current > maximumContentSizeCategory ? maximumContentSizeCategory : current
        return UIFont.preferredFont(forTextStyle: style, compatibleWith: UITraitCollection(preferredContentSizeCategory: category))
    }

    // 0x1005c4cb4
    @MainActor
    static func make(bounds: CGRect, safeAreaInsets: UIEdgeInsets, layoutType: UInt8, topBarRegion: CGRect, bottomBarRegion: CGRect, traitCollection: UITraitCollection) -> MusicNPNowPlayingControlsSpecs {
        let s24 = seconds(0x18)
        let s38 = seconds(0x26)
        let s266 = seconds(0x10a)
        let s72 = seconds(0x48)
        let s230 = seconds(0xe6)
        let s8 = seconds(8)
        let s2 = seconds(2)
        let s4 = seconds(4)
        let s48 = seconds(0x30)
        let s41 = seconds(0x29)
        let s35 = seconds(0x23)
        let s44 = seconds(0x2c)
        let s10 = seconds(10)
        let s16 = seconds(0x10)
        let s66 = seconds(0x42)
        let headline = preferredFont(.headline, maximumContentSizeCategory: .extraExtraExtraLarge, traits: UITraitCollection.current)
        let subheadline = preferredFont(.subheadline, maximumContentSizeCategory: .extraExtraExtraLarge, traits: UITraitCollection.current)
        let height = bounds.height
        let top = safeAreaInsets.top
        let left = safeAreaInsets.left
        let bottom = safeAreaInsets.bottom
        let right = safeAreaInsets.right
        var l140: CGFloat
        var l148: CGFloat
        var l150: CGFloat
        var l158: CGFloat
        var l160: CGFloat
        var l168: CGFloat
        var l170: CGFloat
        var l178: CGFloat
        var d7: CGFloat
        switch layoutType {
        case 0:
            l140 = top <= 20.0 ? 12.0 : 7.0
            l170 = height <= 754.0 ? 32.0 : 40.0
            l150 = bottom != 0.0 ? 6.0 : 2.0
            l158 = 22.0
            l160 = 13.0
            l168 = 36.0
            l178 = 110.0
            l148 = 32.0
            d7 = 200.0
        case 1:
            l150 = bottom != 0.0 ? 6.0 : 2.0
            l158 = 23.0
            l140 = 7.0
            l160 = 12.0
            l148 = 32.0
            l168 = 86.0
            l178 = 95.0
            l170 = 40.0
            d7 = 140.0
        case 2:
            l140 = 12.0
            l150 = 6.0
            l160 = 14.0
            l158 = 36.0
            l170 = 40.0
            l168 = 50.0
            l178 = 130.0
            l148 = 32.0
            d7 = 200.0
        default:
            l140 = 12.0
            l150 = 6.0
            l160 = 14.0
            l148 = 25.0
            l158 = 16.0
            l168 = 32.0
            l178 = 110.0
            l170 = 40.0
            d7 = 140.0
        }
        let isAccessibility = traitCollection.preferredContentSizeCategory.isAccessibilityCategory
        let s14 = seconds(0xe)
        let topMinY = topBarRegion.minY
        var leading = DAT_10110d660[Int(min(layoutType, 3))]
        if leading < left {
            leading = left
        }
        let maxY = bounds.maxY
        let bottomMaxY = bottomBarRegion.maxY
        var trailing: CGFloat
        if layoutType == 1 {
            leading = left <= 0.0 ? 38.0 : left + s14
            trailing = 0.0 < right ? right + s14 : 38.0
        } else {
            trailing = layoutType == 0 ? 32.0 : (layoutType == 2 ? 78.0 : 52.0)
            if trailing < right {
                trailing = right
            }
        }
        var v = [CGFloat](repeating: 0.0, count: 50)
        v[0] = max(8.0, topMinY)
        v[1] = leading
        v[2] = max(8.0, maxY - bottomMaxY)
        v[3] = trailing
        v[4] = 0.0
        v[5] = 24.0
        v[6] = 0.0
        v[7] = 24.0
        v[8] = 0.0
        v[9] = 12.0
        v[10] = 0.0
        v[11] = 12.0
        v[12] = s24
        v[13] = s38
        v[14] = s266
        v[15] = s72
        v[16] = s230
        v[17] = isAccessibility ? 33.0 : 20.0
        v[18] = 60.0
        v[19] = 4.0
        v[20] = 32.0
        v[21] = 32.0
        v[22] = 20.0
        v[23] = 2.0
        v[24] = 32.0
        v[25] = 32.0
        v[26] = d7
        v[27] = l178
        v[28] = isAccessibility ? 50.0 : l170
        v[29] = s8
        v[30] = s2
        v[31] = s4
        v[32] = l160
        v[33] = s48
        v[34] = 9.0
        v[35] = s41
        v[36] = l150
        v[37] = 17.0
        v[38] = s35
        v[39] = l168
        v[40] = l140
        v[41] = l158
        v[42] = s44
        v[43] = s10
        v[44] = s16
        v[45] = l148
        v[46] = s4
        v[47] = s66
        v[48] = s16
        v[49] = s16
        return MusicNPNowPlayingControlsSpecs(values: v, titleFont: headline, subtitleFont: subheadline)
    }

    // 0x1005c42fc
    @MainActor
    static func makeDefault() -> MusicNPNowPlayingControlsSpecs {
        make(bounds: .zero, safeAreaInsets: .zero, layoutType: 0, topBarRegion: .zero, bottomBarRegion: .zero, traitCollection: UITraitCollection.current)
    }
}

struct MusicNPNowPlayingControlsLayoutFrames {
    var layoutMargins: NSDirectionalEdgeInsets = .zero
    var shouldUseCollapsedModeInCompactExtended: Bool = false
    var grabberViewFrame: CGRect = .zero
    var dismissButtonFrame: CGRect = .zero
    var contextSystemButtonFrame: CGRect = .zero
    var favoriteSystemButtonFrame: CGRect = .zero
    var reactionButtonFrame: CGRect = .zero
    var timeControlFrame: CGRect = .zero
    var volumeSliderFrame: CGRect = .zero
    var lyricsButtonFrame: CGRect = .zero
    var queueButtonFrame: CGRect = .zero
    var queueModeBadgeViewFrame: CGRect = .zero
    var routeSharePlayTogetherControlFrame: CGRect = .zero
    var routeLabelFrame: CGRect = .zero
    var contentLayoutGuideFrame: CGRect = .zero
    var playingItemAudioTraitButtonFrame: CGRect = .zero
    var smartTransitionIndicatorViewFrame: CGRect = .zero
    var smartTransitionIndicatorViewIsHidden: Bool = false
    var singIndicatorViewFrame: CGRect = .zero
    var singIndicatorViewIsHidden: Bool = false
    var playPauseStopButtonFrame: CGRect = .zero
    var leftButtonFrame: CGRect = .zero
    var rightButtonFrame: CGRect = .zero
    var shuffleButtonFrame: CGRect = .zero
    var repeatButtonFrame: CGRect = .zero
    var titlesStackViewFrame: CGRect = .zero
    var attributionViewFrame: CGRect = .zero
    var attributionViewIsHidden: Bool = false
    var artworkViewFrame: CGRect = .zero
    var splaweArtworkViewFrame: CGRect = .zero
    var artworkAvailableArea: CGRect = .zero
    var artworkFrame: CGRect = .zero
}

extension MusicNPMusicNowPlayingControlsViewController {
    static var controlsLayoutSource: (any MusicNPControlsLayoutSource)?

    static let DAT_1010f7c00: [CGFloat] = [32.0, 38.0, 78.0, 52.0]

    // 0x1001a25ac
    func setSpecs(_ newSpecs: MusicNPNowPlayingControlsSpecs) {
        let old = specs
        specs = newSpecs
        if old != newSpecs && specsUpdateRequiresLayout {
            view.setNeedsLayout()
        }
    }

    func musicNP_applyLayoutFrame(_ frame: CGRect, to target: UIView?) {
        guard let target else { return }
        if frozenViews.contains(target) { return }
        target.musicNP_untransformedFrame = frame
    }

    // 0x1001a6930
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let requiresLayout = specsUpdateRequiresLayout
        specsUpdateRequiresLayout = false
        let layoutType = currentLayoutType.rawValue
        let source = Self.controlsLayoutSource
        let regions = source?.controlsSafeAreaBarRegions(of: view) ?? (top: .zero, bottom: .zero)
        setSpecs(MusicNPNowPlayingControlsSpecs.make(
            bounds: view.bounds,
            safeAreaInsets: view.safeAreaInsets,
            layoutType: layoutType,
            topBarRegion: regions.top,
            bottomBarRegion: regions.bottom,
            traitCollection: traitCollection))
        let container: UIView? = mainContainerView
        container?.frame = view.bounds
        let computed: MusicNPNowPlayingControlsLayoutFrames?
        if let pending = pendingLayoutFrames {
            computed = pending
        } else {
            computed = source?.controlsLayoutFrames(specs: specs, controls: self)
        }
        pendingLayoutFrames = nil
        guard let frames = computed else {
            specsUpdateRequiresLayout = requiresLayout
            return
        }
        view.directionalLayoutMargins = frames.layoutMargins
        musicNP_applyLayoutFrame(frames.grabberViewFrame, to: grabberView)
        musicNP_applyLayoutFrame(frames.dismissButtonFrame, to: dismissButton)
        musicNP_applyLayoutFrame(frames.contextSystemButtonFrame, to: contextSystemButton)
        musicNP_applyLayoutFrame(frames.favoriteSystemButtonFrame, to: favoriteSystemButton)
        musicNP_applyLayoutFrame(frames.reactionButtonFrame, to: reactionButton)
        musicNP_applyLayoutFrame(frames.timeControlFrame, to: timeControl)
        musicNP_applyLayoutFrame(frames.volumeSliderFrame, to: volumeSlider)
        musicNP_applyLayoutFrame(frames.lyricsButtonFrame, to: lyricsButton)
        musicNP_applyLayoutFrame(frames.queueButtonFrame, to: queueButton)
        musicNP_applyLayoutFrame(frames.queueModeBadgeViewFrame, to: queueModeBadgeView)
        musicNP_applyLayoutFrame(frames.routeSharePlayTogetherControlFrame, to: routeSharePlayTogetherControl)
        musicNP_applyLayoutFrame(frames.routeLabelFrame, to: routeLabel)
        musicNP_applyLayoutFrame(frames.playingItemAudioTraitButtonFrame, to: playingItemAudioTraitButton)
        if !frames.smartTransitionIndicatorViewIsHidden {
            musicNP_applyLayoutFrame(frames.smartTransitionIndicatorViewFrame, to: smartTransitionIndicatorView)
        }
        if !frames.singIndicatorViewIsHidden {
            musicNP_applyLayoutFrame(frames.singIndicatorViewFrame, to: singIndicatorView)
        }
        musicNP_applyLayoutFrame(frames.playPauseStopButtonFrame, to: playPauseStopButton)
        musicNP_applyLayoutFrame(frames.leftButtonFrame, to: leftButton)
        musicNP_applyLayoutFrame(frames.rightButtonFrame, to: rightButton)
        musicNP_applyLayoutFrame(frames.repeatButtonFrame, to: repeatButton)
        musicNP_applyLayoutFrame(frames.shuffleButtonFrame, to: shuffleButton)
        musicNP_applyLayoutFrame(frames.titlesStackViewFrame, to: titlesStackView)
        if !frames.attributionViewIsHidden {
            musicNP_applyLayoutFrame(frames.attributionViewFrame, to: attributionView)
        }
        let artwork: MusicNPNowPlayingContentView? = artworkView
        if let artwork, !artwork.isBeingDonated, !deferArtworkModeUpdates {
            musicNP_applyLayoutFrame(frames.artworkViewFrame, to: artwork)
        }
        let artworkPlaceholder: UIView? = artworkLayoutGuidePlaceholderView
        artworkPlaceholder?.frame = frames.artworkFrame
        let outgoing: UIView? = outgoingArtwork
        if let outgoing {
            if let superview = outgoing.superview, superview != view {
                musicNP_applyLayoutFrame(superview.convert(frames.artworkFrame, from: view), to: outgoing)
            } else {
                musicNP_applyLayoutFrame(frames.artworkFrame, to: outgoing)
            }
        }
        let lyrics: UIView? = lyricsButton
        lyrics?.cornerConfiguration = .capsule(maximumRadius: nil)
        let queue: UIView? = queueButton
        queue?.cornerConfiguration = .capsule(maximumRadius: nil)
        let contentPlaceholder: UIView? = contentLayoutGuidePlaceholderView
        if let contentPlaceholder, !contentPlaceholder.frame.equalTo(frames.contentLayoutGuideFrame) {
            contentPlaceholder.frame = frames.contentLayoutGuideFrame
            source?.controlsContentLayoutGuideDidChange(contentLayoutGuide, controls: self)
        }
        let wasCollapsed = shouldUseCollapsedModeInCompactExtended
        shouldUseCollapsedModeInCompactExtended = frames.shouldUseCollapsedModeInCompactExtended
        source?.controlsDidApplyLayout(controls: self)
        if frames.shouldUseCollapsedModeInCompactExtended != wasCollapsed {
            source?.controlsCollapsedModeDidChange(controls: self)
        }
        if source?.controlsSplaweArtworkEnabled() == true {
            musicNP_applyLayoutFrame(frames.splaweArtworkViewFrame, to: splaweArtworkView)
            source?.controlsSetSplaweArtwork(artworkFrame: frames.artworkFrame, artworkAvailableArea: frames.artworkAvailableArea, controls: self)
        }
        specsUpdateRequiresLayout = requiresLayout
    }

    // 0x1001b4994
    func updateTopViewsTransform() {
        let titles: UIView? = titlesStackView
        let titlesInView = titles?.superview.map { $0 == view } ?? false
        let artwork: UIView? = artworkView
        let artworkInView = artwork?.superview.map { $0 == view } ?? false
        if titlesInView && artworkInView { return }
        let table = Self.DAT_1010f7c00
        let index = Int(min(currentLayoutType.rawValue, 3))
        let placeholder: UIView? = contentLayoutGuidePlaceholderView
        let height = placeholder?.frame.height ?? 0.0
        let lower = -specs[15] - table[index]
        var offset = artworkTopOffset ?? 0.0
        if offset < lower {
            offset = lower
        }
        if height < offset {
            offset = height
        }
        if !titlesInView {
            let views: [UIView?] = [titlesStackView, attributionView, reactionButton, favoriteSystemButton, contextSystemButton]
            for item in views {
                item?.transform = CGAffineTransform(translationX: 0.0, y: offset)
            }
        }
        if !artworkInView {
            artwork?.transform = CGAffineTransform(translationX: 0.0, y: offset)
        }
    }

    // 0x1001b33e8
    func makeTitlesStackView() -> MusicNPTrackTitleStackView {
        let source = Self.controlsLayoutSource
        let fadeInsets = NSDirectionalEdgeInsets(top: specs[4], leading: specs[5], bottom: specs[6], trailing: specs[7])
        let titleFont = UIFont.preferredFont(forTextStyle: .headline)
        let titleColor = source?.controlsTitleColor(traitCollection) ?? UIColor.label
        let titleAttributes = MusicNPTrackTitleStackViewLabel.Attributes(
            font: titleFont,
            color: titleColor,
            isHidden: false,
            marquee: .init(isEnabled: true, contentGap: 32.0, fadeInsets: fadeInsets),
            action: nil)
        let subtitleFont = UIFont.preferredFont(forTextStyle: .subheadline)
        let subtitleColor = source?.controlsSubtitleColor() ?? UIColor.secondaryLabel
        let subtitleAttributes = MusicNPTrackTitleStackViewLabel.Attributes(
            font: subtitleFont,
            color: subtitleColor,
            isHidden: false,
            marquee: .init(isEnabled: true, contentGap: 32.0, fadeInsets: fadeInsets),
            action: .init(primary: nil, menu: nil, disabledColor: UIColor.secondaryLabel))
        return MusicNPTrackTitleStackView(titleAttributes: titleAttributes, subtitleAttributes: subtitleAttributes)
    }
}
