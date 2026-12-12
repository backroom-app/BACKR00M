# Design map

Every padding, spacing, corner radius, font size and frame size in the app screens, from `Backroom/Core/Shared/Design.swift`. Written by `scripts/design-map.py --write`; the gate fails when it is out of date. The Now Playing port and Chroma keep their own numbers.

549 values, 1447 uses.

## Shared values

### Page

| Name | Value | Uses | Screens |
|---|---|---|---|
| `Design.Page.side` | 20 | 83 | Album, Artist, History, Library, Lyrics, NowPlaying, Onboarding, QueueTab, Search, Settings, Shared, Social, Stats, Trackers |
| `Design.Page.messageSide` | 32 | 5 | Library, Onboarding |
| `Design.Page.sectionTop` | 26 | 9 | Artist, Library |
| `Design.Page.barRoom` | 60 | 7 | Library, QueueTab, Stats, Trackers |

### List

| Name | Value | Uses | Screens |
|---|---|---|---|
| `Design.List.side` | 16 | 3 | Shared |
| `Design.List.boxGap` | 10 | 1 | Album |
| `Design.List.rowInset` | 8 | 1 | Shared |
| `Design.List.boxCorner` | 26 | 2 | Shared |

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
| `Design.Space.xxs` | 2 | 67 | Album, Artist, Create, History, Library, Lyrics, NowPlaying, QueueTab, Search, Settings, Shared, Social, Stats, Trackers |
| `Design.Space.xs` | 4 | 45 | Album, Artist, Library, Lyrics, NowPlaying, Onboarding, QueueTab, Settings, Shared, Social, Stats |
| `Design.Space.s` | 6 | 60 | Album, Artist, Create, Library, NowPlaying, Onboarding, Settings, Shared, Social, Stats, Trackers |
| `Design.Space.m` | 8 | 79 | Album, Artist, Create, History, Library, Lyrics, NowPlaying, Onboarding, QueueTab, Search, Settings, Shared, Social, Stats, Trackers |
| `Design.Space.ml` | 10 | 41 | Album, Artist, Create, History, Library, NowPlaying, Onboarding, QueueTab, Search, Settings, Shared, Social, Stats, Trackers |
| `Design.Space.l` | 12 | 101 | Album, Artist, Create, History, Library, Lyrics, NowPlaying, Onboarding, QueueTab, Search, Settings, Shared, Social, Stats, Trackers |
| `Design.Space.xl` | 16 | 26 | Album, Create, Library, Lyrics, NowPlaying, Onboarding, QueueTab, Settings, Shared, Social |
| `Design.Space.xxl` | 20 | 4 | Artist, Social |
| `Design.Space.xxxl` | 24 | 20 | Create, Library, NowPlaying, Onboarding, Shared, Social |

### Corner

| Name | Value | Uses | Screens |
|---|---|---|---|
| `Design.Corner.small` | 6 | 0 | unused |
| `Design.Corner.medium` | 8 | 0 | unused |
| `Design.Corner.large` | 10 | 1 | NowPlaying |
| `Design.Corner.card` | 12 | 8 | Create, Library, NowPlaying, Search |

### TextSize

| Name | Value | Uses | Screens |
|---|---|---|---|
| `Design.TextSize.caption2` | 11 | 12 | Artist, Lyrics, NowPlaying, Stats, Trackers |
| `Design.TextSize.caption` | 12 | 22 | Album, Artist, Library, Lyrics, NowPlaying, Trackers |
| `Design.TextSize.footnote` | 13 | 29 | Album, Artist, Create, Library, Lyrics, NowPlaying, Search, Stats |
| `Design.TextSize.subheadline` | 15 | 15 | Album, Artist, Library, Lyrics, Search, Stats, Trackers |
| `Design.TextSize.callout` | 16 | 9 | Album, Artist, Library, Trackers |
| `Design.TextSize.body` | 17 | 11 | Library, Lyrics, NowPlaying, Search, Trackers |
| `Design.TextSize.title3` | 20 | 3 | Album, Artist, Trackers |
| `Design.TextSize.title2` | 22 | 5 | Album, Artist, Trackers |
| `Design.TextSize.title` | 28 | 1 | Stats |
| `Design.TextSize.largeTitle` | 34 | 0 | unused |

## By screen and view

### Album

90 values of its own (`Design.Album`).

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

- spacing 6: `Design.Space.s` (line 172)
- font 17.3: `Design.Album.actionPillFont` (line 174)
- font 17.3: `Design.Album.actionPillFont` (line 176)
- size 160: `Design.Album.actionPillWidth` (line 179)
- size 48: `Design.Album.actionPillHeight` (line 179)

**ActionWheel** (`Album/AlbumActionRow.swift`)

- constant 48: `Design.Album.actionCircle` (line 236)
- constant 160: `Design.Album.actionPillWidth` (line 236)
- size 48: `Design.Album.actionWheelHeight` (line 256)
- size 48: `Design.Album.actionWheelHeight` (line 256)

**AlbumActionRow** (`Album/AlbumActionRow.swift`)

- spacing 14.33: `Design.Album.actionRowSpacing` (line 12)

**CircleActionButton** (`Album/AlbumActionRow.swift`)

- font 19: `Design.Album.actionCircleGlyph` (line 146)
- size 48: `Design.Album.actionCircle` (line 148)
- size 48: `Design.Album.actionCircle` (line 148)

**ListBoxGap** (`Album/AlbumActionRow.swift`)

- constant 10: `Design.List.boxGap` (line 113)

**WheelSlot** (`Album/AlbumActionRow.swift`)

- size 48: `Design.Album.actionCircle` (line 380)

**AlbumBackdropContent** (`Album/AlbumBackdrop.swift`)

- size 420: `Design.Album.backdropCanvasSide` (line 87)
- size 420: `Design.Album.backdropCanvasSide` (line 87)

**AlbumDescription** (`Album/AlbumDetailPieces.swift`)

- font 15.1: `Design.Album.descriptionFont` (line 63)
- spacing 1.97: `Design.Album.descriptionLineSpacing` (line 65)
- padding 16: `Design.Space.xl` (line 86)
- size 340: `Design.Album.descriptionPopoverWidth` (line 88)
- size 420: `Design.Album.descriptionPopoverMaxHeight` (line 88)
- size 40: `Design.Album.descriptionFadeWidth` (line 121)
- font 13: `Design.TextSize.footnote` (line 123)
- size 18: `Design.Album.descriptionMoreRowHeight` (line 125)
- font 13: `Design.TextSize.footnote` (line 131)
- padding 1.33: `Design.Album.descriptionMoreBottomPad` (line 135)

**LosslessGlyph** (`Album/AlbumDetailPieces.swift`)

- constant 14.67: `Design.Album.losslessGlyphInkWidth` (line 17)
- constant 8: `Design.Album.losslessGlyphInkHeight` (line 18)

**QualityPopover** (`Album/AlbumDetailPieces.swift`)

- spacing 10: `Design.Space.ml` (line 173)
- spacing 2: `Design.Space.xxs` (line 175)
- font 15: `Design.TextSize.subheadline` (line 176)
- font 13: `Design.TextSize.footnote` (line 177)
- padding 16: `Design.Space.xl` (line 181)
- size 300: `Design.Album.popoverWidth` (line 184)
- size 360: `Design.Album.popoverMaxHeight` (line 185)

**AlbumDetailView** (`Album/AlbumDetailView.swift`)

- spacing 2.5: `Design.Album.songDuplicateSpacing` (line 559)
- padding 8.33: `Design.Album.albumScrollContentTop` (line 622)
- font 12: `Design.TextSize.caption` (line 849)
- size 44: `Design.Control.tap` (line 855)
- size 44: `Design.Control.tap` (line 855)
- size 44: `Design.Control.tap` (line 875)
- size 44: `Design.Control.tap` (line 883)
- padding 17.19: `Design.Album.headerDividerTop` (line 902)
- padding 5.66: `Design.Album.headerBottomPad` (line 906)
- padding 20: `Design.Page.side` (line 915)
- font 22: `Design.TextSize.title2` (line 928)
- font 22: `Design.TextSize.title2` (line 939)
- font 15.3: `Design.Album.songDuplicateBottomPadding` (line 939)
- padding 27.59: `Design.Album.headerTitleTop` (line 947)
- font 19.9: `Design.Album.headerArtistFont` (line 994)
- size 18: `Design.Album.headerArtistHeight` (line 998)
- padding 15.2: `Design.Album.headerArtistTop` (line 1004)
- font 12: `Design.TextSize.caption` (line 1028)
- size 8.5: `Design.Album.headerMetadataHeight` (line 1031)
- padding 10.9: `Design.Album.headerMetadataTop` (line 1032)
- size 10.33: `Design.Album.genreLineHeight` (line 1143)
- padding 9.97: `Design.Album.genreLineTop` (line 1148)
- padding 0.17: `Design.Album.genreLineBottom` (line 1149)
- spacing 14.33: `Design.Album.actionRowSpacing` (line 1169)
- padding 18.33: `Design.Album.actionsTop` (line 1189)
- padding 20: `Design.Page.side` (line 1190)
- spacing 8.67: `Design.Album.genreLineMetricsSpacing` (line 1329)
- spacing 8: `Design.Space.m` (line 1348)
- font 16: `Design.TextSize.callout` (line 1350)
- size 12.33: `Design.Album.discHeaderHeight` (line 1351)
- padding 20: `Design.Page.side` (line 1354)
- padding 19.87333: `Design.Album.discHeaderTop` (line 1359)
- padding 20.14: `Design.Album.discHeaderBottom` (line 1367)
- padding 22.3: `Design.Album.descriptionTop` (line 1597)
- padding 20: `Design.Page.side` (line 1598)
- size 1: `Design.Line.hairline` (line 1618)
- padding 20: `Design.Page.side` (line 1619)
- size 1: `Design.Line.hairline` (line 1709)
- padding 20: `Design.Page.side` (line 1710)
- padding 20: `Design.Page.side` (line 1711)
- spacing 10: `Design.Space.ml` (line 1730)
- font 20: `Design.TextSize.title3` (line 1732)
- padding 20: `Design.Page.side` (line 1734)
- spacing 12: `Design.Space.l` (line 1736)
- spacing 4: `Design.Space.xs` (line 1741)
- other 120: `Design.Album.relatedRailArtSide` (line 1742)
- other 120: `Design.Album.relatedRailArtSide` (line 1743)
- size 120: `Design.Album.relatedRailArtSide` (line 1745)
- size 120: `Design.Album.relatedRailArtSide` (line 1747)
- padding 20: `Design.Page.side` (line 1753)
- padding 8: `Design.Space.m` (line 1755)
- padding 18: `Design.Album.relatedRailTop` (line 1757)
- other 12.5: `Design.Album.downloadedDisc` (line 1772)
- other 6: `Design.Space.s` (line 1772)
- font 16: `Design.TextSize.callout` (line 1805)
- size 44: `Design.Control.tap` (line 1807)
- size 44: `Design.Control.tap` (line 1807)
- padding 12: `Design.Space.l` (line 1814)
- font 16: `Design.TextSize.callout` (line 1844)
- size 44: `Design.Control.tap` (line 1846)
- size 44: `Design.Control.tap` (line 1846)
- spacing 6: `Design.Space.s` (line 1847)
- font 16: `Design.TextSize.callout` (line 1849)
- padding 8: `Design.Space.m` (line 1856)
- padding 17: `Design.Album.relatedRowTop` (line 1857)
- padding 16: `Design.Space.xl` (line 1858)
- size 1: `Design.Line.hairline` (line 1874)

**GenreLineMetrics** (`Album/AlbumDetailView.swift`)

- constant 11.6: `Design.Album.genreLineFont` (line 1063)
- constant 3.66: `Design.Album.genreLineBadgeGap` (line 1092)
- constant 2.67: `Design.Album.genreLineLosslessGap` (line 1093)

**AlbumEditDot** (`Album/AlbumEditPanel.swift`)

- size 66: `Design.Album.editDotSide` (line 330)
- size 66: `Design.Album.editDotSide` (line 330)

**AlbumEditDotLayer** (`Album/AlbumEditPanel.swift`)

- padding 20: `Design.Page.side` (line 401)
- padding 14: `Design.Album.editDotLift` (line 402)

**AlbumEditPanel** (`Album/AlbumEditPanel.swift`)

- padding 16: `Design.Space.xl` (line 240)
- padding 8: `Design.Space.m` (line 241)

**CoverEditButtons** (`Album/AlbumEditPieces.swift`)

- corner 9: `Design.Album.coverEditPillCorner` (line 36)
- spacing 10: `Design.Space.ml` (line 40)
- padding 18: `Design.Album.coverEditPillPadX` (line 53)
- padding 11: `Design.Album.coverEditPillPadY` (line 54)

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
- other 48: `Design.Album.dockFlyerSide` (line 142)
- other 160: `Design.Album.actionPillWidth` (line 143)
- other 48: `Design.Album.actionPillHeight` (line 143)
- spacing 6: `Design.Space.s` (line 152)

**RowDownloadAccessory** (`Album/AlbumRowDownloads.swift`)

- spacing 6: `Design.Space.s` (line 252)
- font 13: `Design.TextSize.footnote` (line 255)

**RowFavoriteMark** (`Album/AlbumRowDownloads.swift`)

- size 12.5: `Design.Album.downloadedDisc` (line 279)
- size 12.5: `Design.Album.downloadedDisc` (line 279)

**EqualizerBars** (`Album/AlbumSongRow.swift`)

- spacing 1: `Design.Album.equalizerBarGap` (line 275)
- corner 1: `Design.Album.equalizerBarCorner` (line 277)
- size 2: `Design.Album.equalizerBarWidth` (line 279)
- size 14: `Design.Album.equalizerWidth` (line 282)
- size 16: `Design.Album.equalizerHeight` (line 282)
- other 5: `Design.Album.equalizerRestHeight` (line 293)
- other 10.5: `Design.Album.equalizerStillHeight` (line 294)
- other 5: `Design.Album.equalizerRestHeight` (line 295)
- other 16: `Design.Album.equalizerHeight` (line 296)

**SongFooter** (`Album/AlbumSongRow.swift`)

- font 15.67: `Design.Album.songFooterFontSize` (line 306)
- size 11.33: `Design.Album.songFooterHeight` (line 308)
- padding 19.67: `Design.Album.songFooterTopPad` (line 311)
- padding 8: `Design.Space.m` (line 312)
- padding 21: `Design.Album.songFooterLeadingInset` (line 313)

**SongRow** (`Album/AlbumSongRow.swift`)

- spacing 13: `Design.Album.dividerNumberGap` (line 58)
- font 15.33: `Design.Album.dividerNumberFontSize` (line 93)
- padding 1.55: `Design.Album.dividerActiveNumberTop` (line 100)
- padding 0.1: `Design.Album.dividerNumberTop` (line 100)
- size 14: `Design.Album.dividerNumberWidth` (line 101)
- spacing 1.67: `Design.Album.dividerSubtitleGap` (line 107)
- spacing 5.66: `Design.Album.dividerBadgeGap` (line 110)
- font 16: `Design.Album.trackTitleFontSize` (line 142)
- font 13: `Design.TextSize.footnote` (line 183)
- padding 16.36: `Design.Album.dividerTopPadNoSubtitle` (line 226)
- padding 14.2: `Design.Album.dividerTopPadSubtitle` (line 226)
- padding 4.11: `Design.Album.dividerBottomPadNoSubtitle` (line 227)
- padding 1.94: `Design.Album.dividerBottomPadSubtitle` (line 227)
- padding 24: `Design.Album.dividerLeadingInset` (line 228)
- padding 20: `Design.Page.side` (line 229)
- padding 1: `Design.Line.hairline` (line 252)

**TrackTitleLabel** (`Album/AlbumSongRow.swift`)

- font 16: `Design.Album.trackTitleFontSize` (line 322)

**AlbumDownloadIcon** (`Album/LocalAlbumView.swift`)

- constant 32: `Design.Control.small` (line 656)
- size 32: `Design.Control.small` (line 672)
- size 32: `Design.Control.small` (line 672)
- font 18: `Design.Album.downloadGlyphSize` (line 681)
- size 32: `Design.Control.small` (line 683)
- size 32: `Design.Control.small` (line 683)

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

18 values of its own (`Design.Artist`).

**AppleCardsSeeAllView** (`Artist/AppleSeeAllViews.swift`)

- spacing 20: `Design.Space.xxl` (line 100)
- padding 20: `Design.Page.side` (line 105)
- padding 12: `Design.Space.l` (line 106)
- spacing 12: `Design.Space.l` (line 115)
- spacing 4: `Design.Space.xs` (line 137)
- other 155: `Design.Artist.cardWidth` (line 138)
- other 155: `Design.Artist.cardWidth` (line 139)
- other 87: `Design.Artist.videoArtHeight` (line 139)
- font 11: `Design.TextSize.caption2` (line 143)
- size 155: `Design.Artist.cardWidth` (line 146)
- spacing 6: `Design.Space.s` (line 153)
- font 12: `Design.TextSize.caption` (line 155)

**TopSongsSeeAllView** (`Artist/AppleSeeAllViews.swift`)

- padding 80: `Design.Artist.topSongsDividerInset` (line 33)
- padding 8: `Design.Space.m` (line 36)
- spacing 12: `Design.Space.l` (line 49)
- spacing 2: `Design.Space.xxs` (line 52)
- spacing 7: `Design.Artist.songBadgeGap` (line 53)
- font 15: `Design.TextSize.subheadline` (line 55)
- font 12: `Design.TextSize.caption` (line 61)
- size 32: `Design.Control.small` (line 74)
- size 44: `Design.Control.tap` (line 74)
- padding 20: `Design.Page.side` (line 76)
- padding 8: `Design.Space.m` (line 77)

**ArtistSectionHeader** (`Artist/ArtistSectionHeader.swift`)

- spacing 10: `Design.Space.ml` (line 20)
- padding 20: `Design.Page.side` (line 31)
- padding 26: `Design.Page.sectionTop` (line 32)
- padding 10: `Design.Space.ml` (line 33)

**OnlineArtistView** (`Artist/OnlineArtistView.swift`)

- spacing 12: `Design.Space.l` (line 230)
- other 160: `Design.Artist.avatarSide` (line 231)
- padding 20: `Design.Page.side` (line 241)
- padding 12: `Design.Artist.avatarTop` (line 242)
- size 44: `Design.Artist.logoHeight` (line 279)
- size 210: `Design.Artist.logoMaxWidth` (line 280)
- size 48: `Design.Artist.logoBoxHeight` (line 281)
- padding 22: `Design.Artist.heroTitleInset` (line 283)
- padding 14: `Design.Artist.heroTitleBottom` (line 284)
- font 26: `Design.Artist.heroNameSize` (line 288)
- padding 22: `Design.Artist.heroTitleInset` (line 290)
- padding 14: `Design.Artist.heroTitleBottom` (line 291)
- padding 20: `Design.Page.side` (line 297)
- padding 22: `Design.Artist.playButtonBottom` (line 298)
- size 390: `Design.Artist.heroHeight` (line 304)
- padding 60: `Design.Artist.heroTopBleed` (line 307)
- font 22: `Design.TextSize.title2` (line 315)
- padding 20: `Design.Page.side` (line 317)
- padding 26: `Design.Page.sectionTop` (line 318)
- padding 20: `Design.Page.side` (line 341)
- padding 26: `Design.Page.sectionTop` (line 342)
- padding 20: `Design.Page.side` (line 350)
- padding 26: `Design.Page.sectionTop` (line 351)
- spacing 8: `Design.Space.m` (line 355)
- font 22: `Design.TextSize.title2` (line 357)
- font 14: `Design.Artist.seeAllChevronSize` (line 360)
- spacing 12: `Design.Space.l` (line 372)
- spacing 2: `Design.Space.xxs` (line 374)
- font 12: `Design.TextSize.caption` (line 376)
- font 15: `Design.TextSize.subheadline` (line 379)
- padding 20: `Design.Page.side` (line 385)
- padding 18: `Design.Artist.latestReleaseTop` (line 386)
- spacing 12: `Design.Space.l` (line 426)
- spacing 2: `Design.Space.xxs` (line 429)
- spacing 7: `Design.Artist.songBadgeGap` (line 430)
- font 12: `Design.TextSize.caption` (line 435)
- size 32: `Design.Control.small` (line 446)
- size 44: `Design.Control.tap` (line 446)
- padding 4: `Design.Space.xs` (line 448)
- spacing 12: `Design.Space.l` (line 468)
- padding 20: `Design.Page.side` (line 474)
- padding 4: `Design.Space.xs` (line 475)
- spacing 12: `Design.Space.l` (line 492)
- padding 20: `Design.Page.side` (line 498)
- padding 4: `Design.Space.xs` (line 499)
- spacing 12: `Design.Space.l` (line 518)
- padding 20: `Design.Page.side` (line 529)
- padding 4: `Design.Space.xs` (line 530)
- spacing 12: `Design.Space.l` (line 624)
- padding 20: `Design.Page.side` (line 630)
- padding 4: `Design.Space.xs` (line 631)
- spacing 4: `Design.Space.xs` (line 641)
- other 155: `Design.Artist.cardWidth` (line 642)
- size 155: `Design.Artist.cardWidth` (line 647)
- spacing 12: `Design.Space.l` (line 671)
- padding 20: `Design.Page.side` (line 677)
- padding 4: `Design.Space.xs` (line 678)
- spacing 6: `Design.Space.s` (line 692)
- spacing 4: `Design.Space.xs` (line 732)
- spacing 6: `Design.Space.s` (line 735)
- font 12: `Design.TextSize.caption` (line 737)
- size 155: `Design.Artist.cardWidth` (line 742)
- font 11: `Design.TextSize.caption2` (line 745)
- spacing 12: `Design.Space.l` (line 765)
- padding 20: `Design.Page.side` (line 770)
- padding 4: `Design.Space.xs` (line 771)
- spacing 12: `Design.Space.l` (line 787)
- padding 20: `Design.Page.side` (line 792)
- padding 4: `Design.Space.xs` (line 793)
- spacing 4: `Design.Space.xs` (line 803)
- other 155: `Design.Artist.cardWidth` (line 804)
- other 155: `Design.Artist.cardWidth` (line 805)
- other 87: `Design.Artist.videoArtHeight` (line 805)
- font 12: `Design.TextSize.caption` (line 807)
- size 155: `Design.Artist.cardWidth` (line 810)
- font 11: `Design.TextSize.caption2` (line 813)
- size 155: `Design.Artist.cardWidth` (line 816)
- spacing 4: `Design.Space.xs` (line 836)
- other 155: `Design.Artist.cardWidth` (line 837)
- other 155: `Design.Artist.cardWidth` (line 838)
- other 87: `Design.Artist.videoArtHeight` (line 838)
- font 12: `Design.TextSize.caption` (line 840)
- size 155: `Design.Artist.cardWidth` (line 843)
- font 11: `Design.TextSize.caption2` (line 846)
- spacing 12: `Design.Space.l` (line 868)
- spacing 20: `Design.Space.xxl` (line 870)
- padding 20: `Design.Page.side` (line 875)
- padding 12: `Design.Space.l` (line 876)
- spacing 12: `Design.Space.l` (line 879)
- padding 20: `Design.Page.side` (line 884)
- padding 4: `Design.Space.xs` (line 885)
- spacing 8: `Design.Space.m` (line 905)
- other 99: `Design.Artist.circleCardWidth` (line 906)
- size 99: `Design.Artist.circleCardWidth` (line 911)
- spacing 8: `Design.Space.m` (line 927)
- font 20: `Design.TextSize.title3` (line 931)
- padding 20: `Design.Page.side` (line 938)
- padding 26: `Design.Page.sectionTop` (line 939)
- font 13: `Design.TextSize.footnote` (line 941)
- padding 20: `Design.Page.side` (line 944)
- size 26: `Design.Page.sectionTop` (line 948)
- spacing 2: `Design.Space.xxs` (line 992)
- font 12: `Design.TextSize.caption` (line 994)
- font 16: `Design.TextSize.callout` (line 997)
- padding 20: `Design.Page.side` (line 1000)
- padding 12: `Design.Space.l` (line 1001)

### Create

14 values of its own (`Design.Create`).

**ArtMarquee** (`Create/CreateView.swift`)

- constant 96: `Design.Create.artMarqueeSide` (line 312)
- constant 10: `Design.Space.ml` (line 313)

**CodeSheet** (`Create/CreateView.swift`)

- spacing 16: `Design.Space.xl` (line 254)
- spacing 8: `Design.Space.m` (line 268)
- size 52: `Design.Create.codeBoxHeight` (line 273)
- corner 12: `Design.Corner.card` (line 274)
- corner 12: `Design.Corner.card` (line 275)
- padding 24: `Design.Space.xxxl` (line 296)

**CreateDropView** (`Create/CreateView.swift`)

- spacing 8: `Design.Space.m` (line 562)
- padding 6: `Design.Space.s` (line 567)

**CreateDropsView** (`Create/CreateView.swift`)

- spacing 12: `Design.Space.l` (line 385)
- spacing 12: `Design.Space.l` (line 386)
- spacing 18: `Design.Create.dropTileBottom` (line 391)
- padding 21.33: `Design.Create.dropsSide` (line 398)
- padding 18.33: `Design.Create.dropsTop` (line 399)
- corner 12: `Design.Corner.card` (line 461)
- size 169: `Design.Create.dropTileSize` (line 463)
- size 169: `Design.Create.dropTileSize` (line 463)
- font 34: `Design.Create.newDropIconSize` (line 465)
- font 13: `Design.TextSize.footnote` (line 468)
- padding 8: `Design.Space.m` (line 471)
- font 13: `Design.TextSize.footnote` (line 472)
- font 2: `Design.Space.xxs` (line 472)
- font 13: `Design.TextSize.footnote` (line 483)
- padding 8: `Design.Space.m` (line 486)
- font 13: `Design.TextSize.footnote` (line 488)
- padding 2: `Design.Space.xxs` (line 491)

**CreateSignInView** (`Create/CreateView.swift`)

- spacing 7: `Design.Create.signInGap` (line 55)
- padding 7: `Design.Create.signInTextBottom` (line 61)
- padding 6: `Design.Space.s` (line 85)
- padding 21: `Design.Create.cardPadding` (line 89)
- padding 21: `Design.Create.cardPadding` (line 91)
- spacing 10: `Design.Space.ml` (line 112)
- size 16: `Design.Create.sendArrowSize` (line 124)
- size 16: `Design.Create.sendArrowSize` (line 124)
- size 16: `Design.Create.sendArrowSize` (line 139)
- size 16: `Design.Create.sendArrowSize` (line 139)
- padding 20: `Design.Create.pillLeading` (line 178)
- padding 7: `Design.Create.pillTrailing` (line 179)
- size 50: `Design.Create.pillHeight` (line 180)

**PlaceholderArt** (`Create/CreateView.swift`)

- corner 12: `Design.Corner.card` (line 365)

### History

**HistorySessionPlays** (`History/HistorySessionPlays.swift`)

- spacing 11: `Design.Stats.historyRowGap` (line 37)
- padding 20: `Design.Page.side` (line 39)
- padding 20: `Design.Page.side` (line 44)
- padding 20: `Design.Page.side` (line 91)
- padding 12: `Design.Space.l` (line 92)
- spacing 12: `Design.Space.l` (line 105)
- spacing 12: `Design.Space.l` (line 113)
- other 56: `Design.Stats.sessionArt` (line 114)
- spacing 2: `Design.Space.xxs` (line 115)
- other 8: `Design.Space.m` (line 131)
- size 44: `Design.Control.tap` (line 144)
- size 44: `Design.Control.tap` (line 144)
- padding 10: `Design.Space.ml` (line 150)
- padding 20: `Design.Page.side` (line 151)

**SessionDetailView** (`History/SessionDetailView.swift`)

- spacing 10: `Design.Space.ml` (line 105)

**SessionFilters** (`History/SessionsHeader.swift`)

- spacing 8: `Design.Space.m` (line 14)

### Library

31 values of its own (`Design.Library`).

**FavoritesView** (`Library/FavoritesView.swift`)

- spacing 10: `Design.Space.ml` (line 63)
- font 34: `Design.Library.favoritesEmptyIcon` (line 65)
- font 15: `Design.TextSize.subheadline` (line 68)
- font 13: `Design.TextSize.footnote` (line 71)
- padding 40: `Design.Library.favoritesEmptyInset` (line 76)

**LibraryHome** (`Library/LibraryHome.swift`)

- padding 8: `Design.Space.m` (line 223)

**LibrarySectionHeader** (`Library/LibraryHome.swift`)

- padding 20: `Design.Page.side` (line 39)
- padding 26: `Design.Page.sectionTop` (line 40)
- padding 10: `Design.Space.ml` (line 41)
- size 44: `Design.Control.tap` (line 54)

**LibrarySongRow** (`Library/LibraryHome.swift`)

- spacing 12: `Design.Space.l` (line 486)
- spacing 2: `Design.Space.xxs` (line 489)
- spacing 6: `Design.Space.s` (line 490)
- padding 4: `Design.Space.xs` (line 501)

**LibraryAlbumCell** (`Library/LibraryListsView.swift`)

- padding 7: `Design.Library.albumCellLabelTop` (line 400)

**LibraryAlbumLabels** (`Library/LibraryListsView.swift`)

- padding 2: `Design.Space.xxs` (line 421)

**LibraryAlbumsView** (`Library/LibraryListsView.swift`)

- padding 20: `Design.Page.side` (line 325)
- padding 12: `Design.Space.l` (line 326)
- padding 20: `Design.Page.side` (line 353)
- padding 12: `Design.Space.l` (line 354)

**LibraryArtistsView** (`Library/LibraryListsView.swift`)

- spacing 12: `Design.Space.l` (line 231)
- font 13: `Design.TextSize.footnote` (line 236)

**MediaGrid** (`Library/LibraryListsView.swift`)

- constant 12: `Design.Space.l` (line 5)

**LibraryView** (`Library/LibraryView.swift`)

- spacing 6: `Design.Space.s` (line 382)
- font 44: `Design.Library.emptyAlbumsIcon` (line 384)
- padding 8: `Design.Space.m` (line 386)
- spacing 14: `Design.Library.importButtonGap` (line 394)
- spacing 14: `Design.Library.importButtonGap` (line 395)
- size 146: `Design.Library.emptyButtonWidth` (line 398)
- size 21: `Design.Library.emptyButtonHeight` (line 398)
- size 146: `Design.Library.emptyButtonWidth` (line 403)
- size 21: `Design.Library.emptyButtonHeight` (line 403)
- size 21: `Design.Library.emptyButtonHeight` (line 409)
- other 21: `Design.Library.emptyButtonHeight` (line 410)
- padding 18: `Design.Library.emptyButtonsTop` (line 415)
- padding 120: `Design.Library.emptyStateTop` (line 418)
- padding 32: `Design.Page.messageSide` (line 419)

**ArtistTabBar** (`Library/LocalArtistCatalogView.swift`)

- spacing 8: `Design.Space.m` (line 176)
- spacing 8: `Design.Space.m` (line 177)
- padding 14: `Design.Library.artistTabHPad` (line 182)
- padding 7: `Design.Library.artistTabVPad` (line 183)
- padding 16: `Design.Space.xl` (line 206)
- padding 6: `Design.Space.s` (line 207)

**ArtistYearIndex** (`Library/LocalArtistCatalogView.swift`)

- constant 16: `Design.Library.yearIndexRowHeight` (line 221)
- constant 6: `Design.Space.s` (line 222)
- font 11: `Design.Library.yearIndexFont` (line 228)
- padding 6: `Design.Space.s` (line 233)
- padding 4: `Design.Space.xs` (line 248)

**LocalArtistCatalogView** (`Library/LocalArtistCatalogView.swift`)

- padding 20: `Design.Page.side` (line 398)
- padding 26: `Design.Page.sectionTop` (line 399)
- padding 20: `Design.Page.side` (line 408)
- padding 60: `Design.Page.barRoom` (line 411)
- other 320: `Design.Library.eraCoverSide` (line 482)
- padding 26: `Design.Page.sectionTop` (line 494)
- spacing 13: `Design.Library.artistTrackGap` (line 517)
- font 16: `Design.TextSize.callout` (line 519)
- size 14: `Design.Library.artistTrackNumberWidth` (line 521)
- font 17: `Design.TextSize.body` (line 523)
- font 12: `Design.TextSize.caption` (line 529)
- padding 28: `Design.Library.artistTrackTrailingPad` (line 532)
- padding 15.21: `Design.Library.artistTrackTop` (line 535)
- padding 15.43667: `Design.Library.artistTrackBottom` (line 536)
- padding 24: `Design.Space.xxxl` (line 537)
- padding 26.67: `Design.Library.artistTrackTrailing` (line 538)
- size 1: `Design.Line.hairline` (line 542)
- padding 51: `Design.Library.artistTrackRuleLeading` (line 543)
- padding 20: `Design.Page.side` (line 544)
- font 16: `Design.Library.artistMenuIcon` (line 575)
- size 44: `Design.Control.tap` (line 577)
- size 44: `Design.Control.tap` (line 577)
- padding 12.17: `Design.Library.artistMenuTrailing` (line 581)

**PageDotsPlacement** (`Library/PageDotsPlacement.swift`)

- constant 8: `Design.Space.m` (line 4)
- constant 23: `Design.Library.pageDotsPillHeight` (line 5)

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

- spacing 13: `Design.Library.addPlaylistRowGap` (line 419)
- other 48: `Design.Library.addPlaylistArt` (line 420)
- spacing 2: `Design.Space.xxs` (line 421)
- spacing 13: `Design.Library.addPlaylistRowGap` (line 449)
- other 48: `Design.Library.addPlaylistArt` (line 450)
- spacing 2: `Design.Space.xxs` (line 451)

**PlaylistsView** (`Library/PlaylistsView.swift`)

- spacing 12: `Design.Space.l` (line 16)
- spacing 12: `Design.Space.l` (line 17)
- padding 21.33: `Design.Library.playlistsSide` (line 36)
- padding 18.33: `Design.Library.playlistsTop` (line 37)
- corner 12: `Design.Corner.card` (line 50)
- size 169: `Design.Library.playlistTileSide` (line 52)
- size 169: `Design.Library.playlistTileSide` (line 52)
- font 34: `Design.Library.newPlaylistIcon` (line 55)
- font 13: `Design.TextSize.footnote` (line 59)
- padding 8: `Design.Space.m` (line 62)
- font 13: `Design.TextSize.footnote` (line 64)
- padding 2: `Design.Space.xxs` (line 65)
- padding 18: `Design.Library.playlistTileBottom` (line 68)
- font 13: `Design.TextSize.footnote` (line 90)
- padding 8: `Design.Space.m` (line 93)
- font 13: `Design.TextSize.footnote` (line 95)
- padding 2: `Design.Space.xxs` (line 98)
- padding 18: `Design.Library.playlistTileBottom` (line 101)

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

139 values of its own (`Design.NowPlaying`).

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

**NativeMorphDriver** (`NowPlaying/NativeMorphDriver.swift`)

- constant 0.0459: `Design.Shared.pictureCornerShare` (line 367)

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

**NowPlayingPlacement** (`NowPlaying/NowPlayingPlacement.swift`)

- constant 8: `Design.Space.m` (line 4)
- other 28.18: `Design.NowPlaying.progressBarTop` (line 7)
- other 72: `Design.NowPlaying.queueHeaderArt` (line 10)
- other 32: `Design.NowPlaying.queueHeaderSide` (line 10)
- other 72: `Design.NowPlaying.queueHeaderArt` (line 11)
- other 79: `Design.NowPlaying.queueHeaderTop` (line 11)

**PlaybackBarRow** (`NowPlaying/NowPlayingProgressBars.swift`)

- constant 40: `Design.NowPlaying.commentWaveHeight` (line 218)
- constant 48: `Design.NowPlaying.commentWaveExpandedHeight` (line 219)
- constant 28.18: `Design.NowPlaying.progressBarTop` (line 220)
- constant 342: `Design.NowPlaying.progressBarSlotWidth` (line 221)
- constant 326: `Design.NowPlaying.progressBarWidth` (line 222)
- constant 40: `Design.NowPlaying.progressTimeColumn` (line 223)
- font 12: `Design.TextSize.caption` (line 283)
- size 14.133: `Design.NowPlaying.progressTimeHeight` (line 298)
- font 12: `Design.TextSize.caption` (line 301)
- size 14.133: `Design.NowPlaying.progressTimeHeight` (line 308)
- padding 5.73: `Design.NowPlaying.progressLabelTop` (line 316)

**ProgressBarView** (`NowPlaying/NowPlayingProgressBars.swift`)

- constant 1.5: `Design.NowPlaying.progressFillOverhang` (line 28)
- other 40: `Design.NowPlaying.progressBarViewWidth` (line 75)
- other 44: `Design.Control.tap` (line 116)
- other 26: `Design.NowPlaying.scrubCatcherReach` (line 116)
- other 5: `Design.NowPlaying.scrubSnapReach` (line 133)

**WaveformShape** (`NowPlaying/NowPlayingProgressBars.swift`)

- other 2: `Design.NowPlaying.waveBarGap` (line 388)

**NowPlayingView** (`NowPlaying/NowPlayingView.swift`)

- constant 125: `Design.NowPlaying.commentsOpenDrop` (line 128)
- constant 18: `Design.NowPlaying.swipeTextGap` (line 295)
- other 29.9: `Design.NowPlaying.transportSkipFont` (line 331)
- font 29.9: `Design.NowPlaying.transportSkipFont` (line 332)
- size 39.7: `Design.NowPlaying.transportSkipWidth` (line 333)
- size 22.7: `Design.NowPlaying.transportSkipHeight` (line 333)
- padding 69.67: `Design.NowPlaying.transportPrevGap` (line 342)
- size 31.7: `Design.NowPlaying.playGlyphWidth` (line 349)
- size 35.7: `Design.NowPlaying.playGlyphHeight` (line 349)
- padding 69.66: `Design.NowPlaying.transportPlayGap` (line 372)
- other 29.9: `Design.NowPlaying.transportSkipFont` (line 374)
- font 29.9: `Design.NowPlaying.transportSkipFont` (line 375)
- size 39.7: `Design.NowPlaying.transportSkipWidth` (line 376)
- size 22.7: `Design.NowPlaying.transportSkipHeight` (line 376)
- padding 42.64: `Design.NowPlaying.transportTop` (line 389)
- font 14.2: `Design.NowPlaying.speakerIconFont` (line 431)
- size 8.3: `Design.NowPlaying.speakerIconWidth` (line 441)
- size 12.3: `Design.NowPlaying.speakerIconHeight` (line 441)
- padding 8: `Design.Space.m` (line 453)
- padding 7.33: `Design.NowPlaying.volumeTrailing` (line 454)
- font 13.9: `Design.NowPlaying.speakerWaveFont` (line 456)
- size 18.3: `Design.NowPlaying.speakerWaveWidth` (line 465)
- size 13.7: `Design.NowPlaying.speakerWaveHeight` (line 465)
- padding 35: `Design.NowPlaying.volumeGroupLeading` (line 467)
- padding 34.37: `Design.NowPlaying.volumeGroupTrailing` (line 468)
- padding 61.37: `Design.NowPlaying.volumeRowTop` (line 474)
- size 38: `Design.NowPlaying.buttonCircle` (line 508)
- size 38: `Design.NowPlaying.buttonCircle` (line 508)
- font 20.6: `Design.NowPlaying.lyricsGlyphFont` (line 539)
- size 22.3: `Design.NowPlaying.lyricsGlyphWidth` (line 540)
- size 21: `Design.NowPlaying.lyricsGlyphHeight` (line 540)
- font 20.3: `Design.NowPlaying.airplayFont` (line 549)
- size 44: `Design.Control.tap` (line 552)
- size 44: `Design.Control.tap` (line 552)
- size 44: `Design.Control.tap` (line 556)
- size 44: `Design.Control.tap` (line 556)
- font 21: `Design.NowPlaying.queueGlyphFont` (line 566)
- size 44: `Design.Control.tap` (line 570)
- size 44: `Design.Control.tap` (line 570)
- size 38: `Design.NowPlaying.buttonCircle` (line 574)
- size 38: `Design.NowPlaying.buttonCircle` (line 574)
- padding 81.1: `Design.NowPlaying.controlRowAirplayGap` (line 590)
- padding 70: `Design.NowPlaying.controlRowQueueGap` (line 592)
- padding 10.6: `Design.NowPlaying.controlRowLeading` (line 596)
- padding 8: `Design.Space.m` (line 600)
- padding 21.05: `Design.NowPlaying.controlRowTop` (line 600)
- padding 56.67: `Design.NowPlaying.controlRowBottom` (line 601)
- corner 2.5: `Design.NowPlaying.dragBarCorner` (line 616)
- size 60: `Design.NowPlaying.dragBarWidth` (line 618)
- size 4: `Design.NowPlaying.dragBarHeight` (line 618)
- padding 54: `Design.NowPlaying.dragBarTop` (line 620)
- spacing 16: `Design.Space.xl` (line 636)
- padding 4: `Design.NowPlaying.nowPlayingViewTrailingPadding` (line 639)
- font 20.5: `Design.NowPlaying.favoriteIconFont` (line 651)
- size 32: `Design.Control.small` (line 679)
- size 32: `Design.Control.small` (line 679)
- spacing 0.9: `Design.NowPlaying.titleColumnSpacing` (line 718)
- spacing 6.67: `Design.NowPlaying.titleBadgeSpacing` (line 730)
- padding 8: `Design.Space.m` (line 739)
- padding 8: `Design.NowPlaying.nowPlayingViewPadding` (line 750)
- size 23.555: `Design.NowPlaying.titleRowHeight` (line 753)
- size 23.555: `Design.NowPlaying.titleRowHeight` (line 759)
- size 22.377: `Design.NowPlaying.artistRowHeight` (line 772)
- size 22.377: `Design.NowPlaying.artistRowHeight` (line 778)
- spacing 0.9: `Design.NowPlaying.titleColumnSpacing` (line 799)
- spacing 6.67: `Design.NowPlaying.titleBadgeSpacing` (line 802)
- size 23.555: `Design.NowPlaying.titleRowHeight` (line 812)
- size 22.377: `Design.NowPlaying.artistRowHeight` (line 815)
- padding 32: `Design.NowPlaying.titleSide` (line 865)
- padding 32: `Design.NowPlaying.titleSide` (line 866)
- padding 90.33: `Design.NowPlaying.titleTop` (line 867)
- size 249.33: `Design.NowPlaying.artSlotSide` (line 893)
- size 249.33: `Design.NowPlaying.artSlotSide` (line 893)
- other 249.33: `Design.NowPlaying.artSlotSide` (line 895)
- other 249.33: `Design.NowPlaying.artSlotSide` (line 897)
- other 249.33: `Design.NowPlaying.artSlotSide` (line 902)
- other 249.33: `Design.NowPlaying.artSlotSide` (line 916)
- size 249.33: `Design.NowPlaying.artSlotSide` (line 974)
- size 249.33: `Design.NowPlaying.artSlotSide` (line 974)
- padding 68.33: `Design.NowPlaying.artTop` (line 1100)
- size 325: `Design.NowPlaying.landscapeArtSide` (line 1177)
- size 325: `Design.NowPlaying.landscapeArtSide` (line 1177)
- padding 14.69: `Design.NowPlaying.landscapeBarBottom` (line 1202)
- padding 32.67: `Design.NowPlaying.landscapeColumnPad` (line 1206)
- padding 32.67: `Design.NowPlaying.landscapeColumnPad` (line 1207)
- padding 24: `Design.Space.xxxl` (line 1210)

**AccessoryCircle** (`NowPlaying/PlaybackMenuContent.swift`)

- constant 32: `Design.Control.small` (line 53)

**MenuSlidersView** (`NowPlaying/PlaybackMenuContent.swift`)

- font 13: `Design.TextSize.footnote` (line 351)
- font 13: `Design.TextSize.footnote` (line 382)

**PlayerDotMenuButton** (`NowPlaying/PlaybackMenuContent.swift`)

- size 32: `Design.Control.small` (line 233)
- size 32: `Design.Control.small` (line 233)

**PopupBarButtons** (`NowPlaying/PopupBar.swift`)

- size 44: `Design.Control.tap` (line 47)
- size 44: `Design.Control.tap` (line 47)
- size 44: `Design.Control.tap` (line 53)
- size 44: `Design.Control.tap` (line 53)
- padding 2: `Design.Space.xxs` (line 60)

**PopupTransitionProgress** (`NowPlaying/PopupTransition.swift`)

- constant 0.0459: `Design.Shared.pictureCornerShare` (line 1615)

**PlayCirclePressStyle** (`NowPlaying/PressStyles.swift`)

- constant 57.33: `Design.NowPlaying.playPressedCircle` (line 11)
- constant 71.5: `Design.NowPlaying.playRestCircle` (line 12)

**QueueHeaderOverlay** (`NowPlaying/QueueListView.swift`)

- size 72: `Design.NowPlaying.queueHeaderArt` (line 107)
- size 72: `Design.NowPlaying.queueHeaderArt` (line 107)
- spacing 9: `Design.NowPlaying.queueHeaderTextGap` (line 109)
- padding 12.67: `Design.NowPlaying.queueHeaderTextLead` (line 123)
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

- spacing 10: `Design.Space.ml` (line 416)
- spacing 3: `Design.NowPlaying.commentRowGap` (line 419)
- padding 7: `Design.NowPlaying.commentReplyVertical` (line 436)
- padding 9: `Design.NowPlaying.commentRowVertical` (line 436)
- corner 12: `Design.Corner.card` (line 438)
- corner 6: `Design.NowPlaying.songCommentRowPadding` (line 438)
- padding 40: `Design.NowPlaying.commentReplyIndent` (line 451)
- spacing 6: `Design.Space.s` (line 458)
- spacing 4: `Design.Space.xs` (line 464)
- spacing 6: `Design.Space.s` (line 472)
- spacing 3: `Design.NowPlaying.iconGap` (line 497)
- spacing 16: `Design.Space.xl` (line 533)
- padding 2: `Design.Space.xxs` (line 551)
- spacing 1: `Design.NowPlaying.commentLikeGap` (line 566)
- size 34: `Design.NowPlaying.commentLikeWidth` (line 577)
- size 40: `Design.NowPlaying.commentLikeHeight` (line 577)

**SongCommentTimeButton** (`NowPlaying/SongCommentsViews.swift`)

- spacing 4: `Design.Space.xs` (line 376)
- padding 12: `Design.Space.l` (line 389)
- size 32: `Design.Control.small` (line 390)

**SongCommentsPane** (`NowPlaying/SongCommentsViews.swift`)

- padding 14: `Design.NowPlaying.commentChipsTop` (line 169)
- padding 20: `Design.Page.side` (line 170)
- spacing 6: `Design.Space.s` (line 191)
- spacing 4: `Design.Space.xs` (line 204)
- size 32: `Design.Control.small` (line 211)
- padding 6: `Design.Space.s` (line 212)
- spacing 6: `Design.NowPlaying.commentChipGap` (line 224)
- size 11: `Design.NowPlaying.commentEqualizerWidth` (line 230)
- size 12: `Design.NowPlaying.commentEqualizerHeight` (line 230)
- padding 12: `Design.Space.l` (line 233)
- size 32: `Design.Control.small` (line 234)
- padding 48: `Design.NowPlaying.commentEmptyTop` (line 251)
- padding 20: `Design.Page.side` (line 259)
- padding 8: `Design.Space.m` (line 260)
- padding 12: `Design.Space.l` (line 261)
- size 60: `Design.NowPlaying.commentComposerSlot` (line 287)
- padding 12: `Design.Space.l` (line 291)
- padding 6: `Design.Space.s` (line 292)
- size 140: `Design.NowPlaying.commentKeyboardShade` (line 297)
- spacing 6: `Design.Space.s` (line 307)
- spacing 6: `Design.Space.s` (line 309)
- size 26: `Design.NowPlaying.commentReplyX` (line 320)
- size 26: `Design.NowPlaying.commentReplyX` (line 320)
- padding 8: `Design.Space.m` (line 326)
- spacing 8: `Design.Space.m` (line 328)
- padding 16: `Design.Space.xl` (line 352)
- padding 6: `Design.Space.s` (line 353)
- size 44: `Design.Control.tap` (line 354)
- corner 22: `Design.NowPlaying.commentComposerCorner` (line 355)

**View** (`NowPlaying/SongCommentsViews.swift`)

- padding 8: `Design.Space.m` (line 610)
- size 22: `Design.NowPlaying.commentBadgeHeight` (line 611)

**TrackInfoBody** (`NowPlaying/TrackInfoPopoverView.swift`)

- font 11: `Design.TextSize.caption2` (line 250)

**TrackInfoPopoverView** (`NowPlaying/TrackInfoPopoverView.swift`)

- size 350: `Design.NowPlaying.audioSpecsWidth` (line 76)
- size 480: `Design.NowPlaying.audioSpecsHeight` (line 76)

**UpNextInteractiveRow** (`NowPlaying/UpNextList.swift`)

- constant 74: `Design.NowPlaying.upNextDeleteReveal` (line 339)
- font 16: `Design.NowPlaying.upNextTrashIcon` (line 378)
- size 56: `Design.NowPlaying.upNextDeleteWidth` (line 380)
- size 46: `Design.NowPlaying.upNextDeleteHeight` (line 380)
- padding 24: `Design.Space.xxxl` (line 384)
- size 56: `Design.NowPlaying.upNextRowHeight` (line 406)
- size 52: `Design.NowPlaying.upNextTouchWidth` (line 406)
- padding 18: `Design.NowPlaying.upNextTouchTrail` (line 408)
- corner 10: `Design.Corner.large` (line 428)
- padding 18: `Design.NowPlaying.upNextDragInset` (line 430)
- size 56: `Design.NowPlaying.upNextRowHeight` (line 506)

**UpNextList** (`NowPlaying/UpNextList.swift`)

- padding 18.7: `Design.NowPlaying.upNextListTop` (line 63)
- constant 56: `Design.NowPlaying.upNextRowHeight` (line 121)

**UpNextRow** (`NowPlaying/UpNextList.swift`)

- other 48: `Design.NowPlaying.upNextArtSide` (line 233)
- spacing 2: `Design.Space.xxs` (line 238)
- font 17: `Design.TextSize.body` (line 240)
- size 1: `Design.NowPlaying.upNextRowWidth` (line 246)
- size 1: `Design.NowPlaying.upNextRowHeightUpNextRow` (line 246)
- font 13: `Design.TextSize.footnote` (line 251)
- padding 13: `Design.NowPlaying.upNextTextLead` (line 256)
- font 14: `Design.NowPlaying.upNextHandleIcon` (line 263)
- size 22: `Design.NowPlaying.upNextHandleWidth` (line 265)
- size 11.33: `Design.NowPlaying.upNextHandleHeight` (line 265)
- padding 32: `Design.NowPlaying.upNextRowLead` (line 267)
- padding 35: `Design.NowPlaying.upNextRowTrail` (line 268)
- size 56: `Design.NowPlaying.upNextRowHeight` (line 269)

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

- size 44: `Design.Onboarding.pressRippleSize` (line 304)
- size 44: `Design.Onboarding.pressRippleSize` (line 304)
- size 18: `Design.Onboarding.pressDotSize` (line 306)
- size 18: `Design.Onboarding.pressDotSize` (line 306)

**TourOverlay** (`Onboarding/Tour.swift`)

- corner 22: `Design.Onboarding.spotlightCorner` (line 232)
- spacing 14: `Design.Onboarding.tourCardStack` (line 247)
- font 26: `Design.Onboarding.tourIconSize` (line 249)
- size 56: `Design.Onboarding.tourIconTile` (line 250)
- size 56: `Design.Onboarding.tourIconTile` (line 250)
- spacing 6: `Design.Space.s` (line 252)
- spacing 6: `Design.Space.s` (line 260)
- padding 24: `Design.Space.xxxl` (line 269)
- size 340: `Design.Onboarding.tourCardMaxWidth` (line 270)
- padding 120: `Design.Onboarding.tourEdgeRoom` (line 277)
- padding 20: `Design.Page.side` (line 278)
- padding 62: `Design.Onboarding.tourTopRoom` (line 292)
- padding 20: `Design.Page.side` (line 293)

### QueueTab

6 values of its own (`Design.QueueTab`).

**DuplicateCard** (`QueueTab/DuplicatesView.swift`)

- padding 8: `Design.Space.m` (line 267)

**DuplicateCopyRow** (`QueueTab/DuplicatesView.swift`)

- spacing 12: `Design.Space.l` (line 31)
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
- padding 12: `Design.Search.searchBarSide` (line 112)
- spacing 7: `Design.Search.genreGridGap` (line 327)
- spacing 7: `Design.Search.genreGridGap` (line 327)
- spacing 2: `Design.Space.xxs` (line 337)
- font 13: `Design.TextSize.footnote` (line 339)
- font 11: `Design.Search.genreCountSize` (line 343)
- padding 8: `Design.Space.m` (line 347)
- size 62: `Design.Search.genreCardHeight` (line 348)
- corner 12: `Design.Corner.card` (line 351)
- corner 12: `Design.Corner.card` (line 353)
- spacing 9: `Design.Search.rowIconGap` (line 404)
- padding 8: `Design.Space.m` (line 863)
- spacing 12: `Design.Space.l` (line 894)
- spacing 2: `Design.Space.xxs` (line 897)
- padding 10: `Design.Space.ml` (line 907)
- spacing 9: `Design.Search.rowIconGap` (line 1017)
- font 17: `Design.Search.searchIconSize` (line 1019)
- size 16.3: `Design.Search.searchIconWidth` (line 1021)
- font 17: `Design.TextSize.body` (line 1028)
- size 52: `Design.Search.suggestionRowHeight` (line 1034)
- size 32: `Design.Control.small` (line 1076)
- size 44: `Design.Control.tap` (line 1076)
- spacing 12: `Design.Space.l` (line 1089)
- spacing 12: `Design.Space.l` (line 1091)
- size 32: `Design.Control.small` (line 1117)
- size 44: `Design.Control.tap` (line 1117)
- padding 10: `Design.Space.ml` (line 1119)
- spacing 12: `Design.Space.l` (line 1132)
- spacing 12: `Design.Space.l` (line 1150)
- size 32: `Design.Control.small` (line 1215)
- size 44: `Design.Control.tap` (line 1215)
- font 14: `Design.Search.chevronSize` (line 1420)
- spacing 2: `Design.Space.xxs` (line 1431)
- spacing 7: `Design.Search.featureTitleGap` (line 1432)
- font 15: `Design.TextSize.subheadline` (line 1433)
- font 12.6: `Design.Search.featureSubtitleSize` (line 1436)
- spacing 12: `Design.Space.l` (line 1453)
- padding 10: `Design.Space.ml` (line 1470)

### Settings

10 values of its own (`Design.Settings`).

**AlbumArtworkEditor** (`Settings/ArtworkManagerView.swift`)

- spacing 10: `Design.Space.ml` (line 132)
- spacing 6: `Design.Space.s` (line 150)
- spacing 12: `Design.Space.l` (line 170)
- spacing 12: `Design.Space.l` (line 170)
- spacing 6: `Design.Space.s` (line 176)
- other 100: `Design.Settings.artworkTileSize` (line 178)
- corner 100: `Design.Settings.artworkTileSize` (line 179)
- size 100: `Design.Settings.artworkTileSize` (line 181)
- size 100: `Design.Settings.artworkTileSize` (line 181)

**ArtworkManagerView** (`Settings/ArtworkManagerView.swift`)

- spacing 2: `Design.Space.xxs` (line 39)
- padding 10: `Design.Space.ml` (line 61)

**BackendSettingsView** (`Settings/BackendSettingsView.swift`)

- spacing 12: `Design.Space.l` (line 208)
- size 29: `Design.Settings.settingsIconTile` (line 212)
- size 29: `Design.Settings.settingsIconTile` (line 212)
- corner 7: `Design.Settings.settingsIconCorner` (line 213)

**DirectoryListingView** (`Settings/DirectoryListingView.swift`)

- spacing 12: `Design.Space.l` (line 28)
- other 20: `Design.Page.side` (line 49)

**ImportServiceIcon** (`Settings/ImportLibraryView.swift`)

- other 29: `Design.Settings.settingsIconTile` (line 50)

**ImportServiceView** (`Settings/ImportLibraryView.swift`)

- spacing 8: `Design.Space.m` (line 77)

**ImportStatusSections** (`Settings/ImportLibraryView.swift`)

- spacing 2: `Design.Space.xxs` (line 185)

**LegalDocView** (`Settings/LegalView.swift`)

- spacing 12: `Design.Space.l` (line 78)
- padding 6: `Design.Space.s` (line 85)

**ModuleSettingsView** (`Settings/ModulesView.swift`)

- spacing 6: `Design.Space.s` (line 269)

**ModulesScreen** (`Settings/ModulesView.swift`)

- spacing 2: `Design.Space.xxs` (line 71)
- spacing 6: `Design.Space.s` (line 101)
- spacing 10: `Design.Space.ml` (line 116)
- spacing 10: `Design.Space.ml` (line 118)
- size 18: `Design.Settings.moduleRankWidth` (line 122)
- spacing 2: `Design.Space.xxs` (line 123)
- spacing 12: `Design.Space.l` (line 149)
- spacing 2: `Design.Space.xxs` (line 150)
- spacing 6: `Design.Space.s` (line 190)

**RoadmapView** (`Settings/RoadmapView.swift`)

- spacing 2: `Design.Space.xxs` (line 40)

**SettingRow** (`Settings/SettingRow.swift`)

- spacing 8: `Design.Space.m` (line 9)
- padding 4: `Design.Space.xs` (line 15)

**SettingsArtRow** (`Settings/SettingRow.swift`)

- other 16: `Design.Space.xl` (line 61)

**TrimManagerView** (`Settings/TrimManagerView.swift`)

- spacing 8: `Design.Space.m` (line 99)
- size 34: `Design.Settings.trimVerdictWidth` (line 306)
- size 9: `Design.Settings.trimVerdictHeight` (line 306)

### Shared

37 values of its own (`Design.Shared`).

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

- constant 90: `Design.Shared.artworkBarPixels` (line 362)
- constant 90: `Design.Shared.artworkBarPixels` (line 396)

**ArtworkView** (`Shared/ArtworkView.swift`)

- constant 254: `Design.Shared.albumHeaderArtSide` (line 209)
- font 0.3: `Design.Shared.placeholderNoteShare` (line 318)

**View** (`Shared/ArtworkView.swift`)

- other 16: `Design.List.side` (line 114)

**BottomStack** (`Shared/BottomStack.swift`)

- constant 8: `Design.Space.m` (line 71)
- constant 10: `Design.Space.ml` (line 123)
- other 16: `Design.Space.xl` (line 124)
- other 16: `Design.Space.xl` (line 124)
- other 16: `Design.Space.xl` (line 124)
- other 16: `Design.List.side` (line 128)
- other 16: `Design.List.side` (line 128)

**ExplicitBadge** (`Shared/ExplicitBadge.swift`)

- corner 2: `Design.Shared.explicitBadgeListCorner` (line 41)
- corner 3: `Design.Shared.explicitBadgeNowPlayingCorner` (line 51)

**HandIcons** (`Shared/HandIcons.swift`)

- other 28: `Design.Shared.calmIconFrom` (line 11)

**InitialLetter** (`Shared/InitialLetter.swift`)

- other 0.42: `Design.Shared.initialLetterShare` (line 10)

**GlassRing** (`Shared/LoadingRingView.swift`)

- other 1: `Design.Shared.loadingRingRim` (line 36)
- other 1: `Design.Shared.loadingRingRim` (line 39)

**LoadingRingView** (`Shared/LoadingRingView.swift`)

- other 20: `Design.Shared.loadingRing` (line 4)
- other 0.18: `Design.Shared.loadingRingBand` (line 9)

**SongLoadingMark** (`Shared/LoadingRingView.swift`)

- other 0.6: `Design.Shared.loadingRingShare` (line 58)
- other 56: `Design.Shared.loadingRingLargest` (line 58)

**Picture** (`Shared/Picture.swift`)

- other 0.0459: `Design.Shared.pictureCornerShare` (line 20)
- other 0.2237: `Design.Shared.pictureCornerCap` (line 25)
- other 26: `Design.List.boxCorner` (line 25)
- other 0.2237: `Design.Shared.pictureCornerCap` (line 27)
- other 0.2237: `Design.Shared.pictureCornerCap` (line 31)
- other 26: `Design.List.boxCorner` (line 49)
- other 8: `Design.Shared.picturePadding` (line 53)
- other 44: `Design.Shared.picturePaddingSide` (line 53)
- other 8: `Design.Shared.picturePadding` (line 57)
- other 8: `Design.Shared.picturePadding` (line 57)
- other 44: `Design.Shared.picturePaddingSide` (line 57)

**PictureCardLook** (`Shared/PictureCardLooks.swift`)

- other 22: `Design.Card.chipArt` (line 16)
- spacing 6: `Design.Space.s` (line 17)
- other 40: `Design.Social.repliedArt` (line 19)
- spacing 10: `Design.Space.ml` (line 20)
- spacing 1: `Design.Social.repliedCardGap` (line 20)
- other 44: `Design.Social.sentSongArt` (line 22)
- spacing 10: `Design.Space.ml` (line 23)
- spacing 1: `Design.Social.socialSentSongTextGap` (line 23)
- other 44: `Design.Card.rowArt` (line 25)
- spacing 2: `Design.Space.xxs` (line 26)
- spacing 12: `Design.Space.l` (line 26)
- other 44: `Design.Card.rowArt` (line 28)
- spacing 2: `Design.Space.xxs` (line 29)
- spacing 12: `Design.Space.l` (line 29)
- other 44: `Design.Card.rowArt` (line 31)
- spacing 2: `Design.Space.xxs` (line 32)
- spacing 12: `Design.Space.l` (line 32)
- other 60: `Design.Settings.accountAvatarSize` (line 34)
- spacing 2: `Design.Space.xxs` (line 35)
- spacing 14: `Design.Settings.accountGap` (line 35)
- other 64: `Design.Card.recapArt` (line 37)
- spacing 2: `Design.Space.xxs` (line 38)
- spacing 14: `Design.Social.coverTextGap` (line 38)
- other 22: `Design.Stats.graphCardCoverSize` (line 40)
- spacing 7: `Design.Stats.cardRowGap` (line 41)
- other 58: `Design.Social.songCodeCardCoverSide` (line 43)
- other 58: `Design.Social.codeFaceSide` (line 44)
- spacing 6: `Design.Space.s` (line 46)
- spacing 6: `Design.Space.s` (line 46)

**SheetBottomStack** (`Shared/SheetHeights.swift`)

- padding 10: `Design.Space.ml` (line 126)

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

- constant 28: `Design.Shared.pageCardGap` (line 286)

**SlidingPageTitle** (`Shared/SwipePager.swift`)

- constant 28: `Design.Shared.slidingTitleEdgeFade` (line 432)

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

- constant 44: `Design.Shared.glassFieldHeight` (line 197)
- constant 8: `Design.Space.m` (line 198)
- constant 3: `Design.Shared.listFirstBoxTop` (line 201)

**GlassFieldBox** (`Shared/ToolbarChrome.swift`)

- padding 16: `Design.Space.xl` (line 210)

**GlassSwitcher** (`Shared/ToolbarChrome.swift`)

- size 36: `Design.Shared.glassSwitcherOptionHeight` (line 247)
- padding 4: `Design.Space.xs` (line 259)
- size 36: `Design.Shared.glassSwitcherOptionHeight` (line 268)
- padding 4: `Design.Space.xs` (line 271)
- corner 22: `Design.Shared.glassSwitcherCorner` (line 274)

**TopBarGlyph** (`Shared/ToolbarChrome.swift`)

- size 22: `Design.Shared.topBarGlyphWidth` (line 169)
- size 21: `Design.Shared.topBarGlyphHeight` (line 169)
- size 30: `Design.Shared.topBarGlassSize` (line 171)
- size 30: `Design.Shared.topBarGlassSize` (line 171)
- size 30: `Design.Shared.topBarGlassSize` (line 174)
- size 30: `Design.Shared.topBarGlassSize` (line 174)

**TopBarSize** (`Shared/ToolbarChrome.swift`)

- constant 44: `Design.Control.tap` (line 68)
- constant 8: `Design.Space.m` (line 69)

**UniversalButton** (`Shared/UniversalButton.swift`)

- constant 8: `Design.List.rowInset` (line 95)

**View** (`Shared/UniversalButton.swift`)

- padding 6: `Design.Space.s` (line 142)
- padding 6: `Design.Space.s` (line 142)
- spacing 8: `Design.Space.m` (line 159)

### Social

58 values of its own (`Design.Social`).

**SocialChatPage** (`Social/SocialChatPage.swift`)

- constant 72: `Design.Social.chatTimesWidth` (line 45)
- spacing 6: `Design.Space.s` (line 55)
- padding 12: `Design.Space.l` (line 61)
- padding 12: `Design.Space.l` (line 68)
- padding 8: `Design.Space.m` (line 108)

**SocialComposer** (`Social/SocialChatPage.swift`)

- padding 16: `Design.Space.xl` (line 128)
- size 44: `Design.Control.tap` (line 129)

**SocialMessageRow** (`Social/SocialChatPage.swift`)

- corner 19: `Design.Social.chatBubbleCorner` (line 140)
- spacing 6: `Design.Space.s` (line 145)
- padding 14: `Design.Social.chatBubbleSide` (line 158)
- padding 9: `Design.Social.chatBubbleVertical` (line 159)
- padding 4: `Design.Social.socialMessageRowTrailingPadding` (line 180)

**SocialPersonTitle** (`Social/SocialChatPage.swift`)

- spacing 8: `Design.Space.m` (line 30)

**SocialInbox** (`Social/SocialInbox.swift`)

- padding 16: `Design.Space.xl` (line 18)
- padding 4: `Design.Space.xs` (line 19)

**SocialReactionRow** (`Social/SocialInbox.swift`)

- constant 58: `Design.Social.reactionCover` (line 117)
- spacing 12: `Design.Space.l` (line 120)
- spacing 2: `Design.Space.xxs` (line 123)
- padding 8: `Design.Space.m` (line 137)

**SocialReactionSheet** (`Social/SocialInbox.swift`)

- spacing 20: `Design.Space.xxl` (line 42)
- other 200: `Design.Social.reactionSheetCover` (line 44)
- font 68: `Design.Social.reactionSheetStamp` (line 46)
- spacing 2: `Design.Space.xxs` (line 50)
- padding 12: `Design.Space.l` (line 56)

**SocialRecapCard** (`Social/SocialInbox.swift`)

- padding 6: `Design.Space.s` (line 109)

**SocialChartRow** (`Social/SocialProfile.swift`)

- spacing 12: `Design.Space.l` (line 696)
- spacing 2: `Design.Space.xxs` (line 697)
- size 30: `Design.Social.rankWidth` (line 701)
- other 52: `Design.Social.chartArt` (line 702)
- spacing 2: `Design.Space.xxs` (line 703)
- spacing 4: `Design.Social.facesCountGap` (line 707)
- other 26: `Design.Social.chartFace` (line 708)
- padding 6: `Design.Space.s` (line 715)

**SocialChips** (`Social/SocialProfile.swift`)

- spacing 6: `Design.Space.s` (line 865)
- other 10: `Design.Space.ml` (line 868)

**SocialFaces** (`Social/SocialProfile.swift`)

- spacing 0.3: `Design.Social.facesOverlap` (line 613)
- corner 1.5: `Design.Social.facesRing` (line 620)
- size 1.5: `Design.Social.facesRing` (line 621)
- size 1.5: `Design.Social.facesRing` (line 621)
- other 0.3: `Design.Social.facesOverlap` (line 622)

**SocialFindFriends** (`Social/SocialProfile.swift`)

- padding 2: `Design.Search.searchScopeInset` (line 115)
- other 2: `Design.Search.searchScopeInset` (line 116)
- spacing 12: `Design.Space.l` (line 189)
- spacing 12: `Design.Space.l` (line 191)
- other 56: `Design.Social.findFace` (line 192)
- spacing 2: `Design.Space.xxs` (line 193)
- padding 10: `Design.Space.ml` (line 206)

**SocialIcon** (`Social/SocialProfile.swift`)

- size 40: `Design.Social.iconButton` (line 31)
- size 40: `Design.Social.iconButton` (line 31)

**SocialListenersPage** (`Social/SocialProfile.swift`)

- spacing 18: `Design.Social.sectionGap` (line 819)
- spacing 8: `Design.Space.m` (line 820)
- padding 24: `Design.Space.xxxl` (line 830)
- spacing 12: `Design.Space.l` (line 837)
- padding 8: `Design.Space.m` (line 841)
- padding 3: `Design.Social.listenersRankVertical` (line 842)
- padding 12: `Design.Space.l` (line 844)
- spacing 6: `Design.Space.s` (line 847)

**SocialMoveLabel** (`Social/SocialProfile.swift`)

- spacing 2: `Design.Space.xxs` (line 733)

**SocialProfileHeader** (`Social/SocialProfile.swift`)

- spacing 12: `Design.Space.l` (line 64)
- other 84: `Design.Social.profileAvatar` (line 65)
- spacing 4: `Design.Space.xs` (line 66)

**SocialProfilePage** (`Social/SocialProfile.swift`)

- padding 12: `Design.Space.l` (line 455)
- padding 24: `Design.Space.xxxl` (line 472)
- spacing 6: `Design.Space.s` (line 496)
- other 20: `Design.Social.mutualFace` (line 497)

**SocialRank** (`Social/SocialProfile.swift`)

- font 15.33: `Design.Album.dividerNumberFontSize` (line 683)

**SocialSchoolArtistRow** (`Social/SocialProfile.swift`)

- spacing 12: `Design.Space.l` (line 748)
- spacing 12: `Design.Space.l` (line 750)
- size 30: `Design.Social.rankWidth` (line 752)
- other 52: `Design.Social.chartArt` (line 753)
- spacing 2: `Design.Space.xxs` (line 754)
- spacing 4: `Design.Space.xs` (line 756)
- other 16: `Design.Social.topListenerFace` (line 758)
- padding 6: `Design.Space.s` (line 778)

**SocialSchoolPage** (`Social/SocialProfile.swift`)

- padding 24: `Design.Space.xxxl` (line 646)

**SocialTop50Page** (`Social/SocialProfile.swift`)

- padding 6: `Design.Space.s` (line 791)
- padding 24: `Design.Space.xxxl` (line 792)

**SocialTopArtistsPage** (`Social/SocialProfile.swift`)

- padding 6: `Design.Space.s` (line 807)
- padding 24: `Design.Space.xxxl` (line 808)

**BackroomCodeCard** (`Social/SocialProfileCode.swift`)

- spacing 2: `Design.Space.xxs` (line 40)
- padding 12: `Design.Space.l` (line 56)
- padding 26: `Design.Social.codeCardInset` (line 62)
- padding 26: `Design.Social.codeCardInset` (line 63)
- padding 22: `Design.Social.codeCardBottom` (line 64)
- corner 34: `Design.Social.codeCardCorner` (line 66)

**BackroomCodeImage** (`Social/SocialProfileCode.swift`)

- padding 28: `Design.Social.codeExportInset` (line 124)

**BackroomCodeSheetBody** (`Social/SocialProfileCode.swift`)

- spacing 14: `Design.Social.codeSheetGap` (line 104)
- padding 4: `Design.Space.xs` (line 116)

**SocialLinkBar** (`Social/SocialProfileCode.swift`)

- spacing 7: `Design.Social.linkBarGap` (line 189)
- padding 14: `Design.Social.linkBarInset` (line 198)
- size 44: `Design.Control.tap` (line 199)

**SocialProfileCodeSheet** (`Social/SocialProfileCode.swift`)

- padding 24: `Design.Space.xxxl` (line 158)
- padding 12: `Design.Space.l` (line 159)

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
- corner 4: `Design.Space.xs` (line 213)
- size 34: `Design.Social.podiumBadge` (line 218)
- size 34: `Design.Social.podiumBadge` (line 218)
- padding 18: `Design.Social.podiumMedalBottom` (line 222)
- padding 64: `Design.Social.podiumDrop` (line 231)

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

- spacing 12: `Design.Space.l` (line 277)
- spacing 2: `Design.Space.xxs` (line 280)
- padding 8: `Design.Space.m` (line 298)

**SocialFeed** (`Social/SocialView.swift`)

- padding 8: `Design.Space.m` (line 200)

**SocialNotesRow** (`Social/SocialView.swift`)

- constant 84: `Design.Social.noteSide` (line 230)
- constant 32: `Design.Social.noteAvatar` (line 231)
- constant 10: `Design.Social.noteHang` (line 232)
- padding 2: `Design.Space.xxs` (line 243)
- corner 2: `Design.Space.xxs` (line 244)
- padding 4: `Design.Space.xs` (line 246)
- padding 8: `Design.Space.m` (line 268)

**SocialReplySheet** (`Social/SocialView.swift`)

- spacing 16: `Design.Space.xl` (line 327)
- spacing 18: `Design.Social.sectionGap` (line 346)
- spacing 6: `Design.Space.s` (line 347)
- spacing 12: `Design.Space.l` (line 353)
- spacing 2: `Design.Space.xxs` (line 355)
- spacing 16: `Design.Space.xl` (line 372)
- font 48: `Design.Social.replyStamp` (line 375)
- padding 24: `Design.Space.xxxl` (line 385)
- padding 10: `Design.Space.ml` (line 389)

**View** (`Social/SocialView.swift`)

- spacing 8: `Design.Space.m` (line 310)
- padding 24: `Design.Space.xxxl` (line 315)

**BackroomShareTile** (`Social/SongShareSheet.swift`)

- spacing 7: `Design.Social.backroomShareTileGap` (line 198)
- size 76: `Design.Social.backroomShareTileMinHeight` (line 207)
- corner 22: `Design.Social.backroomShareTileCorner` (line 208)
- corner 22: `Design.Social.backroomShareTileCorner` (line 211)

**SocialSentSongCard** (`Social/SongShareSheet.swift`)

- size 30: `Design.Social.socialSentSongPlaySide` (line 284)
- size 30: `Design.Social.socialSentSongPlaySide` (line 284)
- size 260: `Design.Social.socialSentSongMaxWidth` (line 287)

**SongSendFace** (`Social/SongShareSheet.swift`)

- constant 56: `Design.Social.songSendFaceSide` (line 165)
- spacing 6: `Design.Space.s` (line 168)
- size 22: `Design.Social.songSendFaceBadgeSide` (line 175)
- size 22: `Design.Social.songSendFaceBadgeSide` (line 175)
- other 2: `Design.Social.songSendFaceBadgeOverhang` (line 178)
- other 2: `Design.Social.songSendFaceBadgeOverhang` (line 178)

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

23 values of its own (`Design.Stats`).

**RadioView** (`Stats/RadioView.swift`)

- spacing 11: `Design.Stats.historyRowGap` (line 183)
- spacing 4: `Design.Space.xs` (line 297)
- font 13: `Design.TextSize.footnote` (line 299)
- font 11: `Design.Stats.periodChevronSize` (line 302)
- padding 12: `Design.Stats.periodPillPadX` (line 305)
- size 32: `Design.Stats.periodPillHeight` (line 307)
- spacing 12: `Design.Space.l` (line 316)
- spacing 10: `Design.Space.ml` (line 317)
- padding 20: `Design.Page.side` (line 327)
- font 14: `Design.Stats.chevronSize` (line 334)
- size 44: `Design.Control.tap` (line 395)
- size 32: `Design.Stats.dotsCellWidth` (line 395)
- spacing 11: `Design.Stats.historyRowGap` (line 406)
- font 13: `Design.TextSize.footnote` (line 415)
- padding 40: `Design.Stats.connectHintSide` (line 419)
- padding 11: `Design.Stats.historyRowGap` (line 420)
- padding 8: `Design.Space.m` (line 423)
- padding 60: `Design.Page.barRoom` (line 424)
- padding 20: `Design.Page.side` (line 432)
- spacing 14: `Design.Stats.rankedPageGap` (line 441)
- padding 8: `Design.Space.m` (line 452)
- padding 60: `Design.Page.barRoom` (line 453)
- spacing 12: `Design.Space.l` (line 473)
- spacing 2: `Design.Space.xxs` (line 475)
- font 15: `Design.TextSize.subheadline` (line 477)
- font 12.6: `Design.Stats.keyRowSubtitle` (line 481)
- padding 10: `Design.Space.ml` (line 488)
- padding 20: `Design.Page.side` (line 492)
- spacing 14: `Design.Stats.rankedPageGap` (line 499)
- padding 8: `Design.Space.m` (line 510)
- padding 60: `Design.Page.barRoom` (line 511)
- padding 20: `Design.Page.side` (line 553)
- spacing 12: `Design.Space.l` (line 559)
- spacing 2: `Design.Space.xxs` (line 561)
- font 15: `Design.TextSize.subheadline` (line 563)
- font 12.6: `Design.Stats.keyRowSubtitle` (line 567)
- font 11: `Design.TextSize.caption2` (line 573)
- padding 10: `Design.Space.ml` (line 577)
- spacing 14: `Design.Stats.rankedPageGap` (line 584)
- padding 8: `Design.Space.m` (line 595)
- padding 60: `Design.Page.barRoom` (line 596)
- spacing 12: `Design.Space.l` (line 603)
- spacing 12: `Design.Space.l` (line 607)
- spacing 2: `Design.Space.xxs` (line 610)
- font 15: `Design.TextSize.subheadline` (line 612)
- font 12.6: `Design.Stats.keyRowSubtitle` (line 616)
- spacing 2: `Design.Space.xxs` (line 621)
- font 13: `Design.TextSize.footnote` (line 623)
- font 11: `Design.TextSize.caption2` (line 626)
- padding 10: `Design.Space.ml` (line 635)
- padding 20: `Design.Page.side` (line 636)
- spacing 12: `Design.Space.l` (line 658)
- spacing 12: `Design.Space.l` (line 662)
- spacing 2: `Design.Space.xxs` (line 665)
- font 15: `Design.TextSize.subheadline` (line 667)
- font 12.6: `Design.Stats.keyRowSubtitle` (line 671)
- font 11: `Design.TextSize.caption2` (line 679)
- padding 10: `Design.Space.ml` (line 688)
- padding 20: `Design.Page.side` (line 689)
- font 13: `Design.TextSize.footnote` (line 695)
- padding 20: `Design.Page.side` (line 697)

**StatsGraphView** (`Stats/StatsGraph.swift`)

- constant 110: `Design.Stats.graphBarsHeight` (line 98)
- constant 2: `Design.Stats.graphBarGap` (line 99)
- constant 186: `Design.Stats.graphCardWidth` (line 100)
- constant 10: `Design.Stats.graphCardGap` (line 102)
- constant 12: `Design.Stats.graphArrowSide` (line 103)
- spacing 6: `Design.Space.s` (line 130)
- font 28: `Design.TextSize.title` (line 136)
- corner 2: `Design.Stats.graphArrowCorner` (line 232)
- spacing 3: `Design.Stats.cardLineGap` (line 248)
- spacing 4: `Design.Space.xs` (line 249)
- font 13: `Design.TextSize.footnote` (line 251)
- font 11: `Design.TextSize.caption2` (line 254)
- padding 2: `Design.Space.xxs` (line 258)

**StatsPageDots** (`Stats/StatsPageDots.swift`)

- size 7: `Design.Stats.pageDotSize` (line 31)
- size 7: `Design.Stats.pageDotSize` (line 31)
- other 7: `Design.Stats.pageDotSize` (line 32)
- other 7: `Design.Stats.pageDotGap` (line 32)
- spacing 7: `Design.Stats.pageDotGap` (line 57)
- size 7: `Design.Stats.pageDotSize` (line 61)
- size 7: `Design.Stats.pageDotSize` (line 61)

### Trackers

21 values of its own (`Design.Trackers`).

**ArtistCatalogView** (`Trackers/ArtistCatalogView.swift`)

- spacing 10: `Design.Space.ml` (line 91)
- font 14: `Design.Trackers.loadingFont` (line 93)
- font 15: `Design.TextSize.subheadline` (line 99)
- padding 30: `Design.Trackers.failurePad` (line 102)
- spacing 8: `Design.Space.m` (line 112)
- font 12: `Design.TextSize.caption` (line 114)
- padding 12: `Design.Space.l` (line 117)
- padding 6: `Design.Space.s` (line 118)
- padding 8: `Design.Space.m` (line 120)
- font 15: `Design.TextSize.subheadline` (line 347)
- padding 20: `Design.Page.side` (line 349)
- padding 60: `Design.Page.barRoom` (line 352)
- other 320: `Design.Trackers.versionBannerArt` (line 404)
- padding 26: `Design.Trackers.versionBannerTop` (line 407)
- font 12: `Design.TextSize.caption` (line 424)
- padding 8: `Design.Space.m` (line 427)
- spacing 10: `Design.Space.ml` (line 445)
- font 12: `Design.TextSize.caption` (line 447)
- padding 10: `Design.Space.ml` (line 451)
- spacing 13: `Design.Trackers.trackRowGap` (line 461)
- font 16: `Design.TextSize.callout` (line 463)
- size 14: `Design.Trackers.trackNumberWidth` (line 465)
- font 17: `Design.TextSize.body` (line 467)
- font 12: `Design.TextSize.caption` (line 472)
- spacing 13: `Design.Trackers.trackRowGap` (line 558)
- spacing 13: `Design.Trackers.trackRowGap` (line 565)
- font 16: `Design.TextSize.callout` (line 567)
- size 14: `Design.Trackers.trackNumberWidth` (line 569)
- font 17: `Design.TextSize.body` (line 571)
- font 12: `Design.TextSize.caption` (line 576)
- padding 15.21: `Design.Trackers.trackRowInsetTop` (line 589)
- padding 15.43667: `Design.Trackers.trackRowInsetBottom` (line 590)
- padding 24: `Design.Trackers.trackRowInsetLeading` (line 591)
- padding 20: `Design.Page.side` (line 592)
- size 1: `Design.Line.hairline` (line 596)
- padding 51: `Design.Trackers.trackSeparatorLeading` (line 597)
- padding 20: `Design.Page.side` (line 598)

**EraDownloadConfirmView** (`Trackers/ArtistCatalogView.swift`)

- padding 15: `Design.Trackers.eraCoverTop` (line 683)
- padding 22: `Design.Trackers.eraTitleTop` (line 686)
- padding 20: `Design.Page.side` (line 687)
- font 20: `Design.TextSize.title3` (line 689)
- padding 14: `Design.Trackers.eraArtistTop` (line 693)
- padding 20: `Design.Page.side` (line 694)
- font 11: `Design.TextSize.caption2` (line 696)
- padding 13.7: `Design.Trackers.eraCountTop` (line 698)
- size 1: `Design.Line.hairline` (line 701)
- padding 20: `Design.Page.side` (line 702)
- padding 23: `Design.Trackers.eraRuleTop` (line 703)
- padding 8: `Design.Space.m` (line 704)
- padding 40: `Design.Trackers.scrollBottom` (line 712)
- spacing 13: `Design.Trackers.trackRowGap` (line 749)
- font 16: `Design.TextSize.callout` (line 751)
- size 14: `Design.Trackers.trackNumberWidth` (line 753)
- font 17: `Design.TextSize.body` (line 755)
- font 12: `Design.TextSize.caption` (line 760)
- padding 15.21: `Design.Trackers.trackRowInsetTop` (line 769)
- padding 15.43667: `Design.Trackers.trackRowInsetBottom` (line 770)
- padding 24: `Design.Trackers.trackRowInsetLeading` (line 771)
- padding 20: `Design.Page.side` (line 772)
- size 1: `Design.Line.hairline` (line 775)
- padding 51: `Design.Trackers.trackSeparatorLeading` (line 776)
- padding 20: `Design.Page.side` (line 777)

**ArtistCard** (`Trackers/HomeExploreView.swift`)

- padding 7: `Design.Trackers.artistCardNameTop` (line 174)
- padding 2: `Design.Space.xxs` (line 179)

**ArtistNameRow** (`Trackers/HomeExploreView.swift`)

- spacing 3: `Design.Trackers.artistNameRowGap` (line 190)

**HomeExploreView** (`Trackers/HomeExploreView.swift`)

- spacing 10: `Design.Space.ml` (line 44)
- font 14: `Design.Trackers.loadingFont` (line 46)
- font 15: `Design.TextSize.subheadline` (line 52)
- padding 30: `Design.Trackers.failurePad` (line 55)
- spacing 26: `Design.Trackers.exploreStackGap` (line 98)
- font 15: `Design.TextSize.subheadline` (line 100)
- padding 20: `Design.Page.side` (line 102)
- padding 15.67: `Design.Trackers.exploreSectionTop` (line 107)
- padding 21.33: `Design.Trackers.exploreGridSide` (line 118)
- padding 40: `Design.Trackers.scrollBottom` (line 121)
- font 22: `Design.TextSize.title2` (line 128)
- padding 20: `Design.Page.side` (line 130)

## Unused values

- `Design.Corner.small`
- `Design.Corner.medium`
- `Design.TextSize.largeTitle`
- `Design.Settings.directoryRowInsetV`
- `Design.Settings.directoryRowLeading`
- `Design.Shared.artworkViewPadding`
- `Design.Shared.viewPadding`
- `Design.Stats.cardNoteFont`
- `Design.Stats.headerStatGap`
