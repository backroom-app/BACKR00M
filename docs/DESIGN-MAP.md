# Design map

Every padding, spacing, corner radius, font size and frame size in the app screens, from `Backroom/Views/Shared/Design.swift`. Written by `scripts/design-map.py --write`; the gate fails when it is out of date. The Now Playing port and Chroma keep their own numbers.

548 values, 1462 uses.

## Shared values

### Page

| Name | Value | Uses | Screens |
|---|---|---|---|
| `Design.Page.side` | 20 | 80 | Album, Artist, History, Library, Lyrics, NowPlaying, Onboarding, QueueTab, Search, Settings, Shared, Social, Stats, Trackers |
| `Design.Page.messageSide` | 32 | 5 | Library, Onboarding |
| `Design.Page.sectionTop` | 26 | 9 | Artist, Library |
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
| `Design.Space.xs` | 4 | 47 | Album, Artist, Library, Lyrics, NowPlaying, Onboarding, QueueTab, Settings, Shared, Social, Stats |
| `Design.Space.s` | 6 | 62 | Album, Artist, Create, Library, NowPlaying, Onboarding, QueueTab, Settings, Shared, Social, Stats, Trackers |
| `Design.Space.m` | 8 | 82 | Album, Artist, Create, History, Library, Lyrics, NowPlaying, Onboarding, QueueTab, Search, Settings, Shared, Social, Stats, Trackers |
| `Design.Space.ml` | 10 | 42 | Album, Artist, Create, History, Library, NowPlaying, Onboarding, QueueTab, Search, Settings, Shared, Social, Stats, Trackers |
| `Design.Space.l` | 12 | 98 | Album, Artist, Create, History, Library, Lyrics, NowPlaying, Onboarding, QueueTab, Search, Settings, Shared, Social, Stats, Trackers |
| `Design.Space.xl` | 16 | 26 | Album, Create, Library, Lyrics, NowPlaying, Onboarding, QueueTab, Shared, Social |
| `Design.Space.xxl` | 20 | 4 | Artist, Social |
| `Design.Space.xxxl` | 24 | 20 | Create, Library, NowPlaying, Onboarding, Shared, Social |

### Corner

| Name | Value | Uses | Screens |
|---|---|---|---|
| `Design.Corner.small` | 6 | 3 | QueueTab, Settings |
| `Design.Corner.medium` | 8 | 5 | Album, Settings |
| `Design.Corner.large` | 10 | 7 | Library, NowPlaying, Trackers |
| `Design.Corner.card` | 12 | 11 | Create, Library, NowPlaying, Search, Social, Stats |

### TextSize

| Name | Value | Uses | Screens |
|---|---|---|---|
| `Design.TextSize.caption2` | 11 | 12 | Artist, Lyrics, NowPlaying, Stats, Trackers |
| `Design.TextSize.caption` | 12 | 23 | Album, Artist, Library, Lyrics, NowPlaying, Stats, Trackers |
| `Design.TextSize.footnote` | 13 | 29 | Album, Artist, Create, Library, Lyrics, NowPlaying, Search, Stats |
| `Design.TextSize.subheadline` | 15 | 16 | Album, Artist, Library, Lyrics, Search, Social, Stats, Trackers |
| `Design.TextSize.callout` | 16 | 9 | Album, Artist, Library, Trackers |
| `Design.TextSize.body` | 17 | 11 | Library, Lyrics, NowPlaying, Search, Trackers |
| `Design.TextSize.title3` | 20 | 3 | Album, Artist, Trackers |
| `Design.TextSize.title2` | 22 | 5 | Album, Artist, Trackers |
| `Design.TextSize.title` | 28 | 1 | Stats |
| `Design.TextSize.largeTitle` | 34 | 1 | Shared |

## By screen and view

### Album

92 values of its own (`Design.Album`).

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

- constant 48: `Design.Album.actionCircle` (line 231)
- constant 160: `Design.Album.actionPillWidth` (line 231)
- size 48: `Design.Album.actionWheelHeight` (line 250)
- size 48: `Design.Album.actionWheelHeight` (line 250)

**AlbumActionRow** (`Album/AlbumActionRow.swift`)

- spacing 14.33: `Design.Album.actionRowSpacing` (line 11)

**CircleActionButton** (`Album/AlbumActionRow.swift`)

- font 19: `Design.Album.actionCircleGlyph` (line 144)
- size 48: `Design.Album.actionCircle` (line 146)
- size 48: `Design.Album.actionCircle` (line 146)

**ListBoxGap** (`Album/AlbumActionRow.swift`)

- constant 10: `Design.List.boxGap` (line 111)

**WheelSlot** (`Album/AlbumActionRow.swift`)

- size 48: `Design.Album.actionCircle` (line 365)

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

- spacing 2.5: `Design.Album.songDuplicateSpacing` (line 516)
- padding 8.33: `Design.Album.albumScrollContentTop` (line 579)
- font 12: `Design.TextSize.caption` (line 806)
- size 44: `Design.Control.tap` (line 812)
- size 44: `Design.Control.tap` (line 812)
- size 44: `Design.Control.tap` (line 832)
- size 44: `Design.Control.tap` (line 840)
- padding 17.19: `Design.Album.headerDividerTop` (line 859)
- padding 5.66: `Design.Album.headerBottomPad` (line 863)
- padding 20: `Design.Page.side` (line 872)
- font 22: `Design.TextSize.title2` (line 885)
- font 22: `Design.TextSize.title2` (line 896)
- font 15.3: `Design.Album.songDuplicateBottomPadding` (line 896)
- padding 27.59: `Design.Album.headerTitleTop` (line 904)
- font 19.9: `Design.Album.headerArtistFont` (line 951)
- size 18: `Design.Album.headerArtistHeight` (line 955)
- padding 15.2: `Design.Album.headerArtistTop` (line 961)
- font 12: `Design.TextSize.caption` (line 985)
- size 8.5: `Design.Album.headerMetadataHeight` (line 988)
- padding 10.9: `Design.Album.headerMetadataTop` (line 989)
- size 10.33: `Design.Album.genreLineHeight` (line 1100)
- padding 9.97: `Design.Album.genreLineTop` (line 1105)
- padding 0.17: `Design.Album.genreLineBottom` (line 1106)
- spacing 14.33: `Design.Album.actionRowSpacing` (line 1126)
- padding 18.33: `Design.Album.actionsTop` (line 1145)
- padding 20: `Design.Page.side` (line 1146)
- corner 9: `Design.Album.headerArtCorner` (line 1206)
- corner 9: `Design.Album.headerArtCorner` (line 1230)
- corner 9: `Design.Album.headerArtCorner` (line 1233)
- corner 9: `Design.Album.headerArtCorner` (line 1241)
- spacing 8.67: `Design.Album.genreLineMetricsSpacing` (line 1297)
- spacing 8: `Design.Space.m` (line 1315)
- font 16: `Design.TextSize.callout` (line 1317)
- size 12.33: `Design.Album.discHeaderHeight` (line 1318)
- padding 20: `Design.Page.side` (line 1321)
- padding 19.87333: `Design.Album.discHeaderTop` (line 1326)
- padding 20.14: `Design.Album.discHeaderBottom` (line 1334)
- padding 22.3: `Design.Album.descriptionTop` (line 1561)
- padding 20: `Design.Page.side` (line 1562)
- size 1: `Design.Line.hairline` (line 1582)
- padding 20: `Design.Page.side` (line 1583)
- size 1: `Design.Line.hairline` (line 1673)
- spacing 10: `Design.Space.ml` (line 1694)
- font 20: `Design.TextSize.title3` (line 1696)
- padding 20: `Design.Page.side` (line 1698)
- spacing 12: `Design.Space.l` (line 1700)
- spacing 4: `Design.Space.xs` (line 1705)
- corner 8: `Design.Corner.medium` (line 1708)
- corner 8: `Design.Corner.medium` (line 1709)
- corner 8: `Design.Corner.medium` (line 1711)
- size 120: `Design.Album.relatedRailArtSide` (line 1713)
- size 120: `Design.Album.relatedRailArtSide` (line 1713)
- size 120: `Design.Album.relatedRailArtSide` (line 1716)
- size 120: `Design.Album.relatedRailArtSide` (line 1718)
- padding 20: `Design.Page.side` (line 1724)
- padding 8: `Design.Space.m` (line 1726)
- padding 18: `Design.Album.relatedRailTop` (line 1728)
- font 16: `Design.TextSize.callout` (line 1773)
- size 44: `Design.Control.tap` (line 1775)
- size 44: `Design.Control.tap` (line 1775)
- padding 12: `Design.Space.l` (line 1782)
- font 16: `Design.TextSize.callout` (line 1812)
- size 44: `Design.Control.tap` (line 1814)
- size 44: `Design.Control.tap` (line 1814)
- spacing 6: `Design.Space.s` (line 1815)
- font 16: `Design.TextSize.callout` (line 1817)
- padding 8: `Design.Space.m` (line 1824)
- padding 17: `Design.Album.relatedRowTop` (line 1825)
- padding 16: `Design.Space.xl` (line 1826)
- size 1: `Design.Line.hairline` (line 1842)

**GenreLineMetrics** (`Album/AlbumDetailView.swift`)

- constant 11.6: `Design.Album.genreLineFont` (line 1020)
- constant 3.66: `Design.Album.genreLineBadgeGap` (line 1049)
- constant 2.67: `Design.Album.genreLineLosslessGap` (line 1050)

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
- spacing 6: `Design.Space.s` (line 155)

**RowDownloadAccessory** (`Album/AlbumRowDownloads.swift`)

- spacing 6: `Design.Space.s` (line 245)
- font 13: `Design.TextSize.footnote` (line 248)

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
- corner 2: `Design.Album.dividerPlayingCorner` (line 78)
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

- constant 32: `Design.Control.small` (line 670)
- size 32: `Design.Control.small` (line 686)
- size 32: `Design.Control.small` (line 686)
- font 18: `Design.Album.downloadGlyphSize` (line 695)
- size 32: `Design.Control.small` (line 697)
- size 32: `Design.Control.small` (line 697)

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

- spacing 20: `Design.Space.xxl` (line 99)
- padding 20: `Design.Page.side` (line 104)
- padding 12: `Design.Space.l` (line 105)
- spacing 12: `Design.Space.l` (line 114)
- spacing 4: `Design.Space.xs` (line 135)
- size 155: `Design.Artist.cardWidth` (line 137)
- size 87: `Design.Artist.videoArtHeight` (line 137)
- corner 7: `Design.Artist.videoCorner` (line 139)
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

- spacing 12: `Design.Space.l` (line 225)
- other 160: `Design.Artist.avatarSide` (line 226)
- padding 20: `Design.Page.side` (line 236)
- padding 12: `Design.Artist.avatarTop` (line 237)
- size 44: `Design.Artist.logoHeight` (line 274)
- size 210: `Design.Artist.logoMaxWidth` (line 275)
- size 48: `Design.Artist.logoBoxHeight` (line 276)
- padding 22: `Design.Artist.heroTitleInset` (line 278)
- padding 14: `Design.Artist.heroTitleBottom` (line 279)
- font 26: `Design.Artist.heroNameSize` (line 283)
- padding 22: `Design.Artist.heroTitleInset` (line 285)
- padding 14: `Design.Artist.heroTitleBottom` (line 286)
- padding 20: `Design.Page.side` (line 292)
- padding 22: `Design.Artist.playButtonBottom` (line 293)
- size 390: `Design.Artist.heroHeight` (line 299)
- padding 60: `Design.Artist.heroTopBleed` (line 302)
- font 22: `Design.TextSize.title2` (line 310)
- padding 20: `Design.Page.side` (line 312)
- padding 26: `Design.Page.sectionTop` (line 313)
- padding 20: `Design.Page.side` (line 336)
- padding 26: `Design.Page.sectionTop` (line 337)
- padding 20: `Design.Page.side` (line 345)
- padding 26: `Design.Page.sectionTop` (line 346)
- spacing 8: `Design.Space.m` (line 350)
- font 22: `Design.TextSize.title2` (line 352)
- font 14: `Design.Artist.seeAllChevronSize` (line 355)
- spacing 12: `Design.Space.l` (line 367)
- spacing 2: `Design.Space.xxs` (line 369)
- font 12: `Design.TextSize.caption` (line 371)
- font 15: `Design.TextSize.subheadline` (line 374)
- padding 20: `Design.Page.side` (line 380)
- padding 18: `Design.Artist.latestReleaseTop` (line 381)
- spacing 12: `Design.Space.l` (line 421)
- spacing 2: `Design.Space.xxs` (line 424)
- spacing 7: `Design.Artist.songBadgeGap` (line 425)
- font 12: `Design.TextSize.caption` (line 430)
- size 32: `Design.Control.small` (line 441)
- size 44: `Design.Control.tap` (line 441)
- padding 4: `Design.Space.xs` (line 443)
- spacing 12: `Design.Space.l` (line 463)
- padding 20: `Design.Page.side` (line 469)
- padding 4: `Design.Space.xs` (line 470)
- spacing 12: `Design.Space.l` (line 487)
- padding 20: `Design.Page.side` (line 493)
- padding 4: `Design.Space.xs` (line 494)
- spacing 12: `Design.Space.l` (line 513)
- padding 20: `Design.Page.side` (line 524)
- padding 4: `Design.Space.xs` (line 525)
- spacing 12: `Design.Space.l` (line 619)
- padding 20: `Design.Page.side` (line 625)
- padding 4: `Design.Space.xs` (line 626)
- spacing 4: `Design.Space.xs` (line 636)
- other 155: `Design.Artist.cardWidth` (line 637)
- size 155: `Design.Artist.cardWidth` (line 642)
- spacing 12: `Design.Space.l` (line 666)
- padding 20: `Design.Page.side` (line 672)
- padding 4: `Design.Space.xs` (line 673)
- spacing 6: `Design.Space.s` (line 687)
- spacing 4: `Design.Space.xs` (line 727)
- spacing 6: `Design.Space.s` (line 730)
- font 12: `Design.TextSize.caption` (line 732)
- size 155: `Design.Artist.cardWidth` (line 737)
- font 11: `Design.TextSize.caption2` (line 740)
- spacing 12: `Design.Space.l` (line 760)
- padding 20: `Design.Page.side` (line 765)
- padding 4: `Design.Space.xs` (line 766)
- spacing 12: `Design.Space.l` (line 782)
- padding 20: `Design.Page.side` (line 787)
- padding 4: `Design.Space.xs` (line 788)
- spacing 4: `Design.Space.xs` (line 798)
- size 155: `Design.Artist.cardWidth` (line 800)
- size 87: `Design.Artist.videoArtHeight` (line 800)
- corner 7: `Design.Artist.videoCorner` (line 802)
- font 12: `Design.TextSize.caption` (line 804)
- size 155: `Design.Artist.cardWidth` (line 807)
- font 11: `Design.TextSize.caption2` (line 810)
- size 155: `Design.Artist.cardWidth` (line 813)
- spacing 4: `Design.Space.xs` (line 831)
- size 155: `Design.Artist.cardWidth` (line 833)
- size 87: `Design.Artist.videoArtHeight` (line 833)
- corner 7: `Design.Artist.videoCorner` (line 835)
- font 12: `Design.TextSize.caption` (line 837)
- size 155: `Design.Artist.cardWidth` (line 840)
- font 11: `Design.TextSize.caption2` (line 843)
- spacing 12: `Design.Space.l` (line 864)
- spacing 20: `Design.Space.xxl` (line 866)
- padding 20: `Design.Page.side` (line 871)
- padding 12: `Design.Space.l` (line 872)
- spacing 12: `Design.Space.l` (line 875)
- padding 20: `Design.Page.side` (line 880)
- padding 4: `Design.Space.xs` (line 881)
- spacing 8: `Design.Space.m` (line 901)
- other 99: `Design.Artist.circleCardWidth` (line 902)
- size 99: `Design.Artist.circleCardWidth` (line 907)
- spacing 8: `Design.Space.m` (line 923)
- font 20: `Design.TextSize.title3` (line 927)
- padding 20: `Design.Page.side` (line 934)
- padding 26: `Design.Page.sectionTop` (line 935)
- font 13: `Design.TextSize.footnote` (line 937)
- padding 20: `Design.Page.side` (line 940)
- size 26: `Design.Page.sectionTop` (line 944)
- spacing 2: `Design.Space.xxs` (line 981)
- font 12: `Design.TextSize.caption` (line 983)
- font 16: `Design.TextSize.callout` (line 986)
- padding 20: `Design.Page.side` (line 989)
- padding 12: `Design.Space.l` (line 990)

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

- spacing 8: `Design.Space.m` (line 564)
- padding 6: `Design.Space.s` (line 569)

**CreateDropsView** (`Create/CreateView.swift`)

- spacing 12: `Design.Space.l` (line 385)
- spacing 12: `Design.Space.l` (line 386)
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
- padding 18: `Design.Create.dropTileBottom` (line 475)
- font 13: `Design.TextSize.footnote` (line 484)
- padding 8: `Design.Space.m` (line 487)
- font 13: `Design.TextSize.footnote` (line 489)
- padding 2: `Design.Space.xxs` (line 492)
- padding 18: `Design.Create.dropTileBottom` (line 495)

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

32 values of its own (`Design.Library`).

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

- spacing 12: `Design.Space.l` (line 459)
- spacing 2: `Design.Space.xxs` (line 462)
- spacing 6: `Design.Space.s` (line 463)
- padding 4: `Design.Space.xs` (line 474)

**LibraryAlbumCell** (`Library/LibraryListsView.swift`)

- padding 7: `Design.Library.albumCellLabelTop` (line 403)

**LibraryAlbumLabels** (`Library/LibraryListsView.swift`)

- padding 2: `Design.Space.xxs` (line 424)

**LibraryAlbumsView** (`Library/LibraryListsView.swift`)

- padding 20: `Design.Page.side` (line 326)
- padding 12: `Design.Space.l` (line 327)
- padding 20: `Design.Page.side` (line 354)
- padding 12: `Design.Space.l` (line 355)

**LibraryArtistsView** (`Library/LibraryListsView.swift`)

- spacing 12: `Design.Space.l` (line 231)
- font 13: `Design.TextSize.footnote` (line 236)

**MediaGrid** (`Library/LibraryListsView.swift`)

- constant 12: `Design.Space.l` (line 5)

**LibraryView** (`Library/LibraryView.swift`)

- spacing 6: `Design.Space.s` (line 377)
- font 44: `Design.Library.emptyAlbumsIcon` (line 379)
- padding 8: `Design.Space.m` (line 381)
- spacing 14: `Design.Library.importButtonGap` (line 389)
- size 132: `Design.Library.emptyButtonWidth` (line 392)
- size 21: `Design.Library.emptyButtonHeight` (line 392)
- size 132: `Design.Library.emptyButtonWidth` (line 397)
- size 21: `Design.Library.emptyButtonHeight` (line 397)
- padding 18: `Design.Library.emptyButtonsTop` (line 402)
- padding 120: `Design.Library.emptyStateTop` (line 405)
- padding 32: `Design.Page.messageSide` (line 406)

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
- size 320: `Design.Library.eraCoverSide` (line 483)
- size 320: `Design.Library.eraCoverSide` (line 483)
- corner 10: `Design.Corner.large` (line 484)
- corner 10: `Design.Corner.large` (line 485)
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
- other 7: `Design.Stats.pageDotSize` (line 34)
- other 7: `Design.Stats.pageDotGap` (line 34)
- other 7: `Design.Stats.pageDotSize` (line 35)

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

- spacing 13: `Design.Library.addPlaylistRowGap` (line 398)
- other 48: `Design.Library.addPlaylistArt` (line 399)
- corner 5: `Design.Library.addPlaylistArtCorner` (line 400)
- spacing 2: `Design.Space.xxs` (line 401)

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

**NowPlayingPlacement** (`NowPlaying/NowPlayingPlacement.swift`)

- constant 8: `Design.Space.m` (line 4)
- other 28.18: `Design.NowPlaying.progressBarTop` (line 7)
- other 32: `Design.NowPlaying.queueHeaderSide` (line 10)
- other 72: `Design.NowPlaying.queueHeaderArt` (line 10)
- other 72: `Design.NowPlaying.queueHeaderArt` (line 11)
- other 79: `Design.NowPlaying.queueHeaderTop` (line 11)

**PlaybackBarRow** (`NowPlaying/NowPlayingProgressBars.swift`)

- constant 40: `Design.NowPlaying.commentWaveHeight` (line 219)
- constant 48: `Design.NowPlaying.commentWaveExpandedHeight` (line 220)
- constant 28.18: `Design.NowPlaying.progressBarTop` (line 221)
- constant 342: `Design.NowPlaying.progressBarSlotWidth` (line 222)
- constant 326: `Design.NowPlaying.progressBarWidth` (line 223)
- constant 40: `Design.NowPlaying.progressTimeColumn` (line 224)
- font 12: `Design.TextSize.caption` (line 284)
- size 14.133: `Design.NowPlaying.progressTimeHeight` (line 299)
- font 12: `Design.TextSize.caption` (line 302)
- size 14.133: `Design.NowPlaying.progressTimeHeight` (line 309)
- padding 5.73: `Design.NowPlaying.progressLabelTop` (line 317)

**ProgressBarView** (`NowPlaying/NowPlayingProgressBars.swift`)

- constant 1.5: `Design.NowPlaying.progressFillOverhang` (line 28)
- other 40: `Design.NowPlaying.progressBarViewWidth` (line 75)
- other 44: `Design.Control.tap` (line 116)
- other 26: `Design.NowPlaying.scrubCatcherReach` (line 116)
- other 5: `Design.NowPlaying.scrubSnapReach` (line 133)

**WaveformShape** (`NowPlaying/NowPlayingProgressBars.swift`)

- other 2: `Design.NowPlaying.waveBarGap` (line 394)
- other 2: `Design.NowPlaying.waveBarGap` (line 394)
- other 0.5: `Design.NowPlaying.waveBarPressedGap` (line 394)

**NowPlayingView** (`NowPlaying/NowPlayingView.swift`)

- constant 125: `Design.NowPlaying.commentsOpenDrop` (line 128)
- constant 18: `Design.NowPlaying.swipeTextGap` (line 295)
- font 29.9: `Design.NowPlaying.transportSkipFont` (line 332)
- size 39.7: `Design.NowPlaying.transportSkipWidth` (line 333)
- size 22.7: `Design.NowPlaying.transportSkipHeight` (line 333)
- padding 69.67: `Design.NowPlaying.transportPrevGap` (line 342)
- size 31.7: `Design.NowPlaying.playGlyphWidth` (line 349)
- size 35.7: `Design.NowPlaying.playGlyphHeight` (line 349)
- padding 69.66: `Design.NowPlaying.transportPlayGap` (line 372)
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
- size 249.33: `Design.NowPlaying.artSlotSide` (line 900)
- size 249.33: `Design.NowPlaying.artSlotSide` (line 900)
- size 249.33: `Design.NowPlaying.artSlotSide` (line 988)
- size 249.33: `Design.NowPlaying.artSlotSide` (line 988)
- padding 68.33: `Design.NowPlaying.artTop` (line 1114)
- size 325: `Design.NowPlaying.landscapeArtSide` (line 1191)
- size 325: `Design.NowPlaying.landscapeArtSide` (line 1191)
- padding 14.69: `Design.NowPlaying.landscapeBarBottom` (line 1216)
- padding 32.67: `Design.NowPlaying.landscapeColumnPad` (line 1220)
- padding 32.67: `Design.NowPlaying.landscapeColumnPad` (line 1221)
- padding 24: `Design.Space.xxxl` (line 1224)

**AccessoryCircle** (`NowPlaying/PlaybackMenuContent.swift`)

- constant 32: `Design.Control.small` (line 61)

**MenuSlidersView** (`NowPlaying/PlaybackMenuContent.swift`)

- font 13: `Design.TextSize.footnote` (line 359)
- font 13: `Design.TextSize.footnote` (line 394)

**PlayerDotMenuButton** (`NowPlaying/PlaybackMenuContent.swift`)

- size 32: `Design.Control.small` (line 241)
- size 32: `Design.Control.small` (line 241)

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
- padding 12.67: `Design.NowPlaying.queueHeaderTextLead` (line 112)
- spacing 16: `Design.Space.xl` (line 116)
- padding 12: `Design.Space.l` (line 120)
- font 17.5: `Design.NowPlaying.queueFavoriteIcon` (line 128)
- size 32: `Design.Control.small` (line 133)
- size 32: `Design.Control.small` (line 133)
- padding 32: `Design.NowPlaying.queueHeaderSide` (line 158)
- spacing 13: `Design.NowPlaying.queueModePillGap` (line 192)
- padding 32: `Design.NowPlaying.queueHeaderSide` (line 217)
- padding 15: `Design.NowPlaying.queuePillsTop` (line 222)
- font 17: `Design.TextSize.body` (line 264)
- padding 106: `Design.NowPlaying.queueEmptyTextTop` (line 267)
- padding 20.3: `Design.NowPlaying.queueSubheadTop` (line 272)
- padding 79: `Design.NowPlaying.queueHeaderTop` (line 287)
- spacing 8: `Design.Space.m` (line 329)
- font 17: `Design.TextSize.body` (line 333)
- size 21: `Design.NowPlaying.queueSubheadHeight` (line 335)
- padding 33: `Design.NowPlaying.queueSubheadSide` (line 339)
- padding 33: `Design.NowPlaying.queueSubheadSide` (line 340)
- size 21: `Design.NowPlaying.queueSubheadHeight` (line 341)
- spacing 3: `Design.NowPlaying.iconGap` (line 348)
- font 12: `Design.TextSize.caption` (line 351)
- font 11: `Design.TextSize.caption2` (line 354)
- size 16: `Design.NowPlaying.queueTextLineHeight` (line 357)
- padding 20.3: `Design.NowPlaying.queueSubheadTop` (line 400)
- font 13: `Design.TextSize.footnote` (line 407)
- size 16: `Design.NowPlaying.queueTextLineHeight` (line 409)
- padding 33: `Design.NowPlaying.queueSubheadSide` (line 410)
- padding 5: `Design.NowPlaying.queueSourceTop` (line 411)
- padding 20.3: `Design.NowPlaying.queueSubheadTop` (line 459)
- font 17: `Design.TextSize.body` (line 468)
- padding 106: `Design.NowPlaying.queueEmptyTextTop` (line 471)
- padding 18.7: `Design.NowPlaying.upNextListTop` (line 486)
- size 71.67: `Design.NowPlaying.queueModePillWidth` (line 522)
- size 38: `Design.NowPlaying.queueModePillMaxHeight` (line 523)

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
- spacing 2: `Design.Space.xxs` (line 896)
- padding 10: `Design.Space.ml` (line 906)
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

12 values of its own (`Design.Settings`).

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

**ArtworkManagerView** (`Settings/ArtworkManagerView.swift`)

- spacing 2: `Design.Space.xxs` (line 39)
- padding 10: `Design.Space.ml` (line 61)

**BackendSettingsView** (`Settings/BackendSettingsView.swift`)

- spacing 12: `Design.Space.l` (line 238)
- size 29: `Design.Settings.settingsIconTile` (line 242)
- size 29: `Design.Settings.settingsIconTile` (line 242)
- corner 7: `Design.Settings.settingsIconCorner` (line 243)

**SettingsAccountCard** (`Settings/BackendSettingsView.swift`)

- spacing 14: `Design.Settings.accountGap` (line 381)
- spacing 2: `Design.Space.xxs` (line 383)
- padding 6: `Design.Space.s` (line 404)
- other 60: `Design.Settings.accountAvatarSize` (line 434)
- size 60: `Design.Settings.accountAvatarSize` (line 439)
- size 60: `Design.Settings.accountAvatarSize` (line 439)
- font 28: `Design.Settings.accountPersonIcon` (line 442)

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
- constant 10: `Design.Space.ml` (line 121)
- other 16: `Design.Space.xl` (line 122)
- other 16: `Design.Space.xl` (line 122)
- other 16: `Design.Space.xl` (line 122)
- other 16: `Design.List.side` (line 126)
- other 16: `Design.List.side` (line 126)

**DotRingLoader** (`Shared/DotRing.swift`)

- other 20: `Design.Shared.loadingRing` (line 45)
- other 20: `Design.Shared.loadingRing` (line 50)
- other 3.5: `Design.Shared.loadingDot` (line 50)

**SongLoadingMark** (`Shared/DotRing.swift`)

- other 56: `Design.Shared.loadingRingLargest` (line 82)

**ExplicitBadge** (`Shared/ExplicitBadge.swift`)

- corner 2: `Design.Shared.explicitBadgeListCorner` (line 41)
- corner 3: `Design.Shared.explicitBadgeNowPlayingCorner` (line 51)

**InitialLetter** (`Shared/InitialLetter.swift`)

- other 0.42: `Design.Shared.initialLetterShare` (line 10)

**SheetBottomStack** (`Shared/SheetHeights.swift`)

- padding 10: `Design.Space.ml` (line 107)

**SongPages** (`Shared/SongPages.swift`)

- padding 20: `Design.Page.side` (line 20)
- padding 20: `Design.Page.side` (line 23)

**GridTile** (`Shared/StatsLook.swift`)

- spacing 6: `Design.Space.s` (line 165)
- spacing 4: `Design.Space.xs` (line 167)
- spacing 4: `Design.Space.xs` (line 182)
- padding 6: `Design.Space.s` (line 193)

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

- constant 28: `Design.Shared.slidingTitleEdgeFade` (line 423)

**View** (`Shared/Theme.swift`)

- padding 6: `Design.Shared.viewPadding` (line 65)
- padding 6: `Design.Shared.viewPadding` (line 74)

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

- constant 44: `Design.Shared.glassFieldHeight` (line 207)
- constant 8: `Design.Space.m` (line 208)
- constant 3: `Design.Shared.listFirstBoxTop` (line 211)

**GlassFieldBox** (`Shared/ToolbarChrome.swift`)

- padding 16: `Design.Space.xl` (line 220)

**GlassSwitcher** (`Shared/ToolbarChrome.swift`)

- size 36: `Design.Shared.glassSwitcherOptionHeight` (line 257)
- padding 4: `Design.Space.xs` (line 269)
- size 36: `Design.Shared.glassSwitcherOptionHeight` (line 278)
- padding 4: `Design.Space.xs` (line 281)
- corner 22: `Design.Shared.glassSwitcherCorner` (line 284)

**TopBarGlyph** (`Shared/ToolbarChrome.swift`)

- size 22: `Design.Shared.topBarGlyphWidth` (line 180)
- size 21: `Design.Shared.topBarGlyphHeight` (line 180)
- size 30: `Design.Shared.topBarGlassSize` (line 182)
- size 30: `Design.Shared.topBarGlassSize` (line 182)
- size 30: `Design.Shared.topBarGlassSize` (line 185)
- size 30: `Design.Shared.topBarGlassSize` (line 185)

**TopBarSize** (`Shared/ToolbarChrome.swift`)

- constant 44: `Design.Control.tap` (line 79)
- constant 8: `Design.Space.m` (line 80)

**UniversalButton** (`Shared/UniversalButton.swift`)

- constant 8: `Design.List.rowInset` (line 97)

**View** (`Shared/UniversalButton.swift`)

- padding 6: `Design.Space.s` (line 144)
- padding 6: `Design.Space.s` (line 144)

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

**SocialRepliedCard** (`Social/SocialChatPage.swift`)

- spacing 10: `Design.Space.ml` (line 190)
- other 40: `Design.Social.repliedArt` (line 191)
- other 8: `Design.Space.m` (line 192)
- other 19: `Design.Social.chatBubbleCorner` (line 192)
- other 40: `Design.Social.repliedArt` (line 192)
- spacing 1: `Design.Social.repliedCardGap` (line 193)
- padding 8: `Design.Space.m` (line 198)
- corner 19: `Design.Social.chatBubbleCorner` (line 199)

**SocialInbox** (`Social/SocialInbox.swift`)

- padding 16: `Design.Space.xl` (line 18)
- padding 4: `Design.Space.xs` (line 19)

**SocialReactionRow** (`Social/SocialInbox.swift`)

- constant 58: `Design.Social.reactionCover` (line 112)
- spacing 12: `Design.Space.l` (line 115)
- spacing 2: `Design.Space.xxs` (line 118)
- padding 8: `Design.Space.m` (line 133)

**SocialReactionSheet** (`Social/SocialInbox.swift`)

- spacing 20: `Design.Space.xxl` (line 40)
- other 200: `Design.Social.reactionSheetCover` (line 42)
- spacing 2: `Design.Space.xxs` (line 49)
- padding 12: `Design.Space.l` (line 57)

**SocialRecapCard** (`Social/SocialInbox.swift`)

- corner 24: `Design.Social.recapCorner` (line 81)
- spacing 14: `Design.Social.coverTextGap` (line 82)
- spacing 2: `Design.Space.xxs` (line 85)
- padding 14: `Design.Social.recapInset` (line 101)
- padding 6: `Design.Space.s` (line 105)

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
- spacing 6: `Design.Space.s` (line 872)
- padding 4: `Design.Space.xs` (line 876)
- padding 10: `Design.Space.ml` (line 877)
- padding 4: `Design.Space.xs` (line 878)

**SocialFaces** (`Social/SocialProfile.swift`)

- spacing 0.3: `Design.Social.facesOverlap` (line 615)
- size 1.5: `Design.Social.facesRing` (line 623)
- size 1.5: `Design.Social.facesRing` (line 623)
- other 0.3: `Design.Social.facesOverlap` (line 624)

**SocialFindFriends** (`Social/SocialProfile.swift`)

- padding 2: `Design.Search.searchScopeInset` (line 115)
- other 2: `Design.Search.searchScopeInset` (line 116)
- padding 12: `Design.Search.searchBarSide` (line 151)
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
- spacing 4: `Design.Space.xs` (line 66)

**SocialProfilePage** (`Social/SocialProfile.swift`)

- padding 12: `Design.Space.l` (line 458)
- padding 24: `Design.Space.xxxl` (line 475)
- spacing 6: `Design.Space.s` (line 498)
- other 20: `Design.Social.mutualFace` (line 499)

**SocialRank** (`Social/SocialProfile.swift`)

- other 15: `Design.TextSize.subheadline` (line 688)
- other 15.33: `Design.Album.dividerNumberFontSize` (line 688)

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

- padding 24: `Design.Space.xxxl` (line 648)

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

- padding 28: `Design.Social.codeExportInset` (line 125)

**BackroomCodeSheetBody** (`Social/SocialProfileCode.swift`)

- spacing 14: `Design.Social.codeSheetGap` (line 105)
- padding 4: `Design.Space.xs` (line 117)

**SocialLinkBar** (`Social/SocialProfileCode.swift`)

- spacing 7: `Design.Social.linkBarGap` (line 190)
- padding 14: `Design.Social.linkBarInset` (line 199)
- size 44: `Design.Control.tap` (line 200)

**SocialProfileCodeCard** (`Social/SocialProfileCode.swift`)

- constant 58: `Design.Social.codeFaceSide` (line 75)
- padding 6: `Design.Space.s` (line 80)

**SocialProfileCodeSheet** (`Social/SocialProfileCode.swift`)

- padding 24: `Design.Space.xxxl` (line 159)
- padding 12: `Design.Space.l` (line 160)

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

- spacing 12: `Design.Space.l` (line 274)
- spacing 2: `Design.Space.xxs` (line 277)
- padding 8: `Design.Space.m` (line 295)

**SocialFeed** (`Social/SocialView.swift`)

- padding 8: `Design.Space.m` (line 197)

**SocialNotesRow** (`Social/SocialView.swift`)

- constant 84: `Design.Social.noteSide` (line 227)
- constant 32: `Design.Social.noteAvatar` (line 228)
- constant 10: `Design.Social.noteHang` (line 229)
- padding 2: `Design.Space.xxs` (line 240)
- padding 4: `Design.Space.xs` (line 243)
- padding 8: `Design.Space.m` (line 265)

**SocialReplySheet** (`Social/SocialView.swift`)

- spacing 16: `Design.Space.xl` (line 324)
- spacing 18: `Design.Social.sectionGap` (line 343)
- spacing 6: `Design.Space.s` (line 344)
- spacing 12: `Design.Space.l` (line 350)
- spacing 2: `Design.Space.xxs` (line 352)
- spacing 16: `Design.Space.xl` (line 369)
- padding 24: `Design.Space.xxxl` (line 383)
- padding 10: `Design.Space.ml` (line 387)

**View** (`Social/SocialView.swift`)

- spacing 8: `Design.Space.m` (line 307)
- padding 24: `Design.Space.xxxl` (line 312)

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
- spacing 1: `Design.Social.socialSentSongTextGap` (line 278)
- size 30: `Design.Social.socialSentSongPlaySide` (line 285)
- size 30: `Design.Social.socialSentSongPlaySide` (line 285)
- padding 8: `Design.Space.m` (line 288)
- size 260: `Design.Social.socialSentSongMaxWidth` (line 289)
- corner 19: `Design.Social.socialSentSongCorner` (line 290)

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

- spacing 4: `Design.Space.xs` (line 307)
- font 13: `Design.TextSize.footnote` (line 309)
- font 11: `Design.Stats.periodChevronSize` (line 312)
- padding 12: `Design.Stats.periodPillPadX` (line 315)
- size 32: `Design.Stats.periodPillHeight` (line 317)
- spacing 12: `Design.Space.l` (line 332)
- spacing 28: `Design.Stats.headerStatGap` (line 334)
- spacing 10: `Design.Space.ml` (line 339)
- padding 20: `Design.Page.side` (line 349)
- font 14: `Design.Stats.chevronSize` (line 360)
- size 44: `Design.Control.tap` (line 421)
- size 32: `Design.Stats.dotsCellWidth` (line 421)
- spacing 11: `Design.Stats.historyRowGap` (line 432)
- font 13: `Design.TextSize.footnote` (line 441)
- padding 40: `Design.Stats.connectHintSide` (line 445)
- padding 11: `Design.Stats.historyRowGap` (line 446)
- padding 8: `Design.Space.m` (line 449)
- padding 60: `Design.Page.barRoom` (line 450)
- padding 20: `Design.Page.side` (line 458)
- spacing 14: `Design.Stats.rankedPageGap` (line 467)
- padding 8: `Design.Space.m` (line 481)
- padding 60: `Design.Page.barRoom` (line 482)
- spacing 12: `Design.Space.l` (line 502)
- spacing 2: `Design.Space.xxs` (line 504)
- font 15: `Design.TextSize.subheadline` (line 506)
- font 12.6: `Design.Stats.keyRowSubtitle` (line 510)
- padding 10: `Design.Space.ml` (line 517)
- padding 20: `Design.Page.side` (line 521)
- spacing 14: `Design.Stats.rankedPageGap` (line 528)
- padding 8: `Design.Space.m` (line 542)
- padding 60: `Design.Page.barRoom` (line 543)
- padding 20: `Design.Page.side` (line 585)
- spacing 12: `Design.Space.l` (line 591)
- spacing 2: `Design.Space.xxs` (line 593)
- font 15: `Design.TextSize.subheadline` (line 595)
- font 12.6: `Design.Stats.keyRowSubtitle` (line 599)
- font 11: `Design.TextSize.caption2` (line 605)
- padding 10: `Design.Space.ml` (line 609)
- spacing 14: `Design.Stats.rankedPageGap` (line 616)
- padding 8: `Design.Space.m` (line 630)
- padding 60: `Design.Page.barRoom` (line 631)
- spacing 12: `Design.Space.l` (line 638)
- spacing 12: `Design.Space.l` (line 642)
- spacing 2: `Design.Space.xxs` (line 645)
- font 15: `Design.TextSize.subheadline` (line 647)
- font 12.6: `Design.Stats.keyRowSubtitle` (line 651)
- spacing 2: `Design.Space.xxs` (line 656)
- font 13: `Design.TextSize.footnote` (line 658)
- font 11: `Design.TextSize.caption2` (line 661)
- padding 10: `Design.Space.ml` (line 670)
- padding 20: `Design.Page.side` (line 671)
- spacing 12: `Design.Space.l` (line 693)
- spacing 12: `Design.Space.l` (line 697)
- spacing 2: `Design.Space.xxs` (line 700)
- font 15: `Design.TextSize.subheadline` (line 702)
- font 12.6: `Design.Stats.keyRowSubtitle` (line 706)
- font 11: `Design.TextSize.caption2` (line 714)
- padding 10: `Design.Space.ml` (line 723)
- padding 20: `Design.Page.side` (line 724)
- font 13: `Design.TextSize.footnote` (line 730)
- padding 20: `Design.Page.side` (line 732)

**StatsGraphView** (`Stats/StatsGraph.swift`)

- constant 110: `Design.Stats.graphBarsHeight` (line 93)
- constant 2: `Design.Stats.graphBarGap` (line 94)
- constant 186: `Design.Stats.graphCardWidth` (line 95)
- constant 22: `Design.Stats.graphCardCoverSize` (line 96)
- constant 10: `Design.Stats.graphCardGap` (line 97)
- constant 12: `Design.Stats.graphArrowSide` (line 98)
- spacing 6: `Design.Space.s` (line 125)
- font 28: `Design.TextSize.title` (line 131)
- corner 2: `Design.Stats.graphArrowCorner` (line 225)
- corner 12: `Design.Corner.card` (line 234)
- spacing 3: `Design.Stats.cardLineGap` (line 241)
- spacing 4: `Design.Space.xs` (line 242)
- font 13: `Design.TextSize.footnote` (line 244)
- font 11: `Design.TextSize.caption2` (line 247)
- padding 2: `Design.Space.xxs` (line 251)
- spacing 7: `Design.Stats.cardRowGap` (line 253)
- font 12: `Design.TextSize.caption` (line 256)
- font 11: `Design.Stats.cardNoteFont` (line 261)
- padding 10: `Design.Space.ml` (line 266)
- padding 8: `Design.Space.m` (line 267)

**StatsPageDots** (`Stats/StatsPageDots.swift`)

- spacing 7: `Design.Stats.pageDotGap` (line 27)
- size 7: `Design.Stats.pageDotSize` (line 31)
- size 7: `Design.Stats.pageDotSize` (line 31)
- size 7: `Design.Stats.pageDotSize` (line 37)
- size 7: `Design.Stats.pageDotSize` (line 37)
- other 7: `Design.Stats.pageDotSize` (line 38)
- other 7: `Design.Stats.pageDotGap` (line 38)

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
- font 15: `Design.TextSize.subheadline` (line 348)
- padding 20: `Design.Page.side` (line 350)
- padding 60: `Design.Page.barRoom` (line 353)
- size 320: `Design.Trackers.versionBannerArt` (line 406)
- size 320: `Design.Trackers.versionBannerArt` (line 406)
- corner 10: `Design.Corner.large` (line 407)
- corner 10: `Design.Corner.large` (line 408)
- padding 26: `Design.Trackers.versionBannerTop` (line 411)
- font 12: `Design.TextSize.caption` (line 428)
- padding 8: `Design.Space.m` (line 431)
- spacing 10: `Design.Space.ml` (line 449)
- font 12: `Design.TextSize.caption` (line 451)
- padding 10: `Design.Space.ml` (line 455)
- spacing 13: `Design.Trackers.trackRowGap` (line 465)
- font 16: `Design.TextSize.callout` (line 467)
- size 14: `Design.Trackers.trackNumberWidth` (line 469)
- font 17: `Design.TextSize.body` (line 471)
- font 12: `Design.TextSize.caption` (line 476)
- spacing 13: `Design.Trackers.trackRowGap` (line 562)
- spacing 13: `Design.Trackers.trackRowGap` (line 569)
- font 16: `Design.TextSize.callout` (line 571)
- size 14: `Design.Trackers.trackNumberWidth` (line 573)
- font 17: `Design.TextSize.body` (line 575)
- font 12: `Design.TextSize.caption` (line 580)
- padding 15.21: `Design.Trackers.trackRowInsetTop` (line 593)
- padding 15.43667: `Design.Trackers.trackRowInsetBottom` (line 594)
- padding 24: `Design.Trackers.trackRowInsetLeading` (line 595)
- padding 20: `Design.Page.side` (line 596)
- size 1: `Design.Line.hairline` (line 600)
- padding 51: `Design.Trackers.trackSeparatorLeading` (line 601)
- padding 20: `Design.Page.side` (line 602)

**EraDownloadConfirmView** (`Trackers/ArtistCatalogView.swift`)

- corner 10: `Design.Corner.large` (line 686)
- corner 10: `Design.Corner.large` (line 687)
- padding 15: `Design.Trackers.eraCoverTop` (line 689)
- padding 22: `Design.Trackers.eraTitleTop` (line 692)
- padding 20: `Design.Page.side` (line 693)
- font 20: `Design.TextSize.title3` (line 695)
- padding 14: `Design.Trackers.eraArtistTop` (line 699)
- padding 20: `Design.Page.side` (line 700)
- font 11: `Design.TextSize.caption2` (line 702)
- padding 13.7: `Design.Trackers.eraCountTop` (line 704)
- size 1: `Design.Line.hairline` (line 707)
- padding 20: `Design.Page.side` (line 708)
- padding 23: `Design.Trackers.eraRuleTop` (line 709)
- padding 8: `Design.Space.m` (line 710)
- padding 40: `Design.Trackers.scrollBottom` (line 718)
- spacing 13: `Design.Trackers.trackRowGap` (line 755)
- font 16: `Design.TextSize.callout` (line 757)
- size 14: `Design.Trackers.trackNumberWidth` (line 759)
- font 17: `Design.TextSize.body` (line 761)
- font 12: `Design.TextSize.caption` (line 766)
- padding 15.21: `Design.Trackers.trackRowInsetTop` (line 775)
- padding 15.43667: `Design.Trackers.trackRowInsetBottom` (line 776)
- padding 24: `Design.Trackers.trackRowInsetLeading` (line 777)
- padding 20: `Design.Page.side` (line 778)
- size 1: `Design.Line.hairline` (line 781)
- padding 51: `Design.Trackers.trackSeparatorLeading` (line 782)
- padding 20: `Design.Page.side` (line 783)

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
