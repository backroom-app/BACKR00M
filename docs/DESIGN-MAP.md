# Design map

Every padding, spacing, corner radius, font size and frame size in the app screens, from `Backroom/Core/Shared/Design.swift`. Written by `scripts/design-map.py --write`; the gate fails when it is out of date. The Now Playing port and Chroma keep their own numbers.

564 values, 1467 uses.

## Shared values

### Page

| Name | Value | Uses | Screens |
|---|---|---|---|
| `Design.Page.side` | 20 | 86 | Album, Artist, History, Library, Lyrics, NowPlaying, Onboarding, QueueTab, Search, Settings, Shared, Social, Stats, Trackers |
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
| `Design.Control.tap` | 44 | 40 | Album, Artist, History, Library, NowPlaying, Search, Shared, Social, Stats |
| `Design.Control.small` | 32 | 22 | Album, Artist, NowPlaying, Search |

### Line

| Name | Value | Uses | Screens |
|---|---|---|---|
| `Design.Line.hairline` | 1 | 8 | Album, Library, Trackers |

### Space

| Name | Value | Uses | Screens |
|---|---|---|---|
| `Design.Space.xxs` | 2 | 65 | Album, Artist, Create, History, Library, Lyrics, NowPlaying, QueueTab, Search, Settings, Shared, Social, Stats |
| `Design.Space.xs` | 4 | 45 | Album, Artist, Library, Lyrics, NowPlaying, Onboarding, QueueTab, Search, Settings, Shared, Social, Stats |
| `Design.Space.s` | 6 | 63 | Album, Artist, Create, Library, NowPlaying, Onboarding, Settings, Shared, Social, Stats, Trackers |
| `Design.Space.m` | 8 | 82 | Album, Artist, Create, History, Library, Lyrics, NowPlaying, Onboarding, QueueTab, Search, Settings, Shared, Social, Stats, Trackers |
| `Design.Space.ml` | 10 | 40 | Album, Artist, Create, History, Library, NowPlaying, Onboarding, QueueTab, Search, Settings, Shared, Social, Stats, Trackers |
| `Design.Space.l` | 12 | 101 | Album, Artist, Create, History, Library, Lyrics, NowPlaying, Onboarding, QueueTab, Search, Settings, Shared, Social, Stats, Trackers |
| `Design.Space.xl` | 16 | 27 | Album, Create, Library, Lyrics, NowPlaying, Onboarding, QueueTab, Settings, Shared, Social |
| `Design.Space.xxl` | 20 | 3 | Artist, Social |
| `Design.Space.xxxl` | 24 | 18 | Create, Library, NowPlaying, Onboarding, Shared, Social |

### Corner

| Name | Value | Uses | Screens |
|---|---|---|---|
| `Design.Corner.small` | 6 | 0 | unused |
| `Design.Corner.medium` | 8 | 0 | unused |
| `Design.Corner.large` | 10 | 1 | NowPlaying |
| `Design.Corner.card` | 12 | 7 | Create, Library, NowPlaying, Search |

### TextSize

| Name | Value | Uses | Screens |
|---|---|---|---|
| `Design.TextSize.caption2` | 11 | 12 | Artist, Lyrics, NowPlaying, Stats, Trackers |
| `Design.TextSize.caption` | 12 | 22 | Album, Artist, Library, Lyrics, NowPlaying, Trackers |
| `Design.TextSize.footnote` | 13 | 27 | Album, Artist, Create, Library, Lyrics, NowPlaying, Search, Stats |
| `Design.TextSize.subheadline` | 15 | 15 | Album, Artist, Library, Lyrics, Search, Stats, Trackers |
| `Design.TextSize.callout` | 16 | 9 | Album, Artist, Library, Trackers |
| `Design.TextSize.body` | 17 | 11 | Library, Lyrics, NowPlaying, Search, Trackers |
| `Design.TextSize.title3` | 20 | 3 | Album, Artist, Trackers |
| `Design.TextSize.title2` | 22 | 5 | Album, Artist, Trackers |
| `Design.TextSize.title` | 28 | 1 | Stats |
| `Design.TextSize.largeTitle` | 34 | 0 | unused |

## By screen and view

### Album

93 values of its own (`Design.Album`).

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

- spacing 6: `Design.Space.s` (line 171)
- font 17.3: `Design.Album.actionPillFont` (line 173)
- font 17.3: `Design.Album.actionPillFont` (line 175)
- size 160: `Design.Album.actionPillWidth` (line 178)
- size 48: `Design.Album.actionPillHeight` (line 178)

**ActionWheel** (`Album/AlbumActionRow.swift`)

- constant 48: `Design.Album.actionCircle` (line 235)
- constant 160: `Design.Album.actionPillWidth` (line 235)
- size 48: `Design.Album.actionWheelHeight` (line 255)
- size 48: `Design.Album.actionWheelHeight` (line 255)

**AlbumActionRow** (`Album/AlbumActionRow.swift`)

- spacing 14.33: `Design.Album.actionRowSpacing` (line 12)

**CircleActionButton** (`Album/AlbumActionRow.swift`)

- font 19: `Design.Album.actionCircleGlyph` (line 145)
- size 48: `Design.Album.actionCircle` (line 147)
- size 48: `Design.Album.actionCircle` (line 147)

**ListBoxGap** (`Album/AlbumActionRow.swift`)

- constant 10: `Design.List.boxGap` (line 112)

**WheelSlot** (`Album/AlbumActionRow.swift`)

- size 48: `Design.Album.actionCircle` (line 379)

**AlbumBackdropContent** (`Album/AlbumBackdrop.swift`)

- size 420: `Design.Album.backdropCanvasSide` (line 99)
- size 420: `Design.Album.backdropCanvasSide` (line 99)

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

- spacing 2.5: `Design.Album.songDuplicateSpacing` (line 572)
- padding 20: `Design.Page.side` (line 620)
- padding 22.3: `Design.Album.descriptionTop` (line 621)
- padding 8.33: `Design.Album.albumScrollContentTop` (line 643)
- font 12: `Design.TextSize.caption` (line 867)
- size 44: `Design.Control.tap` (line 873)
- size 44: `Design.Control.tap` (line 873)
- size 44: `Design.Control.tap` (line 900)
- size 44: `Design.Control.tap` (line 908)
- other 120: `Design.Album.tallTitleBlock` (line 924)
- other 0.45: `Design.Album.tallScrimOpacity` (line 933)
- padding 12: `Design.Album.tallTitleBottom` (line 942)
- padding 8.33: `Design.Album.albumScrollContentTop` (line 945)
- padding 17.19: `Design.Album.headerDividerTop` (line 969)
- padding 5.66: `Design.Album.headerBottomPad` (line 973)
- padding 20: `Design.Page.side` (line 982)
- font 22: `Design.TextSize.title2` (line 989)
- font 22: `Design.TextSize.title2` (line 1000)
- font 15.3: `Design.Album.songDuplicateBottomPadding` (line 1000)
- padding 27.59: `Design.Album.headerTitleTop` (line 1008)
- font 19.9: `Design.Album.headerArtistFont` (line 1055)
- size 18: `Design.Album.headerArtistHeight` (line 1059)
- padding 15.2: `Design.Album.headerArtistTop` (line 1065)
- font 12: `Design.TextSize.caption` (line 1089)
- size 8.5: `Design.Album.headerMetadataHeight` (line 1092)
- padding 10.9: `Design.Album.headerMetadataTop` (line 1093)
- size 10.33: `Design.Album.genreLineHeight` (line 1204)
- padding 9.97: `Design.Album.genreLineTop` (line 1209)
- padding 0.17: `Design.Album.genreLineBottom` (line 1210)
- spacing 14.33: `Design.Album.actionRowSpacing` (line 1230)
- padding 18.33: `Design.Album.actionsTop` (line 1250)
- padding 20: `Design.Page.side` (line 1251)
- spacing 8.67: `Design.Album.genreLineMetricsSpacing` (line 1392)
- spacing 8: `Design.Space.m` (line 1411)
- font 16: `Design.TextSize.callout` (line 1413)
- size 12.33: `Design.Album.discHeaderHeight` (line 1414)
- padding 20: `Design.Page.side` (line 1417)
- padding 19.87333: `Design.Album.discHeaderTop` (line 1422)
- padding 20.14: `Design.Album.discHeaderBottom` (line 1430)
- padding 22.3: `Design.Album.descriptionTop` (line 1672)
- padding 20: `Design.Page.side` (line 1673)
- size 1: `Design.Line.hairline` (line 1693)
- padding 20: `Design.Page.side` (line 1694)
- size 1: `Design.Line.hairline` (line 1786)
- padding 20: `Design.Page.side` (line 1787)
- padding 20: `Design.Page.side` (line 1788)
- spacing 10: `Design.Space.ml` (line 1807)
- font 20: `Design.TextSize.title3` (line 1809)
- padding 20: `Design.Page.side` (line 1811)
- spacing 12: `Design.Space.l` (line 1813)
- spacing 4: `Design.Space.xs` (line 1818)
- other 120: `Design.Album.relatedRailArtSide` (line 1819)
- other 120: `Design.Album.relatedRailArtSide` (line 1820)
- size 120: `Design.Album.relatedRailArtSide` (line 1822)
- size 120: `Design.Album.relatedRailArtSide` (line 1824)
- padding 20: `Design.Page.side` (line 1830)
- padding 8: `Design.Space.m` (line 1832)
- padding 18: `Design.Album.relatedRailTop` (line 1834)
- other 12.5: `Design.Album.downloadedDisc` (line 1849)
- other 6: `Design.Space.s` (line 1849)
- font 16: `Design.TextSize.callout` (line 1882)
- size 44: `Design.Control.tap` (line 1884)
- size 44: `Design.Control.tap` (line 1884)
- padding 12: `Design.Space.l` (line 1891)
- font 16: `Design.TextSize.callout` (line 1922)
- size 44: `Design.Control.tap` (line 1924)
- size 44: `Design.Control.tap` (line 1924)
- spacing 6: `Design.Space.s` (line 1925)
- font 16: `Design.TextSize.callout` (line 1927)
- padding 8: `Design.Space.m` (line 1934)
- padding 17: `Design.Album.relatedRowTop` (line 1935)
- padding 16: `Design.Space.xl` (line 1936)
- size 1: `Design.Line.hairline` (line 1952)

**GenreLineMetrics** (`Album/AlbumDetailView.swift`)

- constant 11.6: `Design.Album.genreLineFont` (line 1124)
- constant 3.66: `Design.Album.genreLineBadgeGap` (line 1153)
- constant 2.67: `Design.Album.genreLineLosslessGap` (line 1154)

**AlbumEditDot** (`Album/AlbumEditPanel.swift`)

- size 66: `Design.Album.editDotSide` (line 302)
- size 66: `Design.Album.editDotSide` (line 302)

**AlbumEditDotLayer** (`Album/AlbumEditPanel.swift`)

- padding 20: `Design.Page.side` (line 373)
- padding 14: `Design.Album.editDotLift` (line 374)

**AlbumEditPanel** (`Album/AlbumEditPanel.swift`)

- padding 16: `Design.Space.xl` (line 212)
- padding 8: `Design.Space.m` (line 213)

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

- spacing 12: `Design.Space.l` (line 34)
- spacing 2: `Design.Space.xxs` (line 36)
- spacing 12: `Design.Space.l` (line 178)
- spacing 2: `Design.Space.xxs` (line 179)
- spacing 12: `Design.Space.l` (line 202)
- spacing 2: `Design.Space.xxs` (line 203)

**AlbumDockFlyer** (`Album/AlbumRowDownloads.swift`)

- other 48: `Design.Album.dockFlyerSide` (line 108)
- other 48: `Design.Album.dockFlyerSide` (line 108)
- other 160: `Design.Album.actionPillWidth` (line 109)
- other 48: `Design.Album.actionPillHeight` (line 109)
- spacing 6: `Design.Space.s` (line 118)

**RowDownloadAccessory** (`Album/AlbumRowDownloads.swift`)

- spacing 6: `Design.Space.s` (line 219)
- font 13: `Design.TextSize.footnote` (line 222)

**RowFavoriteMark** (`Album/AlbumRowDownloads.swift`)

- size 12.5: `Design.Album.downloadedDisc` (line 245)
- size 12.5: `Design.Album.downloadedDisc` (line 245)

**EqualizerBars** (`Album/AlbumSongRow.swift`)

- spacing 1: `Design.Album.equalizerBarGap` (line 276)
- corner 1: `Design.Album.equalizerBarCorner` (line 278)
- size 2: `Design.Album.equalizerBarWidth` (line 280)
- size 14: `Design.Album.equalizerWidth` (line 283)
- size 16: `Design.Album.equalizerHeight` (line 283)
- other 5: `Design.Album.equalizerRestHeight` (line 294)
- other 10.5: `Design.Album.equalizerStillHeight` (line 295)
- other 5: `Design.Album.equalizerRestHeight` (line 296)
- other 16: `Design.Album.equalizerHeight` (line 297)

**SongFooter** (`Album/AlbumSongRow.swift`)

- font 15.67: `Design.Album.songFooterFontSize` (line 307)
- size 11.33: `Design.Album.songFooterHeight` (line 309)
- padding 19.67: `Design.Album.songFooterTopPad` (line 312)
- padding 8: `Design.Space.m` (line 313)
- padding 21: `Design.Album.songFooterLeadingInset` (line 314)

**SongRow** (`Album/AlbumSongRow.swift`)

- spacing 13: `Design.Album.dividerNumberGap` (line 59)
- font 15.33: `Design.Album.dividerNumberFontSize` (line 94)
- padding 1.55: `Design.Album.dividerActiveNumberTop` (line 101)
- padding 0.1: `Design.Album.dividerNumberTop` (line 101)
- size 14: `Design.Album.dividerNumberWidth` (line 102)
- spacing 1.67: `Design.Album.dividerSubtitleGap` (line 108)
- spacing 5.66: `Design.Album.dividerBadgeGap` (line 111)
- font 16: `Design.Album.trackTitleFontSize` (line 143)
- font 13: `Design.TextSize.footnote` (line 184)
- padding 16.36: `Design.Album.dividerTopPadNoSubtitle` (line 227)
- padding 14.2: `Design.Album.dividerTopPadSubtitle` (line 227)
- padding 4.11: `Design.Album.dividerBottomPadNoSubtitle` (line 228)
- padding 1.94: `Design.Album.dividerBottomPadSubtitle` (line 228)
- padding 24: `Design.Album.dividerLeadingInset` (line 229)
- padding 20: `Design.Page.side` (line 230)
- padding 1: `Design.Line.hairline` (line 253)

**TrackTitleLabel** (`Album/AlbumSongRow.swift`)

- font 16: `Design.Album.trackTitleFontSize` (line 323)

**AlbumDownloadIcon** (`Album/LocalAlbumView.swift`)

- constant 32: `Design.Control.small` (line 652)
- size 32: `Design.Control.small` (line 667)
- size 32: `Design.Control.small` (line 667)
- font 18: `Design.Album.downloadGlyphSize` (line 676)
- size 32: `Design.Control.small` (line 678)
- size 32: `Design.Control.small` (line 678)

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

- spacing 20: `Design.Space.xxl` (line 102)
- padding 20: `Design.Page.side` (line 107)
- padding 12: `Design.Space.l` (line 108)
- spacing 12: `Design.Space.l` (line 117)
- spacing 4: `Design.Space.xs` (line 139)
- other 155: `Design.Artist.cardWidth` (line 140)
- other 155: `Design.Artist.cardWidth` (line 141)
- other 87: `Design.Artist.videoArtHeight` (line 141)
- font 11: `Design.TextSize.caption2` (line 145)
- size 155: `Design.Artist.cardWidth` (line 148)
- spacing 6: `Design.Space.s` (line 155)
- font 12: `Design.TextSize.caption` (line 157)

**TopSongsSeeAllView** (`Artist/AppleSeeAllViews.swift`)

- padding 80: `Design.Artist.topSongsDividerInset` (line 35)
- padding 8: `Design.Space.m` (line 38)
- spacing 12: `Design.Space.l` (line 51)
- spacing 2: `Design.Space.xxs` (line 54)
- spacing 7: `Design.Artist.songBadgeGap` (line 55)
- font 15: `Design.TextSize.subheadline` (line 57)
- font 12: `Design.TextSize.caption` (line 63)
- size 32: `Design.Control.small` (line 76)
- size 44: `Design.Control.tap` (line 76)
- padding 20: `Design.Page.side` (line 78)
- padding 8: `Design.Space.m` (line 79)

**ArtistSectionHeader** (`Artist/ArtistSectionHeader.swift`)

- spacing 10: `Design.Space.ml` (line 20)
- padding 20: `Design.Page.side` (line 31)
- padding 26: `Design.Page.sectionTop` (line 32)
- padding 10: `Design.Space.ml` (line 33)

**OnlineArtistView** (`Artist/OnlineArtistView.swift`)

- spacing 12: `Design.Space.l` (line 235)
- other 160: `Design.Artist.avatarSide` (line 236)
- padding 20: `Design.Page.side` (line 246)
- padding 12: `Design.Artist.avatarTop` (line 247)
- size 44: `Design.Artist.logoHeight` (line 284)
- size 210: `Design.Artist.logoMaxWidth` (line 285)
- size 48: `Design.Artist.logoBoxHeight` (line 286)
- padding 22: `Design.Artist.heroTitleInset` (line 288)
- padding 14: `Design.Artist.heroTitleBottom` (line 289)
- font 26: `Design.Artist.heroNameSize` (line 293)
- padding 22: `Design.Artist.heroTitleInset` (line 295)
- padding 14: `Design.Artist.heroTitleBottom` (line 296)
- padding 20: `Design.Page.side` (line 302)
- padding 22: `Design.Artist.playButtonBottom` (line 303)
- size 390: `Design.Artist.heroHeight` (line 309)
- padding 60: `Design.Artist.heroTopBleed` (line 312)
- font 22: `Design.TextSize.title2` (line 320)
- padding 20: `Design.Page.side` (line 322)
- padding 26: `Design.Page.sectionTop` (line 323)
- padding 20: `Design.Page.side` (line 346)
- padding 26: `Design.Page.sectionTop` (line 347)
- padding 20: `Design.Page.side` (line 355)
- padding 26: `Design.Page.sectionTop` (line 356)
- spacing 8: `Design.Space.m` (line 360)
- font 22: `Design.TextSize.title2` (line 362)
- font 14: `Design.Artist.seeAllChevronSize` (line 365)
- spacing 12: `Design.Space.l` (line 377)
- spacing 2: `Design.Space.xxs` (line 379)
- font 12: `Design.TextSize.caption` (line 381)
- font 15: `Design.TextSize.subheadline` (line 384)
- padding 20: `Design.Page.side` (line 390)
- padding 18: `Design.Artist.latestReleaseTop` (line 391)
- spacing 12: `Design.Space.l` (line 434)
- spacing 2: `Design.Space.xxs` (line 437)
- spacing 7: `Design.Artist.songBadgeGap` (line 438)
- font 12: `Design.TextSize.caption` (line 443)
- size 32: `Design.Control.small` (line 454)
- size 44: `Design.Control.tap` (line 454)
- padding 4: `Design.Space.xs` (line 456)
- spacing 12: `Design.Space.l` (line 476)
- padding 20: `Design.Page.side` (line 482)
- padding 4: `Design.Space.xs` (line 483)
- spacing 12: `Design.Space.l` (line 500)
- padding 20: `Design.Page.side` (line 506)
- padding 4: `Design.Space.xs` (line 507)
- spacing 12: `Design.Space.l` (line 526)
- padding 20: `Design.Page.side` (line 537)
- padding 4: `Design.Space.xs` (line 538)
- spacing 12: `Design.Space.l` (line 632)
- padding 20: `Design.Page.side` (line 638)
- padding 4: `Design.Space.xs` (line 639)
- spacing 4: `Design.Space.xs` (line 649)
- other 155: `Design.Artist.cardWidth` (line 650)
- size 155: `Design.Artist.cardWidth` (line 655)
- spacing 12: `Design.Space.l` (line 679)
- padding 20: `Design.Page.side` (line 685)
- padding 4: `Design.Space.xs` (line 686)
- spacing 6: `Design.Space.s` (line 700)
- spacing 4: `Design.Space.xs` (line 740)
- spacing 6: `Design.Space.s` (line 743)
- font 12: `Design.TextSize.caption` (line 745)
- size 155: `Design.Artist.cardWidth` (line 750)
- font 11: `Design.TextSize.caption2` (line 753)
- spacing 12: `Design.Space.l` (line 773)
- padding 20: `Design.Page.side` (line 778)
- padding 4: `Design.Space.xs` (line 779)
- spacing 12: `Design.Space.l` (line 795)
- padding 20: `Design.Page.side` (line 800)
- padding 4: `Design.Space.xs` (line 801)
- spacing 4: `Design.Space.xs` (line 811)
- other 155: `Design.Artist.cardWidth` (line 812)
- other 155: `Design.Artist.cardWidth` (line 813)
- other 87: `Design.Artist.videoArtHeight` (line 813)
- font 12: `Design.TextSize.caption` (line 815)
- size 155: `Design.Artist.cardWidth` (line 818)
- font 11: `Design.TextSize.caption2` (line 821)
- size 155: `Design.Artist.cardWidth` (line 824)
- spacing 4: `Design.Space.xs` (line 844)
- other 155: `Design.Artist.cardWidth` (line 845)
- other 155: `Design.Artist.cardWidth` (line 846)
- other 87: `Design.Artist.videoArtHeight` (line 846)
- font 12: `Design.TextSize.caption` (line 848)
- size 155: `Design.Artist.cardWidth` (line 851)
- font 11: `Design.TextSize.caption2` (line 854)
- spacing 12: `Design.Space.l` (line 876)
- spacing 20: `Design.Space.xxl` (line 878)
- padding 20: `Design.Page.side` (line 883)
- padding 12: `Design.Space.l` (line 884)
- spacing 12: `Design.Space.l` (line 887)
- padding 20: `Design.Page.side` (line 892)
- padding 4: `Design.Space.xs` (line 893)
- spacing 8: `Design.Space.m` (line 913)
- other 99: `Design.Artist.circleCardWidth` (line 914)
- size 99: `Design.Artist.circleCardWidth` (line 919)
- spacing 8: `Design.Space.m` (line 935)
- font 20: `Design.TextSize.title3` (line 939)
- padding 20: `Design.Page.side` (line 946)
- padding 26: `Design.Page.sectionTop` (line 947)
- font 13: `Design.TextSize.footnote` (line 949)
- padding 20: `Design.Page.side` (line 952)
- size 26: `Design.Page.sectionTop` (line 956)
- padding 20: `Design.Page.side` (line 972)
- spacing 2: `Design.Space.xxs` (line 1007)
- font 12: `Design.TextSize.caption` (line 1009)
- font 16: `Design.TextSize.callout` (line 1012)
- padding 20: `Design.Page.side` (line 1015)
- padding 12: `Design.Space.l` (line 1016)

### Create

13 values of its own (`Design.Create`).

**ArtMarquee** (`Create/CreateView.swift`)

- constant 96: `Design.Create.artMarqueeSide` (line 313)
- constant 10: `Design.Space.ml` (line 314)

**CodeSheet** (`Create/CreateView.swift`)

- spacing 16: `Design.Space.xl` (line 255)
- spacing 8: `Design.Space.m` (line 269)
- size 52: `Design.Create.codeBoxHeight` (line 274)
- corner 12: `Design.Corner.card` (line 275)
- corner 12: `Design.Corner.card` (line 276)
- padding 24: `Design.Space.xxxl` (line 297)

**CreateBottomButtons** (`Create/CreateView.swift`)

- spacing 8: `Design.Space.m` (line 668)

**CreateDropView** (`Create/CreateView.swift`)

- spacing 8: `Design.Space.m` (line 557)
- padding 6: `Design.Space.s` (line 562)

**CreateDropsView** (`Create/CreateView.swift`)

- spacing 12: `Design.Space.l` (line 390)
- spacing 12: `Design.Space.l` (line 391)
- spacing 18: `Design.Create.dropTileBottom` (line 396)
- padding 21.33: `Design.Create.dropsSide` (line 404)
- padding 18.33: `Design.Create.dropsTop` (line 405)
- other 169: `Design.Create.dropTileSize` (line 475)
- other 169: `Design.Create.dropTileSize` (line 476)
- font 13: `Design.TextSize.footnote` (line 478)
- padding 8: `Design.Space.m` (line 481)
- font 13: `Design.TextSize.footnote` (line 483)
- padding 2: `Design.Space.xxs` (line 486)

**CreateSignInView** (`Create/CreateView.swift`)

- spacing 7: `Design.Create.signInGap` (line 56)
- padding 7: `Design.Create.signInTextBottom` (line 62)
- padding 6: `Design.Space.s` (line 86)
- padding 21: `Design.Create.cardPadding` (line 90)
- padding 21: `Design.Create.cardPadding` (line 92)
- spacing 10: `Design.Space.ml` (line 113)
- size 16: `Design.Create.sendArrowSize` (line 125)
- size 16: `Design.Create.sendArrowSize` (line 125)
- size 16: `Design.Create.sendArrowSize` (line 140)
- size 16: `Design.Create.sendArrowSize` (line 140)
- padding 20: `Design.Create.pillLeading` (line 179)
- padding 7: `Design.Create.pillTrailing` (line 180)
- size 50: `Design.Create.pillHeight` (line 181)

**EditDropSheet** (`Create/CreateView.swift`)

- spacing 8: `Design.Space.m` (line 641)

**PlaceholderArt** (`Create/CreateView.swift`)

- corner 12: `Design.Corner.card` (line 366)

### History

**HistorySessionPlays** (`History/HistorySessionPlays.swift`)

- spacing 11: `Design.Stats.historyRowGap` (line 37)
- padding 20: `Design.Page.side` (line 39)
- padding 20: `Design.Page.side` (line 44)
- padding 20: `Design.Page.side` (line 86)
- padding 12: `Design.Space.l` (line 87)
- padding 10: `Design.Stats.sessionGap` (line 91)
- spacing 12: `Design.Space.l` (line 101)
- spacing 12: `Design.Space.l` (line 109)
- other 56: `Design.Stats.sessionArt` (line 110)
- spacing 2: `Design.Space.xxs` (line 111)
- other 8: `Design.Space.m` (line 133)
- size 44: `Design.Control.tap` (line 146)
- size 44: `Design.Control.tap` (line 146)
- padding 10: `Design.Space.ml` (line 152)
- padding 20: `Design.Page.side` (line 153)

**SessionDetailView** (`History/SessionDetailView.swift`)

- spacing 10: `Design.Space.ml` (line 103)

**SessionFilters** (`History/SessionsHeader.swift`)

- spacing 8: `Design.Space.m` (line 14)

### Library

32 values of its own (`Design.Library`).

**FavoritesView** (`Library/FavoritesView.swift`)

- spacing 10: `Design.Space.ml` (line 64)
- font 34: `Design.Library.favoritesEmptyIcon` (line 66)
- font 15: `Design.TextSize.subheadline` (line 69)
- font 13: `Design.TextSize.footnote` (line 72)
- padding 40: `Design.Library.favoritesEmptyInset` (line 77)

**LibraryHome** (`Library/LibraryHome.swift`)

- padding 8: `Design.Space.m` (line 220)

**LibrarySectionHeader** (`Library/LibraryHome.swift`)

- padding 20: `Design.Page.side` (line 39)
- padding 26: `Design.Page.sectionTop` (line 40)
- padding 10: `Design.Space.ml` (line 41)
- size 44: `Design.Control.tap` (line 54)

**LibrarySongRow** (`Library/LibraryHome.swift`)

- spacing 12: `Design.Space.l` (line 490)
- spacing 2: `Design.Space.xxs` (line 493)
- spacing 6: `Design.Space.s` (line 494)
- padding 4: `Design.Space.xs` (line 505)

**LibraryAlbumCell** (`Library/LibraryListsView.swift`)

- padding 7: `Design.Library.albumCellLabelTop` (line 268)

**LibraryAlbumLabels** (`Library/LibraryListsView.swift`)

- padding 2: `Design.Space.xxs` (line 288)

**LibraryAlbumsView** (`Library/LibraryListsView.swift`)

- padding 20: `Design.Page.side` (line 194)
- padding 12: `Design.Space.l` (line 195)
- padding 20: `Design.Page.side` (line 222)
- padding 12: `Design.Space.l` (line 223)

**LibraryArtistsView** (`Library/LibraryListsView.swift`)

- spacing 12: `Design.Space.l` (line 106)
- font 13: `Design.TextSize.footnote` (line 111)

**MediaGrid** (`Library/LibraryListsView.swift`)

- constant 12: `Design.Space.l` (line 5)

**HomeScrollFade** (`Library/LibraryView.swift`)

- other 4: `Design.Library.homeFadeTrigger` (line 114)

**LibraryView** (`Library/LibraryView.swift`)

- spacing 6: `Design.Space.s` (line 394)
- font 44: `Design.Library.emptyAlbumsIcon` (line 396)
- padding 8: `Design.Space.m` (line 398)
- spacing 14: `Design.Library.importButtonGap` (line 406)
- spacing 14: `Design.Library.importButtonGap` (line 407)
- size 146: `Design.Library.emptyButtonWidth` (line 410)
- size 21: `Design.Library.emptyButtonHeight` (line 410)
- size 146: `Design.Library.emptyButtonWidth` (line 415)
- size 21: `Design.Library.emptyButtonHeight` (line 415)
- size 21: `Design.Library.emptyButtonHeight` (line 421)
- other 21: `Design.Library.emptyButtonHeight` (line 422)
- padding 18: `Design.Library.emptyButtonsTop` (line 427)
- padding 120: `Design.Library.emptyStateTop` (line 430)
- padding 32: `Design.Page.messageSide` (line 431)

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

- padding 20: `Design.Page.side` (line 401)
- padding 26: `Design.Page.sectionTop` (line 402)
- padding 20: `Design.Page.side` (line 411)
- padding 60: `Design.Page.barRoom` (line 414)
- other 320: `Design.Library.eraCoverSide` (line 485)
- padding 26: `Design.Page.sectionTop` (line 497)
- spacing 13: `Design.Library.artistTrackGap` (line 520)
- font 16: `Design.TextSize.callout` (line 522)
- size 14: `Design.Library.artistTrackNumberWidth` (line 524)
- font 17: `Design.TextSize.body` (line 526)
- font 12: `Design.TextSize.caption` (line 532)
- padding 28: `Design.Library.artistTrackTrailingPad` (line 535)
- padding 15.21: `Design.Library.artistTrackTop` (line 538)
- padding 15.43667: `Design.Library.artistTrackBottom` (line 539)
- padding 24: `Design.Space.xxxl` (line 540)
- padding 26.67: `Design.Library.artistTrackTrailing` (line 541)
- size 1: `Design.Line.hairline` (line 545)
- padding 51: `Design.Library.artistTrackRuleLeading` (line 546)
- padding 20: `Design.Page.side` (line 547)
- font 16: `Design.Library.artistMenuIcon` (line 578)
- size 44: `Design.Control.tap` (line 580)
- size 44: `Design.Control.tap` (line 580)
- padding 12.17: `Design.Library.artistMenuTrailing` (line 584)

**PageDotsPlacement** (`Library/PageDotsPlacement.swift`)

- constant 8: `Design.Space.m` (line 4)
- constant 23: `Design.Library.pageDotsPillHeight` (line 5)

**PinHistoryView** (`Library/PinHistoryView.swift`)

- padding 20: `Design.Page.side` (line 16)
- padding 20: `Design.Page.side` (line 21)
- padding 8: `Design.Space.m` (line 22)
- padding 24: `Design.Space.xxxl` (line 29)
- padding 20: `Design.Page.side` (line 44)
- spacing 12: `Design.Space.l` (line 53)
- spacing 2: `Design.Space.xxs` (line 55)
- size 44: `Design.Control.tap` (line 70)
- size 44: `Design.Control.tap` (line 70)
- padding 20: `Design.Page.side` (line 76)
- padding 4: `Design.Space.xs` (line 77)

**AddToPlaylistSheet** (`Library/PlaylistsView.swift`)

- spacing 13: `Design.Library.addPlaylistRowGap` (line 426)
- other 48: `Design.Library.addPlaylistArt` (line 427)
- spacing 2: `Design.Space.xxs` (line 428)
- spacing 13: `Design.Library.addPlaylistRowGap` (line 456)
- other 48: `Design.Library.addPlaylistArt` (line 457)
- spacing 2: `Design.Space.xxs` (line 458)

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
- spacing 2: `Design.Space.xxs` (line 208)
- font 13: `Design.TextSize.footnote` (line 210)
- font 11: `Design.TextSize.caption2` (line 213)
- size 21: `Design.Lyrics.lyricsOffsetButtonHeight` (line 218)
- padding 18.7: `Design.Lyrics.lyricsLinesTop` (line 309)
- padding 80: `Design.Lyrics.lyricsLinesBottom` (line 310)
- padding 33: `Design.Lyrics.lyricsSideInset` (line 311)
- padding 33: `Design.Lyrics.lyricsSideInset` (line 312)
- size 338: `Design.Lyrics.lyricsSlotHeight` (line 322)
- size 1: `Design.Lyrics.lyricsAnchorSide` (line 340)
- size 1: `Design.Lyrics.lyricsAnchorSide` (line 340)
- spacing 12: `Design.Space.l` (line 343)
- spacing 14: `Design.Lyrics.lyricsEmptyGap` (line 376)
- font 14: `Design.Lyrics.lyricsAttachLabelSize` (line 383)
- padding 16: `Design.Space.xl` (line 385)
- padding 9: `Design.Lyrics.lyricsAttachPadY` (line 386)
- spacing 2: `Design.Space.xxs` (line 413)
- font 30: `Design.Lyrics.lyricsLineFontSize` (line 425)
- font 15: `Design.TextSize.subheadline` (line 431)
- padding 2: `Design.Space.xxs` (line 437)
- spacing 8: `Design.Space.m` (line 525)
- font 17: `Design.TextSize.body` (line 527)
- size 21: `Design.Lyrics.lyricsSubheadHeight` (line 529)
- padding 33: `Design.Lyrics.lyricsSideInset` (line 533)
- size 21: `Design.Lyrics.lyricsSubheadHeight` (line 534)
- font 17: `Design.TextSize.body` (line 539)
- padding 106: `Design.Lyrics.lyricsEmptyTop` (line 542)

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

- padding 40: `Design.NowPlaying.backdropEffectInset` (line 92)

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

- constant 40: `Design.NowPlaying.commentWaveHeight` (line 216)
- constant 48: `Design.NowPlaying.commentWaveExpandedHeight` (line 217)
- constant 28.18: `Design.NowPlaying.progressBarTop` (line 218)
- constant 342: `Design.NowPlaying.progressBarSlotWidth` (line 219)
- constant 326: `Design.NowPlaying.progressBarWidth` (line 220)
- constant 40: `Design.NowPlaying.progressTimeColumn` (line 221)
- font 12: `Design.TextSize.caption` (line 277)
- size 14.133: `Design.NowPlaying.progressTimeHeight` (line 292)
- font 12: `Design.TextSize.caption` (line 295)
- size 14.133: `Design.NowPlaying.progressTimeHeight` (line 302)
- padding 5.73: `Design.NowPlaying.progressLabelTop` (line 310)

**ProgressBarView** (`NowPlaying/NowPlayingProgressBars.swift`)

- constant 1.5: `Design.NowPlaying.progressFillOverhang` (line 28)
- other 40: `Design.NowPlaying.progressBarViewWidth` (line 75)
- other 44: `Design.Control.tap` (line 116)
- other 26: `Design.NowPlaying.scrubCatcherReach` (line 116)
- other 5: `Design.NowPlaying.scrubSnapReach` (line 133)

**NowPlayingView** (`NowPlaying/NowPlayingView.swift`)

- constant 125: `Design.NowPlaying.commentsOpenDrop` (line 128)
- constant 18: `Design.NowPlaying.swipeTextGap` (line 299)
- other 29.9: `Design.NowPlaying.transportSkipFont` (line 335)
- size 39.7: `Design.NowPlaying.transportSkipWidth` (line 336)
- size 22.7: `Design.NowPlaying.transportSkipHeight` (line 336)
- padding 69.67: `Design.NowPlaying.transportPrevGap` (line 345)
- other 49: `Design.NowPlaying.transportPauseFont` (line 348)
- other 43.3: `Design.NowPlaying.transportPlayFont` (line 348)
- size 31.7: `Design.NowPlaying.playGlyphWidth` (line 352)
- size 35.7: `Design.NowPlaying.playGlyphHeight` (line 352)
- padding 69.66: `Design.NowPlaying.transportPlayGap` (line 375)
- other 29.9: `Design.NowPlaying.transportSkipFont` (line 377)
- size 39.7: `Design.NowPlaying.transportSkipWidth` (line 378)
- size 22.7: `Design.NowPlaying.transportSkipHeight` (line 378)
- padding 42.64: `Design.NowPlaying.transportTop` (line 391)
- font 14.2: `Design.NowPlaying.speakerIconFont` (line 433)
- size 8.3: `Design.NowPlaying.speakerIconWidth` (line 443)
- size 12.3: `Design.NowPlaying.speakerIconHeight` (line 443)
- padding 8: `Design.Space.m` (line 455)
- padding 7.33: `Design.NowPlaying.volumeTrailing` (line 456)
- font 13.9: `Design.NowPlaying.speakerWaveFont` (line 458)
- size 18.3: `Design.NowPlaying.speakerWaveWidth` (line 467)
- size 13.7: `Design.NowPlaying.speakerWaveHeight` (line 467)
- padding 35: `Design.NowPlaying.volumeGroupLeading` (line 469)
- padding 34.37: `Design.NowPlaying.volumeGroupTrailing` (line 470)
- padding 61.37: `Design.NowPlaying.volumeRowTop` (line 476)
- size 38: `Design.NowPlaying.buttonCircle` (line 510)
- size 38: `Design.NowPlaying.buttonCircle` (line 510)
- font 20.6: `Design.NowPlaying.lyricsGlyphFont` (line 541)
- size 22.3: `Design.NowPlaying.lyricsGlyphWidth` (line 542)
- size 21: `Design.NowPlaying.lyricsGlyphHeight` (line 542)
- font 20.3: `Design.NowPlaying.airplayFont` (line 551)
- size 44: `Design.Control.tap` (line 554)
- size 44: `Design.Control.tap` (line 554)
- size 44: `Design.Control.tap` (line 558)
- size 44: `Design.Control.tap` (line 558)
- font 21: `Design.NowPlaying.queueGlyphFont` (line 568)
- size 44: `Design.Control.tap` (line 572)
- size 44: `Design.Control.tap` (line 572)
- size 38: `Design.NowPlaying.buttonCircle` (line 576)
- size 38: `Design.NowPlaying.buttonCircle` (line 576)
- padding 81.1: `Design.NowPlaying.controlRowAirplayGap` (line 592)
- padding 70: `Design.NowPlaying.controlRowQueueGap` (line 594)
- padding 10.6: `Design.NowPlaying.controlRowLeading` (line 598)
- padding 8: `Design.Space.m` (line 602)
- padding 21.05: `Design.NowPlaying.controlRowTop` (line 602)
- padding 56.67: `Design.NowPlaying.controlRowBottom` (line 603)
- corner 2.5: `Design.NowPlaying.dragBarCorner` (line 618)
- size 60: `Design.NowPlaying.dragBarWidth` (line 620)
- size 4: `Design.NowPlaying.dragBarHeight` (line 620)
- padding 54: `Design.NowPlaying.dragBarTop` (line 622)
- spacing 16: `Design.Space.xl` (line 638)
- padding 4: `Design.NowPlaying.nowPlayingViewTrailingPadding` (line 641)
- font 20.5: `Design.NowPlaying.favoriteIconFont` (line 653)
- size 32: `Design.Control.small` (line 681)
- size 32: `Design.Control.small` (line 681)
- spacing 0.9: `Design.NowPlaying.titleColumnSpacing` (line 720)
- spacing 6.67: `Design.NowPlaying.titleBadgeSpacing` (line 733)
- padding 8: `Design.Space.m` (line 742)
- padding 8: `Design.NowPlaying.nowPlayingViewPadding` (line 753)
- size 23.555: `Design.NowPlaying.titleRowHeight` (line 756)
- size 23.555: `Design.NowPlaying.titleRowHeight` (line 762)
- size 22.377: `Design.NowPlaying.artistRowHeight` (line 775)
- size 22.377: `Design.NowPlaying.artistRowHeight` (line 781)
- spacing 0.9: `Design.NowPlaying.titleColumnSpacing` (line 802)
- spacing 6.67: `Design.NowPlaying.titleBadgeSpacing` (line 806)
- size 23.555: `Design.NowPlaying.titleRowHeight` (line 816)
- size 22.377: `Design.NowPlaying.artistRowHeight` (line 819)
- padding 32: `Design.NowPlaying.titleSide` (line 869)
- padding 32: `Design.NowPlaying.titleSide` (line 870)
- padding 90.33: `Design.NowPlaying.titleTop` (line 871)
- size 249.33: `Design.NowPlaying.artSlotSide` (line 897)
- size 249.33: `Design.NowPlaying.artSlotSide` (line 897)
- other 249.33: `Design.NowPlaying.artSlotSide` (line 899)
- other 249.33: `Design.NowPlaying.artSlotSide` (line 901)
- other 249.33: `Design.NowPlaying.artSlotSide` (line 906)
- other 249.33: `Design.NowPlaying.artSlotSide` (line 920)
- size 249.33: `Design.NowPlaying.artSlotSide` (line 978)
- size 249.33: `Design.NowPlaying.artSlotSide` (line 978)
- padding 68.33: `Design.NowPlaying.artTop` (line 1104)
- size 325: `Design.NowPlaying.landscapeArtSide` (line 1181)
- size 325: `Design.NowPlaying.landscapeArtSide` (line 1181)
- padding 14.69: `Design.NowPlaying.landscapeBarBottom` (line 1206)
- padding 32.67: `Design.NowPlaying.landscapeColumnPad` (line 1210)
- padding 32.67: `Design.NowPlaying.landscapeColumnPad` (line 1211)
- padding 24: `Design.Space.xxxl` (line 1214)

**AccessoryCircle** (`NowPlaying/PlaybackMenuContent.swift`)

- constant 32: `Design.Control.small` (line 53)

**MenuSlidersView** (`NowPlaying/PlaybackMenuContent.swift`)

- font 13: `Design.TextSize.footnote` (line 346)
- font 13: `Design.TextSize.footnote` (line 377)

**PlayerDotMenuButton** (`NowPlaying/PlaybackMenuContent.swift`)

- size 32: `Design.Control.small` (line 228)
- size 32: `Design.Control.small` (line 228)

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

- size 72: `Design.NowPlaying.queueHeaderArt` (line 101)
- size 72: `Design.NowPlaying.queueHeaderArt` (line 101)
- spacing 9: `Design.NowPlaying.queueHeaderTextGap` (line 103)
- padding 12.67: `Design.NowPlaying.queueHeaderTextLead` (line 111)
- spacing 16: `Design.Space.xl` (line 115)
- padding 12: `Design.Space.l` (line 119)
- font 17.5: `Design.NowPlaying.queueFavoriteIcon` (line 127)
- size 32: `Design.Control.small` (line 132)
- size 32: `Design.Control.small` (line 132)
- padding 32: `Design.NowPlaying.queueHeaderSide` (line 157)
- spacing 13: `Design.NowPlaying.queueModePillGap` (line 191)
- padding 32: `Design.NowPlaying.queueHeaderSide` (line 216)
- padding 15: `Design.NowPlaying.queuePillsTop` (line 221)
- font 17: `Design.TextSize.body` (line 263)
- padding 106: `Design.NowPlaying.queueEmptyTextTop` (line 266)
- padding 20.3: `Design.NowPlaying.queueSubheadTop` (line 271)
- padding 79: `Design.NowPlaying.queueHeaderTop` (line 286)
- spacing 8: `Design.Space.m` (line 328)
- font 17: `Design.TextSize.body` (line 332)
- size 21: `Design.NowPlaying.queueSubheadHeight` (line 334)
- padding 33: `Design.NowPlaying.queueSubheadSide` (line 338)
- padding 33: `Design.NowPlaying.queueSubheadSide` (line 339)
- size 21: `Design.NowPlaying.queueSubheadHeight` (line 340)
- spacing 3: `Design.NowPlaying.iconGap` (line 347)
- font 12: `Design.TextSize.caption` (line 350)
- font 11: `Design.TextSize.caption2` (line 353)
- size 16: `Design.NowPlaying.queueTextLineHeight` (line 356)
- padding 20.3: `Design.NowPlaying.queueSubheadTop` (line 399)
- font 13: `Design.TextSize.footnote` (line 406)
- size 16: `Design.NowPlaying.queueTextLineHeight` (line 408)
- padding 33: `Design.NowPlaying.queueSubheadSide` (line 409)
- padding 5: `Design.NowPlaying.queueSourceTop` (line 410)
- padding 20.3: `Design.NowPlaying.queueSubheadTop` (line 458)
- font 17: `Design.TextSize.body` (line 467)
- padding 106: `Design.NowPlaying.queueEmptyTextTop` (line 470)
- padding 18.7: `Design.NowPlaying.upNextListTop` (line 485)
- size 71.67: `Design.NowPlaying.queueModePillWidth` (line 521)
- size 38: `Design.NowPlaying.queueModePillMaxHeight` (line 522)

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

- spacing 10: `Design.Space.ml` (line 403)
- spacing 3: `Design.NowPlaying.commentRowGap` (line 406)
- padding 7: `Design.NowPlaying.commentReplyVertical` (line 423)
- padding 9: `Design.NowPlaying.commentRowVertical` (line 423)
- corner 12: `Design.Corner.card` (line 425)
- corner 6: `Design.NowPlaying.songCommentRowPadding` (line 425)
- padding 40: `Design.NowPlaying.commentReplyIndent` (line 438)
- spacing 6: `Design.Space.s` (line 445)
- spacing 4: `Design.Space.xs` (line 451)
- spacing 6: `Design.Space.s` (line 459)
- spacing 3: `Design.NowPlaying.iconGap` (line 484)
- spacing 16: `Design.Space.xl` (line 520)
- padding 2: `Design.Space.xxs` (line 538)
- spacing 1: `Design.NowPlaying.commentLikeGap` (line 553)
- size 34: `Design.NowPlaying.commentLikeWidth` (line 564)
- size 40: `Design.NowPlaying.commentLikeHeight` (line 564)

**SongCommentTimeButton** (`NowPlaying/SongCommentsViews.swift`)

- spacing 4: `Design.Space.xs` (line 363)
- padding 12: `Design.Space.l` (line 376)
- size 32: `Design.Control.small` (line 377)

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

**View** (`NowPlaying/SongCommentsViews.swift`)

- padding 8: `Design.Space.m` (line 597)
- size 22: `Design.NowPlaying.commentBadgeHeight` (line 598)

**TrackInfoBody** (`NowPlaying/TrackInfoPopoverView.swift`)

- font 11: `Design.TextSize.caption2` (line 180)

**TrackInfoPopoverView** (`NowPlaying/TrackInfoPopoverView.swift`)

- size 350: `Design.NowPlaying.audioSpecsWidth` (line 63)
- size 480: `Design.NowPlaying.audioSpecsHeight` (line 63)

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
- size 56: `Design.NowPlaying.upNextRowHeight` (line 505)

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

**WaveformBars** (`NowPlaying/WaveformBars.swift`)

- other 2: `Design.NowPlaying.waveBarGap` (line 9)
- other 1.6: `Design.NowPlaying.waveBarMinWidth` (line 10)
- other 2.5: `Design.NowPlaying.waveBarMinHeight` (line 13)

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

- spacing 22: `Design.Onboarding.controlsSpacing` (line 410)
- padding 32: `Design.Page.messageSide` (line 416)
- padding 32: `Design.Onboarding.buttonSide` (line 420)
- padding 8: `Design.Space.m` (line 422)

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

- size 44: `Design.Onboarding.pressRippleSize` (line 317)
- size 44: `Design.Onboarding.pressRippleSize` (line 317)
- size 18: `Design.Onboarding.pressDotSize` (line 319)
- size 18: `Design.Onboarding.pressDotSize` (line 319)

**TourOverlay** (`Onboarding/Tour.swift`)

- corner 22: `Design.Onboarding.spotlightCorner` (line 245)
- spacing 14: `Design.Onboarding.tourCardStack` (line 260)
- font 26: `Design.Onboarding.tourIconSize` (line 262)
- size 56: `Design.Onboarding.tourIconTile` (line 263)
- size 56: `Design.Onboarding.tourIconTile` (line 263)
- spacing 6: `Design.Space.s` (line 265)
- spacing 6: `Design.Space.s` (line 273)
- padding 24: `Design.Space.xxxl` (line 282)
- size 340: `Design.Onboarding.tourCardMaxWidth` (line 283)
- padding 120: `Design.Onboarding.tourEdgeRoom` (line 290)
- padding 20: `Design.Page.side` (line 291)
- padding 62: `Design.Onboarding.tourTopRoom` (line 305)
- padding 20: `Design.Page.side` (line 306)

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

- spacing 8: `Design.Space.m` (line 78)
- size 40: `Design.QueueTab.queueFileTrashSide` (line 130)
- size 40: `Design.QueueTab.queueFileTrashSide` (line 130)

**QueueTabView** (`QueueTab/QueueTabView.swift`)

- padding 8: `Design.Space.m` (line 24)
- padding 60: `Design.Page.barRoom` (line 25)
- spacing 14: `Design.QueueTab.queueSectionGap` (line 54)
- spacing 28: `Design.QueueTab.queueStorageStatGap` (line 56)
- padding 40: `Design.QueueTab.queueTabViewLeadingPadding` (line 72)
- spacing 4: `Design.Space.xs` (line 129)
- spacing 4: `Design.Space.xs` (line 145)
- spacing 14: `Design.QueueTab.queueSectionGap` (line 168)
- spacing 12: `Design.Space.l` (line 170)
- spacing 4: `Design.Space.xs` (line 202)

### Search

13 values of its own (`Design.Search`).

**GenreCardGlass** (`Search/SearchView.swift`)

- corner 12: `Design.Corner.card` (line 1496)
- other 0.35: `Design.Search.genreGlassTint` (line 1499)

**SearchView** (`Search/SearchView.swift`)

- padding 2: `Design.Search.searchScopeInset` (line 77)
- padding 2: `Design.Search.searchScopeInset` (line 77)
- padding 20: `Design.Page.side` (line 93)
- padding 12: `Design.Search.searchBarSide` (line 111)
- spacing 7: `Design.Search.genreGridGap` (line 330)
- spacing 7: `Design.Search.genreGridGap` (line 330)
- spacing 2: `Design.Space.xxs` (line 340)
- font 13: `Design.TextSize.footnote` (line 342)
- font 11: `Design.Search.genreCountSize` (line 346)
- padding 8: `Design.Space.m` (line 350)
- size 62: `Design.Search.genreCardHeight` (line 351)
- corner 12: `Design.Corner.card` (line 353)
- spacing 9: `Design.Search.rowIconGap` (line 404)
- padding 4: `Design.Space.xs` (line 434)
- padding 8: `Design.Space.m` (line 864)
- spacing 12: `Design.Space.l` (line 895)
- spacing 2: `Design.Space.xxs` (line 898)
- padding 10: `Design.Space.ml` (line 908)
- spacing 9: `Design.Search.rowIconGap` (line 1018)
- font 17: `Design.Search.searchIconSize` (line 1020)
- size 16.3: `Design.Search.searchIconWidth` (line 1022)
- font 17: `Design.TextSize.body` (line 1029)
- size 52: `Design.Search.suggestionRowHeight` (line 1035)
- size 32: `Design.Control.small` (line 1077)
- size 44: `Design.Control.tap` (line 1077)
- spacing 12: `Design.Space.l` (line 1090)
- spacing 12: `Design.Space.l` (line 1092)
- size 32: `Design.Control.small` (line 1118)
- size 44: `Design.Control.tap` (line 1118)
- padding 10: `Design.Space.ml` (line 1120)
- spacing 12: `Design.Space.l` (line 1133)
- spacing 12: `Design.Space.l` (line 1151)
- size 32: `Design.Control.small` (line 1216)
- size 44: `Design.Control.tap` (line 1216)
- font 14: `Design.Search.chevronSize` (line 1430)
- spacing 2: `Design.Space.xxs` (line 1441)
- spacing 7: `Design.Search.featureTitleGap` (line 1442)
- font 15: `Design.TextSize.subheadline` (line 1443)
- font 12.6: `Design.Search.featureSubtitleSize` (line 1450)
- spacing 12: `Design.Space.l` (line 1468)
- padding 10: `Design.Space.ml` (line 1485)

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

- spacing 12: `Design.Space.l` (line 215)
- size 29: `Design.Settings.settingsIconTile` (line 219)
- size 29: `Design.Settings.settingsIconTile` (line 219)
- corner 7: `Design.Settings.settingsIconCorner` (line 220)

**DirectoryListingView** (`Settings/DirectoryListingView.swift`)

- spacing 12: `Design.Space.l` (line 28)
- other 20: `Design.Page.side` (line 49)

**ExportifyImportSheet** (`Settings/ExportifyImportView.swift`)

- padding 6: `Design.Space.s` (line 72)
- padding 12: `Design.Space.l` (line 78)
- padding 6: `Design.Space.s` (line 79)

**ImportServiceIcon** (`Settings/ImportLibraryView.swift`)

- other 29: `Design.Settings.settingsIconTile` (line 50)

**ImportServiceView** (`Settings/ImportLibraryView.swift`)

- spacing 8: `Design.Space.m` (line 79)

**ImportStatusSections** (`Settings/ImportLibraryView.swift`)

- spacing 2: `Design.Space.xxs` (line 222)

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

- spacing 8: `Design.Space.m` (line 96)
- size 34: `Design.Settings.trimVerdictWidth` (line 279)
- size 9: `Design.Settings.trimVerdictHeight` (line 279)

### Shared

43 values of its own (`Design.Shared`).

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

- constant 90: `Design.Shared.artworkBarPixels` (line 305)
- other 0.4: `Design.Shared.goneCoverOpacity` (line 306)
- constant 90: `Design.Shared.artworkBarPixels` (line 342)

**ArtworkView** (`Shared/ArtworkView.swift`)

- constant 254: `Design.Shared.albumHeaderArtSide` (line 173)
- other 0.4: `Design.Shared.goneCoverOpacity` (line 188)
- font 0.3: `Design.Shared.placeholderNoteShare` (line 263)
- font 0.3: `Design.Shared.placeholderNoteShare` (line 268)

**PictureShadow** (`Shared/ArtworkView.swift`)

- other 200: `Design.Shared.pictureShadowFrom` (line 137)
- other 0.45: `Design.Shared.pictureShadowOpacity` (line 140)
- other 16: `Design.Shared.pictureShadowRadius` (line 141)
- other 12: `Design.Shared.pictureShadowY` (line 141)

**View** (`Shared/ArtworkView.swift`)

- other 16: `Design.List.side` (line 114)

**BackroomWatermark** (`Shared/BackroomWatermark.swift`)

- other 1.5: `Design.Shared.watermarkTracking` (line 9)

**BottomStack** (`Shared/BottomStack.swift`)

- constant 8: `Design.Space.m` (line 71)
- constant 10: `Design.Space.ml` (line 121)
- other 16: `Design.Space.xl` (line 122)
- other 16: `Design.Space.xl` (line 122)
- other 16: `Design.Space.xl` (line 122)
- other 16: `Design.List.side` (line 126)
- other 16: `Design.List.side` (line 126)

**ExplicitBadge** (`Shared/ExplicitBadge.swift`)

- corner 2: `Design.Shared.explicitBadgeListCorner` (line 53)
- corner 3: `Design.Shared.explicitBadgeNowPlayingCorner` (line 63)

**HandIconSize** (`Shared/HandIconSize.swift`)

- constant 29.9: `Design.NowPlaying.transportSkipFont` (line 4)
- constant 49: `Design.NowPlaying.transportPauseFont` (line 4)
- constant 43.3: `Design.NowPlaying.transportPlayFont` (line 4)

**HandIcons** (`Shared/HandIcons.swift`)

- other 28: `Design.Shared.calmIconFrom` (line 14)

**InitialLetter** (`Shared/InitialLetter.swift`)

- other 0.42: `Design.Shared.initialLetterShare` (line 12)

**GlassRing** (`Shared/LoadingRingView.swift`)

- other 1: `Design.Shared.loadingRingRim` (line 37)
- other 1: `Design.Shared.loadingRingRim` (line 40)

**LoadingRingView** (`Shared/LoadingRingView.swift`)

- other 20: `Design.Shared.loadingRing` (line 4)
- other 0.18: `Design.Shared.loadingRingBand` (line 9)

**SongLoadingMark** (`Shared/LoadingRingView.swift`)

- other 0.6: `Design.Shared.loadingRingShare` (line 74)
- other 56: `Design.Shared.loadingRingLargest` (line 74)

**MessageBar** (`Shared/MessageBar.swift`)

- spacing 8: `Design.Space.m` (line 10)
- padding 16: `Design.Space.xl` (line 16)
- padding 6: `Design.Space.s` (line 17)
- padding 16: `Design.Space.xl` (line 17)
- size 44: `Design.Control.tap` (line 18)

**Picture** (`Shared/Picture.swift`)

- other 0.0459: `Design.Shared.pictureCornerShare` (line 21)
- other 0.2237: `Design.Shared.pictureCornerCap` (line 26)
- other 26: `Design.List.boxCorner` (line 26)
- other 0.2237: `Design.Shared.pictureCornerCap` (line 28)
- other 0.2237: `Design.Shared.pictureCornerCap` (line 32)
- other 26: `Design.List.boxCorner` (line 52)
- other 8: `Design.Shared.picturePadding` (line 56)
- other 44: `Design.Shared.picturePaddingSide` (line 56)
- other 8: `Design.Shared.picturePadding` (line 60)
- other 8: `Design.Shared.picturePadding` (line 60)
- other 44: `Design.Shared.picturePaddingSide` (line 60)

**CoverTint** (`Shared/PictureCardLooks.swift`)

- other 0.3: `Design.Card.libraryTileTint` (line 57)

**PictureCardLook** (`Shared/PictureCardLooks.swift`)

- other 22: `Design.Card.chipArt` (line 16)
- spacing 6: `Design.Space.s` (line 17)
- other 48: `Design.Card.libraryTileArt` (line 19)
- spacing 8: `Design.Space.m` (line 20)
- other 40: `Design.Social.repliedArt` (line 22)
- spacing 10: `Design.Space.ml` (line 23)
- spacing 1: `Design.Social.repliedCardGap` (line 23)
- other 36: `Design.Social.sentSongArt` (line 25)
- spacing 10: `Design.Space.ml` (line 26)
- spacing 1: `Design.Social.socialSentSongTextGap` (line 26)
- other 44: `Design.Card.rowArt` (line 28)
- spacing 2: `Design.Space.xxs` (line 29)
- spacing 12: `Design.Space.l` (line 29)
- other 44: `Design.Card.rowArt` (line 31)
- spacing 2: `Design.Space.xxs` (line 32)
- spacing 12: `Design.Space.l` (line 32)
- other 44: `Design.Card.rowArt` (line 34)
- spacing 2: `Design.Space.xxs` (line 35)
- spacing 12: `Design.Space.l` (line 35)
- other 60: `Design.Settings.accountAvatarSize` (line 37)
- spacing 2: `Design.Space.xxs` (line 38)
- spacing 14: `Design.Settings.accountGap` (line 38)
- other 64: `Design.Card.recapArt` (line 40)
- spacing 2: `Design.Space.xxs` (line 41)
- spacing 14: `Design.Social.coverTextGap` (line 41)
- other 22: `Design.Stats.graphCardCoverSize` (line 43)
- spacing 7: `Design.Stats.cardRowGap` (line 44)
- other 58: `Design.Social.songCodeCardCoverSide` (line 46)
- other 58: `Design.Social.codeFaceSide` (line 47)
- spacing 6: `Design.Space.s` (line 49)
- spacing 6: `Design.Space.s` (line 49)

**SheetBottomStack** (`Shared/SheetHeights.swift`)

- padding 10: `Design.Space.ml` (line 81)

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

- constant 28: `Design.Shared.slidingTitleEdgeFade` (line 433)

**ToastCard** (`Shared/Toast.swift`)

- spacing 12: `Design.Space.l` (line 130)
- other 8: `Design.Space.m` (line 141)
- padding 18: `Design.Shared.toastPadX` (line 149)
- padding 18: `Design.Shared.toastPadX` (line 150)
- padding 8: `Design.Shared.toastButtonInset` (line 150)
- padding 8: `Design.Shared.toastButtonInset` (line 151)
- padding 12: `Design.Shared.toastPadY` (line 151)

**ToastLayer** (`Shared/Toast.swift`)

- padding 8: `Design.Shared.toastGap` (line 116)
- padding 20: `Design.Page.side` (line 117)

**GlassField** (`Shared/ToolbarChrome.swift`)

- constant 44: `Design.Shared.glassFieldHeight` (line 224)
- constant 8: `Design.Space.m` (line 225)
- constant 3: `Design.Shared.listFirstBoxTop` (line 228)

**GlassFieldBox** (`Shared/ToolbarChrome.swift`)

- padding 16: `Design.Space.xl` (line 237)

**GlassSwitcher** (`Shared/ToolbarChrome.swift`)

- size 36: `Design.Shared.glassSwitcherOptionHeight` (line 274)
- padding 4: `Design.Space.xs` (line 286)
- size 36: `Design.Shared.glassSwitcherOptionHeight` (line 295)
- padding 4: `Design.Space.xs` (line 298)
- corner 22: `Design.Shared.glassSwitcherCorner` (line 301)

**TopBarGlyph** (`Shared/ToolbarChrome.swift`)

- size 22: `Design.Shared.topBarGlyphWidth` (line 196)
- size 21: `Design.Shared.topBarGlyphHeight` (line 196)
- size 30: `Design.Shared.topBarGlassSize` (line 198)
- size 30: `Design.Shared.topBarGlassSize` (line 198)
- size 30: `Design.Shared.topBarGlassSize` (line 201)
- size 30: `Design.Shared.topBarGlassSize` (line 201)

**TopBarSize** (`Shared/ToolbarChrome.swift`)

- constant 44: `Design.Control.tap` (line 86)
- constant 8: `Design.Space.m` (line 87)

**HalfWidthButtonRow** (`Shared/UniversalButton.swift`)

- size 8: `Design.Space.m` (line 253)

**UniversalButton** (`Shared/UniversalButton.swift`)

- constant 8: `Design.List.rowInset` (line 95)

**View** (`Shared/UniversalButton.swift`)

- padding 6: `Design.Space.s` (line 138)
- padding 6: `Design.Space.s` (line 138)
- spacing 8: `Design.Space.m` (line 155)

### Social

60 values of its own (`Design.Social`).

**SocialChatPage** (`Social/SocialChatPage.swift`)

- constant 72: `Design.Social.chatTimesWidth` (line 51)
- spacing 6: `Design.Space.s` (line 63)
- padding 12: `Design.Space.l` (line 68)
- padding 6: `Design.Space.s` (line 73)
- padding 12: `Design.Space.l` (line 77)

**SocialMessageRow** (`Social/SocialChatPage.swift`)

- corner 19: `Design.Social.chatBubbleCorner` (line 135)
- spacing 6: `Design.Space.s` (line 140)
- padding 14: `Design.Social.chatBubbleSide` (line 155)
- padding 9: `Design.Social.chatBubbleVertical` (line 156)
- padding 4: `Design.Social.socialMessageRowTrailingPadding` (line 177)

**SocialPersonTitle** (`Social/SocialChatPage.swift`)

- spacing 8: `Design.Space.m` (line 31)

**SocialInbox** (`Social/SocialInbox.swift`)

- padding 16: `Design.Space.xl` (line 45)
- padding 4: `Design.Space.xs` (line 46)
- spacing 2: `Design.Space.xxs` (line 48)
- padding 6: `Design.Space.s` (line 59)
- padding 16: `Design.Space.xl` (line 68)
- padding 4: `Design.Space.xs` (line 69)

**SocialReactionRow** (`Social/SocialInbox.swift`)

- constant 58: `Design.Social.reactionCover` (line 236)
- spacing 12: `Design.Space.l` (line 239)
- spacing 2: `Design.Space.xxs` (line 242)
- padding 8: `Design.Space.m` (line 256)

**SocialRecapCard** (`Social/SocialInbox.swift`)

- padding 6: `Design.Space.s` (line 228)

**SocialReplySheet** (`Social/SocialInbox.swift`)

- spacing 16: `Design.Space.xl` (line 126)
- spacing 18: `Design.Social.sectionGap` (line 147)
- other 200: `Design.Social.reactionSheetCover` (line 149)
- font 68: `Design.Social.reactionSheetStamp` (line 152)
- spacing 2: `Design.Space.xxs` (line 157)
- spacing 16: `Design.Space.xl` (line 161)
- font 48: `Design.Social.replyStamp` (line 164)
- padding 12: `Design.Space.l` (line 174)

**SocialPicturesOpen** (`Social/SocialPictureOpen.swift`)

- other 342: `Design.Social.pictureOpenSide` (line 69)

**SocialChartRow** (`Social/SocialProfile.swift`)

- spacing 12: `Design.Space.l` (line 700)
- spacing 2: `Design.Space.xxs` (line 701)
- size 30: `Design.Social.rankWidth` (line 705)
- other 52: `Design.Social.chartArt` (line 706)
- spacing 2: `Design.Space.xxs` (line 707)
- spacing 4: `Design.Social.facesCountGap` (line 711)
- other 26: `Design.Social.chartFace` (line 712)
- padding 6: `Design.Space.s` (line 719)

**SocialChips** (`Social/SocialProfile.swift`)

- spacing 6: `Design.Space.s` (line 869)
- other 10: `Design.Space.ml` (line 872)

**SocialFaces** (`Social/SocialProfile.swift`)

- spacing 0.3: `Design.Social.facesOverlap` (line 617)
- corner 1.5: `Design.Social.facesRing` (line 624)
- size 1.5: `Design.Social.facesRing` (line 625)
- size 1.5: `Design.Social.facesRing` (line 625)
- other 0.3: `Design.Social.facesOverlap` (line 626)

**SocialFindFriends** (`Social/SocialProfile.swift`)

- padding 2: `Design.Search.searchScopeInset` (line 118)
- other 2: `Design.Search.searchScopeInset` (line 119)
- spacing 12: `Design.Space.l` (line 192)
- spacing 12: `Design.Space.l` (line 194)
- other 56: `Design.Social.findFace` (line 195)
- spacing 2: `Design.Space.xxs` (line 196)
- padding 10: `Design.Space.ml` (line 209)

**SocialIcon** (`Social/SocialProfile.swift`)

- size 40: `Design.Social.iconButton` (line 31)
- size 40: `Design.Social.iconButton` (line 31)

**SocialListenersPage** (`Social/SocialProfile.swift`)

- spacing 18: `Design.Social.sectionGap` (line 823)
- spacing 8: `Design.Space.m` (line 824)
- padding 24: `Design.Space.xxxl` (line 834)
- spacing 12: `Design.Space.l` (line 841)
- padding 8: `Design.Space.m` (line 845)
- padding 3: `Design.Social.listenersRankVertical` (line 846)
- padding 12: `Design.Space.l` (line 848)
- spacing 6: `Design.Space.s` (line 851)

**SocialMoveLabel** (`Social/SocialProfile.swift`)

- spacing 2: `Design.Space.xxs` (line 737)

**SocialProfileHeader** (`Social/SocialProfile.swift`)

- spacing 12: `Design.Space.l` (line 64)
- other 84: `Design.Social.profileAvatar` (line 65)
- spacing 4: `Design.Space.xs` (line 67)

**SocialProfilePage** (`Social/SocialProfile.swift`)

- padding 12: `Design.Space.l` (line 458)
- padding 24: `Design.Space.xxxl` (line 475)
- spacing 6: `Design.Space.s` (line 500)
- other 20: `Design.Social.mutualFace` (line 501)

**SocialRank** (`Social/SocialProfile.swift`)

- font 15.33: `Design.Album.dividerNumberFontSize` (line 687)

**SocialSchoolArtistRow** (`Social/SocialProfile.swift`)

- spacing 12: `Design.Space.l` (line 752)
- spacing 12: `Design.Space.l` (line 754)
- size 30: `Design.Social.rankWidth` (line 756)
- other 52: `Design.Social.chartArt` (line 757)
- spacing 2: `Design.Space.xxs` (line 758)
- spacing 4: `Design.Space.xs` (line 760)
- other 16: `Design.Social.topListenerFace` (line 762)
- padding 6: `Design.Space.s` (line 782)

**SocialSchoolPage** (`Social/SocialProfile.swift`)

- padding 24: `Design.Space.xxxl` (line 650)

**SocialTop50Page** (`Social/SocialProfile.swift`)

- padding 6: `Design.Space.s` (line 795)
- padding 24: `Design.Space.xxxl` (line 796)

**SocialTopArtistsPage** (`Social/SocialProfile.swift`)

- padding 6: `Design.Space.s` (line 811)
- padding 24: `Design.Space.xxxl` (line 812)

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

- spacing 24: `Design.Space.xxxl` (line 84)
- spacing 6: `Design.Space.s` (line 93)

**SocialRecapPodium** (`Social/SocialRecapReveal.swift`)

- spacing 28: `Design.Social.podiumGap` (line 138)
- spacing 2: `Design.Space.xxs` (line 139)
- spacing 6: `Design.Space.s` (line 143)
- spacing 8: `Design.Space.m` (line 149)
- spacing 8: `Design.Space.m` (line 151)
- spacing 14: `Design.Social.podiumSignGap` (line 159)
- spacing 2: `Design.Space.xxs` (line 161)
- padding 14: `Design.Social.podiumSignInset` (line 167)
- corner 22: `Design.Social.podiumSignCorner` (line 168)
- spacing 4: `Design.Space.xs` (line 179)
- size 34: `Design.Social.podiumBadge` (line 185)
- size 34: `Design.Social.podiumBadge` (line 185)
- other 2.5: `Design.Social.podiumBadgeBorder` (line 187)
- padding 18: `Design.Social.podiumMedalBottom` (line 190)
- padding 64: `Design.Social.podiumDrop` (line 199)

**SocialRecapReveal** (`Social/SocialRecapReveal.swift`)

- spacing 12: `Design.Space.l` (line 55)
- padding 12: `Design.Space.l` (line 72)

**SocialRecapTracks** (`Social/SocialRecapReveal.swift`)

- spacing 18: `Design.Social.sectionGap` (line 115)
- spacing 14: `Design.Social.coverTextGap` (line 119)
- size 30: `Design.Social.rankWidth` (line 120)
- spacing 2: `Design.Space.xxs` (line 122)

**SocialFavoriteFourPage** (`Social/SocialSettings.swift`)

- spacing 12: `Design.Space.l` (line 164)
- spacing 2: `Design.Space.xxs` (line 166)

**SocialChatRow** (`Social/SocialView.swift`)

- spacing 12: `Design.Space.l` (line 295)
- spacing 2: `Design.Space.xxs` (line 298)
- padding 8: `Design.Space.m` (line 316)

**SocialFeed** (`Social/SocialView.swift`)

- padding 8: `Design.Space.m` (line 204)

**SocialInboxArrow** (`Social/SocialView.swift`)

- padding 20: `Design.Page.side` (line 236)

**SocialNotesRow** (`Social/SocialView.swift`)

- constant 84: `Design.Social.noteSide` (line 248)
- constant 32: `Design.Social.noteAvatar` (line 249)
- constant 10: `Design.Social.noteHang` (line 250)
- padding 2: `Design.Space.xxs` (line 261)
- corner 2: `Design.Space.xxs` (line 262)
- padding 4: `Design.Space.xs` (line 264)
- padding 8: `Design.Space.m` (line 286)

**View** (`Social/SocialView.swift`)

- spacing 8: `Design.Space.m` (line 328)
- padding 24: `Design.Space.xxxl` (line 333)

**BackroomShareTile** (`Social/SongShareSheet.swift`)

- spacing 7: `Design.Social.backroomShareTileGap` (line 198)
- size 76: `Design.Social.backroomShareTileMinHeight` (line 207)
- corner 22: `Design.Social.backroomShareTileCorner` (line 208)
- corner 22: `Design.Social.backroomShareTileCorner` (line 211)

**SocialSentSongCard** (`Social/SongShareSheet.swift`)

- size 24: `Design.Social.socialSentSongPlaySide` (line 271)
- size 24: `Design.Social.socialSentSongPlaySide` (line 271)
- size 200: `Design.Social.socialSentSongMaxWidth` (line 274)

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

24 values of its own (`Design.Stats`).

**RadioView** (`Stats/RadioView.swift`)

- spacing 11: `Design.Stats.historyRowGap` (line 202)
- spacing 4: `Design.Space.xs` (line 315)
- font 13: `Design.TextSize.footnote` (line 317)
- font 11: `Design.Stats.periodChevronSize` (line 320)
- padding 12: `Design.Stats.periodPillPadX` (line 323)
- size 32: `Design.Stats.periodPillHeight` (line 325)
- spacing 12: `Design.Space.l` (line 334)
- spacing 10: `Design.Space.ml` (line 335)
- padding 20: `Design.Page.side` (line 345)
- font 14: `Design.Stats.chevronSize` (line 352)
- size 44: `Design.Control.tap` (line 414)
- size 32: `Design.Stats.dotsCellWidth` (line 414)
- spacing 11: `Design.Stats.historyRowGap` (line 425)
- font 13: `Design.TextSize.footnote` (line 434)
- padding 40: `Design.Stats.connectHintSide` (line 438)
- padding 11: `Design.Stats.historyRowGap` (line 439)
- padding 8: `Design.Space.m` (line 442)
- padding 60: `Design.Page.barRoom` (line 443)
- padding 20: `Design.Page.side` (line 451)
- spacing 14: `Design.Stats.rankedPageGap` (line 460)
- padding 8: `Design.Space.m` (line 471)
- padding 60: `Design.Page.barRoom` (line 472)
- spacing 12: `Design.Space.l` (line 492)
- spacing 2: `Design.Space.xxs` (line 494)
- font 15: `Design.TextSize.subheadline` (line 496)
- font 12.6: `Design.Stats.keyRowSubtitle` (line 500)
- padding 10: `Design.Space.ml` (line 507)
- padding 20: `Design.Page.side` (line 511)
- spacing 14: `Design.Stats.rankedPageGap` (line 518)
- padding 8: `Design.Space.m` (line 529)
- padding 60: `Design.Page.barRoom` (line 530)
- padding 20: `Design.Page.side` (line 572)
- spacing 12: `Design.Space.l` (line 578)
- spacing 2: `Design.Space.xxs` (line 580)
- font 15: `Design.TextSize.subheadline` (line 582)
- font 12.6: `Design.Stats.keyRowSubtitle` (line 586)
- font 11: `Design.TextSize.caption2` (line 592)
- padding 10: `Design.Space.ml` (line 596)
- spacing 14: `Design.Stats.rankedPageGap` (line 603)
- padding 8: `Design.Space.m` (line 614)
- padding 60: `Design.Page.barRoom` (line 615)
- spacing 12: `Design.Space.l` (line 622)
- spacing 12: `Design.Space.l` (line 626)
- spacing 2: `Design.Space.xxs` (line 629)
- font 15: `Design.TextSize.subheadline` (line 631)
- font 12.6: `Design.Stats.keyRowSubtitle` (line 635)
- spacing 2: `Design.Space.xxs` (line 640)
- font 13: `Design.TextSize.footnote` (line 642)
- font 11: `Design.TextSize.caption2` (line 645)
- padding 10: `Design.Space.ml` (line 654)
- padding 20: `Design.Page.side` (line 655)
- spacing 12: `Design.Space.l` (line 677)
- spacing 12: `Design.Space.l` (line 681)
- spacing 2: `Design.Space.xxs` (line 684)
- font 15: `Design.TextSize.subheadline` (line 686)
- font 12.6: `Design.Stats.keyRowSubtitle` (line 690)
- font 11: `Design.TextSize.caption2` (line 698)
- padding 10: `Design.Space.ml` (line 707)
- padding 20: `Design.Page.side` (line 708)
- font 13: `Design.TextSize.footnote` (line 714)
- padding 20: `Design.Page.side` (line 716)

**StatsGraphView** (`Stats/StatsGraph.swift`)

- constant 110: `Design.Stats.graphBarsHeight` (line 17)
- constant 2: `Design.Stats.graphBarGap` (line 18)
- constant 186: `Design.Stats.graphCardWidth` (line 19)
- constant 10: `Design.Stats.graphCardGap` (line 21)
- constant 12: `Design.Stats.graphArrowSide` (line 22)
- spacing 6: `Design.Space.s` (line 49)
- font 28: `Design.TextSize.title` (line 55)
- corner 2: `Design.Stats.graphArrowCorner` (line 151)
- spacing 3: `Design.Stats.cardLineGap` (line 167)
- spacing 4: `Design.Space.xs` (line 168)
- font 13: `Design.TextSize.footnote` (line 170)
- font 11: `Design.TextSize.caption2` (line 173)
- padding 2: `Design.Space.xxs` (line 177)

**StatsPageDots** (`Stats/StatsPageDots.swift`)

- size 7: `Design.Stats.pageDotSize` (line 31)
- size 7: `Design.Stats.pageDotSize` (line 31)
- other 7: `Design.Stats.pageDotSize` (line 32)
- other 7: `Design.Stats.pageDotGap` (line 32)
- spacing 7: `Design.Stats.pageDotGap` (line 57)
- size 7: `Design.Stats.pageDotSize` (line 61)
- size 7: `Design.Stats.pageDotSize` (line 61)

### Trackers

18 values of its own (`Design.Trackers`).

**ArtistCatalogView** (`Trackers/ArtistCatalogView.swift`)

- spacing 10: `Design.Space.ml` (line 90)
- font 14: `Design.Trackers.loadingFont` (line 92)
- font 15: `Design.TextSize.subheadline` (line 98)
- padding 30: `Design.Trackers.failurePad` (line 101)
- spacing 8: `Design.Space.m` (line 111)
- font 12: `Design.TextSize.caption` (line 113)
- padding 12: `Design.Space.l` (line 116)
- padding 6: `Design.Space.s` (line 117)
- padding 8: `Design.Space.m` (line 119)
- font 15: `Design.TextSize.subheadline` (line 338)
- padding 20: `Design.Page.side` (line 340)
- padding 60: `Design.Page.barRoom` (line 343)
- other 320: `Design.Trackers.versionBannerArt` (line 395)
- padding 26: `Design.Trackers.versionBannerTop` (line 398)
- font 12: `Design.TextSize.caption` (line 415)
- padding 8: `Design.Space.m` (line 418)
- spacing 10: `Design.Space.ml` (line 436)
- font 12: `Design.TextSize.caption` (line 438)
- padding 10: `Design.Space.ml` (line 442)
- spacing 13: `Design.Trackers.trackRowGap` (line 452)
- font 16: `Design.TextSize.callout` (line 454)
- size 14: `Design.Trackers.trackNumberWidth` (line 456)
- font 17: `Design.TextSize.body` (line 458)
- font 12: `Design.TextSize.caption` (line 463)
- spacing 13: `Design.Trackers.trackRowGap` (line 549)
- spacing 13: `Design.Trackers.trackRowGap` (line 556)
- font 16: `Design.TextSize.callout` (line 558)
- size 14: `Design.Trackers.trackNumberWidth` (line 560)
- font 17: `Design.TextSize.body` (line 562)
- font 12: `Design.TextSize.caption` (line 567)
- padding 15.21: `Design.Trackers.trackRowInsetTop` (line 580)
- padding 15.43667: `Design.Trackers.trackRowInsetBottom` (line 581)
- padding 24: `Design.Trackers.trackRowInsetLeading` (line 582)
- padding 20: `Design.Page.side` (line 583)
- size 1: `Design.Line.hairline` (line 587)
- padding 51: `Design.Trackers.trackSeparatorLeading` (line 588)
- padding 20: `Design.Page.side` (line 589)

**EraDownloadConfirmView** (`Trackers/ArtistCatalogView.swift`)

- padding 15: `Design.Trackers.eraCoverTop` (line 674)
- padding 22: `Design.Trackers.eraTitleTop` (line 677)
- padding 20: `Design.Page.side` (line 678)
- font 20: `Design.TextSize.title3` (line 680)
- padding 14: `Design.Trackers.eraArtistTop` (line 684)
- padding 20: `Design.Page.side` (line 685)
- font 11: `Design.TextSize.caption2` (line 687)
- padding 13.7: `Design.Trackers.eraCountTop` (line 689)
- size 1: `Design.Line.hairline` (line 692)
- padding 20: `Design.Page.side` (line 693)
- padding 23: `Design.Trackers.eraRuleTop` (line 694)
- padding 8: `Design.Space.m` (line 695)
- padding 40: `Design.Trackers.scrollBottom` (line 703)
- spacing 13: `Design.Trackers.trackRowGap` (line 740)
- font 16: `Design.TextSize.callout` (line 742)
- size 14: `Design.Trackers.trackNumberWidth` (line 744)
- font 17: `Design.TextSize.body` (line 746)
- font 12: `Design.TextSize.caption` (line 751)
- padding 15.21: `Design.Trackers.trackRowInsetTop` (line 760)
- padding 15.43667: `Design.Trackers.trackRowInsetBottom` (line 761)
- padding 24: `Design.Trackers.trackRowInsetLeading` (line 762)
- padding 20: `Design.Page.side` (line 763)
- size 1: `Design.Line.hairline` (line 766)
- padding 51: `Design.Trackers.trackSeparatorLeading` (line 767)
- padding 20: `Design.Page.side` (line 768)

**HomeExploreView** (`Trackers/HomeExploreView.swift`)

- spacing 10: `Design.Space.ml` (line 39)
- font 14: `Design.Trackers.loadingFont` (line 41)
- font 15: `Design.TextSize.subheadline` (line 47)
- padding 30: `Design.Trackers.failurePad` (line 50)
- spacing 26: `Design.Trackers.exploreStackGap` (line 82)
- font 15: `Design.TextSize.subheadline` (line 84)
- padding 20: `Design.Page.side` (line 86)
- padding 15.67: `Design.Trackers.exploreSectionTop` (line 91)
- padding 40: `Design.Trackers.scrollBottom` (line 104)
- font 22: `Design.TextSize.title2` (line 115)
- padding 20: `Design.Page.side` (line 117)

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
