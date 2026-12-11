# Design map

Every padding, spacing, corner radius, font size and frame size in the app screens, from `Backroom/Views/Shared/Design.swift`. Written by `scripts/design-map.py --write`; the gate fails when it is out of date. The Now Playing port and Chroma keep their own numbers.

543 values, 1416 uses.

## Shared values

### Page

| Name | Value | Uses | Screens |
|---|---|---|---|
| `Design.Page.side` | 20 | 74 | Album, Artist, Library, Lyrics, NowPlaying, Onboarding, QueueTab, Search, Settings, Shared, Social, Stats, Trackers |
| `Design.Page.messageSide` | 32 | 5 | Library, Onboarding |
| `Design.Page.sectionTop` | 26 | 8 | Artist, Library |
| `Design.Page.barRoom` | 60 | 7 | Library, QueueTab, Stats, Trackers |

### List

| Name | Value | Uses | Screens |
|---|---|---|---|
| `Design.List.side` | 16 | 0 | unused |
| `Design.List.boxGap` | 10 | 1 | Album |
| `Design.List.rowInset` | 8 | 1 | Shared |

### Control

| Name | Value | Uses | Screens |
|---|---|---|---|
| `Design.Control.tap` | 44 | 39 | Album, Artist, Library, NowPlaying, Search, Shared, Social, Stats |
| `Design.Control.small` | 32 | 22 | Album, Artist, NowPlaying, Search |

### Line

| Name | Value | Uses | Screens |
|---|---|---|---|
| `Design.Line.hairline` | 1 | 8 | Album, Library, Trackers |

### Space

| Name | Value | Uses | Screens |
|---|---|---|---|
| `Design.Space.xxs` | 2 | 61 | Album, Artist, Create, Library, Lyrics, NowPlaying, QueueTab, Search, Settings, Shared, Social, Stats, Trackers |
| `Design.Space.xs` | 4 | 48 | Album, Artist, Library, Lyrics, NowPlaying, Onboarding, QueueTab, Settings, Shared, Social, Stats |
| `Design.Space.s` | 6 | 61 | Album, Artist, Create, Library, NowPlaying, Onboarding, QueueTab, Settings, Shared, Social, Stats, Trackers |
| `Design.Space.m` | 8 | 78 | Album, Artist, Create, Library, Lyrics, NowPlaying, Onboarding, QueueTab, Search, Settings, Shared, Social, Stats, Trackers |
| `Design.Space.ml` | 10 | 41 | Album, Artist, Create, Library, NowPlaying, Onboarding, QueueTab, Search, Settings, Shared, Social, Stats, Trackers |
| `Design.Space.l` | 12 | 92 | Album, Artist, Create, Library, Lyrics, NowPlaying, Onboarding, QueueTab, Search, Settings, Shared, Social, Stats, Trackers |
| `Design.Space.xl` | 16 | 23 | Album, Create, Library, Lyrics, NowPlaying, Onboarding, QueueTab, Shared, Social |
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

95 values of its own (`Design.Album`).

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

- spacing 2.5: `Design.Album.songDuplicateSpacing` (line 519)
- padding 8.33: `Design.Album.albumScrollContentTop` (line 599)
- font 12: `Design.TextSize.caption` (line 826)
- size 44: `Design.Control.tap` (line 832)
- size 44: `Design.Control.tap` (line 832)
- size 44: `Design.Control.tap` (line 850)
- size 44: `Design.Control.tap` (line 858)
- padding 17.19: `Design.Album.headerDividerTop` (line 877)
- padding 5.66: `Design.Album.headerBottomPad` (line 881)
- font 22: `Design.TextSize.title2` (line 886)
- font 22: `Design.TextSize.title2` (line 897)
- font 15.3: `Design.Album.songDuplicateBottomPadding` (line 897)
- padding 27.59: `Design.Album.headerTitleTop` (line 905)
- font 19.9: `Design.Album.headerArtistFont` (line 952)
- size 18: `Design.Album.headerArtistHeight` (line 956)
- padding 15.2: `Design.Album.headerArtistTop` (line 962)
- font 12: `Design.TextSize.caption` (line 986)
- size 8.5: `Design.Album.headerMetadataHeight` (line 989)
- padding 10.9: `Design.Album.headerMetadataTop` (line 990)
- size 10.33: `Design.Album.genreLineHeight` (line 1101)
- padding 9.97: `Design.Album.genreLineTop` (line 1106)
- padding 0.17: `Design.Album.genreLineBottom` (line 1107)
- spacing 14.33: `Design.Album.actionRowSpacing` (line 1127)
- padding 18.33: `Design.Album.actionsTop` (line 1148)
- padding 20: `Design.Page.side` (line 1149)
- corner 9: `Design.Album.headerArtCorner` (line 1199)
- corner 9: `Design.Album.headerArtCorner` (line 1223)
- corner 9: `Design.Album.headerArtCorner` (line 1226)
- corner 9: `Design.Album.headerArtCorner` (line 1234)
- spacing 8.67: `Design.Album.genreLineMetricsSpacing` (line 1290)
- spacing 8: `Design.Space.m` (line 1308)
- font 16: `Design.TextSize.callout` (line 1310)
- size 12.33: `Design.Album.discHeaderHeight` (line 1311)
- padding 20: `Design.Page.side` (line 1314)
- padding 19.87333: `Design.Album.discHeaderTop` (line 1319)
- padding 20.14: `Design.Album.discHeaderBottom` (line 1327)
- padding 22.3: `Design.Album.descriptionTop` (line 1554)
- padding 20: `Design.Page.side` (line 1555)
- size 1: `Design.Line.hairline` (line 1575)
- padding 20: `Design.Page.side` (line 1576)
- size 1: `Design.Line.hairline` (line 1666)
- spacing 10: `Design.Space.ml` (line 1687)
- font 20: `Design.TextSize.title3` (line 1689)
- padding 20: `Design.Page.side` (line 1691)
- spacing 12: `Design.Space.l` (line 1693)
- spacing 4: `Design.Space.xs` (line 1698)
- corner 8: `Design.Corner.medium` (line 1701)
- corner 8: `Design.Corner.medium` (line 1702)
- corner 8: `Design.Corner.medium` (line 1704)
- size 120: `Design.Album.relatedRailArtSide` (line 1706)
- size 120: `Design.Album.relatedRailArtSide` (line 1706)
- size 120: `Design.Album.relatedRailArtSide` (line 1709)
- size 120: `Design.Album.relatedRailArtSide` (line 1711)
- padding 20: `Design.Page.side` (line 1717)
- padding 8: `Design.Space.m` (line 1719)
- padding 18: `Design.Album.relatedRailTop` (line 1721)
- font 16: `Design.TextSize.callout` (line 1766)
- size 44: `Design.Control.tap` (line 1768)
- size 44: `Design.Control.tap` (line 1768)
- padding 12: `Design.Space.l` (line 1775)
- font 16: `Design.TextSize.callout` (line 1805)
- size 44: `Design.Control.tap` (line 1807)
- size 44: `Design.Control.tap` (line 1807)
- spacing 6: `Design.Space.s` (line 1808)
- font 16: `Design.TextSize.callout` (line 1810)
- padding 8: `Design.Space.m` (line 1817)
- padding 17: `Design.Album.relatedRowTop` (line 1818)
- padding 16: `Design.Space.xl` (line 1819)
- size 1: `Design.Line.hairline` (line 1835)
- spacing 10: `Design.Space.ml` (line 1847)
- font 20: `Design.TextSize.title3` (line 1849)
- padding 20: `Design.Page.side` (line 1851)
- spacing 12: `Design.Space.l` (line 1853)
- spacing 4: `Design.Space.xs` (line 1855)
- corner 8: `Design.Corner.medium` (line 1856)
- size 120: `Design.Album.relatedRailArtSide` (line 1858)
- size 120: `Design.Album.relatedRailArtSide` (line 1858)
- corner 5: `Design.Album.relatedRailPlaceholderCorner` (line 1859)
- size 100: `Design.Album.relatedRailPlaceholderLong` (line 1861)
- size 10: `Design.Album.relatedRailPlaceholderLineHeight` (line 1861)
- corner 5: `Design.Album.relatedRailPlaceholderCorner` (line 1862)
- size 10: `Design.Album.relatedRailPlaceholderLineHeight` (line 1864)
- size 70: `Design.Album.relatedRailPlaceholderShort` (line 1864)
- padding 20: `Design.Page.side` (line 1868)
- padding 8: `Design.Space.m` (line 1870)
- padding 18: `Design.Album.relatedRailTop` (line 1872)

**GenreLineMetrics** (`Album/AlbumDetailView.swift`)

- constant 11.6: `Design.Album.genreLineFont` (line 1021)
- constant 3.66: `Design.Album.genreLineBadgeGap` (line 1050)
- constant 2.67: `Design.Album.genreLineLosslessGap` (line 1051)

**AlbumEditDot** (`Album/AlbumEditPanel.swift`)

- size 66: `Design.Album.editDotSide` (line 341)
- size 66: `Design.Album.editDotSide` (line 341)

**AlbumEditDotLayer** (`Album/AlbumEditPanel.swift`)

- padding 20: `Design.Page.side` (line 412)
- padding 14: `Design.Album.editDotLift` (line 413)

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

- spacing 12: `Design.Space.l` (line 32)
- spacing 2: `Design.Space.xxs` (line 34)
- spacing 12: `Design.Space.l` (line 191)
- spacing 2: `Design.Space.xxs` (line 192)
- spacing 12: `Design.Space.l` (line 215)
- spacing 2: `Design.Space.xxs` (line 216)

**AlbumDockFlyer** (`Album/AlbumRowDownloads.swift`)

- size 48: `Design.Album.dockFlyerSide` (line 139)
- size 48: `Design.Album.dockFlyerSide` (line 139)

**RowDownloadAccessory** (`Album/AlbumRowDownloads.swift`)

- spacing 6: `Design.Space.s` (line 166)
- font 13: `Design.TextSize.footnote` (line 169)

**EqualizerBars** (`Album/AlbumSongRow.swift`)

- spacing 1: `Design.Album.equalizerBarGap` (line 265)
- corner 1: `Design.Album.equalizerBarCorner` (line 267)
- size 2: `Design.Album.equalizerBarWidth` (line 269)
- size 14: `Design.Album.equalizerWidth` (line 272)
- size 16: `Design.Album.equalizerHeight` (line 272)

**SongFooter** (`Album/AlbumSongRow.swift`)

- font 15.67: `Design.Album.songFooterFontSize` (line 288)
- size 11.33: `Design.Album.songFooterHeight` (line 290)
- padding 19.67: `Design.Album.songFooterTopPad` (line 293)
- padding 8: `Design.Space.m` (line 294)
- padding 21: `Design.Album.songFooterLeadingInset` (line 295)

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

- font 16: `Design.Album.trackTitleFontSize` (line 304)

**AlbumDownloadIcon** (`Album/LocalAlbumView.swift`)

- constant 32: `Design.Control.small` (line 674)
- size 32: `Design.Control.small` (line 690)
- size 32: `Design.Control.small` (line 690)
- font 18: `Design.Album.downloadGlyphSize` (line 699)
- size 32: `Design.Control.small` (line 701)
- size 32: `Design.Control.small` (line 701)

**SongVideoSwitchButton** (`Album/SongVideoSwitch.swift`)

- size 44: `Design.Control.tap` (line 41)
- size 40: `Design.Album.videoSwitchButtonWidth` (line 41)

**TVCapsuleToggle** (`Album/SongVideoSwitch.swift`)

- size 34: `Design.Album.tvCapsuleWidth` (line 54)
- size 26: `Design.Album.tvCapsuleHeight` (line 54)

**TagEditorPopoverView** (`Album/TagEditorPopoverView.swift`)

- spacing 8: `Design.Space.m` (line 46)
- size 380: `Design.Album.tagEditorWidth` (line 138)
- size 560: `Design.Album.tagEditorHeight` (line 138)

### Artist

17 values of its own (`Design.Artist`).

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

- size 44: `Design.Artist.logoHeight` (line 212)
- size 210: `Design.Artist.logoMaxWidth` (line 213)
- size 48: `Design.Artist.logoBoxHeight` (line 214)
- padding 22: `Design.Artist.heroTitleInset` (line 216)
- padding 14: `Design.Artist.heroTitleBottom` (line 217)
- font 26: `Design.Artist.heroNameSize` (line 221)
- padding 22: `Design.Artist.heroTitleInset` (line 223)
- padding 14: `Design.Artist.heroTitleBottom` (line 224)
- padding 20: `Design.Page.side` (line 230)
- padding 22: `Design.Artist.playButtonBottom` (line 231)
- size 390: `Design.Artist.heroHeight` (line 237)
- padding 60: `Design.Artist.heroTopBleed` (line 240)
- font 22: `Design.TextSize.title2` (line 248)
- padding 20: `Design.Page.side` (line 250)
- padding 26: `Design.Page.sectionTop` (line 251)
- spacing 8: `Design.Space.m` (line 262)
- font 22: `Design.TextSize.title2` (line 264)
- font 14: `Design.Artist.seeAllChevronSize` (line 267)
- padding 20: `Design.Page.side` (line 272)
- padding 26: `Design.Page.sectionTop` (line 273)
- spacing 12: `Design.Space.l` (line 282)
- spacing 2: `Design.Space.xxs` (line 284)
- font 12: `Design.TextSize.caption` (line 286)
- font 15: `Design.TextSize.subheadline` (line 289)
- padding 20: `Design.Page.side` (line 295)
- padding 18: `Design.Artist.latestReleaseTop` (line 296)
- spacing 12: `Design.Space.l` (line 343)
- spacing 2: `Design.Space.xxs` (line 345)
- spacing 7: `Design.Artist.songBadgeGap` (line 346)
- font 12: `Design.TextSize.caption` (line 351)
- size 32: `Design.Control.small` (line 362)
- size 44: `Design.Control.tap` (line 362)
- padding 4: `Design.Space.xs` (line 364)
- spacing 12: `Design.Space.l` (line 384)
- padding 20: `Design.Page.side` (line 389)
- padding 4: `Design.Space.xs` (line 390)
- spacing 12: `Design.Space.l` (line 407)
- padding 20: `Design.Page.side` (line 412)
- padding 4: `Design.Space.xs` (line 413)
- spacing 12: `Design.Space.l` (line 430)
- padding 20: `Design.Page.side` (line 438)
- padding 4: `Design.Space.xs` (line 439)
- spacing 12: `Design.Space.l` (line 464)
- padding 20: `Design.Page.side` (line 469)
- padding 4: `Design.Space.xs` (line 470)
- spacing 6: `Design.Space.s` (line 484)
- spacing 4: `Design.Space.xs` (line 528)
- spacing 6: `Design.Space.s` (line 531)
- font 12: `Design.TextSize.caption` (line 533)
- size 155: `Design.Artist.cardWidth` (line 538)
- font 11: `Design.TextSize.caption2` (line 541)
- spacing 12: `Design.Space.l` (line 563)
- padding 20: `Design.Page.side` (line 568)
- padding 4: `Design.Space.xs` (line 569)
- spacing 12: `Design.Space.l` (line 587)
- padding 20: `Design.Page.side` (line 592)
- padding 4: `Design.Space.xs` (line 593)
- spacing 4: `Design.Space.xs` (line 603)
- size 155: `Design.Artist.cardWidth` (line 605)
- size 87: `Design.Artist.videoArtHeight` (line 605)
- corner 7: `Design.Artist.videoCorner` (line 607)
- font 12: `Design.TextSize.caption` (line 609)
- size 155: `Design.Artist.cardWidth` (line 612)
- font 11: `Design.TextSize.caption2` (line 615)
- size 155: `Design.Artist.cardWidth` (line 618)
- spacing 4: `Design.Space.xs` (line 636)
- size 155: `Design.Artist.cardWidth` (line 638)
- size 87: `Design.Artist.videoArtHeight` (line 638)
- corner 7: `Design.Artist.videoCorner` (line 640)
- font 12: `Design.TextSize.caption` (line 642)
- size 155: `Design.Artist.cardWidth` (line 645)
- font 11: `Design.TextSize.caption2` (line 648)
- spacing 12: `Design.Space.l` (line 675)
- spacing 8: `Design.Space.m` (line 687)
- font 15: `Design.TextSize.subheadline` (line 690)
- size 99: `Design.Artist.circleCardWidth` (line 693)
- padding 20: `Design.Page.side` (line 701)
- padding 4: `Design.Space.xs` (line 702)
- spacing 8: `Design.Space.m` (line 718)
- font 20: `Design.TextSize.title3` (line 722)
- font 13: `Design.TextSize.footnote` (line 727)
- padding 20: `Design.Page.side` (line 732)
- padding 26: `Design.Page.sectionTop` (line 733)
- font 13: `Design.TextSize.footnote` (line 735)
- padding 20: `Design.Page.side` (line 738)
- size 26: `Design.Page.sectionTop` (line 742)
- spacing 2: `Design.Space.xxs` (line 776)
- font 12: `Design.TextSize.caption` (line 778)
- font 16: `Design.TextSize.callout` (line 781)
- padding 20: `Design.Page.side` (line 784)
- padding 12: `Design.Space.l` (line 785)

### Create

15 values of its own (`Design.Create`).

**ArtMarquee** (`Create/CreateView.swift`)

- constant 96: `Design.Create.artMarqueeSide` (line 343)
- constant 10: `Design.Space.ml` (line 344)

**CodeSheet** (`Create/CreateView.swift`)

- spacing 16: `Design.Space.xl` (line 261)
- spacing 8: `Design.Space.m` (line 275)
- size 52: `Design.Create.codeBoxHeight` (line 280)
- corner 12: `Design.Corner.card` (line 281)
- corner 12: `Design.Corner.card` (line 282)
- padding 24: `Design.Space.xxxl` (line 306)

**CreateDropView** (`Create/CreateView.swift`)

- spacing 8: `Design.Space.m` (line 587)
- padding 6: `Design.Space.s` (line 592)

**CreateDropsView** (`Create/CreateView.swift`)

- spacing 12: `Design.Space.l` (line 409)
- spacing 12: `Design.Space.l` (line 410)
- padding 21.33: `Design.Create.dropsSide` (line 416)
- padding 21.33: `Design.Create.dropsSide` (line 425)
- padding 18.33: `Design.Create.dropsTop` (line 426)
- corner 12: `Design.Corner.card` (line 488)
- size 169: `Design.Create.dropTileSize` (line 490)
- size 169: `Design.Create.dropTileSize` (line 490)
- font 34: `Design.Create.newDropIconSize` (line 492)
- font 13: `Design.TextSize.footnote` (line 495)
- padding 8: `Design.Space.m` (line 498)
- font 13: `Design.TextSize.footnote` (line 499)
- font 2: `Design.Space.xxs` (line 499)
- padding 18: `Design.Create.dropTileBottom` (line 502)
- font 13: `Design.TextSize.footnote` (line 511)
- padding 8: `Design.Space.m` (line 514)
- font 13: `Design.TextSize.footnote` (line 516)
- padding 2: `Design.Space.xxs` (line 519)
- padding 18: `Design.Create.dropTileBottom` (line 522)

**CreateSignInView** (`Create/CreateView.swift`)

- spacing 7: `Design.Create.signInGap` (line 57)
- padding 7: `Design.Create.signInTextBottom` (line 63)
- padding 6: `Design.Space.s` (line 93)
- padding 21: `Design.Create.cardPadding` (line 97)
- padding 21: `Design.Create.cardPadding` (line 99)
- spacing 10: `Design.Space.ml` (line 118)
- size 16: `Design.Create.sendArrowSize` (line 130)
- size 16: `Design.Create.sendArrowSize` (line 130)
- size 16: `Design.Create.sendArrowSize` (line 145)
- size 16: `Design.Create.sendArrowSize` (line 145)
- padding 20: `Design.Create.pillLeading` (line 184)
- padding 7: `Design.Create.pillTrailing` (line 185)
- size 50: `Design.Create.pillHeight` (line 186)

**PlaceholderArt** (`Create/CreateView.swift`)

- corner 12: `Design.Corner.card` (line 389)

**ScreenVignette** (`Create/CreateView.swift`)

- constant 12: `Design.Create.vignetteInset` (line 319)

### Library

32 values of its own (`Design.Library`).

**FavoritesView** (`Library/FavoritesView.swift`)

- spacing 10: `Design.Space.ml` (line 63)
- font 34: `Design.Library.favoritesEmptyIcon` (line 65)
- font 15: `Design.TextSize.subheadline` (line 68)
- font 13: `Design.TextSize.footnote` (line 71)
- padding 40: `Design.Library.favoritesEmptyInset` (line 76)

**LibraryHome** (`Library/LibraryHome.swift`)

- padding 8: `Design.Space.m` (line 168)

**LibrarySeeAllHeader** (`Library/LibraryHome.swift`)

- spacing 4: `Design.Space.xs` (line 18)
- padding 20: `Design.Page.side` (line 30)
- padding 26: `Design.Page.sectionTop` (line 31)
- padding 10: `Design.Space.ml` (line 32)

**LibrarySongRow** (`Library/LibraryHome.swift`)

- spacing 12: `Design.Space.l` (line 412)
- spacing 2: `Design.Space.xxs` (line 414)
- spacing 6: `Design.Space.s` (line 415)
- padding 4: `Design.Space.xs` (line 426)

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

- spacing 1: `Design.Library.homeCircleIconGap` (line 192)

**LibraryView** (`Library/LibraryView.swift`)

- spacing 6: `Design.Space.s` (line 396)
- font 44: `Design.Library.emptyAlbumsIcon` (line 398)
- padding 8: `Design.Space.m` (line 400)
- spacing 14: `Design.Library.importButtonGap` (line 408)
- size 132: `Design.Library.emptyButtonWidth` (line 411)
- size 21: `Design.Library.emptyButtonHeight` (line 411)
- size 132: `Design.Library.emptyButtonWidth` (line 416)
- size 21: `Design.Library.emptyButtonHeight` (line 416)
- padding 18: `Design.Library.emptyButtonsTop` (line 421)
- padding 120: `Design.Library.emptyStateTop` (line 425)
- padding 32: `Design.Page.messageSide` (line 426)

**ArtistTabBar** (`Library/LocalArtistCatalogView.swift`)

- spacing 8: `Design.Space.m` (line 175)
- padding 14: `Design.Library.artistTabHPad` (line 180)
- padding 7: `Design.Library.artistTabVPad` (line 181)
- padding 16: `Design.Space.xl` (line 189)
- padding 6: `Design.Space.s` (line 190)

**ArtistYearIndex** (`Library/LocalArtistCatalogView.swift`)

- constant 16: `Design.Library.yearIndexRowHeight` (line 203)
- constant 6: `Design.Space.s` (line 204)
- font 11: `Design.Library.yearIndexFont` (line 210)
- padding 6: `Design.Space.s` (line 215)
- padding 4: `Design.Space.xs` (line 230)

**LocalArtistCatalogView** (`Library/LocalArtistCatalogView.swift`)

- padding 20: `Design.Page.side` (line 345)
- padding 26: `Design.Page.sectionTop` (line 346)
- padding 20: `Design.Page.side` (line 355)
- padding 60: `Design.Page.barRoom` (line 358)
- size 320: `Design.Library.eraCoverSide` (line 448)
- size 320: `Design.Library.eraCoverSide` (line 448)
- corner 10: `Design.Corner.large` (line 449)
- corner 10: `Design.Corner.large` (line 450)
- padding 26: `Design.Page.sectionTop` (line 453)
- spacing 13: `Design.Library.artistTrackGap` (line 475)
- font 16: `Design.TextSize.callout` (line 477)
- size 14: `Design.Library.artistTrackNumberWidth` (line 479)
- font 17: `Design.TextSize.body` (line 481)
- font 12: `Design.TextSize.caption` (line 487)
- padding 28: `Design.Library.artistTrackTrailingPad` (line 490)
- padding 15.21: `Design.Library.artistTrackTop` (line 493)
- padding 15.43667: `Design.Library.artistTrackBottom` (line 494)
- padding 24: `Design.Space.xxxl` (line 495)
- padding 26.67: `Design.Library.artistTrackTrailing` (line 496)
- size 1: `Design.Line.hairline` (line 500)
- padding 51: `Design.Library.artistTrackRuleLeading` (line 501)
- padding 20: `Design.Page.side` (line 502)
- font 16: `Design.Library.artistMenuIcon` (line 533)
- size 44: `Design.Control.tap` (line 535)
- size 44: `Design.Control.tap` (line 535)
- padding 12.17: `Design.Library.artistMenuTrailing` (line 539)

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

- spacing 13: `Design.Library.addPlaylistRowGap` (line 388)
- corner 5: `Design.Library.addPlaylistArtCorner` (line 390)
- spacing 2: `Design.Space.xxs` (line 391)

**PlaylistsView** (`Library/PlaylistsView.swift`)

- spacing 12: `Design.Space.l` (line 19)
- spacing 12: `Design.Space.l` (line 20)
- padding 21.33: `Design.Library.playlistsSide` (line 38)
- padding 18.33: `Design.Library.playlistsTop` (line 39)
- corner 12: `Design.Corner.card` (line 62)
- size 169: `Design.Library.playlistTileSide` (line 64)
- size 169: `Design.Library.playlistTileSide` (line 64)
- font 34: `Design.Library.newPlaylistIcon` (line 67)
- font 13: `Design.TextSize.footnote` (line 71)
- padding 8: `Design.Space.m` (line 74)
- font 13: `Design.TextSize.footnote` (line 76)
- padding 2: `Design.Space.xxs` (line 77)
- padding 18: `Design.Library.playlistTileBottom` (line 80)
- font 13: `Design.TextSize.footnote` (line 90)
- padding 8: `Design.Space.m` (line 93)
- font 13: `Design.TextSize.footnote` (line 95)
- padding 2: `Design.Space.xxs` (line 98)
- padding 18: `Design.Library.playlistTileBottom` (line 101)

### Lyrics

17 values of its own (`Design.Lyrics`).

**AttachLyricsSheet** (`Lyrics/AttachLyricsSheet.swift`)

- spacing 4: `Design.Space.xs` (line 69)
- size 130: `Design.Lyrics.attachLyricsEditorMinHeight` (line 97)
- font 13: `Design.TextSize.footnote` (line 98)
- spacing 8: `Design.Space.m` (line 104)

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

142 values of its own (`Design.NowPlaying`).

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

- constant 40: `Design.NowPlaying.commentWaveHeight` (line 197)
- constant 48: `Design.NowPlaying.commentWaveExpandedHeight` (line 198)
- constant 28.18: `Design.NowPlaying.progressBarTop` (line 199)
- constant 342: `Design.NowPlaying.progressBarSlotWidth` (line 200)
- constant 326: `Design.NowPlaying.progressBarWidth` (line 201)
- constant 40: `Design.NowPlaying.progressTimeColumn` (line 202)
- font 12: `Design.TextSize.caption` (line 276)
- size 14.133: `Design.NowPlaying.progressTimeHeight` (line 291)
- font 12: `Design.TextSize.caption` (line 294)
- size 14.133: `Design.NowPlaying.progressTimeHeight` (line 301)
- padding 5.73: `Design.NowPlaying.progressLabelTop` (line 309)

**ProgressBarView** (`NowPlaying/NowPlayingProgressBars.swift`)

- constant 1.5: `Design.NowPlaying.progressFillOverhang` (line 26)
- other 40: `Design.NowPlaying.progressBarViewWidth` (line 71)
- size 44: `Design.Control.tap` (line 111)

**WaveformScrubBarView** (`NowPlaying/NowPlayingProgressBars.swift`)

- size 44: `Design.Control.tap` (line 414)

**WaveformShape** (`NowPlaying/NowPlayingProgressBars.swift`)

- constant 2: `Design.NowPlaying.waveBarGap` (line 460)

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
- spacing 0.9: `Design.NowPlaying.titleColumnSpacing` (line 728)
- spacing 6.67: `Design.NowPlaying.titleBadgeSpacing` (line 740)
- padding 8: `Design.Space.m` (line 749)
- padding 8: `Design.NowPlaying.nowPlayingViewPadding` (line 760)
- size 23.555: `Design.NowPlaying.titleRowHeight` (line 763)
- size 23.555: `Design.NowPlaying.titleRowHeight` (line 769)
- size 22.377: `Design.NowPlaying.artistRowHeight` (line 782)
- size 22.377: `Design.NowPlaying.artistRowHeight` (line 788)
- spacing 0.9: `Design.NowPlaying.titleColumnSpacing` (line 809)
- spacing 6.67: `Design.NowPlaying.titleBadgeSpacing` (line 812)
- size 23.555: `Design.NowPlaying.titleRowHeight` (line 822)
- size 22.377: `Design.NowPlaying.artistRowHeight` (line 825)
- padding 32: `Design.NowPlaying.titleSide` (line 872)
- padding 32: `Design.NowPlaying.titleSide` (line 873)
- padding 90.33: `Design.NowPlaying.titleTop` (line 874)
- size 249.33: `Design.NowPlaying.artSlotSide` (line 907)
- size 249.33: `Design.NowPlaying.artSlotSide` (line 907)
- size 249.33: `Design.NowPlaying.artSlotSide` (line 995)
- size 249.33: `Design.NowPlaying.artSlotSide` (line 995)
- padding 68.33: `Design.NowPlaying.artTop` (line 1120)
- size 325: `Design.NowPlaying.landscapeArtSide` (line 1193)
- size 325: `Design.NowPlaying.landscapeArtSide` (line 1193)
- padding 14.69: `Design.NowPlaying.landscapeBarBottom` (line 1217)
- padding 32.67: `Design.NowPlaying.landscapeColumnPad` (line 1221)
- padding 32.67: `Design.NowPlaying.landscapeColumnPad` (line 1222)
- padding 24: `Design.Space.xxxl` (line 1225)
- size 844: `Design.NowPlaying.nowPlayingViewMaxHeight` (line 1425)

**AccessoryCircle** (`NowPlaying/PlaybackMenuContent.swift`)

- constant 32: `Design.Control.small` (line 65)

**MenuSlidersView** (`NowPlaying/PlaybackMenuContent.swift`)

- font 13: `Design.TextSize.footnote` (line 309)
- font 13: `Design.TextSize.footnote` (line 344)

**PlayerDotMenuButton** (`NowPlaying/PlaybackMenuContent.swift`)

- size 32: `Design.Control.small` (line 246)
- size 32: `Design.Control.small` (line 246)

**SpeedPitchMenuContent** (`NowPlaying/PlaybackMenuContent.swift`)

- font 13: `Design.TextSize.footnote` (line 38)

**PopupBarButtons** (`NowPlaying/PopupBar.swift`)

- size 44: `Design.Control.tap` (line 47)
- size 44: `Design.Control.tap` (line 47)
- size 44: `Design.Control.tap` (line 53)
- size 44: `Design.Control.tap` (line 53)
- padding 2: `Design.Space.xxs` (line 60)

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
- size 32: `Design.Control.small` (line 145)
- size 32: `Design.Control.small` (line 145)
- padding 32: `Design.NowPlaying.queueHeaderSide` (line 170)
- spacing 13: `Design.NowPlaying.queueModePillGap` (line 204)
- padding 32: `Design.NowPlaying.queueHeaderSide` (line 229)
- padding 15: `Design.NowPlaying.queuePillsTop` (line 234)
- font 17: `Design.TextSize.body` (line 276)
- padding 106: `Design.NowPlaying.queueEmptyTextTop` (line 279)
- padding 20.3: `Design.NowPlaying.queueSubheadTop` (line 284)
- padding 79: `Design.NowPlaying.queueHeaderTop` (line 299)
- spacing 8: `Design.Space.m` (line 341)
- font 17: `Design.TextSize.body` (line 345)
- size 21: `Design.NowPlaying.queueSubheadHeight` (line 347)
- padding 33: `Design.NowPlaying.queueSubheadSide` (line 351)
- padding 33: `Design.NowPlaying.queueSubheadSide` (line 352)
- size 21: `Design.NowPlaying.queueSubheadHeight` (line 353)
- spacing 3: `Design.NowPlaying.iconGap` (line 360)
- font 12: `Design.TextSize.caption` (line 363)
- font 11: `Design.TextSize.caption2` (line 366)
- size 16: `Design.NowPlaying.queueTextLineHeight` (line 369)
- padding 20.3: `Design.NowPlaying.queueSubheadTop` (line 412)
- font 13: `Design.TextSize.footnote` (line 419)
- size 16: `Design.NowPlaying.queueTextLineHeight` (line 421)
- padding 33: `Design.NowPlaying.queueSubheadSide` (line 422)
- padding 5: `Design.NowPlaying.queueSourceTop` (line 423)
- padding 20.3: `Design.NowPlaying.queueSubheadTop` (line 471)
- font 17: `Design.TextSize.body` (line 480)
- padding 106: `Design.NowPlaying.queueEmptyTextTop` (line 483)
- padding 18.7: `Design.NowPlaying.upNextListTop` (line 498)
- size 71.67: `Design.NowPlaying.queueModePillWidth` (line 534)
- size 38: `Design.NowPlaying.queueModePillMaxHeight` (line 535)

**SongCommentBubble** (`NowPlaying/SongCommentsViews.swift`)

- spacing 2: `Design.Space.xxs` (line 95)
- spacing 8: `Design.Space.m` (line 96)
- spacing 3: `Design.NowPlaying.iconGap` (line 103)
- padding 8: `Design.Space.m` (line 117)
- padding 9: `Design.NowPlaying.commentBubbleBottom` (line 118)
- padding 14: `Design.NowPlaying.commentBubbleLead` (line 119)
- padding 13: `Design.NowPlaying.commentBubbleTrail` (line 120)
- corner 18: `Design.NowPlaying.commentBubbleCorner` (line 121)
- corner 18: `Design.NowPlaying.commentBubbleCorner` (line 122)

**SongCommentCountButton** (`NowPlaying/SongCommentsViews.swift`)

- constant 64: `Design.NowPlaying.commentCountWidth` (line 10)
- spacing 4: `Design.Space.xs` (line 14)
- size 32: `Design.Control.small` (line 24)

**SongCommentRow** (`NowPlaying/SongCommentsViews.swift`)

- spacing 10: `Design.Space.ml` (line 427)
- spacing 3: `Design.NowPlaying.commentRowGap` (line 429)
- padding 7: `Design.NowPlaying.commentReplyVertical` (line 445)
- padding 9: `Design.NowPlaying.commentRowVertical` (line 445)
- corner 12: `Design.Corner.card` (line 447)
- corner 6: `Design.NowPlaying.songCommentRowPadding` (line 447)
- padding 40: `Design.NowPlaying.commentReplyIndent` (line 460)
- spacing 6: `Design.Space.s` (line 467)
- spacing 4: `Design.Space.xs` (line 471)
- spacing 6: `Design.Space.s` (line 479)
- spacing 3: `Design.NowPlaying.iconGap` (line 504)
- spacing 16: `Design.Space.xl` (line 540)
- padding 2: `Design.Space.xxs` (line 558)
- spacing 1: `Design.NowPlaying.commentLikeGap` (line 573)
- size 34: `Design.NowPlaying.commentLikeWidth` (line 584)
- size 40: `Design.NowPlaying.commentLikeHeight` (line 584)

**SongCommentTimeButton** (`NowPlaying/SongCommentsViews.swift`)

- spacing 4: `Design.Space.xs` (line 386)
- padding 9: `Design.NowPlaying.commentTimeSide` (line 400)
- size 32: `Design.Control.small` (line 401)

**SongCommentsPane** (`NowPlaying/SongCommentsViews.swift`)

- constant 481: `Design.NowPlaying.commentsPaneHeight` (line 166)
- padding 14: `Design.NowPlaying.commentChipsTop` (line 176)
- padding 20: `Design.Page.side` (line 177)
- spacing 6: `Design.Space.s` (line 198)
- spacing 4: `Design.Space.xs` (line 211)
- size 32: `Design.Control.small` (line 218)
- padding 6: `Design.Space.s` (line 219)
- spacing 6: `Design.NowPlaying.commentChipGap` (line 231)
- size 11: `Design.NowPlaying.commentEqualizerWidth` (line 237)
- size 12: `Design.NowPlaying.commentEqualizerHeight` (line 237)
- padding 12: `Design.Space.l` (line 241)
- size 32: `Design.Control.small` (line 242)
- padding 48: `Design.NowPlaying.commentEmptyTop` (line 260)
- padding 20: `Design.Page.side` (line 268)
- padding 8: `Design.Space.m` (line 269)
- padding 12: `Design.Space.l` (line 270)
- size 60: `Design.NowPlaying.commentComposerSlot` (line 296)
- padding 12: `Design.Space.l` (line 300)
- padding 6: `Design.Space.s` (line 301)
- size 140: `Design.NowPlaying.commentKeyboardShade` (line 306)
- spacing 6: `Design.Space.s` (line 316)
- spacing 6: `Design.Space.s` (line 318)
- size 26: `Design.NowPlaying.commentReplyX` (line 330)
- size 26: `Design.NowPlaying.commentReplyX` (line 330)
- padding 8: `Design.Space.m` (line 336)
- spacing 8: `Design.Space.m` (line 338)
- padding 16: `Design.Space.xl` (line 362)
- padding 6: `Design.Space.s` (line 363)
- size 44: `Design.Control.tap` (line 364)
- corner 22: `Design.NowPlaying.commentComposerCorner` (line 365)

**View** (`NowPlaying/SongCommentsViews.swift`)

- padding 8: `Design.Space.m` (line 617)
- size 22: `Design.NowPlaying.commentBadgeHeight` (line 618)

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

- spacing 12: `Design.Space.l` (line 132)
- font 28: `Design.Onboarding.tipIconSize` (line 135)
- size 34: `Design.Onboarding.tipIconWidth` (line 137)
- spacing 3: `Design.Onboarding.textLineGap` (line 139)
- font 13: `Design.Onboarding.tipCloseSize` (line 150)
- padding 6: `Design.Space.s` (line 152)
- padding 14: `Design.Onboarding.tipPadX` (line 157)
- padding 18: `Design.Onboarding.tipPadY` (line 158)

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
- spacing 7: `Design.Search.genreGridGap` (line 336)
- spacing 7: `Design.Search.genreGridGap` (line 336)
- spacing 2: `Design.Space.xxs` (line 346)
- font 13: `Design.TextSize.footnote` (line 348)
- font 11: `Design.Search.genreCountSize` (line 352)
- padding 8: `Design.Space.m` (line 356)
- size 62: `Design.Search.genreCardHeight` (line 357)
- corner 12: `Design.Corner.card` (line 360)
- corner 12: `Design.Corner.card` (line 362)
- spacing 9: `Design.Search.rowIconGap` (line 413)
- padding 8: `Design.Space.m` (line 874)
- spacing 12: `Design.Space.l` (line 905)
- spacing 2: `Design.Space.xxs` (line 907)
- padding 10: `Design.Space.ml` (line 917)
- spacing 9: `Design.Search.rowIconGap` (line 1033)
- font 17: `Design.Search.searchIconSize` (line 1035)
- size 16.3: `Design.Search.searchIconWidth` (line 1037)
- font 17: `Design.TextSize.body` (line 1044)
- size 52: `Design.Search.suggestionRowHeight` (line 1050)
- size 32: `Design.Control.small` (line 1092)
- size 44: `Design.Control.tap` (line 1092)
- spacing 12: `Design.Space.l` (line 1105)
- spacing 12: `Design.Space.l` (line 1107)
- size 32: `Design.Control.small` (line 1132)
- size 44: `Design.Control.tap` (line 1132)
- padding 10: `Design.Space.ml` (line 1134)
- spacing 12: `Design.Space.l` (line 1147)
- spacing 12: `Design.Space.l` (line 1165)
- size 32: `Design.Control.small` (line 1228)
- size 44: `Design.Control.tap` (line 1228)
- font 14: `Design.Search.chevronSize` (line 1445)
- spacing 2: `Design.Space.xxs` (line 1456)
- spacing 7: `Design.Search.featureTitleGap` (line 1457)
- font 15: `Design.TextSize.subheadline` (line 1458)
- font 12.6: `Design.Search.featureSubtitleSize` (line 1461)
- spacing 12: `Design.Space.l` (line 1478)
- padding 10: `Design.Space.ml` (line 1494)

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

- spacing 12: `Design.Space.l` (line 246)
- size 29: `Design.Settings.settingsIconTile` (line 250)
- size 29: `Design.Settings.settingsIconTile` (line 250)
- corner 7: `Design.Settings.settingsIconCorner` (line 251)

**SettingsAccountCard** (`Settings/BackendSettingsView.swift`)

- spacing 14: `Design.Settings.accountGap` (line 389)
- spacing 2: `Design.Space.xxs` (line 391)
- padding 6: `Design.Space.s` (line 412)
- other 60: `Design.Settings.accountAvatarSize` (line 442)
- size 60: `Design.Settings.accountAvatarSize` (line 447)
- size 60: `Design.Settings.accountAvatarSize` (line 447)
- font 28: `Design.Settings.accountPersonIcon` (line 450)

**DirectoryListingView** (`Settings/DirectoryListingView.swift`)

- spacing 12: `Design.Space.l` (line 28)
- padding 20: `Design.Page.side` (line 49)
- padding 4.33: `Design.Settings.directoryRowInsetV` (line 49)
- padding 4.33: `Design.Settings.directoryRowInsetV` (line 49)
- padding 9.5: `Design.Settings.directoryRowLeading` (line 49)

**LegalDocView** (`Settings/LegalView.swift`)

- spacing 12: `Design.Space.l` (line 60)
- padding 6: `Design.Space.s` (line 66)

**ModuleSettingsView** (`Settings/ModulesView.swift`)

- spacing 6: `Design.Space.s` (line 273)

**ModulesScreen** (`Settings/ModulesView.swift`)

- spacing 2: `Design.Space.xxs` (line 72)
- spacing 6: `Design.Space.s` (line 105)
- spacing 10: `Design.Space.ml` (line 120)
- spacing 10: `Design.Space.ml` (line 122)
- size 18: `Design.Settings.moduleRankWidth` (line 126)
- spacing 2: `Design.Space.xxs` (line 127)
- spacing 12: `Design.Space.l` (line 153)
- spacing 2: `Design.Space.xxs` (line 154)
- spacing 6: `Design.Space.s` (line 194)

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

23 values of its own (`Design.Shared`).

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

- constant 90: `Design.Shared.artworkBarPixels` (line 254)
- constant 90: `Design.Shared.artworkBarPixels` (line 288)

**ArtworkView** (`Shared/ArtworkView.swift`)

- constant 254: `Design.Shared.albumHeaderArtSide` (line 77)
- padding 6: `Design.Shared.artworkViewPadding` (line 192)
- padding 6: `Design.Shared.artworkViewPadding` (line 196)

**InitialCircle** (`Shared/AvatarImage.swift`)

- other 34: `Design.TextSize.largeTitle` (line 45)

**BottomStack** (`Shared/BottomStack.swift`)

- constant 8: `Design.Space.m` (line 66)

**ExplicitBadge** (`Shared/ExplicitBadge.swift`)

- corner 2: `Design.Shared.explicitBadgeListCorner` (line 41)
- corner 3: `Design.Shared.explicitBadgeNowPlayingCorner` (line 51)

**InitialLetter** (`Shared/InitialLetter.swift`)

- other 0.42: `Design.Shared.initialLetterShare` (line 10)

**SheetBottomStack** (`Shared/SheetHeights.swift`)

- padding 10: `Design.Space.ml` (line 20)

**SongPages** (`Shared/SongPages.swift`)

- padding 20: `Design.Page.side` (line 20)
- padding 20: `Design.Page.side` (line 23)

**GridTile** (`Shared/StatsLook.swift`)

- spacing 6: `Design.Space.s` (line 141)
- spacing 4: `Design.Space.xs` (line 143)
- spacing 4: `Design.Space.xs` (line 158)
- padding 6: `Design.Space.s` (line 169)

**StatNumber** (`Shared/StatsLook.swift`)

- spacing 2: `Design.Space.xxs` (line 8)

**StatsLook** (`Shared/StatsLook.swift`)

- constant 20: `Design.Page.side` (line 99)
- constant 10: `Design.Space.ml` (line 100)
- constant 22: `Design.Shared.statsSectionSpacing` (line 101)

**StatsRow** (`Shared/StatsLook.swift`)

- spacing 12: `Design.Space.l` (line 45)
- size 28: `Design.Shared.statsIconWidth` (line 50)
- spacing 2: `Design.Space.xxs` (line 52)

**StatsShareBar** (`Shared/StatsLook.swift`)

- size 4: `Design.Shared.statsShareBarMinWidth` (line 93)

**TileGrid** (`Shared/StatsLook.swift`)

- constant 20: `Design.Page.side` (line 105)
- constant 12: `Design.Space.l` (line 106)
- constant 16: `Design.Space.xl` (line 107)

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

**GlassField** (`Shared/ToolbarChrome.swift`)

- constant 44: `Design.Shared.glassFieldHeight` (line 160)
- constant 8: `Design.Space.m` (line 161)
- constant 3: `Design.Shared.listFirstBoxTop` (line 164)

**GlassFieldBox** (`Shared/ToolbarChrome.swift`)

- padding 16: `Design.Space.xl` (line 173)

**GlassSwitcher** (`Shared/ToolbarChrome.swift`)

- size 36: `Design.Shared.glassSwitcherOptionHeight` (line 210)
- padding 4: `Design.Space.xs` (line 222)
- size 36: `Design.Shared.glassSwitcherOptionHeight` (line 231)
- padding 4: `Design.Space.xs` (line 234)
- corner 22: `Design.Shared.glassSwitcherCorner` (line 237)

**TopBarGlyph** (`Shared/ToolbarChrome.swift`)

- size 22: `Design.Shared.topBarGlyphWidth` (line 133)
- size 21: `Design.Shared.topBarGlyphHeight` (line 133)
- size 30: `Design.Shared.topBarGlassSize` (line 135)
- size 30: `Design.Shared.topBarGlassSize` (line 135)
- size 30: `Design.Shared.topBarGlassSize` (line 138)
- size 30: `Design.Shared.topBarGlassSize` (line 138)

**TopBarSize** (`Shared/ToolbarChrome.swift`)

- constant 44: `Design.Control.tap` (line 79)

**FloatingMorphFace** (`Shared/UniversalButton.swift`)

- constant 14: `Design.Shared.floatingPillPadding` (line 206)

**UniversalButton** (`Shared/UniversalButton.swift`)

- constant 8: `Design.List.rowInset` (line 98)

**View** (`Shared/UniversalButton.swift`)

- padding 6: `Design.Space.s` (line 123)
- padding 6: `Design.Space.s` (line 123)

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

- padding 20: `Design.Page.side` (line 153)
- spacing 4: `Design.Space.xs` (line 315)
- font 13: `Design.TextSize.footnote` (line 317)
- font 11: `Design.Stats.periodChevronSize` (line 320)
- padding 12: `Design.Stats.periodPillPadX` (line 323)
- size 32: `Design.Stats.periodPillHeight` (line 325)
- spacing 12: `Design.Space.l` (line 340)
- spacing 28: `Design.Stats.headerStatGap` (line 342)
- spacing 10: `Design.Space.ml` (line 347)
- padding 20: `Design.Page.side` (line 357)
- font 14: `Design.Stats.chevronSize` (line 368)
- size 44: `Design.Control.tap` (line 424)
- size 32: `Design.Stats.dotsCellWidth` (line 424)
- spacing 22: `Design.Stats.overviewStackGap` (line 435)
- font 13: `Design.TextSize.footnote` (line 442)
- padding 40: `Design.Stats.connectHintSide` (line 446)
- padding 8: `Design.Space.m` (line 449)
- padding 60: `Design.Page.barRoom` (line 450)
- spacing 12: `Design.Space.l` (line 456)
- padding 20: `Design.Page.side` (line 466)
- spacing 14: `Design.Stats.rankedPageGap` (line 475)
- padding 8: `Design.Space.m` (line 489)
- padding 60: `Design.Page.barRoom` (line 490)
- spacing 12: `Design.Space.l` (line 510)
- spacing 2: `Design.Space.xxs` (line 512)
- font 15: `Design.TextSize.subheadline` (line 514)
- font 12.6: `Design.Stats.keyRowSubtitle` (line 518)
- padding 10: `Design.Space.ml` (line 525)
- padding 20: `Design.Page.side` (line 529)
- spacing 14: `Design.Stats.rankedPageGap` (line 536)
- padding 8: `Design.Space.m` (line 550)
- padding 60: `Design.Page.barRoom` (line 551)
- padding 20: `Design.Page.side` (line 593)
- spacing 12: `Design.Space.l` (line 599)
- spacing 2: `Design.Space.xxs` (line 601)
- font 15: `Design.TextSize.subheadline` (line 603)
- font 12.6: `Design.Stats.keyRowSubtitle` (line 607)
- font 11: `Design.TextSize.caption2` (line 613)
- padding 10: `Design.Space.ml` (line 617)
- spacing 14: `Design.Stats.rankedPageGap` (line 624)
- padding 8: `Design.Space.m` (line 638)
- padding 60: `Design.Page.barRoom` (line 639)
- spacing 12: `Design.Space.l` (line 646)
- spacing 12: `Design.Space.l` (line 650)
- spacing 2: `Design.Space.xxs` (line 652)
- font 15: `Design.TextSize.subheadline` (line 654)
- font 12.6: `Design.Stats.keyRowSubtitle` (line 658)
- spacing 2: `Design.Space.xxs` (line 663)
- font 13: `Design.TextSize.footnote` (line 665)
- font 11: `Design.TextSize.caption2` (line 668)
- padding 10: `Design.Space.ml` (line 677)
- padding 20: `Design.Page.side` (line 678)
- spacing 10: `Design.Space.ml` (line 704)
- spacing 12: `Design.Space.l` (line 720)
- spacing 12: `Design.Space.l` (line 724)
- spacing 2: `Design.Space.xxs` (line 726)
- font 15: `Design.TextSize.subheadline` (line 728)
- font 12.6: `Design.Stats.keyRowSubtitle` (line 732)
- font 11: `Design.TextSize.caption2` (line 739)
- padding 10: `Design.Space.ml` (line 748)
- padding 20: `Design.Page.side` (line 749)
- font 13: `Design.TextSize.footnote` (line 755)
- padding 20: `Design.Page.side` (line 757)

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

- spacing 7: `Design.Stats.pageDotGap` (line 19)
- size 7: `Design.Stats.pageDotSize` (line 23)
- size 7: `Design.Stats.pageDotSize` (line 23)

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

- padding 7: `Design.Trackers.artistCardNameTop` (line 192)
- padding 2: `Design.Space.xxs` (line 197)

**ArtistNameRow** (`Trackers/HomeExploreView.swift`)

- spacing 3: `Design.Trackers.artistNameRowGap` (line 208)

**HomeExploreView** (`Trackers/HomeExploreView.swift`)

- spacing 10: `Design.Space.ml` (line 52)
- font 14: `Design.Trackers.loadingFont` (line 54)
- font 15: `Design.TextSize.subheadline` (line 60)
- padding 30: `Design.Trackers.failurePad` (line 63)
- spacing 26: `Design.Trackers.exploreStackGap` (line 111)
- font 15: `Design.TextSize.subheadline` (line 113)
- padding 20: `Design.Page.side` (line 115)
- padding 15.67: `Design.Trackers.exploreSectionTop` (line 120)
- padding 21.33: `Design.Trackers.exploreGridSide` (line 129)
- padding 40: `Design.Trackers.scrollBottom` (line 132)
- font 22: `Design.TextSize.title2` (line 142)
- padding 20: `Design.Page.side` (line 144)

## Unused values

- `Design.List.side`
