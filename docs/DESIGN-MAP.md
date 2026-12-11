# Design map

Every padding, spacing, corner radius, font size and frame size in the app screens, from `Backroom/Views/Shared/Design.swift`. Written by `scripts/design-map.py --write`; the gate fails when it is out of date. The Now Playing port and Chroma keep their own numbers.

555 values, 1474 uses.

## Shared values

### Page

| Name | Value | Uses | Screens |
|---|---|---|---|
| `Design.Page.side` | 20 | 79 | Album, Artist, History, Library, Lyrics, NowPlaying, Onboarding, QueueTab, Search, Settings, Shared, Social, Stats, Trackers |
| `Design.Page.messageSide` | 32 | 5 | Library, Onboarding |
| `Design.Page.sectionTop` | 26 | 8 | Artist, Library |
| `Design.Page.barRoom` | 60 | 7 | Library, QueueTab, Stats, Trackers |

### List

| Name | Value | Uses | Screens |
|---|---|---|---|
| `Design.List.side` | 16 | 2 | Shared |
| `Design.List.boxGap` | 10 | 1 | Album |
| `Design.List.rowInset` | 8 | 2 | History, Shared |
| `Design.List.boxCorner` | 26 | 1 | Shared |

### Control

| Name | Value | Uses | Screens |
|---|---|---|---|
| `Design.Control.tap` | 44 | 41 | Album, Artist, History, Library, NowPlaying, Search, Shared, Social, Stats |
| `Design.Control.small` | 32 | 22 | Album, Artist, NowPlaying, Search |

### Line

| Name | Value | Uses | Screens |
|---|---|---|---|
| `Design.Line.hairline` | 1 | 8 | Album, Library, Trackers |

### Space

| Name | Value | Uses | Screens |
|---|---|---|---|
| `Design.Space.xxs` | 2 | 62 | Album, Artist, Create, History, Library, Lyrics, NowPlaying, QueueTab, Search, Settings, Shared, Social, Stats, Trackers |
| `Design.Space.xs` | 4 | 49 | Album, Artist, Library, Lyrics, NowPlaying, Onboarding, QueueTab, Settings, Shared, Social, Stats |
| `Design.Space.s` | 6 | 61 | Album, Artist, Create, Library, NowPlaying, Onboarding, QueueTab, Settings, Shared, Social, Stats, Trackers |
| `Design.Space.m` | 8 | 82 | Album, Artist, Create, History, Library, Lyrics, NowPlaying, Onboarding, QueueTab, Search, Settings, Shared, Social, Stats, Trackers |
| `Design.Space.ml` | 10 | 43 | Album, Artist, Create, History, Library, NowPlaying, Onboarding, QueueTab, Search, Settings, Shared, Social, Stats, Trackers |
| `Design.Space.l` | 12 | 98 | Album, Artist, Create, History, Library, Lyrics, NowPlaying, Onboarding, QueueTab, Search, Settings, Shared, Social, Stats, Trackers |
| `Design.Space.xl` | 16 | 26 | Album, Create, Library, Lyrics, NowPlaying, Onboarding, QueueTab, Shared, Social |
| `Design.Space.xxl` | 20 | 3 | Artist, Social |
| `Design.Space.xxxl` | 24 | 19 | Create, Library, NowPlaying, Onboarding, Shared, Social |

### Corner

| Name | Value | Uses | Screens |
|---|---|---|---|
| `Design.Corner.small` | 6 | 3 | QueueTab, Settings |
| `Design.Corner.medium` | 8 | 6 | Album, Settings |
| `Design.Corner.large` | 10 | 7 | Library, NowPlaying, Trackers |
| `Design.Corner.card` | 12 | 11 | Create, Library, NowPlaying, Search, Social, Stats |

### TextSize

| Name | Value | Uses | Screens |
|---|---|---|---|
| `Design.TextSize.caption2` | 11 | 12 | Artist, Lyrics, NowPlaying, Stats, Trackers |
| `Design.TextSize.caption` | 12 | 23 | Album, Artist, Library, Lyrics, NowPlaying, Stats, Trackers |
| `Design.TextSize.footnote` | 13 | 31 | Album, Artist, Create, Library, Lyrics, NowPlaying, Search, Stats |
| `Design.TextSize.subheadline` | 15 | 19 | Album, Artist, Library, Lyrics, NowPlaying, Search, Social, Stats, Trackers |
| `Design.TextSize.callout` | 16 | 9 | Album, Artist, Library, Trackers |
| `Design.TextSize.body` | 17 | 12 | Library, Lyrics, NowPlaying, Search, Trackers |
| `Design.TextSize.title3` | 20 | 4 | Album, Artist, Trackers |
| `Design.TextSize.title2` | 22 | 5 | Album, Artist, Trackers |
| `Design.TextSize.title` | 28 | 1 | Stats |
| `Design.TextSize.largeTitle` | 34 | 1 | Shared |

## By screen and view

### Album

97 values of its own (`Design.Album`).

**AlbumDownloadControl** (`Album/AlbumActionMenu.swift`)

- font 19: `Design.Album.actionCircleGlyph` (line 38)
- corner 3: `Design.Album.downloadControlMarkCorner` (line 43)
- size 9.3: `Design.Album.downloadControlMark` (line 45)
- size 9.3: `Design.Album.downloadControlMark` (line 45)
- font 19: `Design.Album.actionCircleGlyph` (line 55)
- size 48: `Design.Album.actionCircle` (line 65)
- size 48: `Design.Album.actionCircle` (line 65)
- size 26: `Design.Album.downloadControlRing` (line 105)
- size 26: `Design.Album.downloadControlRing` (line 105)

**DownloadedTrackDisc** (`Album/AlbumActionMenu.swift`)

- size 12.5: `Design.Album.downloadedDisc` (line 172)
- size 12.5: `Design.Album.downloadedDisc` (line 172)
- font 7.4: `Design.Album.downloadedDiscGlyph` (line 175)

**RowDownloadRing** (`Album/AlbumActionMenu.swift`)

- size 12.5: `Design.Album.downloadedDisc` (line 141)
- size 32: `Design.Control.small` (line 141)

**ActionPill** (`Album/AlbumActionRow.swift`)

- spacing 6: `Design.Space.s` (line 170)
- font 17.3: `Design.Album.actionPillFont` (line 172)
- font 17.3: `Design.Album.actionPillFont` (line 174)
- size 160: `Design.Album.actionPillWidth` (line 177)
- size 48: `Design.Album.actionPillHeight` (line 177)

**ActionWheel** (`Album/AlbumActionRow.swift`)

- size 48: `Design.Album.actionWheelHeight` (line 246)
- size 48: `Design.Album.actionWheelHeight` (line 246)

**AlbumActionRow** (`Album/AlbumActionRow.swift`)

- spacing 14.33: `Design.Album.actionRowSpacing` (line 11)

**CircleActionButton** (`Album/AlbumActionRow.swift`)

- font 19: `Design.Album.actionCircleGlyph` (line 144)
- size 48: `Design.Album.actionCircle` (line 146)
- size 48: `Design.Album.actionCircle` (line 146)

**ListBoxGap** (`Album/AlbumActionRow.swift`)

- constant 10: `Design.List.boxGap` (line 111)

**WheelSlot** (`Album/AlbumActionRow.swift`)

- size 48: `Design.Album.actionCircle` (line 360)

**AlbumBackdropContent** (`Album/AlbumBackdrop.swift`)

- size 420: `Design.Album.backdropCanvasSide` (line 87)
- size 420: `Design.Album.backdropCanvasSide` (line 87)

**AlbumDescription** (`Album/AlbumDetailPieces.swift`)

- font 15.1: `Design.Album.descriptionFont` (line 63)
- spacing 1.97: `Design.Album.descriptionLineSpacing` (line 65)
- padding 16: `Design.Space.xl` (line 85)
- size 340: `Design.Album.descriptionPopoverWidth` (line 87)
- size 420: `Design.Album.descriptionPopoverMaxHeight` (line 87)
- size 40: `Design.Album.descriptionFadeWidth` (line 118)
- font 13: `Design.TextSize.footnote` (line 120)
- size 18: `Design.Album.descriptionMoreRowHeight` (line 122)
- font 13: `Design.TextSize.footnote` (line 128)
- padding 1.33: `Design.Album.descriptionMoreBottomPad` (line 132)

**LosslessGlyph** (`Album/AlbumDetailPieces.swift`)

- constant 14.67: `Design.Album.losslessGlyphInkWidth` (line 17)
- constant 8: `Design.Album.losslessGlyphInkHeight` (line 18)

**QualityPopover** (`Album/AlbumDetailPieces.swift`)

- spacing 10: `Design.Space.ml` (line 170)
- spacing 2: `Design.Space.xxs` (line 172)
- font 15: `Design.TextSize.subheadline` (line 173)
- font 13: `Design.TextSize.footnote` (line 174)
- padding 16: `Design.Space.xl` (line 178)
- size 300: `Design.Album.popoverWidth` (line 181)
- size 360: `Design.Album.popoverMaxHeight` (line 182)

**AlbumDetailView** (`Album/AlbumDetailView.swift`)

- spacing 2.5: `Design.Album.songDuplicateSpacing` (line 520)
- padding 8.33: `Design.Album.albumScrollContentTop` (line 600)
- font 12: `Design.TextSize.caption` (line 827)
- size 44: `Design.Control.tap` (line 833)
- size 44: `Design.Control.tap` (line 833)
- size 44: `Design.Control.tap` (line 851)
- size 44: `Design.Control.tap` (line 859)
- padding 17.19: `Design.Album.headerDividerTop` (line 878)
- padding 5.66: `Design.Album.headerBottomPad` (line 882)
- font 22: `Design.TextSize.title2` (line 887)
- font 22: `Design.TextSize.title2` (line 898)
- font 15.3: `Design.Album.songDuplicateBottomPadding` (line 898)
- padding 27.59: `Design.Album.headerTitleTop` (line 906)
- font 19.9: `Design.Album.headerArtistFont` (line 953)
- size 18: `Design.Album.headerArtistHeight` (line 957)
- padding 15.2: `Design.Album.headerArtistTop` (line 963)
- font 12: `Design.TextSize.caption` (line 987)
- size 8.5: `Design.Album.headerMetadataHeight` (line 990)
- padding 10.9: `Design.Album.headerMetadataTop` (line 991)
- size 10.33: `Design.Album.genreLineHeight` (line 1102)
- padding 9.97: `Design.Album.genreLineTop` (line 1107)
- padding 0.17: `Design.Album.genreLineBottom` (line 1108)
- spacing 14.33: `Design.Album.actionRowSpacing` (line 1128)
- padding 18.33: `Design.Album.actionsTop` (line 1149)
- padding 20: `Design.Page.side` (line 1150)
- corner 9: `Design.Album.headerArtCorner` (line 1200)
- corner 9: `Design.Album.headerArtCorner` (line 1224)
- corner 9: `Design.Album.headerArtCorner` (line 1227)
- corner 9: `Design.Album.headerArtCorner` (line 1235)
- spacing 8.67: `Design.Album.genreLineMetricsSpacing` (line 1291)
- spacing 8: `Design.Space.m` (line 1309)
- font 16: `Design.TextSize.callout` (line 1311)
- size 12.33: `Design.Album.discHeaderHeight` (line 1312)
- padding 20: `Design.Page.side` (line 1315)
- padding 19.87333: `Design.Album.discHeaderTop` (line 1320)
- padding 20.14: `Design.Album.discHeaderBottom` (line 1328)
- padding 22.3: `Design.Album.descriptionTop` (line 1555)
- padding 20: `Design.Page.side` (line 1556)
- size 1: `Design.Line.hairline` (line 1576)
- padding 20: `Design.Page.side` (line 1577)
- size 1: `Design.Line.hairline` (line 1667)
- spacing 10: `Design.Space.ml` (line 1688)
- font 20: `Design.TextSize.title3` (line 1690)
- padding 20: `Design.Page.side` (line 1692)
- spacing 12: `Design.Space.l` (line 1694)
- spacing 4: `Design.Space.xs` (line 1699)
- corner 8: `Design.Corner.medium` (line 1702)
- corner 8: `Design.Corner.medium` (line 1703)
- corner 8: `Design.Corner.medium` (line 1705)
- size 120: `Design.Album.relatedRailArtSide` (line 1707)
- size 120: `Design.Album.relatedRailArtSide` (line 1707)
- size 120: `Design.Album.relatedRailArtSide` (line 1710)
- size 120: `Design.Album.relatedRailArtSide` (line 1712)
- padding 20: `Design.Page.side` (line 1718)
- padding 8: `Design.Space.m` (line 1720)
- padding 18: `Design.Album.relatedRailTop` (line 1722)
- font 16: `Design.TextSize.callout` (line 1767)
- size 44: `Design.Control.tap` (line 1769)
- size 44: `Design.Control.tap` (line 1769)
- padding 12: `Design.Space.l` (line 1776)
- font 16: `Design.TextSize.callout` (line 1806)
- size 44: `Design.Control.tap` (line 1808)
- size 44: `Design.Control.tap` (line 1808)
- spacing 6: `Design.Space.s` (line 1809)
- font 16: `Design.TextSize.callout` (line 1811)
- padding 8: `Design.Space.m` (line 1818)
- padding 17: `Design.Album.relatedRowTop` (line 1819)
- padding 16: `Design.Space.xl` (line 1820)
- size 1: `Design.Line.hairline` (line 1836)
- spacing 10: `Design.Space.ml` (line 1848)
- font 20: `Design.TextSize.title3` (line 1850)
- padding 20: `Design.Page.side` (line 1852)
- spacing 12: `Design.Space.l` (line 1854)
- spacing 4: `Design.Space.xs` (line 1856)
- corner 8: `Design.Corner.medium` (line 1857)
- size 120: `Design.Album.relatedRailArtSide` (line 1859)
- size 120: `Design.Album.relatedRailArtSide` (line 1859)
- corner 5: `Design.Album.relatedRailPlaceholderCorner` (line 1860)
- size 100: `Design.Album.relatedRailPlaceholderLong` (line 1862)
- size 10: `Design.Album.relatedRailPlaceholderLineHeight` (line 1862)
- corner 5: `Design.Album.relatedRailPlaceholderCorner` (line 1863)
- size 10: `Design.Album.relatedRailPlaceholderLineHeight` (line 1865)
- size 70: `Design.Album.relatedRailPlaceholderShort` (line 1865)
- padding 20: `Design.Page.side` (line 1869)
- padding 8: `Design.Space.m` (line 1871)
- padding 18: `Design.Album.relatedRailTop` (line 1873)

**GenreLineMetrics** (`Album/AlbumDetailView.swift`)

- constant 11.6: `Design.Album.genreLineFont` (line 1022)
- constant 3.66: `Design.Album.genreLineBadgeGap` (line 1051)
- constant 2.67: `Design.Album.genreLineLosslessGap` (line 1052)

**AlbumEditDot** (`Album/AlbumEditPanel.swift`)

- size 66: `Design.Album.editDotSide` (line 334)
- size 66: `Design.Album.editDotSide` (line 334)

**AlbumEditDotLayer** (`Album/AlbumEditPanel.swift`)

- padding 20: `Design.Page.side` (line 405)
- padding 14: `Design.Album.editDotLift` (line 406)

**AlbumEditPanel** (`Album/AlbumEditPanel.swift`)

- padding 16: `Design.Space.xl` (line 244)
- padding 8: `Design.Space.m` (line 245)

**CoverEditButtons** (`Album/AlbumEditPieces.swift`)

- corner 9: `Design.Album.coverEditPillCorner` (line 31)
- spacing 10: `Design.Space.ml` (line 35)
- padding 18: `Design.Album.coverEditPillPadX` (line 48)
- padding 11: `Design.Album.coverEditPillPadY` (line 49)

**AlbumLightLayout** (`Album/AlbumLight.swift`)

- constant 51: `Design.Album.ruleLeading` (line 7)
- constant 20.33: `Design.Album.ruleTrailing` (line 8)
- constant 52: `Design.Album.rowPitch` (line 9)

**AlbumMergerView** (`Album/AlbumMergerView.swift`)

- spacing 12: `Design.Space.l` (line 33)
- spacing 2: `Design.Space.xxs` (line 35)
- spacing 12: `Design.Space.l` (line 193)
- spacing 2: `Design.Space.xxs` (line 194)
- spacing 12: `Design.Space.l` (line 217)
- spacing 2: `Design.Space.xxs` (line 218)

**AlbumDockFlyer** (`Album/AlbumRowDownloads.swift`)

- other 48: `Design.Album.dockFlyerSide` (line 142)

**RowDownloadAccessory** (`Album/AlbumRowDownloads.swift`)

- spacing 6: `Design.Space.s` (line 223)
- font 13: `Design.TextSize.footnote` (line 226)

**EqualizerBars** (`Album/AlbumSongRow.swift`)

- spacing 1: `Design.Album.equalizerBarGap` (line 270)
- corner 1: `Design.Album.equalizerBarCorner` (line 272)
- size 2: `Design.Album.equalizerBarWidth` (line 274)
- size 14: `Design.Album.equalizerWidth` (line 277)
- size 16: `Design.Album.equalizerHeight` (line 277)
- other 5: `Design.Album.equalizerRestHeight` (line 288)
- other 10.5: `Design.Album.equalizerStillHeight` (line 289)
- other 5: `Design.Album.equalizerRestHeight` (line 290)
- other 16: `Design.Album.equalizerHeight` (line 291)

**SongFooter** (`Album/AlbumSongRow.swift`)

- font 15.67: `Design.Album.songFooterFontSize` (line 301)
- size 11.33: `Design.Album.songFooterHeight` (line 303)
- padding 19.67: `Design.Album.songFooterTopPad` (line 306)
- padding 8: `Design.Space.m` (line 307)
- padding 21: `Design.Album.songFooterLeadingInset` (line 308)

**SongRow** (`Album/AlbumSongRow.swift`)

- spacing 13: `Design.Album.dividerNumberGap` (line 57)
- corner 2: `Design.Album.dividerPlayingCorner` (line 76)
- font 15: `Design.Album.dividerVideoIconSize` (line 84)
- font 15.33: `Design.Album.dividerNumberFontSize` (line 93)
- padding 1.55: `Design.Album.dividerActiveNumberTop` (line 100)
- padding 0.1: `Design.Album.dividerNumberTop` (line 100)
- size 14: `Design.Album.dividerNumberWidth` (line 101)
- spacing 1.67: `Design.Album.dividerSubtitleGap` (line 107)
- spacing 5.66: `Design.Album.dividerBadgeGap` (line 110)
- font 16: `Design.Album.trackTitleFontSize` (line 142)
- font 13: `Design.TextSize.footnote` (line 178)
- padding 16.36: `Design.Album.dividerTopPadNoSubtitle` (line 221)
- padding 14.2: `Design.Album.dividerTopPadSubtitle` (line 221)
- padding 4.11: `Design.Album.dividerBottomPadNoSubtitle` (line 222)
- padding 1.94: `Design.Album.dividerBottomPadSubtitle` (line 222)
- padding 24: `Design.Album.dividerLeadingInset` (line 223)
- padding 20: `Design.Page.side` (line 224)
- padding 1: `Design.Line.hairline` (line 247)

**TrackTitleLabel** (`Album/AlbumSongRow.swift`)

- font 16: `Design.Album.trackTitleFontSize` (line 317)

**AlbumDownloadIcon** (`Album/LocalAlbumView.swift`)

- constant 32: `Design.Control.small` (line 675)
- size 32: `Design.Control.small` (line 691)
- size 32: `Design.Control.small` (line 691)
- font 18: `Design.Album.downloadGlyphSize` (line 700)
- size 32: `Design.Control.small` (line 702)
- size 32: `Design.Control.small` (line 702)

**SongVideoSwitchButton** (`Album/SongVideoSwitch.swift`)

- size 44: `Design.Control.tap` (line 41)
- size 40: `Design.Album.videoSwitchButtonWidth` (line 41)

**TVCapsuleToggle** (`Album/SongVideoSwitch.swift`)

- size 34: `Design.Album.tvCapsuleWidth` (line 54)
- size 26: `Design.Album.tvCapsuleHeight` (line 54)

**TagEditorPopoverView** (`Album/TagEditorPopoverView.swift`)

- spacing 8: `Design.Space.m` (line 46)
- size 380: `Design.Album.tagEditorWidth` (line 137)
- size 560: `Design.Album.tagEditorHeight` (line 137)

### Artist

19 values of its own (`Design.Artist`).

**AppleCardsSeeAllView** (`Artist/AppleSeeAllViews.swift`)

- spacing 20: `Design.Space.xxl` (line 119)
- padding 20: `Design.Page.side` (line 124)
- padding 12: `Design.Space.l` (line 125)
- spacing 12: `Design.Space.l` (line 138)
- spacing 12: `Design.Space.l` (line 142)
- spacing 8: `Design.Space.m` (line 204)
- font 15: `Design.TextSize.subheadline` (line 207)
- size 99: `Design.Artist.circleCardWidth` (line 210)
- spacing 4: `Design.Space.xs` (line 214)
- size 155: `Design.Artist.cardWidth` (line 216)
- size 87: `Design.Artist.videoArtHeight` (line 216)
- corner 7: `Design.Artist.videoCorner` (line 218)
- font 11: `Design.TextSize.caption2` (line 222)
- size 155: `Design.Artist.cardWidth` (line 225)
- spacing 6: `Design.Space.s` (line 234)
- font 12: `Design.TextSize.caption` (line 236)

**TopSongsSeeAllView** (`Artist/AppleSeeAllViews.swift`)

- padding 80: `Design.Artist.topSongsDividerInset` (line 41)
- padding 8: `Design.Space.m` (line 44)
- spacing 12: `Design.Space.l` (line 57)
- spacing 2: `Design.Space.xxs` (line 59)
- spacing 7: `Design.Artist.songBadgeGap` (line 60)
- font 15: `Design.TextSize.subheadline` (line 62)
- font 12: `Design.TextSize.caption` (line 68)
- size 32: `Design.Control.small` (line 81)
- size 44: `Design.Control.tap` (line 81)
- padding 20: `Design.Page.side` (line 83)
- padding 8: `Design.Space.m` (line 84)

**ArtistSectionHeader** (`Artist/ArtistSectionHeader.swift`)

- spacing 10: `Design.Space.ml` (line 20)
- padding 20: `Design.Page.side` (line 31)
- padding 26: `Design.Page.sectionTop` (line 32)
- padding 10: `Design.Space.ml` (line 33)

**OnlineArtistView** (`Artist/OnlineArtistView.swift`)

- spacing 12: `Design.Space.l` (line 206)
- other 160: `Design.Artist.avatarSide` (line 207)
- padding 20: `Design.Page.side` (line 217)
- padding 12: `Design.Artist.avatarTop` (line 218)
- size 44: `Design.Artist.logoHeight` (line 255)
- size 210: `Design.Artist.logoMaxWidth` (line 256)
- size 48: `Design.Artist.logoBoxHeight` (line 257)
- padding 22: `Design.Artist.heroTitleInset` (line 259)
- padding 14: `Design.Artist.heroTitleBottom` (line 260)
- font 26: `Design.Artist.heroNameSize` (line 264)
- padding 22: `Design.Artist.heroTitleInset` (line 266)
- padding 14: `Design.Artist.heroTitleBottom` (line 267)
- padding 20: `Design.Page.side` (line 273)
- padding 22: `Design.Artist.playButtonBottom` (line 274)
- size 390: `Design.Artist.heroHeight` (line 280)
- padding 60: `Design.Artist.heroTopBleed` (line 283)
- font 22: `Design.TextSize.title2` (line 291)
- padding 20: `Design.Page.side` (line 293)
- padding 26: `Design.Page.sectionTop` (line 294)
- spacing 8: `Design.Space.m` (line 314)
- font 22: `Design.TextSize.title2` (line 316)
- font 14: `Design.Artist.seeAllChevronSize` (line 319)
- padding 20: `Design.Page.side` (line 324)
- padding 26: `Design.Page.sectionTop` (line 325)
- spacing 12: `Design.Space.l` (line 334)
- spacing 2: `Design.Space.xxs` (line 336)
- font 12: `Design.TextSize.caption` (line 338)
- font 15: `Design.TextSize.subheadline` (line 341)
- padding 20: `Design.Page.side` (line 347)
- padding 18: `Design.Artist.latestReleaseTop` (line 348)
- spacing 12: `Design.Space.l` (line 395)
- spacing 2: `Design.Space.xxs` (line 397)
- spacing 7: `Design.Artist.songBadgeGap` (line 398)
- font 12: `Design.TextSize.caption` (line 403)
- size 32: `Design.Control.small` (line 414)
- size 44: `Design.Control.tap` (line 414)
- padding 4: `Design.Space.xs` (line 416)
- spacing 12: `Design.Space.l` (line 436)
- padding 20: `Design.Page.side` (line 441)
- padding 4: `Design.Space.xs` (line 442)
- spacing 12: `Design.Space.l` (line 459)
- padding 20: `Design.Page.side` (line 464)
- padding 4: `Design.Space.xs` (line 465)
- spacing 12: `Design.Space.l` (line 484)
- padding 20: `Design.Page.side` (line 492)
- padding 4: `Design.Space.xs` (line 493)
- spacing 12: `Design.Space.l` (line 579)
- padding 20: `Design.Page.side` (line 584)
- padding 4: `Design.Space.xs` (line 585)
- spacing 4: `Design.Space.xs` (line 595)
- other 155: `Design.Artist.cardWidth` (line 596)
- size 155: `Design.Artist.cardWidth` (line 601)
- spacing 12: `Design.Space.l` (line 624)
- padding 20: `Design.Page.side` (line 629)
- padding 4: `Design.Space.xs` (line 630)
- spacing 6: `Design.Space.s` (line 644)
- spacing 4: `Design.Space.xs` (line 688)
- spacing 6: `Design.Space.s` (line 691)
- font 12: `Design.TextSize.caption` (line 693)
- size 155: `Design.Artist.cardWidth` (line 698)
- font 11: `Design.TextSize.caption2` (line 701)
- spacing 12: `Design.Space.l` (line 723)
- padding 20: `Design.Page.side` (line 728)
- padding 4: `Design.Space.xs` (line 729)
- spacing 12: `Design.Space.l` (line 747)
- padding 20: `Design.Page.side` (line 752)
- padding 4: `Design.Space.xs` (line 753)
- spacing 4: `Design.Space.xs` (line 763)
- size 155: `Design.Artist.cardWidth` (line 765)
- size 87: `Design.Artist.videoArtHeight` (line 765)
- corner 7: `Design.Artist.videoCorner` (line 767)
- font 12: `Design.TextSize.caption` (line 769)
- size 155: `Design.Artist.cardWidth` (line 772)
- font 11: `Design.TextSize.caption2` (line 775)
- size 155: `Design.Artist.cardWidth` (line 778)
- spacing 4: `Design.Space.xs` (line 796)
- size 155: `Design.Artist.cardWidth` (line 798)
- size 87: `Design.Artist.videoArtHeight` (line 798)
- corner 7: `Design.Artist.videoCorner` (line 800)
- font 12: `Design.TextSize.caption` (line 802)
- size 155: `Design.Artist.cardWidth` (line 805)
- font 11: `Design.TextSize.caption2` (line 808)
- spacing 12: `Design.Space.l` (line 835)
- spacing 8: `Design.Space.m` (line 847)
- font 15: `Design.TextSize.subheadline` (line 850)
- size 99: `Design.Artist.circleCardWidth` (line 853)
- padding 20: `Design.Page.side` (line 861)
- padding 4: `Design.Space.xs` (line 862)
- spacing 8: `Design.Space.m` (line 878)
- font 20: `Design.TextSize.title3` (line 882)
- font 13: `Design.TextSize.footnote` (line 887)
- padding 20: `Design.Page.side` (line 892)
- padding 26: `Design.Page.sectionTop` (line 893)
- font 13: `Design.TextSize.footnote` (line 895)
- padding 20: `Design.Page.side` (line 898)
- size 26: `Design.Page.sectionTop` (line 902)
- spacing 2: `Design.Space.xxs` (line 936)
- font 12: `Design.TextSize.caption` (line 938)
- font 16: `Design.TextSize.callout` (line 941)
- padding 20: `Design.Page.side` (line 944)
- padding 12: `Design.Space.l` (line 945)

### Create

14 values of its own (`Design.Create`).

**ArtMarquee** (`Create/CreateView.swift`)

- constant 96: `Design.Create.artMarqueeSide` (line 314)
- constant 10: `Design.Space.ml` (line 315)

**CodeSheet** (`Create/CreateView.swift`)

- spacing 16: `Design.Space.xl` (line 256)
- spacing 8: `Design.Space.m` (line 270)
- size 52: `Design.Create.codeBoxHeight` (line 275)
- corner 12: `Design.Corner.card` (line 276)
- corner 12: `Design.Corner.card` (line 277)
- padding 24: `Design.Space.xxxl` (line 298)

**CreateDropView** (`Create/CreateView.swift`)

- spacing 8: `Design.Space.m` (line 563)
- padding 6: `Design.Space.s` (line 568)

**CreateDropsView** (`Create/CreateView.swift`)

- spacing 12: `Design.Space.l` (line 387)
- spacing 12: `Design.Space.l` (line 388)
- padding 21.33: `Design.Create.dropsSide` (line 400)
- padding 18.33: `Design.Create.dropsTop` (line 401)
- corner 12: `Design.Corner.card` (line 464)
- size 169: `Design.Create.dropTileSize` (line 466)
- size 169: `Design.Create.dropTileSize` (line 466)
- font 34: `Design.Create.newDropIconSize` (line 468)
- font 13: `Design.TextSize.footnote` (line 471)
- padding 8: `Design.Space.m` (line 474)
- font 13: `Design.TextSize.footnote` (line 475)
- font 2: `Design.Space.xxs` (line 475)
- padding 18: `Design.Create.dropTileBottom` (line 478)
- font 13: `Design.TextSize.footnote` (line 487)
- padding 8: `Design.Space.m` (line 490)
- font 13: `Design.TextSize.footnote` (line 492)
- padding 2: `Design.Space.xxs` (line 495)
- padding 18: `Design.Create.dropTileBottom` (line 498)

**CreateSignInView** (`Create/CreateView.swift`)

- spacing 7: `Design.Create.signInGap` (line 56)
- padding 7: `Design.Create.signInTextBottom` (line 62)
- padding 6: `Design.Space.s` (line 86)
- padding 21: `Design.Create.cardPadding` (line 90)
- padding 21: `Design.Create.cardPadding` (line 92)
- spacing 10: `Design.Space.ml` (line 114)
- size 16: `Design.Create.sendArrowSize` (line 126)
- size 16: `Design.Create.sendArrowSize` (line 126)
- size 16: `Design.Create.sendArrowSize` (line 141)
- size 16: `Design.Create.sendArrowSize` (line 141)
- padding 20: `Design.Create.pillLeading` (line 180)
- padding 7: `Design.Create.pillTrailing` (line 181)
- size 50: `Design.Create.pillHeight` (line 182)

**PlaceholderArt** (`Create/CreateView.swift`)

- corner 12: `Design.Corner.card` (line 367)

### History

**HistorySessionPlays** (`History/HistorySessionPlays.swift`)

- spacing 11: `Design.Stats.historyRowGap` (line 31)
- padding 20: `Design.Page.side` (line 33)
- padding 20: `Design.Page.side` (line 38)
- spacing 12: `Design.Space.l` (line 76)
- spacing 12: `Design.Space.l` (line 80)
- spacing 2: `Design.Space.xxs` (line 85)
- other 8: `Design.Space.m` (line 101)
- size 44: `Design.Control.tap` (line 112)
- size 44: `Design.Control.tap` (line 112)
- padding 10: `Design.Space.ml` (line 118)
- padding 20: `Design.Page.side` (line 119)

**VersionRow** (`History/PlaylistHistoryView.swift`)

- constant 8: `Design.List.rowInset` (line 140)

**SessionDetailView** (`History/SessionDetailView.swift`)

- spacing 10: `Design.Space.ml` (line 105)

**SessionFilters** (`History/SessionsHeader.swift`)

- spacing 8: `Design.Space.m` (line 14)

### Library

33 values of its own (`Design.Library`).

**FavoritesView** (`Library/FavoritesView.swift`)

- spacing 10: `Design.Space.ml` (line 63)
- font 34: `Design.Library.favoritesEmptyIcon` (line 65)
- font 15: `Design.TextSize.subheadline` (line 68)
- font 13: `Design.TextSize.footnote` (line 71)
- padding 40: `Design.Library.favoritesEmptyInset` (line 76)

**LibraryHome** (`Library/LibraryHome.swift`)

- padding 8: `Design.Space.m` (line 222)

**LibrarySectionHeader** (`Library/LibraryHome.swift`)

- padding 20: `Design.Page.side` (line 39)
- padding 26: `Design.Page.sectionTop` (line 40)
- padding 10: `Design.Space.ml` (line 41)
- size 44: `Design.Control.tap` (line 54)

**LibrarySongRow** (`Library/LibraryHome.swift`)

- spacing 12: `Design.Space.l` (line 465)
- spacing 2: `Design.Space.xxs` (line 467)
- spacing 6: `Design.Space.s` (line 468)
- padding 4: `Design.Space.xs` (line 479)

**LibraryAlbumCell** (`Library/LibraryListsView.swift`)

- padding 7: `Design.Library.albumCellLabelTop` (line 410)

**LibraryAlbumLabels** (`Library/LibraryListsView.swift`)

- padding 2: `Design.Space.xxs` (line 431)

**LibraryAlbumsView** (`Library/LibraryListsView.swift`)

- padding 20: `Design.Page.side` (line 333)
- padding 12: `Design.Space.l` (line 334)
- padding 20: `Design.Page.side` (line 361)
- padding 12: `Design.Space.l` (line 362)

**LibraryArtistsView** (`Library/LibraryListsView.swift`)

- spacing 12: `Design.Space.l` (line 238)
- font 13: `Design.TextSize.footnote` (line 243)

**MediaGrid** (`Library/LibraryListsView.swift`)

- constant 12: `Design.Space.l` (line 5)

**HomeCircleIcon** (`Library/LibraryView.swift`)

- spacing 1: `Design.Library.homeCircleIconGap` (line 204)

**LibraryView** (`Library/LibraryView.swift`)

- spacing 6: `Design.Space.s` (line 398)
- font 44: `Design.Library.emptyAlbumsIcon` (line 400)
- padding 8: `Design.Space.m` (line 402)
- spacing 14: `Design.Library.importButtonGap` (line 410)
- size 132: `Design.Library.emptyButtonWidth` (line 413)
- size 21: `Design.Library.emptyButtonHeight` (line 413)
- size 132: `Design.Library.emptyButtonWidth` (line 418)
- size 21: `Design.Library.emptyButtonHeight` (line 418)
- padding 18: `Design.Library.emptyButtonsTop` (line 423)
- padding 120: `Design.Library.emptyStateTop` (line 426)
- padding 32: `Design.Page.messageSide` (line 427)

**ArtistTabBar** (`Library/LocalArtistCatalogView.swift`)

- spacing 8: `Design.Space.m` (line 177)
- spacing 8: `Design.Space.m` (line 178)
- padding 14: `Design.Library.artistTabHPad` (line 183)
- padding 7: `Design.Library.artistTabVPad` (line 184)
- padding 16: `Design.Space.xl` (line 200)
- padding 6: `Design.Space.s` (line 201)

**ArtistYearIndex** (`Library/LocalArtistCatalogView.swift`)

- constant 16: `Design.Library.yearIndexRowHeight` (line 215)
- constant 6: `Design.Space.s` (line 216)
- font 11: `Design.Library.yearIndexFont` (line 222)
- padding 6: `Design.Space.s` (line 227)
- padding 4: `Design.Space.xs` (line 242)

**LocalArtistCatalogView** (`Library/LocalArtistCatalogView.swift`)

- padding 20: `Design.Page.side` (line 368)
- padding 26: `Design.Page.sectionTop` (line 369)
- padding 20: `Design.Page.side` (line 378)
- padding 60: `Design.Page.barRoom` (line 381)
- size 320: `Design.Library.eraCoverSide` (line 460)
- size 320: `Design.Library.eraCoverSide` (line 460)
- corner 10: `Design.Corner.large` (line 461)
- corner 10: `Design.Corner.large` (line 462)
- padding 26: `Design.Page.sectionTop` (line 465)
- spacing 13: `Design.Library.artistTrackGap` (line 487)
- font 16: `Design.TextSize.callout` (line 489)
- size 14: `Design.Library.artistTrackNumberWidth` (line 491)
- font 17: `Design.TextSize.body` (line 493)
- font 12: `Design.TextSize.caption` (line 499)
- padding 28: `Design.Library.artistTrackTrailingPad` (line 502)
- padding 15.21: `Design.Library.artistTrackTop` (line 505)
- padding 15.43667: `Design.Library.artistTrackBottom` (line 506)
- padding 24: `Design.Space.xxxl` (line 507)
- padding 26.67: `Design.Library.artistTrackTrailing` (line 508)
- size 1: `Design.Line.hairline` (line 512)
- padding 51: `Design.Library.artistTrackRuleLeading` (line 513)
- padding 20: `Design.Page.side` (line 514)
- font 16: `Design.Library.artistMenuIcon` (line 545)
- size 44: `Design.Control.tap` (line 547)
- size 44: `Design.Control.tap` (line 547)
- padding 12.17: `Design.Library.artistMenuTrailing` (line 551)

**PageDotsPlacement** (`Library/PageDotsPlacement.swift`)

- constant 8: `Design.Space.m` (line 4)
- constant 23: `Design.Library.pageDotsPillHeight` (line 5)
- other 7: `Design.Stats.pageDotSize` (line 72)
- other 7: `Design.Stats.pageDotGap` (line 72)
- other 7: `Design.Stats.pageDotSize` (line 73)

**PinHistoryView** (`Library/PinHistoryView.swift`)

- padding 20: `Design.Page.side` (line 17)
- padding 20: `Design.Page.side` (line 22)
- padding 8: `Design.Space.m` (line 23)
- padding 24: `Design.Space.xxxl` (line 30)
- padding 20: `Design.Page.side` (line 45)
- spacing 12: `Design.Space.l` (line 54)
- spacing 2: `Design.Space.xxs` (line 56)
- size 44: `Design.Control.tap` (line 71)
- size 44: `Design.Control.tap` (line 71)
- padding 20: `Design.Page.side` (line 77)
- padding 4: `Design.Space.xs` (line 78)

**AddToPlaylistSheet** (`Library/PlaylistsView.swift`)

- spacing 13: `Design.Library.addPlaylistRowGap` (line 364)
- corner 5: `Design.Library.addPlaylistArtCorner` (line 365)
- size 48: `Design.Library.addPlaylistArt` (line 367)
- size 48: `Design.Library.addPlaylistArt` (line 367)
- spacing 13: `Design.Library.addPlaylistRowGap` (line 410)
- other 48: `Design.Library.addPlaylistArt` (line 411)
- corner 5: `Design.Library.addPlaylistArtCorner` (line 412)
- spacing 2: `Design.Space.xxs` (line 413)

**PlaylistsView** (`Library/PlaylistsView.swift`)

- spacing 12: `Design.Space.l` (line 16)
- spacing 12: `Design.Space.l` (line 17)
- padding 21.33: `Design.Library.playlistsSide` (line 35)
- padding 18.33: `Design.Library.playlistsTop` (line 36)
- corner 12: `Design.Corner.card` (line 49)
- size 169: `Design.Library.playlistTileSide` (line 51)
- size 169: `Design.Library.playlistTileSide` (line 51)
- font 34: `Design.Library.newPlaylistIcon` (line 54)
- font 13: `Design.TextSize.footnote` (line 58)
- padding 8: `Design.Space.m` (line 61)
- font 13: `Design.TextSize.footnote` (line 63)
- padding 2: `Design.Space.xxs` (line 64)
- padding 18: `Design.Library.playlistTileBottom` (line 67)
- font 13: `Design.TextSize.footnote` (line 77)
- padding 8: `Design.Space.m` (line 80)
- font 13: `Design.TextSize.footnote` (line 82)
- padding 2: `Design.Space.xxs` (line 85)
- padding 18: `Design.Library.playlistTileBottom` (line 88)

### Lyrics

17 values of its own (`Design.Lyrics`).

**AttachLyricsSheet** (`Lyrics/AttachLyricsSheet.swift`)

- size 130: `Design.Lyrics.attachLyricsEditorMinHeight` (line 43)
- font 13: `Design.TextSize.footnote` (line 44)
- spacing 8: `Design.Space.m` (line 48)
- spacing 4: `Design.Space.xs` (line 95)

**LyricsPane** (`Lyrics/LyricsPane.swift`)

- spacing 12: `Design.Space.l` (line 91)
- padding 20.3: `Design.Lyrics.lyricsSubheadTop` (line 102)
- spacing 2: `Design.Space.xxs` (line 205)
- font 13: `Design.TextSize.footnote` (line 207)
- font 11: `Design.TextSize.caption2` (line 210)
- size 21: `Design.Lyrics.lyricsOffsetButtonHeight` (line 215)
- padding 18.7: `Design.Lyrics.lyricsLinesTop` (line 306)
- padding 80: `Design.Lyrics.lyricsLinesBottom` (line 307)
- padding 33: `Design.Lyrics.lyricsSideInset` (line 308)
- padding 33: `Design.Lyrics.lyricsSideInset` (line 309)
- size 338: `Design.Lyrics.lyricsSlotHeight` (line 319)
- size 1: `Design.Lyrics.lyricsAnchorSide` (line 337)
- size 1: `Design.Lyrics.lyricsAnchorSide` (line 337)
- spacing 12: `Design.Space.l` (line 340)
- spacing 14: `Design.Lyrics.lyricsEmptyGap` (line 373)
- font 14: `Design.Lyrics.lyricsAttachLabelSize` (line 380)
- padding 16: `Design.Space.xl` (line 382)
- padding 9: `Design.Lyrics.lyricsAttachPadY` (line 383)
- spacing 2: `Design.Space.xxs` (line 410)
- font 30: `Design.Lyrics.lyricsLineFontSize` (line 422)
- font 15: `Design.TextSize.subheadline` (line 428)
- padding 2: `Design.Space.xxs` (line 434)
- spacing 8: `Design.Space.m` (line 522)
- font 17: `Design.TextSize.body` (line 524)
- size 21: `Design.Lyrics.lyricsSubheadHeight` (line 526)
- padding 33: `Design.Lyrics.lyricsSideInset` (line 530)
- size 21: `Design.Lyrics.lyricsSubheadHeight` (line 531)
- font 17: `Design.TextSize.body` (line 536)
- padding 106: `Design.Lyrics.lyricsEmptyTop` (line 539)

**LyricOffsetPopoverView** (`Lyrics/LyricsPopovers.swift`)

- spacing 12: `Design.Space.l` (line 107)
- font 15: `Design.TextSize.subheadline` (line 110)
- font 14: `Design.Lyrics.lyricOffsetValueSize` (line 114)
- font 12: `Design.TextSize.caption` (line 119)
- spacing 8: `Design.Space.m` (line 122)

**MeaningContent** (`Lyrics/LyricsPopovers.swift`)

- spacing 3: `Design.Lyrics.meaningLineSpacing` (line 84)

**MeaningSheet** (`Lyrics/LyricsPopovers.swift`)

- constant 20: `Design.Page.side` (line 12)
- constant 12: `Design.Lyrics.popoverScrollEnd` (line 13)
- spacing 16: `Design.Space.xl` (line 30)
- spacing 12: `Design.Space.l` (line 55)

### NowPlaying

143 values of its own (`Design.NowPlaying`).

**CleanSongSheet** (`NowPlaying/CleanSongSheet.swift`)

- constant 22: `Design.NowPlaying.cleanSheetCircle` (line 8)
- spacing 18: `Design.NowPlaying.cleanSheetStack` (line 16)
- padding 24: `Design.Space.xxxl` (line 26)
- padding 28: `Design.NowPlaying.cleanSheetTop` (line 27)
- spacing 4: `Design.Space.xs` (line 49)
- padding 6: `Design.Space.s` (line 60)
- spacing 8: `Design.Space.m` (line 92)
- spacing 8: `Design.Space.m` (line 97)
- spacing 14: `Design.NowPlaying.cleanStepGap` (line 124)
- size 2: `Design.NowPlaying.cleanStepLineWidth` (line 130)
- size 16: `Design.NowPlaying.cleanStepLineHeight` (line 130)
- spacing 6: `Design.Space.s` (line 133)

**GlassMorph** (`NowPlaying/GlassMorph.swift`)

- constant 8: `Design.NowPlaying.glassContainerRim` (line 290)
- constant 12: `Design.NowPlaying.glassArtMargin` (line 299)

**ListFadeMask** (`NowPlaying/ListFadeMask.swift`)

- size 24: `Design.NowPlaying.listFadeTopHeight` (line 25)
- size 40: `Design.NowPlaying.listFadeBottomHeight` (line 37)

**MarqueeText** (`NowPlaying/MarqueeText.swift`)

- constant 40: `Design.NowPlaying.marqueeGap` (line 26)

**NativeBackdropView** (`NowPlaying/NativeBackdrop.swift`)

- padding 40: `Design.NowPlaying.backdropEffectInset` (line 93)

**NativeMiniPlayer** (`NowPlaying/NativeNowPlaying.swift`)

- constant 30: `Design.NowPlaying.miniArtSide` (line 45)
- font 19: `Design.NowPlaying.miniTransportFont` (line 48)
- spacing 8: `Design.Space.m` (line 52)
- font 13: `Design.TextSize.footnote` (line 58)
- font 12: `Design.TextSize.caption` (line 63)
- size 44: `Design.Control.tap` (line 74)
- size 44: `Design.Control.tap` (line 74)
- size 44: `Design.Control.tap` (line 81)
- size 44: `Design.Control.tap` (line 81)
- padding 2: `Design.NowPlaying.miniTrailingInset` (line 88)
- padding 16: `Design.Space.xl` (line 91)

**PlaybackBarRow** (`NowPlaying/NowPlayingProgressBars.swift`)

- constant 40: `Design.NowPlaying.commentWaveHeight` (line 207)
- constant 48: `Design.NowPlaying.commentWaveExpandedHeight` (line 208)
- constant 28.18: `Design.NowPlaying.progressBarTop` (line 209)
- constant 342: `Design.NowPlaying.progressBarSlotWidth` (line 210)
- constant 326: `Design.NowPlaying.progressBarWidth` (line 211)
- constant 40: `Design.NowPlaying.progressTimeColumn` (line 212)
- font 12: `Design.TextSize.caption` (line 272)
- size 14.133: `Design.NowPlaying.progressTimeHeight` (line 287)
- font 12: `Design.TextSize.caption` (line 290)
- size 14.133: `Design.NowPlaying.progressTimeHeight` (line 297)
- padding 5.73: `Design.NowPlaying.progressLabelTop` (line 305)

**ProgressBarView** (`NowPlaying/NowPlayingProgressBars.swift`)

- constant 1.5: `Design.NowPlaying.progressFillOverhang` (line 28)
- other 40: `Design.NowPlaying.progressBarViewWidth` (line 73)
- other 44: `Design.Control.tap` (line 114)
- other 26: `Design.NowPlaying.scrubCatcherReach` (line 114)

**WaveformShape** (`NowPlaying/NowPlayingProgressBars.swift`)

- other 2: `Design.NowPlaying.waveBarGap` (line 386)
- other 2: `Design.NowPlaying.waveBarGap` (line 386)
- other 0.5: `Design.NowPlaying.waveBarPressedGap` (line 386)

**NowPlayingView** (`NowPlaying/NowPlayingView.swift`)

- constant 125: `Design.NowPlaying.commentsOpenDrop` (line 128)
- constant 523: `Design.NowPlaying.queueCut` (line 129)
- constant 18: `Design.NowPlaying.swipeTextGap` (line 306)
- font 29.9: `Design.NowPlaying.transportSkipFont` (line 343)
- size 39.7: `Design.NowPlaying.transportSkipWidth` (line 344)
- size 22.7: `Design.NowPlaying.transportSkipHeight` (line 344)
- padding 69.67: `Design.NowPlaying.transportPrevGap` (line 353)
- size 31.7: `Design.NowPlaying.playGlyphWidth` (line 360)
- size 35.7: `Design.NowPlaying.playGlyphHeight` (line 360)
- padding 69.66: `Design.NowPlaying.transportPlayGap` (line 383)
- font 29.9: `Design.NowPlaying.transportSkipFont` (line 386)
- size 39.7: `Design.NowPlaying.transportSkipWidth` (line 387)
- size 22.7: `Design.NowPlaying.transportSkipHeight` (line 387)
- padding 42.64: `Design.NowPlaying.transportTop` (line 400)
- font 14.2: `Design.NowPlaying.speakerIconFont` (line 442)
- size 8.3: `Design.NowPlaying.speakerIconWidth` (line 452)
- size 12.3: `Design.NowPlaying.speakerIconHeight` (line 452)
- padding 8: `Design.Space.m` (line 464)
- padding 7.33: `Design.NowPlaying.volumeTrailing` (line 465)
- font 13.9: `Design.NowPlaying.speakerWaveFont` (line 467)
- size 18.3: `Design.NowPlaying.speakerWaveWidth` (line 476)
- size 13.7: `Design.NowPlaying.speakerWaveHeight` (line 476)
- padding 35: `Design.NowPlaying.volumeGroupLeading` (line 478)
- padding 34.37: `Design.NowPlaying.volumeGroupTrailing` (line 479)
- padding 61.37: `Design.NowPlaying.volumeRowTop` (line 485)
- size 38: `Design.NowPlaying.buttonCircle` (line 519)
- size 38: `Design.NowPlaying.buttonCircle` (line 519)
- font 20.6: `Design.NowPlaying.lyricsGlyphFont` (line 550)
- size 22.3: `Design.NowPlaying.lyricsGlyphWidth` (line 551)
- size 21: `Design.NowPlaying.lyricsGlyphHeight` (line 551)
- font 20.3: `Design.NowPlaying.airplayFont` (line 560)
- size 44: `Design.Control.tap` (line 563)
- size 44: `Design.Control.tap` (line 563)
- size 44: `Design.Control.tap` (line 567)
- size 44: `Design.Control.tap` (line 567)
- font 21: `Design.NowPlaying.queueGlyphFont` (line 577)
- size 44: `Design.Control.tap` (line 581)
- size 44: `Design.Control.tap` (line 581)
- size 38: `Design.NowPlaying.buttonCircle` (line 585)
- size 38: `Design.NowPlaying.buttonCircle` (line 585)
- padding 81.1: `Design.NowPlaying.controlRowAirplayGap` (line 601)
- padding 70: `Design.NowPlaying.controlRowQueueGap` (line 603)
- padding 10.6: `Design.NowPlaying.controlRowLeading` (line 607)
- padding 8: `Design.Space.m` (line 611)
- padding 21.05: `Design.NowPlaying.controlRowTop` (line 611)
- padding 56.67: `Design.NowPlaying.controlRowBottom` (line 612)
- corner 2.5: `Design.NowPlaying.dragBarCorner` (line 627)
- size 60: `Design.NowPlaying.dragBarWidth` (line 629)
- size 4: `Design.NowPlaying.dragBarHeight` (line 629)
- padding 54: `Design.NowPlaying.dragBarTop` (line 631)
- spacing 16: `Design.Space.xl` (line 647)
- padding 4: `Design.NowPlaying.nowPlayingViewTrailingPadding` (line 650)
- font 20.5: `Design.NowPlaying.favoriteIconFont` (line 662)
- size 32: `Design.Control.small` (line 690)
- size 32: `Design.Control.small` (line 690)
- spacing 0.9: `Design.NowPlaying.titleColumnSpacing` (line 729)
- spacing 6.67: `Design.NowPlaying.titleBadgeSpacing` (line 741)
- padding 8: `Design.Space.m` (line 750)
- padding 8: `Design.NowPlaying.nowPlayingViewPadding` (line 761)
- size 23.555: `Design.NowPlaying.titleRowHeight` (line 764)
- size 23.555: `Design.NowPlaying.titleRowHeight` (line 770)
- size 22.377: `Design.NowPlaying.artistRowHeight` (line 783)
- size 22.377: `Design.NowPlaying.artistRowHeight` (line 789)
- spacing 0.9: `Design.NowPlaying.titleColumnSpacing` (line 810)
- spacing 6.67: `Design.NowPlaying.titleBadgeSpacing` (line 813)
- size 23.555: `Design.NowPlaying.titleRowHeight` (line 823)
- size 22.377: `Design.NowPlaying.artistRowHeight` (line 826)
- padding 32: `Design.NowPlaying.titleSide` (line 873)
- padding 32: `Design.NowPlaying.titleSide` (line 874)
- padding 90.33: `Design.NowPlaying.titleTop` (line 875)
- size 249.33: `Design.NowPlaying.artSlotSide` (line 908)
- size 249.33: `Design.NowPlaying.artSlotSide` (line 908)
- size 249.33: `Design.NowPlaying.artSlotSide` (line 996)
- size 249.33: `Design.NowPlaying.artSlotSide` (line 996)
- padding 68.33: `Design.NowPlaying.artTop` (line 1125)
- size 325: `Design.NowPlaying.landscapeArtSide` (line 1199)
- size 325: `Design.NowPlaying.landscapeArtSide` (line 1199)
- padding 14.69: `Design.NowPlaying.landscapeBarBottom` (line 1224)
- padding 32.67: `Design.NowPlaying.landscapeColumnPad` (line 1228)
- padding 32.67: `Design.NowPlaying.landscapeColumnPad` (line 1229)
- padding 24: `Design.Space.xxxl` (line 1232)
- size 844: `Design.NowPlaying.nowPlayingViewMaxHeight` (line 1438)

**AccessoryCircle** (`NowPlaying/PlaybackMenuContent.swift`)

- constant 32: `Design.Control.small` (line 64)

**MenuSlidersView** (`NowPlaying/PlaybackMenuContent.swift`)

- font 13: `Design.TextSize.footnote` (line 362)
- font 13: `Design.TextSize.footnote` (line 397)

**PlayerDotMenuButton** (`NowPlaying/PlaybackMenuContent.swift`)

- size 32: `Design.Control.small` (line 244)
- size 32: `Design.Control.small` (line 244)

**SpeedPitchMenuContent** (`NowPlaying/PlaybackMenuContent.swift`)

- font 13: `Design.TextSize.footnote` (line 38)

**PopupBarButtons** (`NowPlaying/PopupBar.swift`)

- size 44: `Design.Control.tap` (line 53)
- size 44: `Design.Control.tap` (line 53)
- size 44: `Design.Control.tap` (line 60)
- size 44: `Design.Control.tap` (line 60)
- padding 2: `Design.Space.xxs` (line 67)

**PlayCirclePressStyle** (`NowPlaying/PressStyles.swift`)

- constant 57.33: `Design.NowPlaying.playPressedCircle` (line 11)
- constant 71.5: `Design.NowPlaying.playRestCircle` (line 12)

**QueueHeaderOverlay** (`NowPlaying/QueueListView.swift`)

- size 72: `Design.NowPlaying.queueHeaderArt` (line 102)
- size 72: `Design.NowPlaying.queueHeaderArt` (line 102)
- spacing 9: `Design.NowPlaying.queueHeaderTextGap` (line 104)
- font 17: `Design.TextSize.body` (line 106)
- font 15: `Design.TextSize.subheadline` (line 111)
- padding 12.67: `Design.NowPlaying.queueHeaderTextLead` (line 122)
- spacing 16: `Design.Space.xl` (line 127)
- padding 12: `Design.Space.l` (line 131)
- font 17.5: `Design.NowPlaying.queueFavoriteIcon` (line 139)
- size 32: `Design.Control.small` (line 144)
- size 32: `Design.Control.small` (line 144)
- padding 32: `Design.NowPlaying.queueHeaderSide` (line 169)
- spacing 13: `Design.NowPlaying.queueModePillGap` (line 203)
- padding 32: `Design.NowPlaying.queueHeaderSide` (line 228)
- padding 15: `Design.NowPlaying.queuePillsTop` (line 233)
- font 17: `Design.TextSize.body` (line 275)
- padding 106: `Design.NowPlaying.queueEmptyTextTop` (line 278)
- padding 20.3: `Design.NowPlaying.queueSubheadTop` (line 283)
- padding 79: `Design.NowPlaying.queueHeaderTop` (line 298)
- spacing 8: `Design.Space.m` (line 340)
- font 17: `Design.TextSize.body` (line 344)
- size 21: `Design.NowPlaying.queueSubheadHeight` (line 346)
- padding 33: `Design.NowPlaying.queueSubheadSide` (line 350)
- padding 33: `Design.NowPlaying.queueSubheadSide` (line 351)
- size 21: `Design.NowPlaying.queueSubheadHeight` (line 352)
- spacing 3: `Design.NowPlaying.iconGap` (line 359)
- font 12: `Design.TextSize.caption` (line 362)
- font 11: `Design.TextSize.caption2` (line 365)
- size 16: `Design.NowPlaying.queueTextLineHeight` (line 368)
- padding 20.3: `Design.NowPlaying.queueSubheadTop` (line 411)
- font 13: `Design.TextSize.footnote` (line 418)
- size 16: `Design.NowPlaying.queueTextLineHeight` (line 420)
- padding 33: `Design.NowPlaying.queueSubheadSide` (line 421)
- padding 5: `Design.NowPlaying.queueSourceTop` (line 422)
- padding 20.3: `Design.NowPlaying.queueSubheadTop` (line 470)
- font 17: `Design.TextSize.body` (line 479)
- padding 106: `Design.NowPlaying.queueEmptyTextTop` (line 482)
- padding 18.7: `Design.NowPlaying.upNextListTop` (line 497)
- size 71.67: `Design.NowPlaying.queueModePillWidth` (line 533)
- size 38: `Design.NowPlaying.queueModePillMaxHeight` (line 534)

**SongCommentBubble** (`NowPlaying/SongCommentsViews.swift`)

- spacing 2: `Design.Space.xxs` (line 93)
- spacing 8: `Design.Space.m` (line 94)
- spacing 3: `Design.NowPlaying.iconGap` (line 101)
- padding 8: `Design.Space.m` (line 115)
- padding 9: `Design.NowPlaying.commentBubbleBottom` (line 116)
- padding 14: `Design.NowPlaying.commentBubbleLead` (line 117)
- padding 13: `Design.NowPlaying.commentBubbleTrail` (line 118)
- corner 18: `Design.NowPlaying.commentBubbleCorner` (line 119)
- corner 18: `Design.NowPlaying.commentBubbleCorner` (line 120)

**SongCommentCountButton** (`NowPlaying/SongCommentsViews.swift`)

- constant 64: `Design.NowPlaying.commentCountWidth` (line 10)
- spacing 4: `Design.Space.xs` (line 14)
- size 32: `Design.Control.small` (line 23)

**SongCommentRow** (`NowPlaying/SongCommentsViews.swift`)

- spacing 10: `Design.Space.ml` (line 421)
- spacing 3: `Design.NowPlaying.commentRowGap` (line 424)
- padding 7: `Design.NowPlaying.commentReplyVertical` (line 441)
- padding 9: `Design.NowPlaying.commentRowVertical` (line 441)
- corner 12: `Design.Corner.card` (line 443)
- corner 6: `Design.NowPlaying.songCommentRowPadding` (line 443)
- padding 40: `Design.NowPlaying.commentReplyIndent` (line 456)
- spacing 6: `Design.Space.s` (line 463)
- spacing 4: `Design.Space.xs` (line 469)
- spacing 6: `Design.Space.s` (line 477)
- spacing 3: `Design.NowPlaying.iconGap` (line 502)
- spacing 16: `Design.Space.xl` (line 538)
- padding 2: `Design.Space.xxs` (line 556)
- spacing 1: `Design.NowPlaying.commentLikeGap` (line 571)
- size 34: `Design.NowPlaying.commentLikeWidth` (line 582)
- size 40: `Design.NowPlaying.commentLikeHeight` (line 582)

**SongCommentTimeButton** (`NowPlaying/SongCommentsViews.swift`)

- spacing 4: `Design.Space.xs` (line 381)
- padding 12: `Design.Space.l` (line 394)
- size 32: `Design.Control.small` (line 395)

**SongCommentsPane** (`NowPlaying/SongCommentsViews.swift`)

- constant 481: `Design.NowPlaying.commentsPaneHeight` (line 164)
- padding 14: `Design.NowPlaying.commentChipsTop` (line 174)
- padding 20: `Design.Page.side` (line 175)
- spacing 6: `Design.Space.s` (line 196)
- spacing 4: `Design.Space.xs` (line 209)
- size 32: `Design.Control.small` (line 216)
- padding 6: `Design.Space.s` (line 217)
- spacing 6: `Design.NowPlaying.commentChipGap` (line 229)
- size 11: `Design.NowPlaying.commentEqualizerWidth` (line 235)
- size 12: `Design.NowPlaying.commentEqualizerHeight` (line 235)
- padding 12: `Design.Space.l` (line 238)
- size 32: `Design.Control.small` (line 239)
- padding 48: `Design.NowPlaying.commentEmptyTop` (line 256)
- padding 20: `Design.Page.side` (line 264)
- padding 8: `Design.Space.m` (line 265)
- padding 12: `Design.Space.l` (line 266)
- size 60: `Design.NowPlaying.commentComposerSlot` (line 292)
- padding 12: `Design.Space.l` (line 296)
- padding 6: `Design.Space.s` (line 297)
- size 140: `Design.NowPlaying.commentKeyboardShade` (line 302)
- spacing 6: `Design.Space.s` (line 312)
- spacing 6: `Design.Space.s` (line 314)
- size 26: `Design.NowPlaying.commentReplyX` (line 325)
- size 26: `Design.NowPlaying.commentReplyX` (line 325)
- padding 8: `Design.Space.m` (line 331)
- spacing 8: `Design.Space.m` (line 333)
- padding 16: `Design.Space.xl` (line 357)
- padding 6: `Design.Space.s` (line 358)
- size 44: `Design.Control.tap` (line 359)
- corner 22: `Design.NowPlaying.commentComposerCorner` (line 360)

**View** (`NowPlaying/SongCommentsViews.swift`)

- padding 8: `Design.Space.m` (line 615)
- size 22: `Design.NowPlaying.commentBadgeHeight` (line 616)

**TrackInfoBody** (`NowPlaying/TrackInfoPopoverView.swift`)

- font 11: `Design.TextSize.caption2` (line 250)

**TrackInfoPopoverView** (`NowPlaying/TrackInfoPopoverView.swift`)

- size 350: `Design.NowPlaying.audioSpecsWidth` (line 76)
- size 480: `Design.NowPlaying.audioSpecsHeight` (line 76)

**UpNextInteractiveRow** (`NowPlaying/UpNextList.swift`)

- constant 74: `Design.NowPlaying.upNextDeleteReveal` (line 352)
- font 16: `Design.NowPlaying.upNextTrashIcon` (line 391)
- size 56: `Design.NowPlaying.upNextDeleteWidth` (line 393)
- size 46: `Design.NowPlaying.upNextDeleteHeight` (line 393)
- padding 24: `Design.Space.xxxl` (line 397)
- size 56: `Design.NowPlaying.upNextRowHeight` (line 419)
- size 52: `Design.NowPlaying.upNextTouchWidth` (line 419)
- padding 18: `Design.NowPlaying.upNextTouchTrail` (line 421)
- corner 10: `Design.Corner.large` (line 441)
- padding 18: `Design.NowPlaying.upNextDragInset` (line 443)
- size 56: `Design.NowPlaying.upNextRowHeight` (line 519)

**UpNextList** (`NowPlaying/UpNextList.swift`)

- padding 18.7: `Design.NowPlaying.upNextListTop` (line 63)
- constant 56: `Design.NowPlaying.upNextRowHeight` (line 121)

**UpNextRow** (`NowPlaying/UpNextList.swift`)

- corner 8.5: `Design.NowPlaying.upNextArtCorner` (line 237)
- size 48: `Design.NowPlaying.upNextArtSide` (line 239)
- size 48: `Design.NowPlaying.upNextArtSide` (line 239)
- corner 8.5: `Design.NowPlaying.upNextArtCorner` (line 243)
- corner 8.5: `Design.NowPlaying.upNextArtCorner` (line 246)
- spacing 2: `Design.Space.xxs` (line 251)
- font 17: `Design.TextSize.body` (line 253)
- size 1: `Design.NowPlaying.upNextRowWidth` (line 259)
- size 1: `Design.NowPlaying.upNextRowHeightUpNextRow` (line 259)
- font 13: `Design.TextSize.footnote` (line 264)
- padding 13: `Design.NowPlaying.upNextTextLead` (line 269)
- font 14: `Design.NowPlaying.upNextHandleIcon` (line 276)
- size 22: `Design.NowPlaying.upNextHandleWidth` (line 278)
- size 11.33: `Design.NowPlaying.upNextHandleHeight` (line 278)
- padding 32: `Design.NowPlaying.upNextRowLead` (line 280)
- padding 35: `Design.NowPlaying.upNextRowTrail` (line 281)
- size 56: `Design.NowPlaying.upNextRowHeight` (line 282)

### Onboarding

36 values of its own (`Design.Onboarding`).

**CreatePage** (`Onboarding/OnboardingView.swift`)

- spacing 30: `Design.Onboarding.pageStack` (line 280)
- spacing 12: `Design.Space.l` (line 286)
- font 40: `Design.Onboarding.pageTitleSize` (line 288)
- padding 32: `Design.Page.messageSide` (line 300)

**DropCard** (`Onboarding/OnboardingView.swift`)

- spacing 18: `Design.Onboarding.dropCardStack` (line 318)
- spacing 4: `Design.Space.xs` (line 320)
- spacing 6: `Design.Space.s` (line 327)
- spacing 6: `Design.Space.s` (line 328)
- padding 10: `Design.Space.ml` (line 332)
- padding 5: `Design.Onboarding.versionChipPadY` (line 333)
- spacing 3: `Design.Onboarding.barGap` (line 342)
- size 44: `Design.Onboarding.dropBarsHeight` (line 349)
- padding 14: `Design.Onboarding.shareChipPadX` (line 353)
- padding 8: `Design.Space.m` (line 354)
- padding 22: `Design.Onboarding.dropCardPad` (line 362)

**FeatureRow** (`Onboarding/OnboardingView.swift`)

- spacing 16: `Design.Space.xl` (line 249)
- font 20: `Design.Onboarding.featureIconSize` (line 251)
- size 48: `Design.Onboarding.featureIconTile` (line 253)
- size 48: `Design.Onboarding.featureIconTile` (line 253)
- spacing 3: `Design.Onboarding.textLineGap` (line 255)

**GlassRecord** (`Onboarding/OnboardingView.swift`)

- padding 48: `Design.Onboarding.recordArcInset` (line 184)
- size 92: `Design.Onboarding.recordCenterSide` (line 192)
- size 92: `Design.Onboarding.recordCenterSide` (line 192)
- font 34: `Design.Onboarding.recordIconSize` (line 195)

**HeroPage** (`Onboarding/OnboardingView.swift`)

- spacing 36: `Design.Onboarding.heroSpacing` (line 131)
- size 250: `Design.Onboarding.recordSide` (line 134)
- size 250: `Design.Onboarding.recordSide` (line 134)
- spacing 10: `Design.Space.ml` (line 137)
- font 52: `Design.Onboarding.heroTitleSize` (line 139)
- padding 32: `Design.Page.messageSide` (line 151)

**ListeningPage** (`Onboarding/OnboardingView.swift`)

- spacing 30: `Design.Onboarding.pageStack` (line 220)
- font 40: `Design.Onboarding.pageTitleSize` (line 223)
- spacing 18: `Design.Onboarding.glassGroupSpacing` (line 225)
- spacing 24: `Design.Onboarding.featureListSpacing` (line 226)
- padding 32: `Design.Page.messageSide` (line 236)

**OnboardingView** (`Onboarding/OnboardingView.swift`)

- padding 20: `Design.Page.side` (line 43)
- padding 8: `Design.Space.m` (line 47)
- spacing 22: `Design.Onboarding.controlsSpacing` (line 54)
- spacing 8: `Design.Space.m` (line 55)
- size 8: `Design.Onboarding.pageDotSize` (line 59)
- padding 6: `Design.Space.s` (line 72)
- padding 32: `Design.Onboarding.buttonSide` (line 76)

**TermsGate** (`Onboarding/OnboardingView.swift`)

- spacing 22: `Design.Onboarding.controlsSpacing` (line 405)
- padding 32: `Design.Page.messageSide` (line 411)
- padding 32: `Design.Onboarding.buttonSide` (line 415)
- padding 8: `Design.Space.m` (line 417)

**TipCard** (`Onboarding/Tips.swift`)

- spacing 12: `Design.Space.l` (line 187)
- font 28: `Design.Onboarding.tipIconSize` (line 190)
- size 34: `Design.Onboarding.tipIconWidth` (line 192)
- spacing 3: `Design.Onboarding.textLineGap` (line 194)
- font 13: `Design.Onboarding.tipCloseSize` (line 205)
- padding 6: `Design.Space.s` (line 207)
- padding 14: `Design.Onboarding.tipPadX` (line 212)
- padding 18: `Design.Onboarding.tipPadY` (line 213)

**PressRipple** (`Onboarding/Tour.swift`)

- size 44: `Design.Onboarding.pressRippleSize` (line 295)
- size 44: `Design.Onboarding.pressRippleSize` (line 295)
- size 18: `Design.Onboarding.pressDotSize` (line 297)
- size 18: `Design.Onboarding.pressDotSize` (line 297)

**TourOverlay** (`Onboarding/Tour.swift`)

- corner 22: `Design.Onboarding.spotlightCorner` (line 223)
- spacing 14: `Design.Onboarding.tourCardStack` (line 238)
- font 26: `Design.Onboarding.tourIconSize` (line 240)
- size 56: `Design.Onboarding.tourIconTile` (line 241)
- size 56: `Design.Onboarding.tourIconTile` (line 241)
- spacing 6: `Design.Space.s` (line 243)
- spacing 6: `Design.Space.s` (line 251)
- padding 24: `Design.Space.xxxl` (line 260)
- size 340: `Design.Onboarding.tourCardMaxWidth` (line 261)
- padding 120: `Design.Onboarding.tourEdgeRoom` (line 268)
- padding 20: `Design.Page.side` (line 269)
- padding 62: `Design.Onboarding.tourTopRoom` (line 283)
- padding 20: `Design.Page.side` (line 284)

### QueueTab

8 values of its own (`Design.QueueTab`).

**DuplicateCard** (`QueueTab/DuplicatesView.swift`)

- spacing 6: `Design.Space.s` (line 258)
- corner 18: `Design.QueueTab.duplicateCardArtCorner` (line 260)
- padding 8: `Design.Space.m` (line 266)
- padding 16: `Design.Space.xl` (line 275)
- corner 28: `Design.QueueTab.duplicateCardCorner` (line 276)

**DuplicateCopyRow** (`QueueTab/DuplicatesView.swift`)

- spacing 12: `Design.Space.l` (line 31)
- corner 6: `Design.Corner.small` (line 32)
- spacing 2: `Design.Space.xxs` (line 33)

**DuplicateOverview** (`QueueTab/DuplicatesView.swift`)

- spacing 12: `Design.Space.l` (line 70)
- spacing 8: `Design.Space.m` (line 91)
- padding 40: `Design.QueueTab.duplicateEmptyInset` (line 102)
- spacing 12: `Design.Space.l` (line 111)
- padding 20: `Design.Page.side` (line 115)
- spacing 10: `Design.Space.ml` (line 132)

**DuplicateReviewView** (`QueueTab/DuplicatesView.swift`)

- spacing 16: `Design.Space.xl` (line 181)
- padding 32: `Design.QueueTab.duplicateReviewInset` (line 200)
- padding 32: `Design.QueueTab.duplicateReviewInset` (line 210)
- padding 8: `Design.Space.m` (line 214)

**TrailingIconLabel** (`QueueTab/DuplicatesView.swift`)

- spacing 4: `Design.Space.xs` (line 245)

**QueueFileRows** (`QueueTab/QueueFileRows.swift`)

- spacing 8: `Design.Space.m` (line 84)
- size 40: `Design.QueueTab.queueFileTrashSide` (line 133)
- size 40: `Design.QueueTab.queueFileTrashSide` (line 133)

**QueueTabView** (`QueueTab/QueueTabView.swift`)

- padding 8: `Design.Space.m` (line 25)
- padding 60: `Design.Page.barRoom` (line 26)
- spacing 14: `Design.QueueTab.queueSectionGap` (line 55)
- spacing 28: `Design.QueueTab.queueStorageStatGap` (line 57)
- padding 40: `Design.QueueTab.queueTabViewLeadingPadding` (line 73)
- spacing 4: `Design.Space.xs` (line 142)
- spacing 4: `Design.Space.xs` (line 158)
- spacing 14: `Design.QueueTab.queueSectionGap` (line 181)
- spacing 12: `Design.Space.l` (line 183)
- spacing 4: `Design.Space.xs` (line 215)

### Search

12 values of its own (`Design.Search`).

**SearchView** (`Search/SearchView.swift`)

- padding 2: `Design.Search.searchScopeInset` (line 78)
- padding 2: `Design.Search.searchScopeInset` (line 78)
- padding 20: `Design.Page.side` (line 94)
- padding 12: `Design.Search.searchBarSide` (line 111)
- spacing 7: `Design.Search.genreGridGap` (line 326)
- spacing 7: `Design.Search.genreGridGap` (line 326)
- spacing 2: `Design.Space.xxs` (line 336)
- font 13: `Design.TextSize.footnote` (line 338)
- font 11: `Design.Search.genreCountSize` (line 342)
- padding 8: `Design.Space.m` (line 346)
- size 62: `Design.Search.genreCardHeight` (line 347)
- corner 12: `Design.Corner.card` (line 350)
- corner 12: `Design.Corner.card` (line 352)
- spacing 9: `Design.Search.rowIconGap` (line 403)
- padding 8: `Design.Space.m` (line 862)
- spacing 12: `Design.Space.l` (line 893)
- spacing 2: `Design.Space.xxs` (line 895)
- padding 10: `Design.Space.ml` (line 905)
- spacing 9: `Design.Search.rowIconGap` (line 1021)
- font 17: `Design.Search.searchIconSize` (line 1023)
- size 16.3: `Design.Search.searchIconWidth` (line 1025)
- font 17: `Design.TextSize.body` (line 1032)
- size 52: `Design.Search.suggestionRowHeight` (line 1038)
- size 32: `Design.Control.small` (line 1080)
- size 44: `Design.Control.tap` (line 1080)
- spacing 12: `Design.Space.l` (line 1093)
- spacing 12: `Design.Space.l` (line 1095)
- size 32: `Design.Control.small` (line 1120)
- size 44: `Design.Control.tap` (line 1120)
- padding 10: `Design.Space.ml` (line 1122)
- spacing 12: `Design.Space.l` (line 1135)
- spacing 12: `Design.Space.l` (line 1153)
- size 32: `Design.Control.small` (line 1218)
- size 44: `Design.Control.tap` (line 1218)
- font 14: `Design.Search.chevronSize` (line 1435)
- spacing 2: `Design.Space.xxs` (line 1446)
- spacing 7: `Design.Search.featureTitleGap` (line 1447)
- font 15: `Design.TextSize.subheadline` (line 1448)
- font 12.6: `Design.Search.featureSubtitleSize` (line 1451)
- spacing 12: `Design.Space.l` (line 1468)
- padding 10: `Design.Space.ml` (line 1484)

### Settings

13 values of its own (`Design.Settings`).

**AlbumArtworkEditor** (`Settings/ArtworkManagerView.swift`)

- spacing 10: `Design.Space.ml` (line 132)
- corner 9: `Design.Settings.artworkDiscCorner` (line 134)
- spacing 6: `Design.Space.s` (line 150)
- spacing 12: `Design.Space.l` (line 170)
- spacing 12: `Design.Space.l` (line 170)
- spacing 6: `Design.Space.s` (line 176)
- corner 8: `Design.Corner.medium` (line 179)
- corner 8: `Design.Corner.medium` (line 180)
- size 100: `Design.Settings.artworkTileSize` (line 182)
- size 100: `Design.Settings.artworkTileSize` (line 182)
- font 20: `Design.Settings.artworkCheckSize` (line 185)
- padding 4: `Design.Space.xs` (line 188)

**ArtworkManagerView** (`Settings/ArtworkManagerView.swift`)

- spacing 2: `Design.Space.xxs` (line 39)
- padding 10: `Design.Space.ml` (line 61)

**BackendSettingsView** (`Settings/BackendSettingsView.swift`)

- spacing 12: `Design.Space.l` (line 247)
- size 29: `Design.Settings.settingsIconTile` (line 251)
- size 29: `Design.Settings.settingsIconTile` (line 251)
- corner 7: `Design.Settings.settingsIconCorner` (line 252)

**SettingsAccountCard** (`Settings/BackendSettingsView.swift`)

- spacing 14: `Design.Settings.accountGap` (line 390)
- spacing 2: `Design.Space.xxs` (line 392)
- padding 6: `Design.Space.s` (line 413)
- other 60: `Design.Settings.accountAvatarSize` (line 443)
- size 60: `Design.Settings.accountAvatarSize` (line 448)
- size 60: `Design.Settings.accountAvatarSize` (line 448)
- font 28: `Design.Settings.accountPersonIcon` (line 451)

**DirectoryListingView** (`Settings/DirectoryListingView.swift`)

- spacing 12: `Design.Space.l` (line 28)
- padding 20: `Design.Page.side` (line 49)
- padding 4.33: `Design.Settings.directoryRowInsetV` (line 49)
- padding 4.33: `Design.Settings.directoryRowInsetV` (line 49)
- padding 9.5: `Design.Settings.directoryRowLeading` (line 49)

**LegalDocView** (`Settings/LegalView.swift`)

- spacing 12: `Design.Space.l` (line 78)
- padding 6: `Design.Space.s` (line 85)

**ModuleSettingsView** (`Settings/ModulesView.swift`)

- spacing 6: `Design.Space.s` (line 270)

**ModulesScreen** (`Settings/ModulesView.swift`)

- spacing 2: `Design.Space.xxs` (line 72)
- spacing 6: `Design.Space.s` (line 102)
- spacing 10: `Design.Space.ml` (line 117)
- spacing 10: `Design.Space.ml` (line 119)
- size 18: `Design.Settings.moduleRankWidth` (line 123)
- spacing 2: `Design.Space.xxs` (line 124)
- spacing 12: `Design.Space.l` (line 150)
- spacing 2: `Design.Space.xxs` (line 151)
- spacing 6: `Design.Space.s` (line 191)

**RoadmapView** (`Settings/RoadmapView.swift`)

- spacing 2: `Design.Space.xxs` (line 40)

**SettingRow** (`Settings/SettingRow.swift`)

- spacing 8: `Design.Space.m` (line 9)
- padding 4: `Design.Space.xs` (line 15)

**SettingsArtRow** (`Settings/SettingRow.swift`)

- spacing 12: `Design.Space.l` (line 56)
- spacing 2: `Design.Space.xxs` (line 59)
- padding 4: `Design.Space.xs` (line 73)

**SettingsSongRow** (`Settings/SettingRow.swift`)

- corner 6: `Design.Corner.small` (line 36)
- corner 6: `Design.Corner.small` (line 38)

**TrimManagerView** (`Settings/TrimManagerView.swift`)

- spacing 8: `Design.Space.m` (line 99)
- size 34: `Design.Settings.trimVerdictWidth` (line 306)
- size 9: `Design.Settings.trimVerdictHeight` (line 306)

### Shared

29 values of its own (`Design.Shared`).

**PickList** (`Shared/ArrowPopover.swift`)

- constant 44: `Design.Shared.pickListPicture` (line 39)

**PickListPopover** (`Shared/ArrowPopover.swift`)

- spacing 14: `Design.Album.artistsPopoverRowGap` (line 51)
- spacing 12: `Design.Space.l` (line 54)
- spacing 2: `Design.Space.xxs` (line 56)
- padding 16: `Design.Space.xl` (line 67)
- size 300: `Design.Album.popoverWidth` (line 70)
- size 360: `Design.Album.popoverMaxHeight` (line 71)

**PopoverStepButtonStyle** (`Shared/ArrowPopover.swift`)

- padding 7: `Design.Shared.popoverStepPadY` (line 33)

**View** (`Shared/ArrowPopover.swift`)

- corner 32: `Design.Shared.popoverGlassCorner` (line 22)

**ArtworkLoader** (`Shared/ArtworkView.swift`)

- constant 90: `Design.Shared.artworkBarPixels` (line 258)
- constant 90: `Design.Shared.artworkBarPixels` (line 292)

**ArtworkView** (`Shared/ArtworkView.swift`)

- other 26: `Design.List.boxCorner` (line 20)
- constant 254: `Design.Shared.albumHeaderArtSide` (line 81)
- padding 6: `Design.Shared.artworkViewPadding` (line 196)
- padding 6: `Design.Shared.artworkViewPadding` (line 200)

**InitialCircle** (`Shared/AvatarImage.swift`)

- other 34: `Design.TextSize.largeTitle` (line 45)

**BottomStack** (`Shared/BottomStack.swift`)

- constant 8: `Design.Space.m` (line 72)
- constant 10: `Design.Space.ml` (line 118)
- other 16: `Design.Space.xl` (line 119)
- other 16: `Design.Space.xl` (line 119)
- other 16: `Design.Space.xl` (line 119)
- other 16: `Design.List.side` (line 123)
- other 16: `Design.List.side` (line 123)

**DotRingLoader** (`Shared/DotRing.swift`)

- other 3.5: `Design.Shared.loadingDot` (line 48)
- size 20: `Design.Shared.loadingRing` (line 61)
- size 20: `Design.Shared.loadingRing` (line 61)

**ExplicitBadge** (`Shared/ExplicitBadge.swift`)

- corner 2: `Design.Shared.explicitBadgeListCorner` (line 41)
- corner 3: `Design.Shared.explicitBadgeNowPlayingCorner` (line 51)

**InitialLetter** (`Shared/InitialLetter.swift`)

- other 0.42: `Design.Shared.initialLetterShare` (line 10)

**SheetBottomStack** (`Shared/SheetHeights.swift`)

- padding 10: `Design.Space.ml` (line 57)

**SongPages** (`Shared/SongPages.swift`)

- padding 20: `Design.Page.side` (line 20)
- padding 20: `Design.Page.side` (line 23)

**GridTile** (`Shared/StatsLook.swift`)

- spacing 6: `Design.Space.s` (line 164)
- spacing 4: `Design.Space.xs` (line 166)
- spacing 4: `Design.Space.xs` (line 181)
- padding 6: `Design.Space.s` (line 192)

**StatNumber** (`Shared/StatsLook.swift`)

- spacing 2: `Design.Space.xxs` (line 8)

**StatNumberRow** (`Shared/StatsLook.swift`)

- spacing 12: `Design.Space.l` (line 27)

**StatsLook** (`Shared/StatsLook.swift`)

- constant 20: `Design.Page.side` (line 122)
- constant 10: `Design.Space.ml` (line 123)
- constant 22: `Design.Shared.statsSectionSpacing` (line 124)

**StatsRow** (`Shared/StatsLook.swift`)

- spacing 12: `Design.Space.l` (line 68)
- size 28: `Design.Shared.statsIconWidth` (line 73)
- spacing 2: `Design.Space.xxs` (line 75)

**StatsShareBar** (`Shared/StatsLook.swift`)

- size 4: `Design.Shared.statsShareBarMinWidth` (line 116)

**TileGrid** (`Shared/StatsLook.swift`)

- constant 20: `Design.Page.side` (line 128)
- constant 12: `Design.Space.l` (line 129)
- constant 16: `Design.Space.xl` (line 130)

**SwipeDeckCard** (`Shared/SwipeDeckCard.swift`)

- padding 12: `Design.Space.l` (line 49)
- padding 4: `Design.Space.xs` (line 50)
- padding 24: `Design.Space.xxxl` (line 53)

**PageCard** (`Shared/SwipePager.swift`)

- constant 28: `Design.Shared.pageCardGap` (line 288)

**SlidingPageTitle** (`Shared/SwipePager.swift`)

- constant 28: `Design.Shared.slidingTitleEdgeFade` (line 423)

**View** (`Shared/Theme.swift`)

- padding 6: `Design.Shared.viewPadding` (line 63)
- padding 6: `Design.Shared.viewPadding` (line 72)

**ToastCard** (`Shared/Toast.swift`)

- spacing 12: `Design.Space.l` (line 129)
- other 8: `Design.Space.m` (line 140)
- padding 18: `Design.Shared.toastPadX` (line 148)
- padding 18: `Design.Shared.toastPadX` (line 149)
- padding 8: `Design.Shared.toastButtonInset` (line 149)
- padding 8: `Design.Shared.toastButtonInset` (line 150)
- padding 12: `Design.Shared.toastPadY` (line 150)

**ToastLayer** (`Shared/Toast.swift`)

- padding 8: `Design.Shared.toastGap` (line 115)
- padding 20: `Design.Page.side` (line 116)

**GlassField** (`Shared/ToolbarChrome.swift`)

- constant 44: `Design.Shared.glassFieldHeight` (line 208)
- constant 8: `Design.Space.m` (line 209)
- constant 3: `Design.Shared.listFirstBoxTop` (line 212)

**GlassFieldBox** (`Shared/ToolbarChrome.swift`)

- padding 16: `Design.Space.xl` (line 221)

**GlassSwitcher** (`Shared/ToolbarChrome.swift`)

- size 36: `Design.Shared.glassSwitcherOptionHeight` (line 258)
- padding 4: `Design.Space.xs` (line 270)
- size 36: `Design.Shared.glassSwitcherOptionHeight` (line 279)
- padding 4: `Design.Space.xs` (line 282)
- corner 22: `Design.Shared.glassSwitcherCorner` (line 285)

**TopBarGlyph** (`Shared/ToolbarChrome.swift`)

- size 22: `Design.Shared.topBarGlyphWidth` (line 181)
- size 21: `Design.Shared.topBarGlyphHeight` (line 181)
- size 30: `Design.Shared.topBarGlassSize` (line 183)
- size 30: `Design.Shared.topBarGlassSize` (line 183)
- size 30: `Design.Shared.topBarGlassSize` (line 186)
- size 30: `Design.Shared.topBarGlassSize` (line 186)

**TopBarSize** (`Shared/ToolbarChrome.swift`)

- constant 44: `Design.Control.tap` (line 79)

**FloatingMorphFace** (`Shared/UniversalButton.swift`)

- constant 14: `Design.Shared.floatingPillPadding` (line 246)

**UniversalButton** (`Shared/UniversalButton.swift`)

- constant 8: `Design.List.rowInset` (line 91)

**View** (`Shared/UniversalButton.swift`)

- padding 6: `Design.Space.s` (line 159)
- padding 6: `Design.Space.s` (line 159)

### Social

57 values of its own (`Design.Social`).

**SocialChatPage** (`Social/SocialChatPage.swift`)

- constant 72: `Design.Social.chatTimesWidth` (line 34)
- spacing 6: `Design.Space.s` (line 44)
- padding 12: `Design.Space.l` (line 50)
- padding 12: `Design.Space.l` (line 57)
- spacing 8: `Design.Space.m` (line 81)
- padding 8: `Design.Space.m` (line 101)

**SocialComposer** (`Social/SocialChatPage.swift`)

- padding 16: `Design.Space.xl` (line 121)
- size 44: `Design.Control.tap` (line 122)

**SocialMessageRow** (`Social/SocialChatPage.swift`)

- corner 19: `Design.Social.chatBubbleCorner` (line 133)
- spacing 6: `Design.Space.s` (line 138)
- padding 14: `Design.Social.chatBubbleSide` (line 151)
- padding 9: `Design.Social.chatBubbleVertical` (line 152)
- padding 4: `Design.Social.socialMessageRowTrailingPadding` (line 173)

**SocialRepliedCard** (`Social/SocialChatPage.swift`)

- spacing 10: `Design.Space.ml` (line 183)
- other 40: `Design.Social.repliedArt` (line 184)
- other 8: `Design.Space.m` (line 185)
- other 19: `Design.Social.chatBubbleCorner` (line 185)
- other 40: `Design.Social.repliedArt` (line 185)
- spacing 1: `Design.Social.repliedCardGap` (line 186)
- padding 8: `Design.Space.m` (line 191)
- corner 19: `Design.Social.chatBubbleCorner` (line 192)

**SocialInbox** (`Social/SocialInbox.swift`)

- padding 16: `Design.Space.xl` (line 18)
- padding 4: `Design.Space.xs` (line 19)

**SocialReactionCover** (`Social/SocialInbox.swift`)

- spacing 20: `Design.Space.xxl` (line 42)
- spacing 2: `Design.Space.xxs` (line 49)
- padding 12: `Design.Space.l` (line 58)

**SocialReactionRow** (`Social/SocialInbox.swift`)

- constant 58: `Design.Social.reactionCover` (line 122)
- spacing 12: `Design.Space.l` (line 125)
- spacing 2: `Design.Space.xxs` (line 128)
- padding 8: `Design.Space.m` (line 143)

**SocialRecapCard** (`Social/SocialInbox.swift`)

- corner 24: `Design.Social.recapCorner` (line 91)
- spacing 14: `Design.Social.coverTextGap` (line 92)
- spacing 2: `Design.Space.xxs` (line 95)
- padding 14: `Design.Social.recapInset` (line 111)
- padding 6: `Design.Space.s` (line 115)

**SocialChartRow** (`Social/SocialProfile.swift`)

- spacing 12: `Design.Space.l` (line 727)
- spacing 2: `Design.Space.xxs` (line 728)
- size 30: `Design.Social.rankWidth` (line 732)
- other 52: `Design.Social.chartArt` (line 733)
- spacing 2: `Design.Space.xxs` (line 734)
- spacing 4: `Design.Social.facesCountGap` (line 738)
- other 26: `Design.Social.chartFace` (line 739)
- padding 6: `Design.Space.s` (line 746)

**SocialChips** (`Social/SocialProfile.swift`)

- spacing 6: `Design.Space.s` (line 900)
- spacing 6: `Design.Space.s` (line 903)
- padding 4: `Design.Space.xs` (line 907)
- padding 10: `Design.Space.ml` (line 908)
- padding 4: `Design.Space.xs` (line 909)

**SocialFaces** (`Social/SocialProfile.swift`)

- spacing 0.3: `Design.Social.facesOverlap` (line 662)
- size 1.5: `Design.Social.facesRing` (line 670)
- size 1.5: `Design.Social.facesRing` (line 670)
- other 0.3: `Design.Social.facesOverlap` (line 671)

**SocialFindFriends** (`Social/SocialProfile.swift`)

- padding 2: `Design.Search.searchScopeInset` (line 160)
- other 2: `Design.Search.searchScopeInset` (line 161)
- padding 12: `Design.Search.searchBarSide` (line 196)
- spacing 12: `Design.Space.l` (line 236)
- spacing 12: `Design.Space.l` (line 238)
- other 56: `Design.Social.findFace` (line 239)
- spacing 2: `Design.Space.xxs` (line 240)
- padding 10: `Design.Space.ml` (line 253)

**SocialIcon** (`Social/SocialProfile.swift`)

- size 40: `Design.Social.iconButton` (line 75)
- size 40: `Design.Social.iconButton` (line 75)

**SocialListenersPage** (`Social/SocialProfile.swift`)

- spacing 18: `Design.Social.sectionGap` (line 854)
- spacing 8: `Design.Space.m` (line 855)
- padding 24: `Design.Space.xxxl` (line 865)
- spacing 12: `Design.Space.l` (line 872)
- padding 8: `Design.Space.m` (line 876)
- padding 3: `Design.Social.listenersRankVertical` (line 877)
- padding 12: `Design.Space.l` (line 879)
- spacing 6: `Design.Space.s` (line 882)

**SocialMoveLabel** (`Social/SocialProfile.swift`)

- spacing 2: `Design.Space.xxs` (line 764)

**SocialProfileHeader** (`Social/SocialProfile.swift`)

- spacing 12: `Design.Space.l` (line 108)
- other 84: `Design.Social.profileAvatar` (line 109)
- spacing 4: `Design.Space.xs` (line 110)

**SocialProfilePage** (`Social/SocialProfile.swift`)

- padding 12: `Design.Space.l` (line 502)
- padding 24: `Design.Space.xxxl` (line 518)
- spacing 6: `Design.Space.s` (line 542)
- other 20: `Design.Social.mutualFace` (line 543)

**SocialRank** (`Social/SocialProfile.swift`)

- other 15: `Design.TextSize.subheadline` (line 715)
- other 15.33: `Design.Album.dividerNumberFontSize` (line 715)

**SocialSchoolArtistRow** (`Social/SocialProfile.swift`)

- spacing 12: `Design.Space.l` (line 778)
- spacing 12: `Design.Space.l` (line 780)
- size 30: `Design.Social.rankWidth` (line 782)
- other 52: `Design.Social.chartArt` (line 783)
- spacing 2: `Design.Space.xxs` (line 784)
- spacing 4: `Design.Space.xs` (line 786)
- other 16: `Design.Social.topListenerFace` (line 788)
- padding 6: `Design.Space.s` (line 810)

**SocialSchoolPage** (`Social/SocialProfile.swift`)

- padding 24: `Design.Space.xxxl` (line 695)

**SocialTop50Page** (`Social/SocialProfile.swift`)

- padding 6: `Design.Space.s` (line 823)
- padding 24: `Design.Space.xxxl` (line 824)

**SocialTopArtistsPage** (`Social/SocialProfile.swift`)

- padding 6: `Design.Space.s` (line 840)
- padding 24: `Design.Space.xxxl` (line 841)

**BackroomCodeCard** (`Social/SocialProfileCode.swift`)

- spacing 2: `Design.Space.xxs` (line 40)
- padding 12: `Design.Space.l` (line 56)
- padding 26: `Design.Social.codeCardInset` (line 62)
- padding 26: `Design.Social.codeCardInset` (line 63)
- padding 22: `Design.Social.codeCardBottom` (line 64)
- corner 34: `Design.Social.codeCardCorner` (line 66)

**BackroomCodeImage** (`Social/SocialProfileCode.swift`)

- padding 28: `Design.Social.codeExportInset` (line 125)

**BackroomCodeSheetBody** (`Social/SocialProfileCode.swift`)

- spacing 14: `Design.Social.codeSheetGap` (line 105)
- padding 4: `Design.Space.xs` (line 117)

**SocialLinkBar** (`Social/SocialProfileCode.swift`)

- spacing 7: `Design.Social.linkBarGap` (line 192)
- padding 14: `Design.Social.linkBarInset` (line 201)
- size 44: `Design.Control.tap` (line 202)

**SocialProfileCodeCard** (`Social/SocialProfileCode.swift`)

- constant 58: `Design.Social.codeFaceSide` (line 75)
- padding 6: `Design.Space.s` (line 80)

**SocialProfileCodeSheet** (`Social/SocialProfileCode.swift`)

- padding 24: `Design.Space.xxxl` (line 160)
- padding 12: `Design.Space.l` (line 161)

**SocialRecapAlbum** (`Social/SocialRecapReveal.swift`)

- spacing 24: `Design.Space.xxxl` (line 85)
- spacing 6: `Design.Space.s` (line 94)

**SocialRecapPodium** (`Social/SocialRecapReveal.swift`)

- spacing 28: `Design.Social.podiumGap` (line 169)
- spacing 2: `Design.Space.xxs` (line 170)
- spacing 6: `Design.Space.s` (line 174)
- spacing 24: `Design.Space.xxxl` (line 180)
- spacing 8: `Design.Space.m` (line 182)
- spacing 14: `Design.Social.podiumSignGap` (line 190)
- spacing 2: `Design.Space.xxs` (line 192)
- padding 14: `Design.Social.podiumSignInset` (line 198)
- corner 22: `Design.Social.podiumSignCorner` (line 199)
- spacing 4: `Design.Space.xs` (line 210)
- padding 4: `Design.Space.xs` (line 212)
- size 34: `Design.Social.podiumBadge` (line 219)
- size 34: `Design.Social.podiumBadge` (line 219)
- padding 18: `Design.Social.podiumMedalBottom` (line 223)
- padding 64: `Design.Social.podiumDrop` (line 232)

**SocialRecapReveal** (`Social/SocialRecapReveal.swift`)

- spacing 12: `Design.Space.l` (line 51)
- padding 12: `Design.Space.l` (line 63)

**SocialRecapTracks** (`Social/SocialRecapReveal.swift`)

- spacing 18: `Design.Social.sectionGap` (line 146)
- spacing 14: `Design.Social.coverTextGap` (line 150)
- size 30: `Design.Social.rankWidth` (line 151)
- spacing 2: `Design.Space.xxs` (line 153)

**SocialFavoriteFourPage** (`Social/SocialSettings.swift`)

- spacing 12: `Design.Space.l` (line 164)
- spacing 2: `Design.Space.xxs` (line 166)

**SocialChatRow** (`Social/SocialView.swift`)

- spacing 12: `Design.Space.l` (line 168)
- spacing 2: `Design.Space.xxs` (line 171)
- padding 8: `Design.Space.m` (line 189)

**SocialFeed** (`Social/SocialView.swift`)

- padding 8: `Design.Space.m` (line 91)

**SocialNotesRow** (`Social/SocialView.swift`)

- constant 84: `Design.Social.noteSide` (line 121)
- constant 32: `Design.Social.noteAvatar` (line 122)
- constant 10: `Design.Social.noteHang` (line 123)
- padding 2: `Design.Space.xxs` (line 134)
- padding 4: `Design.Space.xs` (line 137)
- padding 8: `Design.Space.m` (line 159)

**SocialReplySheet** (`Social/SocialView.swift`)

- spacing 16: `Design.Space.xl` (line 217)
- spacing 18: `Design.Social.sectionGap` (line 236)
- spacing 6: `Design.Space.s` (line 237)
- spacing 12: `Design.Space.l` (line 243)
- spacing 2: `Design.Space.xxs` (line 245)
- spacing 16: `Design.Space.xl` (line 262)
- padding 24: `Design.Space.xxxl` (line 277)
- padding 10: `Design.Space.ml` (line 281)

**View** (`Social/SocialView.swift`)

- spacing 8: `Design.Space.m` (line 201)

**BackroomShareTile** (`Social/SongShareSheet.swift`)

- spacing 7: `Design.Social.backroomShareTileGap` (line 198)
- size 76: `Design.Social.backroomShareTileMinHeight` (line 207)
- corner 22: `Design.Social.backroomShareTileCorner` (line 208)
- corner 22: `Design.Social.backroomShareTileCorner` (line 211)

**SocialSentSongCard** (`Social/SongShareSheet.swift`)

- spacing 10: `Design.Space.ml` (line 274)
- other 44: `Design.Social.sentSongArt` (line 275)
- corner 8: `Design.Space.m` (line 276)
- corner 44: `Design.Social.sentSongArt` (line 276)
- corner 19: `Design.Social.socialSentSongCorner` (line 276)
- spacing 1: `Design.Social.socialSentSongTextGap` (line 277)
- size 30: `Design.Social.socialSentSongPlaySide` (line 284)
- size 30: `Design.Social.socialSentSongPlaySide` (line 284)
- padding 8: `Design.Space.m` (line 287)
- size 260: `Design.Social.socialSentSongMaxWidth` (line 288)
- corner 19: `Design.Social.socialSentSongCorner` (line 289)

**SongCodeCard** (`Social/SongShareSheet.swift`)

- constant 58: `Design.Social.songCodeCardCoverSide` (line 219)
- corner 6: `Design.Space.s` (line 234)
- corner 12: `Design.Corner.card` (line 234)
- padding 6: `Design.Space.s` (line 235)
- corner 12: `Design.Corner.card` (line 236)

**SongSendFace** (`Social/SongShareSheet.swift`)

- constant 56: `Design.Social.songSendFaceSide` (line 165)
- spacing 6: `Design.Space.s` (line 168)
- size 22: `Design.Social.songSendFaceBadgeSide` (line 175)
- size 22: `Design.Social.songSendFaceBadgeSide` (line 175)

**SongShareSheet** (`Social/SongShareSheet.swift`)

- padding 24: `Design.Space.xxxl` (line 28)
- padding 12: `Design.Space.l` (line 33)
- padding 20: `Design.Page.side` (line 45)
- padding 24: `Design.Space.xxxl` (line 46)
- padding 20: `Design.Page.side` (line 50)
- padding 20: `Design.Space.xxl` (line 51)
- padding 10: `Design.Space.ml` (line 52)
- padding 20: `Design.Page.side` (line 56)
- padding 22: `Design.Social.songShareTilesTop` (line 57)
- padding 20: `Design.Page.side` (line 61)
- padding 18: `Design.Social.songShareComposerTop` (line 62)
- spacing 12: `Design.Space.l` (line 68)
- spacing 2: `Design.Space.xxs` (line 70)
- padding 20: `Design.Page.side` (line 88)
- size 82: `Design.Social.songShareFacesMinHeight` (line 89)
- spacing 14: `Design.Social.songShareFaceGap` (line 92)
- padding 20: `Design.Page.side` (line 102)
- spacing 10: `Design.Space.ml` (line 109)

### Stats

22 values of its own (`Design.Stats`).

**RadioView** (`Stats/RadioView.swift`)

- spacing 4: `Design.Space.xs` (line 310)
- font 13: `Design.TextSize.footnote` (line 312)
- font 11: `Design.Stats.periodChevronSize` (line 315)
- padding 12: `Design.Stats.periodPillPadX` (line 318)
- size 32: `Design.Stats.periodPillHeight` (line 320)
- spacing 12: `Design.Space.l` (line 335)
- spacing 28: `Design.Stats.headerStatGap` (line 337)
- spacing 10: `Design.Space.ml` (line 342)
- padding 20: `Design.Page.side` (line 352)
- font 14: `Design.Stats.chevronSize` (line 363)
- size 44: `Design.Control.tap` (line 419)
- size 32: `Design.Stats.dotsCellWidth` (line 419)
- spacing 11: `Design.Stats.historyRowGap` (line 430)
- font 13: `Design.TextSize.footnote` (line 439)
- padding 40: `Design.Stats.connectHintSide` (line 443)
- padding 11: `Design.Stats.historyRowGap` (line 444)
- padding 8: `Design.Space.m` (line 447)
- padding 60: `Design.Page.barRoom` (line 448)
- padding 20: `Design.Page.side` (line 456)
- spacing 14: `Design.Stats.rankedPageGap` (line 465)
- padding 8: `Design.Space.m` (line 479)
- padding 60: `Design.Page.barRoom` (line 480)
- spacing 12: `Design.Space.l` (line 500)
- spacing 2: `Design.Space.xxs` (line 502)
- font 15: `Design.TextSize.subheadline` (line 504)
- font 12.6: `Design.Stats.keyRowSubtitle` (line 508)
- padding 10: `Design.Space.ml` (line 515)
- padding 20: `Design.Page.side` (line 519)
- spacing 14: `Design.Stats.rankedPageGap` (line 526)
- padding 8: `Design.Space.m` (line 540)
- padding 60: `Design.Page.barRoom` (line 541)
- padding 20: `Design.Page.side` (line 583)
- spacing 12: `Design.Space.l` (line 589)
- spacing 2: `Design.Space.xxs` (line 591)
- font 15: `Design.TextSize.subheadline` (line 593)
- font 12.6: `Design.Stats.keyRowSubtitle` (line 597)
- font 11: `Design.TextSize.caption2` (line 603)
- padding 10: `Design.Space.ml` (line 607)
- spacing 14: `Design.Stats.rankedPageGap` (line 614)
- padding 8: `Design.Space.m` (line 628)
- padding 60: `Design.Page.barRoom` (line 629)
- spacing 12: `Design.Space.l` (line 636)
- spacing 12: `Design.Space.l` (line 640)
- spacing 2: `Design.Space.xxs` (line 642)
- font 15: `Design.TextSize.subheadline` (line 644)
- font 12.6: `Design.Stats.keyRowSubtitle` (line 648)
- spacing 2: `Design.Space.xxs` (line 653)
- font 13: `Design.TextSize.footnote` (line 655)
- font 11: `Design.TextSize.caption2` (line 658)
- padding 10: `Design.Space.ml` (line 667)
- padding 20: `Design.Page.side` (line 668)
- spacing 12: `Design.Space.l` (line 690)
- spacing 12: `Design.Space.l` (line 694)
- spacing 2: `Design.Space.xxs` (line 696)
- font 15: `Design.TextSize.subheadline` (line 698)
- font 12.6: `Design.Stats.keyRowSubtitle` (line 702)
- font 11: `Design.TextSize.caption2` (line 710)
- padding 10: `Design.Space.ml` (line 719)
- padding 20: `Design.Page.side` (line 720)
- font 13: `Design.TextSize.footnote` (line 726)
- padding 20: `Design.Page.side` (line 728)

**StatsGraphView** (`Stats/StatsGraph.swift`)

- constant 110: `Design.Stats.graphBarsHeight` (line 93)
- constant 2: `Design.Stats.graphBarGap` (line 94)
- constant 186: `Design.Stats.graphCardWidth` (line 95)
- constant 22: `Design.Stats.graphCardCoverSize` (line 96)
- constant 10: `Design.Stats.graphCardGap` (line 97)
- constant 12: `Design.Stats.graphArrowSide` (line 98)
- spacing 6: `Design.Space.s` (line 125)
- font 28: `Design.TextSize.title` (line 131)
- corner 2: `Design.Stats.graphArrowCorner` (line 238)
- corner 12: `Design.Corner.card` (line 247)
- spacing 3: `Design.Stats.cardLineGap` (line 254)
- spacing 4: `Design.Space.xs` (line 255)
- font 13: `Design.TextSize.footnote` (line 257)
- font 11: `Design.TextSize.caption2` (line 260)
- padding 2: `Design.Space.xxs` (line 264)
- spacing 7: `Design.Stats.cardRowGap` (line 266)
- font 12: `Design.TextSize.caption` (line 269)
- font 11: `Design.Stats.cardNoteFont` (line 274)
- padding 10: `Design.Space.ml` (line 279)
- padding 8: `Design.Space.m` (line 280)

**StatsPageDots** (`Stats/StatsPageDots.swift`)

- spacing 7: `Design.Stats.pageDotGap` (line 22)
- size 7: `Design.Stats.pageDotSize` (line 26)
- size 7: `Design.Stats.pageDotSize` (line 26)
- size 7: `Design.Stats.pageDotSize` (line 32)
- size 7: `Design.Stats.pageDotSize` (line 32)
- other 7: `Design.Stats.pageDotSize` (line 33)
- other 7: `Design.Stats.pageDotGap` (line 33)

### Trackers

21 values of its own (`Design.Trackers`).

**ArtistCatalogView** (`Trackers/ArtistCatalogView.swift`)

- spacing 10: `Design.Space.ml` (line 91)
- font 14: `Design.Trackers.loadingFont` (line 93)
- font 15: `Design.TextSize.subheadline` (line 99)
- padding 30: `Design.Trackers.failurePad` (line 102)
- spacing 8: `Design.Space.m` (line 111)
- font 12: `Design.TextSize.caption` (line 113)
- padding 12: `Design.Space.l` (line 116)
- padding 6: `Design.Space.s` (line 117)
- padding 8: `Design.Space.m` (line 119)
- font 15: `Design.TextSize.subheadline` (line 371)
- padding 20: `Design.Page.side` (line 373)
- padding 60: `Design.Page.barRoom` (line 376)
- size 320: `Design.Trackers.versionBannerArt` (line 429)
- size 320: `Design.Trackers.versionBannerArt` (line 429)
- corner 10: `Design.Corner.large` (line 430)
- corner 10: `Design.Corner.large` (line 431)
- padding 26: `Design.Trackers.versionBannerTop` (line 434)
- font 12: `Design.TextSize.caption` (line 451)
- padding 8: `Design.Space.m` (line 454)
- spacing 10: `Design.Space.ml` (line 472)
- font 12: `Design.TextSize.caption` (line 474)
- padding 10: `Design.Space.ml` (line 478)
- spacing 13: `Design.Trackers.trackRowGap` (line 488)
- font 16: `Design.TextSize.callout` (line 490)
- size 14: `Design.Trackers.trackNumberWidth` (line 492)
- font 17: `Design.TextSize.body` (line 494)
- font 12: `Design.TextSize.caption` (line 499)
- spacing 13: `Design.Trackers.trackRowGap` (line 577)
- spacing 13: `Design.Trackers.trackRowGap` (line 584)
- font 16: `Design.TextSize.callout` (line 586)
- size 14: `Design.Trackers.trackNumberWidth` (line 588)
- font 17: `Design.TextSize.body` (line 590)
- font 12: `Design.TextSize.caption` (line 595)
- padding 15.21: `Design.Trackers.trackRowInsetTop` (line 608)
- padding 15.43667: `Design.Trackers.trackRowInsetBottom` (line 609)
- padding 24: `Design.Trackers.trackRowInsetLeading` (line 610)
- padding 20: `Design.Page.side` (line 611)
- size 1: `Design.Line.hairline` (line 615)
- padding 51: `Design.Trackers.trackSeparatorLeading` (line 616)
- padding 20: `Design.Page.side` (line 617)

**EraDownloadConfirmView** (`Trackers/ArtistCatalogView.swift`)

- corner 10: `Design.Corner.large` (line 721)
- corner 10: `Design.Corner.large` (line 722)
- padding 15: `Design.Trackers.eraCoverTop` (line 724)
- padding 22: `Design.Trackers.eraTitleTop` (line 727)
- padding 20: `Design.Page.side` (line 728)
- font 20: `Design.TextSize.title3` (line 730)
- padding 14: `Design.Trackers.eraArtistTop` (line 734)
- padding 20: `Design.Page.side` (line 735)
- font 11: `Design.TextSize.caption2` (line 737)
- padding 13.7: `Design.Trackers.eraCountTop` (line 739)
- size 1: `Design.Line.hairline` (line 742)
- padding 20: `Design.Page.side` (line 743)
- padding 23: `Design.Trackers.eraRuleTop` (line 744)
- padding 8: `Design.Space.m` (line 745)
- padding 40: `Design.Trackers.scrollBottom` (line 753)
- spacing 13: `Design.Trackers.trackRowGap` (line 791)
- font 16: `Design.TextSize.callout` (line 793)
- size 14: `Design.Trackers.trackNumberWidth` (line 795)
- font 17: `Design.TextSize.body` (line 797)
- font 12: `Design.TextSize.caption` (line 802)
- padding 15.21: `Design.Trackers.trackRowInsetTop` (line 811)
- padding 15.43667: `Design.Trackers.trackRowInsetBottom` (line 812)
- padding 24: `Design.Trackers.trackRowInsetLeading` (line 813)
- padding 20: `Design.Page.side` (line 814)
- size 1: `Design.Line.hairline` (line 817)
- padding 51: `Design.Trackers.trackSeparatorLeading` (line 818)
- padding 20: `Design.Page.side` (line 819)

**ArtistCard** (`Trackers/HomeExploreView.swift`)

- padding 7: `Design.Trackers.artistCardNameTop` (line 179)
- padding 2: `Design.Space.xxs` (line 184)

**ArtistNameRow** (`Trackers/HomeExploreView.swift`)

- spacing 3: `Design.Trackers.artistNameRowGap` (line 195)

**HomeExploreView** (`Trackers/HomeExploreView.swift`)

- spacing 10: `Design.Space.ml` (line 44)
- font 14: `Design.Trackers.loadingFont` (line 46)
- font 15: `Design.TextSize.subheadline` (line 52)
- padding 30: `Design.Trackers.failurePad` (line 55)
- spacing 26: `Design.Trackers.exploreStackGap` (line 99)
- font 15: `Design.TextSize.subheadline` (line 101)
- padding 20: `Design.Page.side` (line 103)
- padding 15.67: `Design.Trackers.exploreSectionTop` (line 108)
- padding 21.33: `Design.Trackers.exploreGridSide` (line 119)
- padding 40: `Design.Trackers.scrollBottom` (line 122)
- font 22: `Design.TextSize.title2` (line 129)
- padding 20: `Design.Page.side` (line 131)
