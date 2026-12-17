import Foundation

enum Design {
    enum Page {
        static let side: CGFloat = 20
        static let messageSide: CGFloat = 32
        static let sectionTop: CGFloat = 26
        static let barRoom: CGFloat = 60
    }

    enum List {
        static let side: CGFloat = 16
        static let boxGap: CGFloat = 10
        static let rowInset: CGFloat = 8
        static let boxCorner: CGFloat = 26
        static let rowSide: CGFloat = 20
        static let rowVertical: CGFloat = 8
        static let rowArt: CGFloat = 48
        static let artToText: CGFloat = 12
    }

    enum Control {
        static let tap: CGFloat = 44
        static let small: CGFloat = 32
    }

    enum Line {
        static let hairline: CGFloat = 1
    }

    enum Space {
        static let xxs: CGFloat = 2
        static let xs: CGFloat = 4
        static let s: CGFloat = 6
        static let m: CGFloat = 8
        static let ml: CGFloat = 10
        static let l: CGFloat = 12
        static let xl: CGFloat = 16
        static let xxl: CGFloat = 20
        static let xxxl: CGFloat = 24
    }

    enum Card {
        static let chipArt: CGFloat = 22
        static let recapArt: CGFloat = 64
        static let rowArt: CGFloat = 44
    }

    enum Corner {
        static let small: CGFloat = 6
        static let medium: CGFloat = 8
        static let large: CGFloat = 10
        static let card: CGFloat = 12
    }

    enum TextSize {
        static let caption2: CGFloat = 11
        static let caption: CGFloat = 12
        static let footnote: CGFloat = 13
        static let subheadline: CGFloat = 15
        static let callout: CGFloat = 16
        static let body: CGFloat = 17
        static let title3: CGFloat = 20
        static let title2: CGFloat = 22
        static let title: CGFloat = 28
        static let largeTitle: CGFloat = 34
    }

    enum Album {
        static let listBottomRoom: CGFloat = 160
        static let actionCircle: CGFloat = 48
        static let actionCircleGlyph: CGFloat = 19
        static let actionPillFont: CGFloat = 17.3
        static let actionPillHeight: CGFloat = 48
        static let actionPillWidth: CGFloat = 160
        static let actionRowSpacing: CGFloat = 14.33
        static let actionsTop: CGFloat = 18.33
        static let actionWheelHeight: CGFloat = 48
        static let albumScrollContentTop: CGFloat = 8.33
        static let artistsPopoverRowGap: CGFloat = 14
        static let backdropCanvasSide: CGFloat = 420
        static let coverEditPillCorner: CGFloat = 9
        static let coverEditPillPadX: CGFloat = 18
        static let coverEditPillPadY: CGFloat = 11
        static let otherCoverSide: CGFloat = 104
        static let otherCoverGap: CGFloat = 12
        static let descriptionFadeWidth: CGFloat = 40
        static let descriptionFont: CGFloat = 15.1
        static let descriptionLineSpacing: CGFloat = 1.97
        static let descriptionMoreBottomPad: CGFloat = 1.33
        static let descriptionMoreRowHeight: CGFloat = 18
        static let descriptionPopoverMaxHeight: CGFloat = 420
        static let descriptionPopoverWidth: CGFloat = 340
        static let descriptionTop: CGFloat = 22.3
        static let discHeaderBottom: CGFloat = 20.14
        static let discHeaderHeight: CGFloat = 12.33
        static let discHeaderTop: CGFloat = 19.87333
        static let dividerActiveNumberTop: CGFloat = 1.55
        static let dividerBadgeGap: CGFloat = 5.66
        static let dividerBottomPadNoSubtitle: CGFloat = 4.11
        static let dividerBottomPadSubtitle: CGFloat = 1.94
        static let dividerLeadingInset: CGFloat = 24
        static let dividerNumberFontSize: CGFloat = 15.33
        static let dividerNumberGap: CGFloat = 13
        static let dividerNumberTop: CGFloat = 0.1
        static let dividerNumberWidth: CGFloat = 14
        static let dividerSubtitleGap: CGFloat = 1.67
        static let dividerTopPadNoSubtitle: CGFloat = 16.36
        static let dividerTopPadSubtitle: CGFloat = 14.2
        static let dockFlyerSide: CGFloat = 48
        static let downloadControlMark: CGFloat = 9.3
        static let downloadControlMarkCorner: CGFloat = 3
        static let downloadControlRing: CGFloat = 26
        static let downloadedDisc: CGFloat = 12.5
        static let downloadedDiscGlyph: CGFloat = 7.4
        static let downloadGlyphSize: CGFloat = 18
        static let editDotLift: CGFloat = 14
        static let editDotSide: CGFloat = 66
        static let equalizerBarCorner: CGFloat = 1
        static let equalizerBarGap: CGFloat = 1
        static let equalizerBarWidth: CGFloat = 2
        static let equalizerHeight: CGFloat = 16
        static let equalizerRestHeight: CGFloat = 5
        static let equalizerStillHeight: CGFloat = 10.5
        static let equalizerWidth: CGFloat = 14
        static let genreLineBadgeGap: CGFloat = 3.66
        static let genreLineBottom: CGFloat = 0.17
        static let genreLineFont: CGFloat = 11.6
        static let genreLineHeight: CGFloat = 10.33
        static let genreLineLosslessGap: CGFloat = 2.67
        static let genreLineMetricsSpacing: CGFloat = 8.67
        static let genreLineTop: CGFloat = 9.97
        static let headerArtistFont: CGFloat = 19.9
        static let headerArtistHeight: CGFloat = 18
        static let headerArtistTop: CGFloat = 15.2
        static let headerBottomPad: CGFloat = 5.66
        static let tallTitleBlock: CGFloat = 120
        static let tallScrimOpacity: CGFloat = 0.45
        static let tallTitleBottom: CGFloat = 12
        static let headerDividerTop: CGFloat = 17.19
        static let headerMetadataHeight: CGFloat = 8.5
        static let headerMetadataTop: CGFloat = 10.9
        static let headerTitleTop: CGFloat = 27.59
        static let losslessGlyphInkHeight: CGFloat = 8
        static let losslessGlyphInkWidth: CGFloat = 14.67
        static let popoverMaxHeight: CGFloat = 360
        static let popoverWidth: CGFloat = 300
        static let relatedRailArtSide: CGFloat = 120
        static let relatedRailTop: CGFloat = 18
        static let relatedRowTop: CGFloat = 17
        static let rowPitch: CGFloat = 52
        static let ruleLeading: CGFloat = 51
        static let ruleTrailing: CGFloat = 20.33
        static let songDuplicateBottomPadding: CGFloat = 15.3
        static let songDuplicateSpacing: CGFloat = 2.5
        static let songFooterFontSize: CGFloat = 15.67
        static let songFooterHeight: CGFloat = 11.33
        static let songFooterLeadingInset: CGFloat = 21
        static let songFooterTopPad: CGFloat = 19.67
        static let tagEditorHeight: CGFloat = 560
        static let tagEditorWidth: CGFloat = 380
        static let trackTitleFontSize: CGFloat = 16
        static let tvCapsuleHeight: CGFloat = 26
        static let tvCapsuleWidth: CGFloat = 34
        static let videoSwitchButtonWidth: CGFloat = 40
    }

    enum Artist {
        static let avatarSide: CGFloat = 160
        static let avatarTop: CGFloat = 12
        static let cardWidth: CGFloat = 155
        static let circleCardWidth: CGFloat = 99
        static let heroHeight: CGFloat = 390
        static let heroNameSize: CGFloat = 26
        static let heroTitleBottom: CGFloat = 14
        static let heroTitleInset: CGFloat = 22
        static let heroTopBleed: CGFloat = 60
        static let latestReleaseTop: CGFloat = 18
        static let logoBoxHeight: CGFloat = 48
        static let logoHeight: CGFloat = 44
        static let logoMaxWidth: CGFloat = 210
        static let playButtonBottom: CGFloat = 22
        static let seeAllChevronSize: CGFloat = 14
        static let songBadgeGap: CGFloat = 7
        static let topSongsDividerInset: CGFloat = 80
        static let videoArtHeight: CGFloat = 87
    }

    enum Create {
        static let artMarqueeSide: CGFloat = 96
        static let cardPadding: CGFloat = 21
        static let codeBoxHeight: CGFloat = 52
        static let dropsSide: CGFloat = 21.33
        static let dropsTop: CGFloat = 18.33
        static let dropTileBottom: CGFloat = 18
        static let dropTileSize: CGFloat = 169
        static let pillHeight: CGFloat = 50
        static let pillLeading: CGFloat = 20
        static let pillTrailing: CGFloat = 7
        static let sendArrowSize: CGFloat = 16
        static let signInGap: CGFloat = 7
        static let signInTextBottom: CGFloat = 7
    }

    enum Equalizer {
        static let curveHeight: CGFloat = 220
        static let curveCorner: CGFloat = 14
        static let curveLine: CGFloat = 2
        static let gridLine: CGFloat = 0.5
        static let dotSide: CGFloat = 22
        static let dotRing: CGFloat = 2
        static let dotTouch: CGFloat = 44
        static let bandLabelWidth: CGFloat = 44
        static let gainLabelWidth: CGFloat = 72
    }

    enum Library {
        static let homeFadeTrigger: CGFloat = 4
        static let addPlaylistArt: CGFloat = 48
        static let addPlaylistRowGap: CGFloat = 12
        static let albumCellLabelTop: CGFloat = 7
        static let artistMenuIcon: CGFloat = 16
        static let artistMenuTrailing: CGFloat = 12.17
        static let artistTabHPad: CGFloat = 14
        static let artistTabVPad: CGFloat = 7
        static let artistTrackBottom: CGFloat = 15.43667
        static let artistTrackGap: CGFloat = 13
        static let artistTrackNumberWidth: CGFloat = 14
        static let artistTrackRuleLeading: CGFloat = 51
        static let artistTrackTop: CGFloat = 15.21
        static let artistTrackTrailing: CGFloat = 20
        static let artistTrackTrailingPad: CGFloat = 28
        static let emptyAlbumsIcon: CGFloat = 44
        static let emptyButtonHeight: CGFloat = 21
        static let emptyButtonsTop: CGFloat = 18
        static let emptyButtonWidth: CGFloat = 146
        static let emptyStateTop: CGFloat = 120
        static let eraCoverSide: CGFloat = 320
        static let favoritesEmptyIcon: CGFloat = 34
        static let favoritesEmptyInset: CGFloat = 40
        static let importButtonGap: CGFloat = 14
        static let newPlaylistIcon: CGFloat = 34
        static let pageDotsPillHeight: CGFloat = 23
        static let playlistsSide: CGFloat = 21.33
        static let playlistsTop: CGFloat = 18.33
        static let playlistTileBottom: CGFloat = 18
        static let playlistTileSide: CGFloat = 169
        static let yearIndexFont: CGFloat = 11
        static let yearIndexRowHeight: CGFloat = 16
    }

    enum Lyrics {
        static let attachLyricsEditorMinHeight: CGFloat = 130
        static let lyricOffsetValueSize: CGFloat = 14
        static let lyricsAnchorSide: CGFloat = 1
        static let lyricsAttachLabelSize: CGFloat = 14
        static let lyricsAttachPadY: CGFloat = 9
        static let lyricsBreakDot: CGFloat = 9
        static let lyricsTipAnchorHeight: CGFloat = 1
        static let lyricsEmptyGap: CGFloat = 14
        static let lyricsEmptyTop: CGFloat = 106
        static let lyricsLineFontSize: CGFloat = 30
        static let lyricsLinesBottom: CGFloat = 80
        static let lyricsLinesTop: CGFloat = 18.7
        static let lyricsOffsetButtonHeight: CGFloat = 21
        static let lyricsSideInset: CGFloat = 33
        static let lyricsSubheadHeight: CGFloat = 21
        static let lyricsSubheadTop: CGFloat = 20.3
        static let meaningLineSpacing: CGFloat = 3
        static let popoverScrollEnd: CGFloat = 12
    }

    enum Map {
        static let barCorner: CGFloat = 26
        static let barKnobRestShare: CGFloat = 267.3 / 278.6667
        static let barKnobSlot: CGFloat = 17.3333
        static let barMarkRow: CGFloat = 16
        static let barMarkHeight: CGFloat = 6
        static let bubbleArt: CGFloat = 56
        static let bubbleArrow: CGFloat = 8
        static let lineWidth: CGFloat = 5
        static let speedingTickGap: CGFloat = 6
        static let speedingTickHeight: CGFloat = 8
        static let speedingTickLength: CGFloat = 12
        static let speedingTickWidth: CGFloat = 3
        static let tapReach: CGFloat = 44
    }

    enum NowPlaying {
        static let airplayFont: CGFloat = 20.3
        static let artistRowHeight: CGFloat = 22.377
        static let artSlotSide: CGFloat = 249.33
        static let artPlayingSide: CGFloat = 342
        static let artTop: CGFloat = 68.33
        static let audioSpecsHeight: CGFloat = 480
        static let audioSpecsWidth: CGFloat = 350
        static let backdropEffectInset: CGFloat = 40
        static let buttonCircle: CGFloat = 38
        static let cleanSheetCircle: CGFloat = 22
        static let cleanSheetStack: CGFloat = 18
        static let cleanSheetTop: CGFloat = 28
        static let cleanStepGap: CGFloat = 14
        static let cleanStepLineHeight: CGFloat = 16
        static let cleanStepLineWidth: CGFloat = 2
        static let commentBadgeHeight: CGFloat = 22
        static let commentBubbleBottom: CGFloat = 9
        static let commentBubbleCorner: CGFloat = 18
        static let commentBubbleLead: CGFloat = 14
        static let commentBubbleTrail: CGFloat = 13
        static let commentChipGap: CGFloat = 6
        static let commentChipsTop: CGFloat = 14
        static let commentComposerSlot: CGFloat = 60
        static let commentCountWidth: CGFloat = 64
        static let commentEmptyTop: CGFloat = 48
        static let commentEqualizerHeight: CGFloat = 12
        static let commentEqualizerWidth: CGFloat = 11
        static let commentKeyboardShade: CGFloat = 140
        static let commentLikeGap: CGFloat = 1
        static let commentLikeHeight: CGFloat = 40
        static let commentLikeWidth: CGFloat = 34
        static let commentReplyIndent: CGFloat = 40
        static let commentReplyVertical: CGFloat = 7
        static let commentReplyX: CGFloat = 26
        static let commentRowGap: CGFloat = 3
        static let commentRowVertical: CGFloat = 9
        static let commentsOpenDrop: CGFloat = 125
        static let commentWaveExpandedHeight: CGFloat = 48
        static let commentWaveHeight: CGFloat = 40
        static let controlRowAirplayGap: CGFloat = 81.1
        static let controlRowBottom: CGFloat = 56.67
        static let controlRowLeading: CGFloat = 10.6
        static let controlRowQueueGap: CGFloat = 70
        static let controlRowTop: CGFloat = 21.05
        static let dragBarCorner: CGFloat = 2.5
        static let dragBarHeight: CGFloat = 4
        static let dragBarTop: CGFloat = 54
        static let dragBarWidth: CGFloat = 60
        static let favoriteIconFont: CGFloat = 20.5
        static let glassArtMargin: CGFloat = 12
        static let glassContainerRim: CGFloat = 8
        static let iconGap: CGFloat = 3
        static let landscapeArtSide: CGFloat = 325
        static let landscapeBarBottom: CGFloat = 14.69
        static let landscapeColumnPad: CGFloat = 32.67
        static let listFadeBottomHeight: CGFloat = 40
        static let listFadeTopHeight: CGFloat = 24
        static let lyricsGlyphFont: CGFloat = 20.6
        static let lyricsGlyphHeight: CGFloat = 21
        static let lyricsGlyphWidth: CGFloat = 22.3
        static let marqueeGap: CGFloat = 40
        static let miniArtSide: CGFloat = 30
        static let miniTrailingInset: CGFloat = 2
        static let miniTransportFont: CGFloat = 19
        static let nowPlayingViewPadding: CGFloat = 8
        static let nowPlayingViewTrailingPadding: CGFloat = 4
        static let playGlyphHeight: CGFloat = 35.7
        static let playGlyphWidth: CGFloat = 31.7
        static let playPressedCircle: CGFloat = 57.33
        static let playRestCircle: CGFloat = 71.5
        static let progressBarSlotWidth: CGFloat = 342
        static let progressBarTop: CGFloat = 28.18
        static let progressBarViewWidth: CGFloat = 40
        static let progressBarWidth: CGFloat = 326
        static let progressFillOverhang: CGFloat = 1.5
        static let progressLabelTop: CGFloat = 5.73
        static let progressTimeColumn: CGFloat = 40
        static let progressTimeHeight: CGFloat = 14.133
        static let queueEmptyTextTop: CGFloat = 106
        static let queueFavoriteIcon: CGFloat = 17.5
        static let queueGlyphFont: CGFloat = 21
        static let queueHeaderArt: CGFloat = 72
        static let queueHeaderHiddenDrop: CGFloat = 10
        static let queueHeaderSide: CGFloat = 32
        static let queueHeaderTextGap: CGFloat = 9
        static let queueHeaderTextLead: CGFloat = 12.67
        static let queueHeaderTop: CGFloat = 79
        static let queueModePillGap: CGFloat = 13
        static let queueModePillMaxHeight: CGFloat = 38
        static let queueModePillWidth: CGFloat = 71.67
        static let queuePillsTop: CGFloat = 15
        static let queueSourceTop: CGFloat = 5
        static let queueSubheadHeight: CGFloat = 21
        static let queueSubheadSide: CGFloat = 33
        static let queueSubheadTop: CGFloat = 20.3
        static let queueTextLineHeight: CGFloat = 16
        static let scrubCatcherReach: CGFloat = 26
        static let scrubSnapReach: CGFloat = 5
        static let songCommentRowPadding: CGFloat = 6
        static let speakerIconFont: CGFloat = 14.2
        static let speakerIconHeight: CGFloat = 12.3
        static let speakerIconWidth: CGFloat = 8.3
        static let speakerWaveFont: CGFloat = 13.9
        static let speakerWaveHeight: CGFloat = 13.7
        static let speakerWaveWidth: CGFloat = 18.3
        static let swipeTextGap: CGFloat = 18
        static let titleBadgeSpacing: CGFloat = 6.67
        static let titleColumnSpacing: CGFloat = 0.9
        static let titleRowHeight: CGFloat = 23.555
        static let titleSide: CGFloat = 32
        static let titleTop: CGFloat = 90.33
        static let transportPlayGap: CGFloat = 69.66
        static let transportPrevGap: CGFloat = 69.67
        static let transportPauseFont: CGFloat = 49
        static let transportPlayFont: CGFloat = 43.3
        static let transportSkipFont: CGFloat = 29.9
        static let transportSkipHeight: CGFloat = 22.7
        static let transportSkipWidth: CGFloat = 39.7
        static let transportTop: CGFloat = 42.64
        static let upNextArtSide: CGFloat = 48
        static let upNextDeleteHeight: CGFloat = 46
        static let upNextDeleteReveal: CGFloat = 74
        static let upNextDeleteWidth: CGFloat = 56
        static let upNextDragInset: CGFloat = 18
        static let upNextHandleHeight: CGFloat = 11.33
        static let upNextHandleIcon: CGFloat = 14
        static let upNextHandleWidth: CGFloat = 22
        static let upNextListTop: CGFloat = 18.7
        static let upNextRowHeight: CGFloat = 56
        static let upNextRowHeightUpNextRow: CGFloat = 1
        static let upNextRowLead: CGFloat = 32
        static let upNextRowTrail: CGFloat = 35
        static let upNextRowWidth: CGFloat = 1
        static let upNextTextLead: CGFloat = 13
        static let upNextTouchTrail: CGFloat = 18
        static let upNextTouchWidth: CGFloat = 52
        static let upNextTrashIcon: CGFloat = 16
        static let volumeGroupLeading: CGFloat = 35
        static let volumeGroupTrailing: CGFloat = 34.37
        static let volumeRowTop: CGFloat = 61.37
        static let volumeTrailing: CGFloat = 7.33
        static let waveBarGap: CGFloat = 2
        static let waveBarMinHeight: CGFloat = 2.5
        static let waveBarMinWidth: CGFloat = 1.6
    }

    enum Onboarding {
        static let barGap: CGFloat = 3
        static let buttonSide: CGFloat = 32
        static let controlsSpacing: CGFloat = 22
        static let dropBarsHeight: CGFloat = 44
        static let dropCardPad: CGFloat = 22
        static let dropCardStack: CGFloat = 18
        static let featureIconSize: CGFloat = 20
        static let featureIconTile: CGFloat = 48
        static let featureListSpacing: CGFloat = 24
        static let glassGroupSpacing: CGFloat = 18
        static let heroSpacing: CGFloat = 36
        static let heroTitleSize: CGFloat = 52
        static let pageDotSize: CGFloat = 8
        static let pageStack: CGFloat = 30
        static let pageTitleSize: CGFloat = 40
        static let pressDotSize: CGFloat = 18
        static let pressRippleSize: CGFloat = 44
        static let recordArcInset: CGFloat = 48
        static let recordCenterSide: CGFloat = 92
        static let recordIconSize: CGFloat = 34
        static let recordSide: CGFloat = 250
        static let shareChipPadX: CGFloat = 14
        static let spotlightCorner: CGFloat = 22
        static let textLineGap: CGFloat = 3
        static let tipCloseSize: CGFloat = 13
        static let tipIconSize: CGFloat = 28
        static let tipIconWidth: CGFloat = 34
        static let tipPadX: CGFloat = 14
        static let tipPadY: CGFloat = 18
        static let tourCardMaxWidth: CGFloat = 340
        static let tourCardStack: CGFloat = 14
        static let tourEdgeRoom: CGFloat = 120
        static let tourIconSize: CGFloat = 26
        static let tourIconTile: CGFloat = 56
        static let tourTopRoom: CGFloat = 62
        static let versionChipPadY: CGFloat = 5
    }

    enum Unlock {
        static let badgeSide: CGFloat = 7
        static let compareColumn: CGFloat = 64
        static let compareRowGap: CGFloat = 10
        static let headerGap: CGFloat = 6
        static let linkGap: CGFloat = 18
        static let planGap: CGFloat = 10
        static let planHeight: CGFloat = 120
        static let ring: CGFloat = 2
        static let rowCorner: CGFloat = 18
        static let rowPadding: CGFloat = 14
        static let side: CGFloat = 20
        static let stack: CGFloat = 16
        static let top: CGFloat = 26
    }

    enum QueueTab {
        static let duplicateEmptyInset: CGFloat = 40
        static let duplicateReviewInset: CGFloat = 32
        static let queueFileTrashSide: CGFloat = 40
        static let queueSectionGap: CGFloat = 14
        static let queueStorageStatGap: CGFloat = 28
        static let queueTabViewLeadingPadding: CGFloat = 40
    }

    enum Search {
        static let chevronSize: CGFloat = 14
        static let featureSubtitleSize: CGFloat = 12.6
        static let featureTitleGap: CGFloat = 7
        static let genreCardHeight: CGFloat = 62
        static let genreCountSize: CGFloat = 11
        static let genreGridGap: CGFloat = 7
        static let rowIconGap: CGFloat = 9
        static let searchBarSide: CGFloat = 12
        static let searchIconSize: CGFloat = 17
        static let searchIconWidth: CGFloat = 16.3
        static let searchScopeInset: CGFloat = 2
        static let suggestionRowHeight: CGFloat = 52
    }

    enum Settings {
        static let accountAvatarSize: CGFloat = 60
        static let agentTile: CGFloat = 34
        static let agentWheelFade: CGFloat = 28
        static let agentWheelRadius: CGFloat = 82
        static let accountGap: CGFloat = 14
        static let artworkTileSize: CGFloat = 100
        static let directoryRowInsetV: CGFloat = 4.33
        static let directoryRowLeading: CGFloat = 9.5
        static let moduleRankWidth: CGFloat = 18
        static let settingsIconCorner: CGFloat = 7
        static let settingsIconTile: CGFloat = 29
        static let trimVerdictHeight: CGFloat = 9
        static let trimVerdictWidth: CGFloat = 34
    }

    enum Shared {
        static let barAccessoryUnplacedRoom: CGFloat = 72
        static let pictureGlassRim: CGFloat = 2
        static let pictureGlassRimWide: CGFloat = 3
        static let pictureGlassRimWhite: CGFloat = 0.4
        static let pictureGlassFadeBand: CGFloat = 6
        static let pictureGlassRimHairline: CGFloat = 0.5
        static let pictureGlassRimFrom: CGFloat = 24
        static let pictureGlassRimSidePerPoint: CGFloat = 88
        static let watermarkTracking: CGFloat = 1.5
        static let albumHeaderArtSide: CGFloat = 254
        static let artworkBarPixels: CGFloat = 90
        static let artworkViewPadding: CGFloat = 6
        static let goneCoverOpacity: CGFloat = 0.4
        static let explicitBadgeListCorner: CGFloat = 2
        static let explicitBadgeNowPlayingCorner: CGFloat = 3
        static let glassFieldHeight: CGFloat = 44
        static let glassSwitcherCorner: CGFloat = 22
        static let glassSwitcherOptionHeight: CGFloat = 36
        static let initialLetterShare: CGFloat = 0.42
        static let listFirstBoxTop: CGFloat = 3
        static let loadingRing: CGFloat = 20
        static let loadingRingBand: CGFloat = 0.18
        static let loadingRingLargest: CGFloat = 56
        static let loadingRingRim: CGFloat = 1
        static let loadingRingShare: CGFloat = 0.6
        static let pageCardGap: CGFloat = 28
        static let pickListPicture: CGFloat = 44
        static let pictureCornerCap: CGFloat = 0.2237
        static let pictureCornerShare: CGFloat = 0.0459
        static let picturePadding: CGFloat = 8
        static let picturePaddingSide: CGFloat = 44
        static let placeholderNoteShare: CGFloat = 0.3
        static let popoverGlassCorner: CGFloat = 32
        static let popoverStepPadY: CGFloat = 7
        static let slidingTitleEdgeFade: CGFloat = 28
        static let statsIconWidth: CGFloat = 28
        static let statsSectionSpacing: CGFloat = 22
        static let statsShareBarMinWidth: CGFloat = 4
        static let toastButtonInset: CGFloat = 8
        static let toastGap: CGFloat = 8
        static let toastPadX: CGFloat = 18
        static let toastPadY: CGFloat = 12
        static let topBarGlassSize: CGFloat = 30
        static let topBarGlyphHeight: CGFloat = 21
        static let topBarGlyphWidth: CGFloat = 22
        static let viewPadding: CGFloat = 6
    }

    enum Social {
        static let backroomShareTileCorner: CGFloat = 22
        static let backroomShareTileGap: CGFloat = 7
        static let backroomShareTileMinHeight: CGFloat = 76
        static let chartArt: CGFloat = 52
        static let chartFace: CGFloat = 26
        static let chatBubbleCorner: CGFloat = 19
        static let chatBubbleSide: CGFloat = 14
        static let chatBubbleVertical: CGFloat = 9
        static let chatTimesWidth: CGFloat = 72
        static let codeCardBottom: CGFloat = 22
        static let codeCardCorner: CGFloat = 34
        static let codeCardInset: CGFloat = 26
        static let codeExportInset: CGFloat = 28
        static let codeFaceSide: CGFloat = 58
        static let codeSheetGap: CGFloat = 14
        static let coverTextGap: CGFloat = 14
        static let facesCountGap: CGFloat = 4
        static let facesOverlap: CGFloat = 0.3
        static let facesRing: CGFloat = 1.5
        static let findFace: CGFloat = 56
        static let iconButton: CGFloat = 40
        static let linkBarGap: CGFloat = 7
        static let linkBarInset: CGFloat = 14
        static let listenersRankVertical: CGFloat = 3
        static let mutualFace: CGFloat = 20
        static let noteAvatar: CGFloat = 32
        static let noteHang: CGFloat = 10
        static let noteSide: CGFloat = 84
        static let pageBottomRoom: CGFloat = 160
        static let podiumBadge: CGFloat = 34
        static let podiumBadgeBorder: CGFloat = 2.5
        static let podiumDrop: CGFloat = 64
        static let podiumGap: CGFloat = 28
        static let podiumMedalBottom: CGFloat = 18
        static let podiumSignCorner: CGFloat = 22
        static let podiumSignGap: CGFloat = 14
        static let podiumSignInset: CGFloat = 14
        static let pictureOpenSide: CGFloat = 342
        static let profileAvatar: CGFloat = 84
        static let rankWidth: CGFloat = 30
        static let tapPulse: CGFloat = 1.15
        static let tasteRing: CGFloat = 168
        static let tasteRingLine: CGFloat = 14
        static let reactionCover: CGFloat = 58
        static let noticeAvatar: CGFloat = 44
        static let reactionSheetCover: CGFloat = 200
        static let reactionSheetStamp: CGFloat = 68
        static let repliedArt: CGFloat = 40
        static let repliedCardGap: CGFloat = 1
        static let replyStamp: CGFloat = 48
        static let sectionGap: CGFloat = 18
        static let sentSongArt: CGFloat = 36
        static let socialMessageRowTrailingPadding: CGFloat = 4
        static let socialSentSongMaxWidth: CGFloat = 200
        static let socialSentSongPlaySide: CGFloat = 24
        static let socialSentSongTextGap: CGFloat = 1
        static let songCodeCardCoverSide: CGFloat = 58
        static let songSendFaceBadgeOverhang: CGFloat = 2
        static let songSendFaceBadgeSide: CGFloat = 22
        static let songSendFaceSide: CGFloat = 56
        static let songShareComposerTop: CGFloat = 18
        static let songShareFaceGap: CGFloat = 14
        static let songShareFacesMinHeight: CGFloat = 82
        static let songShareTilesTop: CGFloat = 22
        static let topListenerFace: CGFloat = 16
    }

    enum Stats {
        static let cardLineGap: CGFloat = 3
        static let cardNoteFont: CGFloat = 11
        static let cardRowGap: CGFloat = 7
        static let chevronSize: CGFloat = 14
        static let connectHintSide: CGFloat = 40
        static let dotsCellWidth: CGFloat = 32
        static let graphArrowCorner: CGFloat = 2
        static let graphArrowSide: CGFloat = 12
        static let graphBarGap: CGFloat = 2
        static let graphBarsHeight: CGFloat = 110
        static let graphCardCoverSize: CGFloat = 22
        static let graphCardGap: CGFloat = 10
        static let graphCardWidth: CGFloat = 186
        static let headerStatGap: CGFloat = 28
        static let historyRowGap: CGFloat = 11
        static let keyRowSubtitle: CGFloat = 12.6
        static let pageDotGap: CGFloat = 7
        static let pageDotSize: CGFloat = 7
        static let periodChevronSize: CGFloat = 11
        static let periodPillHeight: CGFloat = 32
        static let periodPillPadX: CGFloat = 12
        static let rankedPageGap: CGFloat = 14
        static let sessionArt: CGFloat = 56
        static let sessionGap: CGFloat = 10
    }

    enum Trackers {
        static let eraArtistTop: CGFloat = 14
        static let eraCountTop: CGFloat = 13.7
        static let eraCoverTop: CGFloat = 15
        static let eraRuleTop: CGFloat = 23
        static let eraTitleTop: CGFloat = 22
        static let exploreSectionTop: CGFloat = 15.67
        static let exploreStackGap: CGFloat = 26
        static let failurePad: CGFloat = 30
        static let loadingFont: CGFloat = 14
        static let scrollBottom: CGFloat = 40
        static let trackNumberWidth: CGFloat = 14
        static let trackRowGap: CGFloat = 13
        static let trackRowInsetBottom: CGFloat = 15.43667
        static let trackRowInsetLeading: CGFloat = 24
        static let trackRowInsetTop: CGFloat = 15.21
        static let trackSeparatorLeading: CGFloat = 51
        static let versionBannerArt: CGFloat = 320
        static let versionBannerTop: CGFloat = 26
    }
}
