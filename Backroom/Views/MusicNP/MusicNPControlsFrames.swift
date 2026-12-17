import UIKit

@MainActor
protocol MusicNPControlsFramesSource: AnyObject {
    func controlsSafeAreaBarLeftRegion(of view: UIView) -> CGRect
    func controlsBodyLeading(of font: UIFont) -> CGFloat
}

extension CGRect {
    fileprivate func musicNPFrames_centering(along axes: UIAxis, bounds: CGRect, scale: CGFloat) -> CGRect {
        func rounded(_ value: CGFloat) -> CGFloat {
            scale > 0.0 ? (value * scale).rounded() / scale : value.rounded()
        }
        var origin = self.origin
        if axes.contains(.horizontal) { origin.x = rounded(bounds.midX - width * 0.5) }
        if axes.contains(.vertical) { origin.y = rounded(bounds.midY - height * 0.5) }
        return CGRect(origin: origin, size: size)
    }

    fileprivate func musicNPFrames_centering(along axes: UIAxis, in view: UIView) -> CGRect {
        musicNPFrames_centering(along: axes, bounds: view.bounds, scale: view.traitCollection.displayScale)
    }

    @MainActor fileprivate func musicNPFrames_applyingLayoutDirection(in view: UIView) -> CGRect {
        MusicNPTrackTitleStackView.musicNP_applyingLayoutDirection(self, in: view)
    }
}

extension UIEdgeInsets {
    fileprivate init(musicNPFramesEdges edges: UIRectEdge, inset: CGFloat) {
        self.init(
            top: edges.contains(.top) ? inset : 0.0,
            left: edges.contains(.left) ? inset : 0.0,
            bottom: edges.contains(.bottom) ? inset : 0.0,
            right: edges.contains(.right) ? inset : 0.0)
    }
}

extension MusicNPMusicNowPlayingControlsViewController {
    static var controlsFramesSource: (any MusicNPControlsFramesSource)?

    // 0x1001a27a8
    func controlsLayoutFrames(specs: MusicNPNowPlayingControlsSpecs) -> MusicNPNowPlayingControlsLayoutFrames {
        let layoutType = currentLayoutType.rawValue
        let mode = self.mode
        let rtl = view.effectiveUserInterfaceLayoutDirection == .rightToLeft
        let scale = traitCollection.displayScale
        let table = Self.DAT_1010f7c00[Int(min(layoutType, 3))]
        let margins = UIEdgeInsets(top: specs[0], left: specs[1], bottom: specs[2], right: specs[3])
        var content = view.bounds.inset(by: margins)
        let grabber = CGRect(x: 0.0, y: content.minY + specs[40], width: specs[18], height: specs[19])
            .musicNPFrames_centering(along: .horizontal, in: view)
        let dismissInsets = UIEdgeInsets(musicNPFramesEdges: .all, inset: -specs[41])
        let grabberHit = grabber.inset(by: UIEdgeInsets(musicNPFramesEdges: .bottom, inset: -specs[41]))
        let leftRegion = Self.controlsFramesSource?.controlsSafeAreaBarLeftRegion(of: specsReferenceView()) ?? .zero
        var contentTop = grabberHit.maxY
        if contentTop < leftRegion.minY {
            contentTop = leftRegion.minY
        }
        content = content.inset(by: UIEdgeInsets(musicNPFramesEdges: .top, inset: contentTop - content.minY))
        var playSize = specs[28]
        var playGap = specs[47]
        let viewFrame = view.frame
        let isTall = 600.0 < viewFrame.height
        let isNarrow = viewFrame.width / viewFrame.height < 2.0

        var textArea: CGRect
        var textWidth: CGFloat
        var artworkFrame: CGRect
        switch layoutType {
        case 0, 2:
            let width = content.width
            var artworkY = content.minY
            let artworkSize: CGSize
            if layoutType == 0 {
                artworkSize = CGSize(width: width + specs[29] + specs[29], height: width + specs[29] + specs[29])
            } else {
                artworkY = grabberHit.maxY
                if artworkY < content.minY {
                    artworkY = content.minY
                }
                artworkSize = CGSize(width: width, height: width)
            }
            let artworkMaxY = CGRect(origin: CGPoint(x: 0.0, y: artworkY), size: artworkSize).maxY
            textArea = CGRect(x: content.minX, y: artworkMaxY, width: width, height: content.height - artworkMaxY)
            artworkFrame = CGRect(origin: CGPoint(x: 0.0, y: artworkY), size: artworkSize)
            textWidth = width
        case 1:
            let minY = content.minY
            var available: CGRect
            var reserved: CGFloat
            if isNarrow || isTall {
                let bottom = (content.maxY - specs[32]) - specs[13]
                available = CGRect(x: 0.0, y: grabber.maxY, width: 0.0, height: bottom - grabber.maxY)
                reserved = specs[41] + (view.frame.height - bottom)
            } else {
                available = view.bounds
                reserved = minY
            }
            var side = (view.frame.height - minY) - reserved
            let minX = content.minX
            let usable = content.width - specs[33]
            var lower = usable * 0.5
            var upper = usable * 0.5
            if side <= usable - side {
                lower = side
                upper = usable - side
            }
            textWidth = specs[16]
            side = usable - textWidth
            if textWidth <= upper {
                side = lower
                textWidth = upper
            }
            let fits = playSize * 3.0 + playGap + playGap <= textWidth
            let gap = fits ? playGap : 40.0
            let size = fits ? playSize : 34.0
            let artworkSize = CGSize(width: side, height: side)
            let textX = specs[33] + CGRect(origin: CGPoint(x: minX, y: minY), size: artworkSize).maxX
            let contentHeight = content.height
            let artworkMaxY = CGRect(origin: CGPoint(x: minX, y: minY), size: artworkSize).maxY
            let artworkX = (textX - table) - artworkSize.width
            let centered = CGRect(origin: CGPoint(x: artworkX, y: minY), size: artworkSize)
                .musicNPFrames_centering(along: .vertical, bounds: available, scale: scale)
            artworkFrame = centered.musicNPFrames_applyingLayoutDirection(in: view)
            textArea = CGRect(x: textX, y: centered.minY + specs[43], width: textWidth, height: contentHeight - artworkMaxY)
                .musicNPFrames_applyingLayoutDirection(in: view)
            playGap = gap
            playSize = size
        default:
            textWidth = content.width - (view.frame.width - grabber.minX)
            let artworkY = content.minY
            let artworkSize = CGSize(width: textWidth, height: textWidth)
            let artworkMaxY = CGRect(origin: CGPoint(x: 0.0, y: artworkY), size: artworkSize).maxY
            let rect = CGRect(x: content.minX, y: artworkMaxY, width: textWidth, height: content.height - artworkMaxY)
            if mode == 4 {
                textArea = rect.musicNPFrames_applyingLayoutDirection(in: view)
            } else {
                textArea = rect.musicNPFrames_centering(along: .horizontal, in: view)
            }
            artworkFrame = CGRect(origin: CGPoint(x: 0.0, y: artworkY), size: artworkSize)
        }
        let textAreaHeight = textArea.height

        let titles = titlesStackView
        titles.titleAttributes.font = UIFont.systemFont(ofSize: specs[17], weight: .semibold)
        titles.subtitleAttributes.font = UIFont.systemFont(ofSize: specs[17], weight: .regular)
        let titlesHeight = titles.sizeThatFits(view.frame.size).height
        if mode == 1 || mode == 2 {
            titles.titleAttributes.font = specs.titleFont
            titles.subtitleAttributes.font = specs.subtitleFont
        }
        if layoutType != 1 {
            artworkFrame = artworkFrame.musicNPFrames_centering(along: .horizontal, bounds: textArea, scale: scale)
        }

        let candidates: [UIControl?] = [contextSystemButton, favoriteSystemButton, reactionButton]
        let visible = candidates.compactMap { $0 }.filter { !$0.isHidden }
        var region = textArea
        var contextFrame = CGRect.zero
        var favoriteFrame = CGRect.zero
        var reactionFrame = CGRect.zero
        let buttonWidth = specs[20]
        let buttonHeight = specs[21]
        for (index, button) in visible.enumerated() {
            let spacing = index > 0 ? specs[44] : 0.0
            let x: CGFloat
            if rtl {
                x = spacing + region.minX
                region.origin.x = buttonWidth + x
            } else {
                x = (region.maxX - buttonWidth) - spacing
            }
            region.size.width -= buttonWidth + spacing
            if button == contextSystemButton {
                contextFrame = CGRect(x: x, y: 0.0, width: buttonWidth, height: buttonHeight)
            } else if button == favoriteSystemButton {
                favoriteFrame = CGRect(x: x, y: 0.0, width: buttonWidth, height: buttonHeight)
            } else if let reactionButton, button == reactionButton {
                reactionFrame = CGRect(x: x, y: 0.0, width: buttonWidth, height: buttonHeight)
            }
        }
        var titlesFrame: CGRect
        if rtl {
            titlesFrame = CGRect(x: region.minX, y: 0.0, width: region.width + specs[5], height: titlesHeight)
        } else {
            let trailing = visible.isEmpty ? 0.0 : specs[46]
            titlesFrame = CGRect(x: region.minX - specs[5], y: 0.0, width: (region.width - trailing) + specs[5], height: titlesHeight)
        }

        let fittingSize = CGSize(width: textArea.width, height: textArea.height)
        let timeHeight = timeControl.systemLayoutSizeFitting(fittingSize).height
        let volumeHeight = volumeSlider?.systemLayoutSizeFitting(fittingSize).height ?? 0.0
        let trackTop = MusicNPPlayerTimeControl.trackLayoutGuideTop
        let barHeight = MusicNPSliderView.Specs.barHeight
        var timeFrame = CGRect.zero
        var trackFrame = CGRect.zero
        var rowTop: CGFloat = 0.0
        var bottomRow = CGRect.zero
        var buttonSize = specs[13]
        var lyricsOrigin = CGPoint.zero
        var queueOrigin = CGPoint.zero
        var routeFrame = CGRect.zero
        var routeLabelFrame = CGRect.zero
        var collapsed = false

        func placeBottomRowCompactExtended() {
            let frame = view.frame
            if 600.0 < frame.height || frame.width / frame.height < 2.0 {
                collapsed = frame.width <= 800.0
            } else {
                collapsed = false
            }
            if isNarrow || isTall {
                let width = max(trackFrame.maxX, artworkFrame.maxX) - min(artworkFrame.minX, trackFrame.minX)
                bottomRow = CGRect(x: min(trackFrame.minX, artworkFrame.minX), y: bottomRow.minY, width: width, height: buttonSize)
            } else {
                bottomRow = CGRect(x: 0.0, y: bottomRow.minY, width: trackFrame.width, height: buttonSize)
                    .musicNPFrames_centering(along: .horizontal, bounds: textArea, scale: scale)
            }
        }

        func placeRoute() {
            lyricsOrigin = CGPoint(x: bottomRow.minX, y: bottomRow.minY)
            queueOrigin = CGPoint(x: bottomRow.maxX - buttonSize, y: bottomRow.minY)
            let routeSize = routeSharePlayTogetherControl.sizeThatFits(view.frame.size)
            routeFrame = CGRect(origin: .zero, size: routeSize)
                .musicNPFrames_centering(along: [.horizontal, .vertical], bounds: bottomRow, scale: scale)
            let labelMinX: CGFloat
            let labelMaxX: CGFloat
            if mode == 3 {
                labelMinX = routeFrame.minX
                labelMaxX = bottomRow.maxX
            } else {
                labelMinX = buttonSize + bottomRow.minX
                labelMaxX = bottomRow.maxX - buttonSize
            }
            let labelSize = routeLabel?.sizeThatFits(CGSize(width: labelMaxX - labelMinX, height: .infinity)) ?? .zero
            routeLabelFrame = CGRect(x: labelMinX, y: bottomRow.maxY + specs[36], width: labelSize.width, height: labelSize.height)
                .musicNPFrames_centering(along: .horizontal, bounds: routeFrame, scale: scale)
        }

        var spaceBelowTitles: CGFloat = 0.0
        if layoutType == 1 {
            let artworkHeight = artworkFrame.height
            if isNarrow || isTall {
                spaceBelowTitles = 40.0
                let font = titles.titleAttributes.font
                let bodyLeading = Self.controlsFramesSource?.controlsBodyLeading(of: font) ?? font.lineHeight
                let block = playSize + titlesHeight + 30.0 + barHeight + 40.0 + 40.0 + barHeight
                titlesFrame.origin.y = (artworkFrame.minY + (artworkHeight - block) * 0.5) - abs(bodyLeading - font.ascender) * 0.5
            } else {
                spaceBelowTitles = (artworkHeight - (specs[48] + playSize + titlesHeight + barHeight + barHeight + specs[13])) / 4.75
                titlesFrame.origin.y = artworkFrame.minY + spaceBelowTitles
            }
            let titlesMaxY = titlesFrame.maxY
            timeFrame = CGRect(x: 0.0, y: (titlesMaxY + spaceBelowTitles * 0.75) - trackTop, width: textWidth, height: timeHeight)
                .musicNPFrames_centering(along: .horizontal, bounds: textArea, scale: scale)
            trackFrame = CGRect(x: timeFrame.minX, y: trackTop + timeFrame.minY, width: timeFrame.width, height: barHeight)
            rowTop = spaceBelowTitles + playSize + spaceBelowTitles + trackFrame.maxY
            if isNarrow || isTall {
                buttonSize = specs[13]
                bottomRow = CGRect(x: 0.0, y: (content.maxY - specs[32]) - specs[13], width: specs[14], height: specs[13])
            } else {
                buttonSize = specs[13]
                bottomRow = CGRect(x: 0.0, y: artworkFrame.maxY - specs[13], width: 0.0, height: specs[13])
            }
            placeBottomRowCompactExtended()
            placeRoute()
        } else {
            titlesFrame.origin.y = artworkFrame.maxY + specs[42]
            let titlesMaxY = titlesFrame.maxY
            let gap = specs[45]
            timeFrame = CGRect(x: 0.0, y: (titlesMaxY + gap) - trackTop, width: textWidth, height: timeHeight)
                .musicNPFrames_centering(along: .horizontal, bounds: textArea, scale: scale)
            trackFrame = CGRect(x: timeFrame.minX, y: trackTop + timeFrame.minY, width: timeFrame.width, height: barHeight)
            buttonSize = specs[13]
            let rowY = (content.maxY - specs[32]) - specs[13]
            if layoutType != 3 {
                bottomRow = CGRect(x: 0.0, y: rowY, width: specs[14], height: specs[13])
                    .musicNPFrames_centering(along: .horizontal, bounds: textArea, scale: scale)
                collapsed = false
                placeRoute()
            } else {
                let routeSize = routeSharePlayTogetherControl.sizeThatFits(view.frame.size)
                let rowBounds = CGRect(x: 0.0, y: rowY, width: specs[14], height: buttonSize)
                routeFrame = CGRect(x: content.minX, y: 0.0, width: routeSize.width, height: routeSize.height)
                    .musicNPFrames_centering(along: .vertical, bounds: rowBounds, scale: scale)
                let labelGap = specs[49]
                let labelSize = routeLabel?.sizeThatFits(CGSize(width: grabber.minX - (routeFrame.maxX + labelGap), height: .infinity)) ?? .zero
                routeLabelFrame = CGRect(x: labelGap + routeFrame.maxX, y: 0.0, width: labelSize.width, height: labelSize.height)
                    .musicNPFrames_centering(along: .vertical, bounds: routeFrame, scale: scale)
                queueOrigin = CGPoint(x: content.maxX - buttonSize, y: rowBounds.minY)
                lyricsOrigin = CGPoint(x: (queueOrigin.x - labelGap) - buttonSize, y: rowBounds.minY)
                collapsed = false
                bottomRow = CGRect(x: 0.0, y: rowY, width: specs[14], height: buttonSize)
            }
        }
        let queueFrame = CGRect(origin: queueOrigin, size: CGSize(width: buttonSize, height: buttonSize))
        let badgeFrame = CGRect(x: queueFrame.maxX - specs[34], y: queueFrame.minY - specs[34], width: specs[22], height: specs[22])
        let lyricsFrame = CGRect(origin: lyricsOrigin, size: CGSize(width: buttonSize, height: buttonSize))
        if layoutType != 1 {
            rowTop = bottomRow.minY - specs[39]
        }
        var volumeTrackOffset: CGFloat = 0.0
        if let volumeSlider {
            volumeTrackOffset = CGRect(x: 0.0, y: 0.0, width: volumeSlider.frame.width, height: barHeight)
                .musicNPFrames_centering(along: .vertical, in: volumeSlider).minY
        }
        let volumeFrame = CGRect(x: 0.0, y: rowTop - volumeTrackOffset, width: timeFrame.width, height: volumeHeight)
            .musicNPFrames_centering(along: .horizontal, bounds: textArea, scale: scale)
        let volumeTrack = CGRect(x: volumeFrame.minX, y: volumeFrame.minY + (volumeFrame.height - barHeight) * 0.5, width: volumeFrame.width, height: barHeight)
        var transportTop = trackFrame.maxY
        var transportWidth = textArea.width
        var transportHeight = volumeTrack.minY - trackFrame.maxY
        titlesFrame.size.height = titlesHeight
        if layoutType != 1 {
            if specs[27] <= transportHeight {
                let maximum = specs[26]
                if maximum < transportHeight {
                    let volumeTop = volumeTrack.minY
                    let guide = timeControl.slider.trackLayoutGuide.layoutFrame
                    timeFrame.origin.y = (volumeTop - maximum) - guide.maxY
                    trackFrame = CGRect(x: timeFrame.minX, y: trackTop + timeFrame.minY, width: timeFrame.width, height: barHeight)
                    let gap = specs[45]
                    transportTop = trackFrame.maxY
                    transportWidth = textArea.width
                    transportHeight = volumeTrack.minY - trackFrame.maxY
                    let contentMinY = content.minY
                    titlesFrame.origin.y = (trackFrame.minY - gap) - titlesFrame.height
                    artworkFrame = artworkFrame.musicNPFrames_centering(
                        along: .vertical,
                        bounds: CGRect(x: 0.0, y: contentMinY, width: view.frame.width, height: titlesFrame.minY - contentMinY),
                        scale: scale)
                }
            } else {
                let shortfall = specs[27] - transportHeight
                trackFrame.origin.y -= shortfall
                let titlesGap = specs[38]
                if trackFrame.minY < artworkFrame.maxY + titlesHeight + titlesGap {
                    let side = artworkFrame.height - ((titlesHeight + titlesGap + artworkFrame.maxY) - trackFrame.minY)
                    artworkFrame = CGRect(x: artworkFrame.minX, y: artworkFrame.minY, width: side, height: side)
                        .musicNPFrames_centering(along: .horizontal, bounds: textArea, scale: scale)
                }
                timeFrame.origin.y -= shortfall
                transportTop -= shortfall
                transportHeight += shortfall
                let below = CGRect(x: 0.0, y: artworkFrame.maxY, width: artworkFrame.width, height: trackFrame.maxY - artworkFrame.maxY)
                titlesFrame = titlesFrame.musicNPFrames_centering(along: .vertical, bounds: below, scale: scale)
            }
        }
        let transportRow = CGRect(x: 0.0, y: transportTop, width: transportWidth, height: transportHeight)
        let playPauseFrame = CGRect(x: 0.0, y: 0.0, width: playSize, height: playSize)
            .musicNPFrames_centering(along: .horizontal, bounds: textArea, scale: scale)
            .musicNPFrames_centering(along: .vertical, bounds: transportRow, scale: scale)
        let leftFrame = CGRect(x: (playPauseFrame.minX - playGap) - playSize, y: 0.0, width: playSize, height: playSize)
            .musicNPFrames_centering(along: .vertical, bounds: transportRow, scale: scale)
        let rightFrame = CGRect(x: playGap + playPauseFrame.maxX, y: 0.0, width: playSize, height: playSize)
            .musicNPFrames_centering(along: .vertical, bounds: transportRow, scale: scale)
        let sideGap = specs[35]
        let sideWidth = specs[24]
        let sideHeight = specs[25]
        let outerLeftFrame = CGRect(x: (leftFrame.minX - sideGap) - sideWidth, y: 0.0, width: sideWidth, height: sideHeight)
            .musicNPFrames_centering(along: .vertical, bounds: transportRow, scale: scale)
        let outerRightFrame = CGRect(x: sideGap + rightFrame.maxX, y: 0.0, width: sideWidth, height: sideHeight)
            .musicNPFrames_centering(along: .vertical, bounds: transportRow, scale: scale)

        var contentMinY = content.minY
        let isCollapsedTitles: Bool
        if mode == 1 || mode == 2 || (mode == 3 && shouldUseCollapsedModeInCompactExtended) {
            let small = specs[15]
            let smallX = rtl ? content.maxX - small : content.minX
            let smallFrame = CGRect(x: smallX, y: contentMinY, width: small, height: small)
            var width = (content.width - textArea.width) + (region.width - smallFrame.width)
            if !rtl {
                titlesFrame.origin.x = smallFrame.maxX
                titlesFrame.origin.y = 0.0
                width = width - (visible.isEmpty ? 0.0 : specs[46])
                titlesFrame.size.height = titlesHeight
            }
            titlesFrame.size.width = width
            titlesFrame = titlesFrame.musicNPFrames_centering(along: .vertical, bounds: smallFrame, scale: scale)
            artworkFrame = smallFrame
            isCollapsedTitles = true
        } else if mode == 3 {
            titlesFrame.origin.y = artworkFrame.minY + specs[43]
            if !attributionView.isHidden {
                titlesFrame.origin.y += specs[31] + specs[12]
            }
            isCollapsedTitles = false
        } else {
            isCollapsedTitles = false
        }

        var contentGuideFrame: CGRect
        switch layoutType {
        case 1:
            var guideX: CGFloat = 0.0
            if !isCollapsedTitles {
                if !rtl {
                    guideX = artworkFrame.maxX
                }
                contentMinY = artworkFrame.minY + specs[43]
            }
            let guideWidth: CGFloat
            if !collapsed && rtl {
                guideWidth = artworkFrame.minX
            } else {
                guideWidth = view.frame.width - guideX
            }
            let guideBottom = areControlsHidden ? view.frame.height : lyricsFrame.minY
            contentGuideFrame = CGRect(x: guideX, y: contentMinY, width: guideWidth, height: guideBottom - contentMinY)
        case 0, 2:
            var guideY = grabberHit.maxY
            if guideY < content.minY {
                guideY = content.minY
            }
            if mode != 2 {
                guideY = guideY + specs[15]
            }
            let guideBottom = areControlsHidden ? view.frame.height : trackFrame.minY
            contentGuideFrame = CGRect(x: 0.0, y: guideY, width: view.frame.width, height: guideBottom - guideY)
        default:
            let guideTop = content.minY + specs[37]
            contentGuideFrame = CGRect(x: grabber.minX, y: guideTop, width: (view.frame.width - grabber.minX) + -52.0, height: lyricsFrame.maxY - guideTop)
                .musicNPFrames_applyingLayoutDirection(in: view)
        }

        let audioTraitSize = playingItemAudioTraitButton?.sizeThatFits(CGSize(width: textArea.width, height: textAreaHeight)) ?? .zero
        let elapsedFrame = view.convert(timeControl.elapsedTimeLabel.frame, from: timeControl)
        let audioTraitFrame: CGRect
        if !timeControl.timeObserver.isLiveContent {
            audioTraitFrame = CGRect(origin: .zero, size: audioTraitSize)
                .musicNPFrames_centering(along: .horizontal, bounds: timeFrame, scale: scale)
                .musicNPFrames_centering(along: .vertical, bounds: elapsedFrame, scale: scale)
        } else {
            let liveFrame = view.convert(timeControl.liveLabel.frame, from: timeControl)
            audioTraitFrame = CGRect(x: 0.0, y: liveFrame.maxY + 8.0, width: audioTraitSize.width, height: audioTraitSize.height)
                .musicNPFrames_centering(along: .horizontal, bounds: timeFrame, scale: scale)
        }
        let smartHidden = smartTransitionIndicatorView == nil
        var smartFrame = CGRect.zero
        if let smartTransitionIndicatorView {
            let size = smartTransitionIndicatorView.sizeThatFits(CGSize(width: textArea.width, height: textAreaHeight))
            smartFrame = CGRect(origin: .zero, size: size)
                .musicNPFrames_centering(along: .horizontal, bounds: timeFrame, scale: scale)
                .musicNPFrames_centering(along: .vertical, bounds: elapsedFrame, scale: scale)
        }
        let singHidden = singIndicatorView == nil
        var singFrame = CGRect.zero
        if let singIndicatorView {
            let size = singIndicatorView.sizeThatFits(CGSize(width: textArea.width, height: textAreaHeight))
            singFrame = CGRect(origin: .zero, size: size)
                .musicNPFrames_centering(along: .horizontal, bounds: timeFrame, scale: scale)
                .musicNPFrames_centering(along: .vertical, bounds: elapsedFrame, scale: scale)
        }

        let attributionHiddenAtStart = attributionView.isHidden
        var attributionHidden: Bool
        var attributionFrame = CGRect.zero
        if !attributionHiddenAtStart {
            let maxWidth = isCollapsedTitles ? content.width - artworkFrame.width : trackFrame.width
            let height = specs[12]
            let width = attributionView.sizeThatFits(CGSize(width: maxWidth, height: height)).width
            let extra = isCollapsedTitles ? 0.0 : specs[31]
            let inset = isCollapsedTitles ? specs[9] : specs[5]
            let x: CGFloat
            if rtl {
                x = ((titlesFrame.maxX - inset) - specs[30]) - width
            } else {
                x = (inset + titlesFrame.minX) - specs[30]
            }
            let y: CGFloat
            if currentLayoutType.rawValue == 1 && !isCollapsedTitles {
                y = (titlesFrame.minY - height) - specs[31]
            } else {
                let bounds: CGRect
                if isCollapsedTitles {
                    bounds = artworkFrame
                } else {
                    bounds = CGRect(x: 0.0, y: artworkFrame.maxY, width: 0.0, height: trackFrame.minY - artworkFrame.maxY)
                }
                let block = CGRect(x: 0.0, y: 0.0, width: 0.0, height: titlesHeight + height + extra)
                    .musicNPFrames_centering(along: .vertical, bounds: bounds, scale: scale)
                titlesFrame.origin.y += block.maxY - titlesFrame.maxY
                y = block.minY
            }
            attributionHidden = false
            attributionFrame = CGRect(x: x, y: y, width: width, height: height)
        } else {
            attributionHidden = true
        }

        var titlesShift = CGFloat(0)
        if let superview = titles.superview, superview != view {
            let converted = view.convert(titlesFrame, to: superview)
            titlesShift = titlesFrame.minX - converted.minX
            titlesFrame = converted
        }
        if let superview = attributionView.superview, superview != view {
            attributionFrame = view.convert(attributionHiddenAtStart ? .zero : attributionFrame, to: superview)
            attributionHidden = false
        }

        var artworkViewFrame = artworkFrame
        if let artworkView, !artworkView.isBeingDonated, !deferArtworkModeUpdates {
            if let superview = artworkView.superview, superview != view {
                artworkViewFrame = superview.convert(artworkFrame, from: view)
            } else if nowPlayingShouldShowMotionBackground, mode < 5, (1 << mode) & 0x19 != 0, !artworkView.pauseArtworkUpdates {
                artworkViewFrame = view.bounds
            }
        }

        let contextPlaced = contextFrame.musicNPFrames_centering(along: .vertical, bounds: titlesFrame, scale: scale)
        let favoritePlaced = favoriteFrame.musicNPFrames_centering(along: .vertical, bounds: titlesFrame, scale: scale)
        let reactionPlaced = reactionFrame.musicNPFrames_centering(along: .vertical, bounds: titlesFrame, scale: scale)
        let splaweEnabled = Self.controlsLayoutSource?.controlsSplaweArtworkEnabled() == true
        var splaweFrame = CGRect.zero
        if splaweEnabled {
            splaweFrame = view.bounds
        }
        var artworkAvailableArea = CGRect.zero
        if splaweEnabled {
            splaweArtworkView.frame = view.bounds
            let safe = view.safeAreaLayoutGuide.layoutFrame
            var bottom = (attributionHidden ? titlesFrame : attributionFrame).minY
            let minX: CGFloat
            let maxX: CGFloat
            let minY: CGFloat
            switch layoutType {
            case 1:
                minX = safe.minX
                maxX = contentGuideFrame.minX
                minY = safe.minY
                bottom = (isNarrow || isTall) ? bottomRow.minY : safe.maxY
            case 0, 2:
                minX = view.bounds.minX
                maxX = view.bounds.maxX
                minY = view.bounds.minY
            default:
                minX = timeFrame.minX
                maxX = timeFrame.maxX
                minY = safe.minY
            }
            artworkAvailableArea = CGRect(x: minX, y: minY, width: maxX - minX, height: bottom - minY)
        }

        var frames = MusicNPNowPlayingControlsLayoutFrames()
        frames.layoutMargins = NSDirectionalEdgeInsets(top: margins.top, leading: margins.left, bottom: margins.bottom, trailing: margins.right)
        frames.shouldUseCollapsedModeInCompactExtended = collapsed
        frames.grabberViewFrame = grabber
        frames.dismissButtonFrame = grabber.inset(by: dismissInsets)
        frames.contextSystemButtonFrame = CGRect(x: contextPlaced.minX - titlesShift, y: contextPlaced.minY, width: contextPlaced.width, height: contextPlaced.height)
        frames.favoriteSystemButtonFrame = CGRect(x: favoritePlaced.minX - titlesShift, y: favoritePlaced.minY, width: favoritePlaced.width, height: favoritePlaced.height)
        frames.reactionButtonFrame = CGRect(x: reactionPlaced.minX - titlesShift, y: reactionPlaced.minY, width: reactionPlaced.width, height: reactionPlaced.height)
        frames.timeControlFrame = timeFrame
        frames.volumeSliderFrame = volumeFrame
        frames.lyricsButtonFrame = lyricsFrame
        frames.queueButtonFrame = queueFrame
        frames.queueModeBadgeViewFrame = badgeFrame
        frames.routeSharePlayTogetherControlFrame = routeFrame
        frames.routeLabelFrame = routeLabelFrame
        frames.contentLayoutGuideFrame = contentGuideFrame
        frames.playingItemAudioTraitButtonFrame = audioTraitFrame
        frames.smartTransitionIndicatorViewFrame = smartFrame
        frames.smartTransitionIndicatorViewIsHidden = smartHidden
        frames.singIndicatorViewFrame = singFrame
        frames.singIndicatorViewIsHidden = singHidden
        frames.playPauseStopButtonFrame = playPauseFrame
        frames.leftButtonFrame = leftFrame
        frames.rightButtonFrame = rightFrame
        frames.shuffleButtonFrame = outerLeftFrame
        frames.repeatButtonFrame = outerRightFrame
        frames.titlesStackViewFrame = titlesFrame
        frames.attributionViewFrame = attributionFrame
        frames.attributionViewIsHidden = attributionHidden
        frames.artworkViewFrame = artworkViewFrame
        frames.splaweArtworkViewFrame = splaweFrame
        frames.artworkAvailableArea = artworkAvailableArea
        frames.artworkFrame = artworkFrame
        return frames
    }
}
