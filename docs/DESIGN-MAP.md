# Design map

Every padding, spacing, corner radius, font size and frame size in the app screens, from `Backroom/Core/Shared/Design.swift`. Written by `scripts/design-map.py --write`; the gate fails when it is out of date. The Now Playing port and Chroma keep their own numbers.

593 values, 1606 uses.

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
| `Design.Control.small` | 32 | 25 | Album, Artist, NowPlaying, Search |

### Line

| Name | Value | Uses | Screens |
|---|---|---|---|
| `Design.Line.hairline` | 1 | 8 | Album, Library, Trackers |

### Space

| Name | Value | Uses | Screens |
|---|---|---|---|
| `Design.Space.xxs` | 2 | 78 | Album, Artist, Create, History, Library, Lyrics, NowPlaying, QueueTab, Search, Settings, Shared, Social, Stats |
| `Design.Space.xs` | 4 | 53 | Album, Artist, Create, History, Library, Lyrics, NowPlaying, Onboarding, QueueTab, Search, Settings, Shared, Social, Stats |
| `Design.Space.s` | 6 | 71 | Album, Artist, Create, History, Library, NowPlaying, Onboarding, Settings, Shared, Social, Stats, Trackers |
| `Design.Space.m` | 8 | 94 | Album, Artist, Create, History, Library, Lyrics, NowPlaying, Onboarding, QueueTab, Search, Settings, Shared, Social, Stats, Trackers |
| `Design.Space.ml` | 10 | 40 | Album, Artist, Create, History, Library, NowPlaying, Onboarding, QueueTab, Search, Settings, Shared, Social, Stats, Trackers |
| `Design.Space.l` | 12 | 110 | Album, Artist, Create, History, Library, Lyrics, NowPlaying, Onboarding, QueueTab, Search, Settings, Shared, Social, Stats, Trackers |
| `Design.Space.xl` | 16 | 36 | Album, Create, History, Library, Lyrics, NowPlaying, Onboarding, QueueTab, Settings, Shared, Social |
| `Design.Space.xxl` | 20 | 3 | Artist, Social |
| `Design.Space.xxxl` | 24 | 21 | Create, Library, NowPlaying, Onboarding, Settings, Shared, Social |

### Corner

| Name | Value | Uses | Screens |
|---|---|---|---|
| `Design.Corner.small` | 6 | 0 | unused |
| `Design.Corner.medium` | 8 | 0 | unused |
| `Design.Corner.large` | 10 | 1 | NowPlaying |
| `Design.Corner.card` | 12 | 10 | Create, History, Library, NowPlaying, Search |

### TextSize

| Name | Value | Uses | Screens |
|---|---|---|---|
| `Design.TextSize.caption2` | 11 | 12 | Artist, Lyrics, NowPlaying, Stats, Trackers |
| `Design.TextSize.caption` | 12 | 24 | Album, Artist, Library, Lyrics, NowPlaying, Trackers |
| `Design.TextSize.footnote` | 13 | 28 | Album, Artist, Create, Library, Lyrics, NowPlaying, Search, Stats |
| `Design.TextSize.subheadline` | 15 | 15 | Album, Artist, Library, Lyrics, Search, Stats, Trackers |
| `Design.TextSize.callout` | 16 | 9 | Album, Artist, Library, Trackers |
| `Design.TextSize.body` | 17 | 11 | Library, Lyrics, NowPlaying, Search, Trackers |
| `Design.TextSize.title3` | 20 | 3 | Album, Artist, Trackers |
| `Design.TextSize.title2` | 22 | 6 | Album, Artist, NowPlaying, Trackers |
| `Design.TextSize.title` | 28 | 1 | Stats |
| `Design.TextSize.largeTitle` | 34 | 0 | unused |

## By screen and view

### Album

94 values of its own (`Design.Album`).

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

**AlbumDetailView** (`Album/AlbumDetailView+Artists.swift`)

- font 19.9: `Design.Album.headerArtistFont` (line 53)
- size 18: `Design.Album.headerArtistHeight` (line 57)
- padding 15.2: `Design.Album.headerArtistTop` (line 63)

**AlbumDetailView** (`Album/AlbumDetailView+Duplicates.swift`)

- font 12: `Design.TextSize.caption` (line 43)
- size 44: `Design.Control.tap` (line 49)
- size 44: `Design.Control.tap` (line 49)

**AlbumDetailView** (`Album/AlbumDetailView+Footer.swift`)

- padding 22.3: `Design.Album.descriptionTop` (line 18)
- padding 20: `Design.Page.side` (line 19)
- spacing 10: `Design.Space.ml` (line 35)
- font 20: `Design.TextSize.title3` (line 37)
- padding 20: `Design.Page.side` (line 39)
- spacing 12: `Design.Space.l` (line 41)
- spacing 4: `Design.Space.xs` (line 46)
- other 120: `Design.Album.relatedRailArtSide` (line 47)
- other 120: `Design.Album.relatedRailArtSide` (line 48)
- size 120: `Design.Album.relatedRailArtSide` (line 50)
- size 120: `Design.Album.relatedRailArtSide` (line 52)
- padding 20: `Design.Page.side` (line 58)
- padding 8: `Design.Space.m` (line 60)
- padding 18: `Design.Album.relatedRailTop` (line 62)

**AlbumDetailView** (`Album/AlbumDetailView+Header.swift`)

- size 44: `Design.Control.tap` (line 29)
- size 44: `Design.Control.tap` (line 37)
- other 120: `Design.Album.tallTitleBlock` (line 53)
- other 0.45: `Design.Album.tallScrimOpacity` (line 62)
- padding 12: `Design.Album.tallTitleBottom` (line 74)
- padding 8.33: `Design.Album.albumScrollContentTop` (line 77)
- padding 17.19: `Design.Album.headerDividerTop` (line 101)
- padding 5.66: `Design.Album.headerBottomPad` (line 105)
- padding 20: `Design.Page.side` (line 114)
- font 22: `Design.TextSize.title2` (line 121)
- font 22: `Design.TextSize.title2` (line 132)
- font 15.3: `Design.Album.songDuplicateBottomPadding` (line 132)
- padding 27.59: `Design.Album.headerTitleTop` (line 140)

**AlbumDetailView** (`Album/AlbumDetailView+LightPage.swift`)

- size 1: `Design.Line.hairline` (line 98)
- padding 20: `Design.Page.side` (line 99)
- padding 20: `Design.Page.side` (line 100)

**AlbumDetailView** (`Album/AlbumDetailView+Popular.swift`)

- font 16: `Design.TextSize.callout` (line 36)
- size 44: `Design.Control.tap` (line 38)
- size 44: `Design.Control.tap` (line 38)
- spacing 6: `Design.Space.s` (line 39)
- font 16: `Design.TextSize.callout` (line 41)
- padding 8: `Design.Space.m` (line 48)
- padding 17: `Design.Album.relatedRowTop` (line 49)
- padding 16: `Design.Space.xl` (line 50)
- size 1: `Design.Line.hairline` (line 66)

**AlbumDetailView** (`Album/AlbumDetailView+Row.swift`)

- other 12.5: `Design.Album.downloadedDisc` (line 111)
- other 6: `Design.Space.s` (line 111)

**AlbumDetailView** (`Album/AlbumDetailView+RowMenu.swift`)

- font 16: `Design.TextSize.callout` (line 134)
- size 44: `Design.Control.tap` (line 136)
- size 44: `Design.Control.tap` (line 136)
- padding 12: `Design.Space.l` (line 143)

**AlbumDetailView** (`Album/AlbumDetailView+Sections.swift`)

- spacing 8.67: `Design.Album.genreLineMetricsSpacing` (line 62)
- spacing 8: `Design.Space.m` (line 81)
- font 16: `Design.TextSize.callout` (line 83)
- size 12.33: `Design.Album.discHeaderHeight` (line 84)
- padding 20: `Design.Page.side` (line 87)
- padding 19.87333: `Design.Album.discHeaderTop` (line 92)
- padding 20.14: `Design.Album.discHeaderBottom` (line 100)

**AlbumDetailView** (`Album/AlbumDetailView+SongList.swift`)

- spacing 2.5: `Design.Album.songDuplicateSpacing` (line 40)
- padding 20: `Design.Page.side` (line 88)
- padding 22.3: `Design.Album.descriptionTop` (line 89)
- padding 8.33: `Design.Album.albumScrollContentTop` (line 111)
- padding 160: `Design.Album.listBottomRoom` (line 112)
- size 1: `Design.Line.hairline` (line 129)
- padding 20: `Design.Page.side` (line 130)

**AlbumDetailView** (`Album/AlbumDetailView+Subtitle.swift`)

- font 12: `Design.TextSize.caption` (line 11)
- size 8.5: `Design.Album.headerMetadataHeight` (line 14)
- padding 10.9: `Design.Album.headerMetadataTop` (line 15)
- size 10.33: `Design.Album.genreLineHeight` (line 126)
- padding 9.97: `Design.Album.genreLineTop` (line 131)
- padding 0.17: `Design.Album.genreLineBottom` (line 132)

**GenreLineMetrics** (`Album/AlbumDetailView+Subtitle.swift`)

- constant 11.6: `Design.Album.genreLineFont` (line 46)
- constant 3.66: `Design.Album.genreLineBadgeGap` (line 75)
- constant 2.67: `Design.Album.genreLineLosslessGap` (line 76)

**AlbumDetailView** (`Album/AlbumDetailView+Wheel.swift`)

- spacing 14.33: `Design.Album.actionRowSpacing` (line 30)
- padding 18.33: `Design.Album.actionsTop` (line 50)
- padding 20: `Design.Page.side` (line 51)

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

- corner 9: `Design.Album.coverEditPillCorner` (line 35)
- spacing 10: `Design.Space.ml` (line 39)
- padding 18: `Design.Album.coverEditPillPadX` (line 52)
- padding 11: `Design.Album.coverEditPillPadY` (line 53)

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

- other 48: `Design.Album.dockFlyerSide` (line 109)
- other 48: `Design.Album.dockFlyerSide` (line 109)
- other 160: `Design.Album.actionPillWidth` (line 110)
- other 48: `Design.Album.actionPillHeight` (line 110)
- spacing 6: `Design.Space.s` (line 119)

**RowDownloadAccessory** (`Album/AlbumRowDownloads.swift`)

- spacing 6: `Design.Space.s` (line 221)
- font 13: `Design.TextSize.footnote` (line 224)

**RowFavoriteMark** (`Album/AlbumRowDownloads.swift`)

- size 12.5: `Design.Album.downloadedDisc` (line 249)
- size 12.5: `Design.Album.downloadedDisc` (line 249)

**EqualizerBars** (`Album/AlbumSongRow.swift`)

- spacing 1: `Design.Album.equalizerBarGap` (line 292)
- corner 1: `Design.Album.equalizerBarCorner` (line 294)
- size 2: `Design.Album.equalizerBarWidth` (line 296)
- size 14: `Design.Album.equalizerWidth` (line 299)
- size 16: `Design.Album.equalizerHeight` (line 299)
- other 5: `Design.Album.equalizerRestHeight` (line 310)
- other 10.5: `Design.Album.equalizerStillHeight` (line 311)
- other 5: `Design.Album.equalizerRestHeight` (line 312)
- other 16: `Design.Album.equalizerHeight` (line 313)

**SongFooter** (`Album/AlbumSongRow.swift`)

- font 15.67: `Design.Album.songFooterFontSize` (line 323)
- size 11.33: `Design.Album.songFooterHeight` (line 325)
- padding 19.67: `Design.Album.songFooterTopPad` (line 328)
- padding 8: `Design.Space.m` (line 329)
- padding 21: `Design.Album.songFooterLeadingInset` (line 330)

**SongRow** (`Album/AlbumSongRow.swift`)

- other 1.55: `Design.Album.dividerActiveNumberTop` (line 42)
- other 0.1: `Design.Album.dividerNumberTop` (line 42)
- other 16.36: `Design.Album.dividerTopPadNoSubtitle` (line 47)
- other 14.2: `Design.Album.dividerTopPadSubtitle` (line 47)
- other 4.11: `Design.Album.dividerBottomPadNoSubtitle` (line 52)
- other 1.94: `Design.Album.dividerBottomPadSubtitle` (line 52)
- spacing 13: `Design.Album.dividerNumberGap` (line 74)
- font 15.33: `Design.Album.dividerNumberFontSize` (line 110)
- size 14: `Design.Album.dividerNumberWidth` (line 118)
- spacing 1.67: `Design.Album.dividerSubtitleGap` (line 124)
- spacing 5.66: `Design.Album.dividerBadgeGap` (line 127)
- font 16: `Design.Album.trackTitleFontSize` (line 159)
- font 13: `Design.TextSize.footnote` (line 200)
- padding 24: `Design.Album.dividerLeadingInset` (line 245)
- padding 20: `Design.Page.side` (line 246)
- padding 1: `Design.Line.hairline` (line 269)

**TrackTitleLabel** (`Album/AlbumSongRow.swift`)

- font 16: `Design.Album.trackTitleFontSize` (line 339)

**AlbumDownloadIcon** (`Album/LocalAlbumView.swift`)

- constant 32: `Design.Control.small` (line 666)
- size 32: `Design.Control.small` (line 681)
- size 32: `Design.Control.small` (line 681)
- font 18: `Design.Album.downloadGlyphSize` (line 690)
- size 32: `Design.Control.small` (line 692)
- size 32: `Design.Control.small` (line 692)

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

**OnlineArtistView** (`Artist/OnlineArtistView+About.swift`)

- spacing 8: `Design.Space.m` (line 12)
- font 20: `Design.TextSize.title3` (line 16)
- padding 20: `Design.Page.side` (line 23)
- padding 26: `Design.Page.sectionTop` (line 24)
- font 13: `Design.TextSize.footnote` (line 26)
- padding 20: `Design.Page.side` (line 30)
- size 26: `Design.Page.sectionTop` (line 34)
- spacing 2: `Design.Space.xxs` (line 81)
- font 12: `Design.TextSize.caption` (line 83)
- font 16: `Design.TextSize.callout` (line 86)
- padding 20: `Design.Page.side` (line 89)
- padding 12: `Design.Space.l` (line 90)

**OnlineArtistView** (`Artist/OnlineArtistView+Albums.swift`)

- spacing 12: `Design.Space.l` (line 13)
- padding 20: `Design.Page.side` (line 19)
- padding 4: `Design.Space.xs` (line 20)
- spacing 12: `Design.Space.l` (line 37)
- padding 20: `Design.Page.side` (line 43)
- padding 4: `Design.Space.xs` (line 44)
- spacing 12: `Design.Space.l` (line 63)
- padding 20: `Design.Page.side` (line 74)
- padding 4: `Design.Space.xs` (line 75)
- spacing 12: `Design.Space.l` (line 169)
- padding 20: `Design.Page.side` (line 175)
- padding 4: `Design.Space.xs` (line 176)
- spacing 4: `Design.Space.xs` (line 186)
- other 155: `Design.Artist.cardWidth` (line 187)
- size 155: `Design.Artist.cardWidth` (line 192)
- spacing 12: `Design.Space.l` (line 216)
- padding 20: `Design.Page.side` (line 222)
- padding 4: `Design.Space.xs` (line 223)
- spacing 6: `Design.Space.s` (line 237)
- spacing 4: `Design.Space.xs` (line 277)
- spacing 6: `Design.Space.s` (line 280)
- font 12: `Design.TextSize.caption` (line 282)
- size 155: `Design.Artist.cardWidth` (line 287)
- font 11: `Design.TextSize.caption2` (line 290)

**OnlineArtistView** (`Artist/OnlineArtistView+Header.swift`)

- spacing 12: `Design.Space.l` (line 27)
- other 160: `Design.Artist.avatarSide` (line 28)
- padding 20: `Design.Page.side` (line 38)
- padding 12: `Design.Artist.avatarTop` (line 39)
- size 44: `Design.Artist.logoHeight` (line 76)
- size 210: `Design.Artist.logoMaxWidth` (line 77)
- size 48: `Design.Artist.logoBoxHeight` (line 78)
- padding 22: `Design.Artist.heroTitleInset` (line 80)
- padding 14: `Design.Artist.heroTitleBottom` (line 81)
- font 26: `Design.Artist.heroNameSize` (line 85)
- padding 22: `Design.Artist.heroTitleInset` (line 87)
- padding 14: `Design.Artist.heroTitleBottom` (line 88)
- padding 20: `Design.Page.side` (line 94)
- padding 22: `Design.Artist.playButtonBottom` (line 95)
- size 390: `Design.Artist.heroHeight` (line 101)
- padding 60: `Design.Artist.heroTopBleed` (line 104)
- font 22: `Design.TextSize.title2` (line 112)
- padding 20: `Design.Page.side` (line 114)
- padding 26: `Design.Page.sectionTop` (line 115)
- padding 20: `Design.Page.side` (line 138)
- padding 26: `Design.Page.sectionTop` (line 139)
- padding 20: `Design.Page.side` (line 147)
- padding 26: `Design.Page.sectionTop` (line 148)
- spacing 8: `Design.Space.m` (line 152)
- font 22: `Design.TextSize.title2` (line 154)
- font 14: `Design.Artist.seeAllChevronSize` (line 157)

**OnlineArtistView** (`Artist/OnlineArtistView+Similar.swift`)

- spacing 12: `Design.Space.l` (line 15)
- spacing 20: `Design.Space.xxl` (line 17)
- padding 20: `Design.Page.side` (line 22)
- padding 12: `Design.Space.l` (line 23)
- spacing 12: `Design.Space.l` (line 26)
- padding 20: `Design.Page.side` (line 31)
- padding 4: `Design.Space.xs` (line 32)
- spacing 8: `Design.Space.m` (line 52)
- other 99: `Design.Artist.circleCardWidth` (line 53)
- size 99: `Design.Artist.circleCardWidth` (line 58)

**OnlineArtistView** (`Artist/OnlineArtistView+TopSongs.swift`)

- spacing 12: `Design.Space.l` (line 10)
- spacing 2: `Design.Space.xxs` (line 12)
- font 12: `Design.TextSize.caption` (line 14)
- font 15: `Design.TextSize.subheadline` (line 17)
- padding 20: `Design.Page.side` (line 23)
- padding 18: `Design.Artist.latestReleaseTop` (line 24)
- spacing 12: `Design.Space.l` (line 67)
- spacing 2: `Design.Space.xxs` (line 70)
- spacing 7: `Design.Artist.songBadgeGap` (line 71)
- font 12: `Design.TextSize.caption` (line 76)
- size 32: `Design.Control.small` (line 87)
- size 44: `Design.Control.tap` (line 87)
- padding 4: `Design.Space.xs` (line 89)

**OnlineArtistView** (`Artist/OnlineArtistView+Videos.swift`)

- spacing 12: `Design.Space.l` (line 17)
- padding 20: `Design.Page.side` (line 22)
- padding 4: `Design.Space.xs` (line 23)
- spacing 12: `Design.Space.l` (line 39)
- padding 20: `Design.Page.side` (line 44)
- padding 4: `Design.Space.xs` (line 45)
- spacing 4: `Design.Space.xs` (line 55)
- other 155: `Design.Artist.cardWidth` (line 56)
- other 155: `Design.Artist.cardWidth` (line 57)
- other 87: `Design.Artist.videoArtHeight` (line 57)
- font 12: `Design.TextSize.caption` (line 59)
- size 155: `Design.Artist.cardWidth` (line 62)
- font 11: `Design.TextSize.caption2` (line 65)
- size 155: `Design.Artist.cardWidth` (line 68)
- spacing 4: `Design.Space.xs` (line 88)
- other 155: `Design.Artist.cardWidth` (line 89)
- other 155: `Design.Artist.cardWidth` (line 90)
- other 87: `Design.Artist.videoArtHeight` (line 90)
- font 12: `Design.TextSize.caption` (line 92)
- size 155: `Design.Artist.cardWidth` (line 95)
- font 11: `Design.TextSize.caption2` (line 98)

### Create

13 values of its own (`Design.Create`).

**ArtMarquee** (`Create/CreateView.swift`)

- constant 96: `Design.Create.artMarqueeSide` (line 458)
- constant 10: `Design.Space.ml` (line 459)

**CodeSheet** (`Create/CreateView.swift`)

- spacing 16: `Design.Space.xl` (line 399)
- spacing 8: `Design.Space.m` (line 414)
- size 52: `Design.Create.codeBoxHeight` (line 419)
- corner 12: `Design.Corner.card` (line 420)
- corner 12: `Design.Corner.card` (line 421)
- padding 24: `Design.Space.xxxl` (line 442)

**CreateBottomButtons** (`Create/CreateView.swift`)

- spacing 8: `Design.Space.m` (line 819)

**CreateDropView** (`Create/CreateView.swift`)

- spacing 8: `Design.Space.m` (line 709)
- padding 6: `Design.Space.s` (line 714)

**CreateDropsView** (`Create/CreateView.swift`)

- spacing 12: `Design.Space.l` (line 534)
- spacing 12: `Design.Space.l` (line 535)
- spacing 18: `Design.Create.dropTileBottom` (line 540)
- padding 21.33: `Design.Create.dropsSide` (line 548)
- padding 18.33: `Design.Create.dropsTop` (line 549)
- other 169: `Design.Create.dropTileSize` (line 627)
- other 169: `Design.Create.dropTileSize` (line 628)
- font 13: `Design.TextSize.footnote` (line 630)
- padding 8: `Design.Space.m` (line 633)
- font 13: `Design.TextSize.footnote` (line 635)
- padding 2: `Design.Space.xxs` (line 638)

**CreateSignInView** (`Create/CreateView.swift`)

- spacing 7: `Design.Create.signInGap` (line 86)
- padding 7: `Design.Create.signInTextBottom` (line 93)
- padding 6: `Design.Space.s` (line 118)
- padding 21: `Design.Create.cardPadding` (line 122)
- padding 21: `Design.Create.cardPadding` (line 124)
- spacing 10: `Design.Space.ml` (line 149)
- size 16: `Design.Create.sendArrowSize` (line 162)
- size 16: `Design.Create.sendArrowSize` (line 162)
- size 16: `Design.Space.xl` (line 178)
- size 16: `Design.Space.xl` (line 178)
- size 50: `Design.Create.pillHeight` (line 178)
- size 50: `Design.Create.pillHeight` (line 178)
- spacing 4: `Design.Space.xs` (line 247)
- padding 20: `Design.Create.pillLeading` (line 265)
- padding 7: `Design.Create.pillTrailing` (line 266)
- size 50: `Design.Create.pillHeight` (line 267)

**EditDropSheet** (`Create/CreateView.swift`)

- spacing 8: `Design.Space.m` (line 793)

**PlaceholderArt** (`Create/CreateView.swift`)

- corner 12: `Design.Corner.card` (line 511)

**NewPasswordSheet** (`Create/NewPasswordSheet.swift`)

- spacing 16: `Design.Space.xl` (line 13)
- size 16: `Design.Space.xl` (line 38)
- size 16: `Design.Space.xl` (line 38)
- size 50: `Design.Create.pillHeight` (line 38)
- size 50: `Design.Create.pillHeight` (line 38)
- padding 20: `Design.Create.pillLeading` (line 44)
- padding 7: `Design.Create.pillTrailing` (line 45)
- size 50: `Design.Create.pillHeight` (line 46)
- spacing 4: `Design.Space.xs` (line 48)
- padding 24: `Design.Space.xxxl` (line 63)

### History

**HistoryMapBar** (`History/HistoryMapPieces.swift`)

- spacing 8: `Design.Space.m` (line 119)
- spacing 4: `Design.Space.xs` (line 129)
- other 267.3: `Design.Map.barKnobRestShare` (line 134)
- other 17.3333: `Design.Map.barKnobSlot` (line 136)
- size 4: `Design.Space.xs` (line 140)
- size 17.3333: `Design.Map.barKnobSlot` (line 140)
- size 16: `Design.Map.barMarkRow` (line 140)
- padding 16: `Design.Space.xl` (line 158)
- corner 26: `Design.Map.barCorner` (line 159)
- other 16: `Design.Map.barMarkRow` (line 181)
- other 6: `Design.Map.barMarkHeight` (line 181)
- size 6: `Design.Map.barMarkHeight` (line 186)
- other 6: `Design.Map.barMarkHeight` (line 187)
- size 3: `Design.Map.speedingTickWidth` (line 194)
- size 8: `Design.Map.speedingTickHeight` (line 194)
- other 8: `Design.Map.speedingTickHeight` (line 195)
- size 16: `Design.Map.barMarkRow` (line 199)

**HistoryMapBubble** (`History/HistoryMapPieces.swift`)

- size 8: `Design.Map.bubbleArrow` (line 65)
- size 8: `Design.Map.bubbleArrow` (line 65)
- size 8: `Design.Map.bubbleArrow` (line 82)
- size 8: `Design.Map.bubbleArrow` (line 82)

**HistoryMapSpeedTicks** (`History/HistoryMapPieces.swift`)

- other 6: `Design.Map.speedingTickGap` (line 306)
- other 12: `Design.Map.speedingTickLength` (line 307)
- other 3: `Design.Map.speedingTickWidth` (line 317)

**HistoryMapSpeedingCallout** (`History/HistoryMapPieces.swift`)

- spacing 2: `Design.Space.xxs` (line 208)
- padding 12: `Design.Space.l` (line 219)
- padding 8: `Design.Space.m` (line 220)
- corner 12: `Design.Corner.card` (line 221)
- padding 8: `Design.Space.m` (line 222)

**NetworkActivityView** (`History/HistoryMapPieces.swift`)

- spacing 2: `Design.Space.xxs` (line 242)
- spacing 2: `Design.Space.xxs` (line 249)
- spacing 2: `Design.Space.xxs` (line 265)

**HistoryMapView** (`History/HistoryMapView.swift`)

- other 5: `Design.Map.lineWidth` (line 62)
- other 44: `Design.Map.tapReach` (line 192)
- other 44: `Design.Map.tapReach` (line 192)

**HistorySessionPlays** (`History/HistorySessionPlays.swift`)

- spacing 11: `Design.Stats.historyRowGap` (line 37)
- padding 20: `Design.Page.side` (line 39)
- padding 20: `Design.Page.side` (line 44)
- padding 20: `Design.Page.side` (line 86)
- padding 12: `Design.Space.l` (line 87)
- padding 6: `Design.Space.s` (line 88)
- padding 12: `Design.Space.l` (line 92)
- spacing 12: `Design.Space.l` (line 102)
- spacing 12: `Design.Space.l` (line 110)
- other 56: `Design.Stats.sessionArt` (line 112)
- other 56: `Design.Stats.sessionArt` (line 114)
- spacing 2: `Design.Space.xxs` (line 115)
- other 8: `Design.Space.m` (line 137)
- size 44: `Design.Control.tap` (line 150)
- size 44: `Design.Control.tap` (line 150)
- padding 6: `Design.Space.s` (line 156)
- padding 20: `Design.Page.side` (line 157)

**SessionDetailView** (`History/SessionDetailView.swift`)

- spacing 10: `Design.Space.ml` (line 105)
- padding 10: `Design.Space.ml` (line 117)
- padding 20: `Design.Page.side` (line 117)
- padding 20: `Design.Page.side` (line 117)

**SessionFilters** (`History/SessionsHeader.swift`)

- spacing 8: `Design.Space.m` (line 14)

### Library

32 values of its own (`Design.Library`).

**FavoritesView** (`Library/FavoritesView.swift`)

- spacing 10: `Design.Space.ml` (line 20)
- font 34: `Design.Library.favoritesEmptyIcon` (line 22)
- font 15: `Design.TextSize.subheadline` (line 25)
- font 13: `Design.TextSize.footnote` (line 28)
- padding 40: `Design.Library.favoritesEmptyInset` (line 33)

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

- spacing 6: `Design.Space.s` (line 396)
- font 44: `Design.Library.emptyAlbumsIcon` (line 398)
- padding 8: `Design.Space.m` (line 400)
- spacing 14: `Design.Library.importButtonGap` (line 408)
- spacing 14: `Design.Library.importButtonGap` (line 409)
- size 146: `Design.Library.emptyButtonWidth` (line 412)
- size 21: `Design.Library.emptyButtonHeight` (line 412)
- size 146: `Design.Library.emptyButtonWidth` (line 417)
- size 21: `Design.Library.emptyButtonHeight` (line 417)
- size 21: `Design.Library.emptyButtonHeight` (line 423)
- other 21: `Design.Library.emptyButtonHeight` (line 424)
- padding 18: `Design.Library.emptyButtonsTop` (line 429)
- padding 120: `Design.Library.emptyStateTop` (line 432)
- padding 32: `Design.Page.messageSide` (line 433)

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

- spacing 13: `Design.Library.addPlaylistRowGap` (line 376)
- other 48: `Design.Library.addPlaylistArt` (line 377)
- spacing 2: `Design.Space.xxs` (line 378)
- spacing 13: `Design.Library.addPlaylistRowGap` (line 406)
- other 48: `Design.Library.addPlaylistArt` (line 407)
- spacing 2: `Design.Space.xxs` (line 408)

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

- size 130: `Design.Lyrics.attachLyricsEditorMinHeight` (line 51)
- font 13: `Design.TextSize.footnote` (line 52)
- font 13: `Design.TextSize.footnote` (line 56)
- padding 8: `Design.Space.m` (line 58)
- padding 4: `Design.Space.xs` (line 59)
- spacing 8: `Design.Space.m` (line 66)
- spacing 4: `Design.Space.xs` (line 113)

**LyricsPane** (`Lyrics/LyricsPane.swift`)

- spacing 12: `Design.Space.l` (line 103)
- padding 20.3: `Design.Lyrics.lyricsSubheadTop` (line 113)
- spacing 2: `Design.Space.xxs` (line 213)
- font 13: `Design.TextSize.footnote` (line 215)
- font 11: `Design.TextSize.caption2` (line 218)
- size 21: `Design.Lyrics.lyricsOffsetButtonHeight` (line 223)
- padding 18.7: `Design.Lyrics.lyricsLinesTop` (line 314)
- padding 80: `Design.Lyrics.lyricsLinesBottom` (line 315)
- padding 33: `Design.Lyrics.lyricsSideInset` (line 316)
- padding 33: `Design.Lyrics.lyricsSideInset` (line 317)
- size 338: `Design.Lyrics.lyricsSlotHeight` (line 327)
- size 1: `Design.Lyrics.lyricsAnchorSide` (line 345)
- size 1: `Design.Lyrics.lyricsAnchorSide` (line 345)
- spacing 12: `Design.Space.l` (line 348)
- spacing 14: `Design.Lyrics.lyricsEmptyGap` (line 381)
- font 14: `Design.Lyrics.lyricsAttachLabelSize` (line 388)
- padding 16: `Design.Space.xl` (line 390)
- padding 9: `Design.Lyrics.lyricsAttachPadY` (line 391)
- spacing 2: `Design.Space.xxs` (line 418)
- font 30: `Design.Lyrics.lyricsLineFontSize` (line 430)
- font 15: `Design.TextSize.subheadline` (line 436)
- padding 2: `Design.Space.xxs` (line 442)
- spacing 8: `Design.Space.m` (line 530)
- font 17: `Design.TextSize.body` (line 532)
- size 21: `Design.Lyrics.lyricsSubheadHeight` (line 534)
- padding 33: `Design.Lyrics.lyricsSideInset` (line 538)
- size 21: `Design.Lyrics.lyricsSubheadHeight` (line 539)
- font 17: `Design.TextSize.body` (line 544)
- padding 106: `Design.Lyrics.lyricsEmptyTop` (line 547)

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

144 values of its own (`Design.NowPlaying`).

**CleanSongSheet** (`NowPlaying/CleanSongSheet.swift`)

- constant 22: `Design.NowPlaying.cleanSheetCircle` (line 8)
- spacing 18: `Design.NowPlaying.cleanSheetStack` (line 16)
- padding 24: `Design.Space.xxxl` (line 26)
- padding 28: `Design.NowPlaying.cleanSheetTop` (line 27)
- spacing 4: `Design.Space.xs` (line 49)
- padding 6: `Design.Space.s` (line 60)
- spacing 8: `Design.Space.m` (line 100)
- spacing 8: `Design.Space.m` (line 105)
- spacing 14: `Design.NowPlaying.cleanStepGap` (line 132)
- size 2: `Design.NowPlaying.cleanStepLineWidth` (line 138)
- size 16: `Design.NowPlaying.cleanStepLineHeight` (line 138)
- spacing 6: `Design.Space.s` (line 141)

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
- padding 5.73: `Design.NowPlaying.progressLabelTop` (line 261)
- font 12: `Design.TextSize.caption` (line 338)
- font 12: `Design.TextSize.caption` (line 343)
- size 14.133: `Design.NowPlaying.progressTimeHeight` (line 349)
- font 12: `Design.TextSize.caption` (line 360)
- size 14.133: `Design.NowPlaying.progressTimeHeight` (line 375)
- font 12: `Design.TextSize.caption` (line 378)
- size 14.133: `Design.NowPlaying.progressTimeHeight` (line 385)

**ProgressBarView** (`NowPlaying/NowPlayingProgressBars.swift`)

- constant 1.5: `Design.NowPlaying.progressFillOverhang` (line 28)
- other 40: `Design.NowPlaying.progressBarViewWidth` (line 75)
- other 44: `Design.Control.tap` (line 116)
- other 26: `Design.NowPlaying.scrubCatcherReach` (line 116)
- other 5: `Design.NowPlaying.scrubSnapReach` (line 133)

**NowPlayingView** (`NowPlaying/NowPlayingView+Art.swift`)

- size 249.33: `Design.NowPlaying.artSlotSide` (line 60)
- size 249.33: `Design.NowPlaying.artSlotSide` (line 60)
- other 249.33: `Design.NowPlaying.artSlotSide` (line 62)
- other 249.33: `Design.NowPlaying.artSlotSide` (line 64)
- other 342: `Design.NowPlaying.artPlayingSide` (line 65)
- other 249.33: `Design.NowPlaying.artSlotSide` (line 70)
- other 249.33: `Design.NowPlaying.artSlotSide` (line 86)

**NowPlayingView** (`NowPlaying/NowPlayingView+ArtFlight.swift`)

- size 249.33: `Design.NowPlaying.artSlotSide` (line 30)
- size 249.33: `Design.NowPlaying.artSlotSide` (line 30)

**NowPlayingView** (`NowPlaying/NowPlayingView+BottomRow.swift`)

- size 38: `Design.NowPlaying.buttonCircle` (line 31)
- size 38: `Design.NowPlaying.buttonCircle` (line 31)
- font 20.6: `Design.NowPlaying.lyricsGlyphFont` (line 62)
- size 22.3: `Design.NowPlaying.lyricsGlyphWidth` (line 63)
- size 21: `Design.NowPlaying.lyricsGlyphHeight` (line 63)
- font 20.3: `Design.NowPlaying.airplayFont` (line 72)
- size 44: `Design.Control.tap` (line 75)
- size 44: `Design.Control.tap` (line 75)
- size 44: `Design.Control.tap` (line 79)
- size 44: `Design.Control.tap` (line 79)
- font 21: `Design.NowPlaying.queueGlyphFont` (line 89)
- size 44: `Design.Control.tap` (line 93)
- size 44: `Design.Control.tap` (line 93)
- size 38: `Design.NowPlaying.buttonCircle` (line 97)
- size 38: `Design.NowPlaying.buttonCircle` (line 97)
- padding 81.1: `Design.NowPlaying.controlRowAirplayGap` (line 113)
- padding 70: `Design.NowPlaying.controlRowQueueGap` (line 115)
- padding 10.6: `Design.NowPlaying.controlRowLeading` (line 119)
- padding 8: `Design.Space.m` (line 123)
- padding 21.05: `Design.NowPlaying.controlRowTop` (line 123)
- padding 56.67: `Design.NowPlaying.controlRowBottom` (line 124)

**NowPlayingView** (`NowPlaying/NowPlayingView+DragBar.swift`)

- corner 2.5: `Design.NowPlaying.dragBarCorner` (line 20)
- size 60: `Design.NowPlaying.dragBarWidth` (line 22)
- size 4: `Design.NowPlaying.dragBarHeight` (line 22)
- padding 54: `Design.NowPlaying.dragBarTop` (line 24)

**NowPlayingView** (`NowPlaying/NowPlayingView+Layout.swift`)

- padding 68.33: `Design.NowPlaying.artTop` (line 16)
- size 325: `Design.NowPlaying.landscapeArtSide` (line 98)
- size 325: `Design.NowPlaying.landscapeArtSide` (line 98)
- padding 14.69: `Design.NowPlaying.landscapeBarBottom` (line 123)
- padding 32.67: `Design.NowPlaying.landscapeColumnPad` (line 127)
- padding 32.67: `Design.NowPlaying.landscapeColumnPad` (line 128)
- padding 24: `Design.Space.xxxl` (line 131)
- other 24: `Design.Space.xxxl` (line 137)

**NowPlayingView** (`NowPlaying/NowPlayingView+Title.swift`)

- constant 18: `Design.NowPlaying.swipeTextGap` (line 14)
- spacing 0.9: `Design.NowPlaying.titleColumnSpacing` (line 51)
- spacing 6.67: `Design.NowPlaying.titleBadgeSpacing` (line 64)
- padding 8: `Design.Space.m` (line 73)
- padding 8: `Design.NowPlaying.nowPlayingViewPadding` (line 84)
- size 23.555: `Design.NowPlaying.titleRowHeight` (line 87)
- size 23.555: `Design.NowPlaying.titleRowHeight` (line 93)
- size 22.377: `Design.NowPlaying.artistRowHeight` (line 106)
- size 22.377: `Design.NowPlaying.artistRowHeight` (line 112)
- spacing 0.9: `Design.NowPlaying.titleColumnSpacing` (line 133)
- spacing 6.67: `Design.NowPlaying.titleBadgeSpacing` (line 137)
- size 23.555: `Design.NowPlaying.titleRowHeight` (line 147)
- size 22.377: `Design.NowPlaying.artistRowHeight` (line 150)
- padding 32: `Design.NowPlaying.titleSide` (line 200)
- padding 32: `Design.NowPlaying.titleSide` (line 201)
- padding 90.33: `Design.NowPlaying.titleTop` (line 202)

**NowPlayingView** (`NowPlaying/NowPlayingView+TitleActions.swift`)

- spacing 16: `Design.Space.xl` (line 30)
- font 20.5: `Design.NowPlaying.favoriteIconFont` (line 44)
- size 32: `Design.Control.small` (line 72)
- size 32: `Design.Control.small` (line 72)

**NowPlayingView** (`NowPlaying/NowPlayingView+Transport.swift`)

- other 29.9: `Design.NowPlaying.transportSkipFont` (line 19)
- size 39.7: `Design.NowPlaying.transportSkipWidth` (line 20)
- size 22.7: `Design.NowPlaying.transportSkipHeight` (line 20)
- padding 69.67: `Design.NowPlaying.transportPrevGap` (line 29)
- other 49: `Design.NowPlaying.transportPauseFont` (line 32)
- other 43.3: `Design.NowPlaying.transportPlayFont` (line 32)
- size 31.7: `Design.NowPlaying.playGlyphWidth` (line 36)
- size 35.7: `Design.NowPlaying.playGlyphHeight` (line 36)
- padding 69.66: `Design.NowPlaying.transportPlayGap` (line 59)
- other 29.9: `Design.NowPlaying.transportSkipFont` (line 61)
- size 39.7: `Design.NowPlaying.transportSkipWidth` (line 62)
- size 22.7: `Design.NowPlaying.transportSkipHeight` (line 62)
- padding 42.64: `Design.NowPlaying.transportTop` (line 75)

**NowPlayingView** (`NowPlaying/NowPlayingView+Volume.swift`)

- font 14.2: `Design.NowPlaying.speakerIconFont` (line 25)
- size 8.3: `Design.NowPlaying.speakerIconWidth` (line 35)
- size 12.3: `Design.NowPlaying.speakerIconHeight` (line 35)
- padding 8: `Design.Space.m` (line 47)
- padding 7.33: `Design.NowPlaying.volumeTrailing` (line 48)
- font 13.9: `Design.NowPlaying.speakerWaveFont` (line 50)
- size 18.3: `Design.NowPlaying.speakerWaveWidth` (line 59)
- size 13.7: `Design.NowPlaying.speakerWaveHeight` (line 59)
- padding 35: `Design.NowPlaying.volumeGroupLeading` (line 61)
- padding 34.37: `Design.NowPlaying.volumeGroupTrailing` (line 62)
- padding 61.37: `Design.NowPlaying.volumeRowTop` (line 68)

**NowPlayingView** (`NowPlaying/NowPlayingView.swift`)

- constant 125: `Design.NowPlaying.commentsOpenDrop` (line 125)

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

**PopupTransitionProgress** (`NowPlaying/PopupTransition+Morph.swift`)

- constant 0.0459: `Design.Shared.pictureCornerShare` (line 116)

**PlayCirclePressStyle** (`NowPlaying/PressStyles.swift`)

- constant 57.33: `Design.NowPlaying.playPressedCircle` (line 11)
- constant 71.5: `Design.NowPlaying.playRestCircle` (line 12)

**QueueHeaderOverlay** (`NowPlaying/QueueListView.swift`)

- size 72: `Design.NowPlaying.queueHeaderArt` (line 104)
- size 72: `Design.NowPlaying.queueHeaderArt` (line 104)
- other 10: `Design.NowPlaying.queueHeaderHiddenDrop` (line 106)
- spacing 9: `Design.NowPlaying.queueHeaderTextGap` (line 109)
- padding 12.67: `Design.NowPlaying.queueHeaderTextLead` (line 117)
- spacing 16: `Design.Space.xl` (line 121)
- padding 12: `Design.Space.l` (line 125)
- font 17.5: `Design.NowPlaying.queueFavoriteIcon` (line 133)
- size 32: `Design.Control.small` (line 138)
- size 32: `Design.Control.small` (line 138)
- padding 32: `Design.NowPlaying.queueHeaderSide` (line 163)
- other 10: `Design.NowPlaying.queueHeaderHiddenDrop` (line 169)
- spacing 13: `Design.NowPlaying.queueModePillGap` (line 197)
- padding 32: `Design.NowPlaying.queueHeaderSide` (line 222)
- padding 15: `Design.NowPlaying.queuePillsTop` (line 227)
- font 17: `Design.TextSize.body` (line 269)
- padding 106: `Design.NowPlaying.queueEmptyTextTop` (line 272)
- padding 20.3: `Design.NowPlaying.queueSubheadTop` (line 277)
- padding 79: `Design.NowPlaying.queueHeaderTop` (line 292)
- spacing 8: `Design.Space.m` (line 334)
- font 17: `Design.TextSize.body` (line 338)
- size 21: `Design.NowPlaying.queueSubheadHeight` (line 340)
- padding 33: `Design.NowPlaying.queueSubheadSide` (line 344)
- padding 33: `Design.NowPlaying.queueSubheadSide` (line 345)
- size 21: `Design.NowPlaying.queueSubheadHeight` (line 346)
- spacing 3: `Design.NowPlaying.iconGap` (line 353)
- font 12: `Design.TextSize.caption` (line 356)
- font 11: `Design.TextSize.caption2` (line 359)
- size 16: `Design.NowPlaying.queueTextLineHeight` (line 362)
- padding 20.3: `Design.NowPlaying.queueSubheadTop` (line 402)
- font 13: `Design.TextSize.footnote` (line 409)
- size 16: `Design.NowPlaying.queueTextLineHeight` (line 411)
- padding 33: `Design.NowPlaying.queueSubheadSide` (line 412)
- padding 5: `Design.NowPlaying.queueSourceTop` (line 413)
- padding 20.3: `Design.NowPlaying.queueSubheadTop` (line 462)
- font 17: `Design.TextSize.body` (line 471)
- padding 106: `Design.NowPlaying.queueEmptyTextTop` (line 474)
- padding 18.7: `Design.NowPlaying.upNextListTop` (line 490)
- size 71.67: `Design.NowPlaying.queueModePillWidth` (line 531)
- size 38: `Design.NowPlaying.queueModePillMaxHeight` (line 532)

**SongCommentBubble** (`NowPlaying/SongCommentsViews.swift`)

- spacing 2: `Design.Space.xxs` (line 94)
- spacing 8: `Design.Space.m` (line 95)
- spacing 3: `Design.NowPlaying.iconGap` (line 102)
- padding 8: `Design.Space.m` (line 116)
- padding 9: `Design.NowPlaying.commentBubbleBottom` (line 117)
- padding 14: `Design.NowPlaying.commentBubbleLead` (line 118)
- padding 13: `Design.NowPlaying.commentBubbleTrail` (line 119)
- corner 18: `Design.NowPlaying.commentBubbleCorner` (line 120)
- corner 18: `Design.NowPlaying.commentBubbleCorner` (line 121)

**SongCommentCountButton** (`NowPlaying/SongCommentsViews.swift`)

- constant 64: `Design.NowPlaying.commentCountWidth` (line 10)
- spacing 4: `Design.Space.xs` (line 14)
- padding 32: `Design.Control.small` (line 23)
- padding 20.5: `Design.NowPlaying.favoriteIconFont` (line 23)
- size 32: `Design.Control.small` (line 24)
- size 32: `Design.Control.small` (line 24)
- size 32: `Design.Control.small` (line 24)

**SongCommentMatchPicker** (`NowPlaying/SongCommentsViews.swift`)

- spacing 8: `Design.Space.m` (line 161)
- spacing 6: `Design.Space.s` (line 171)
- spacing 8: `Design.Space.m` (line 176)
- padding 4: `Design.Space.xs` (line 187)
- spacing 8: `Design.Space.m` (line 201)
- spacing 2: `Design.Space.xxs` (line 202)
- padding 8: `Design.Space.m` (line 217)
- size 22: `Design.NowPlaying.commentBadgeHeight` (line 218)
- padding 8: `Design.Space.m` (line 222)
- corner 12: `Design.Corner.card` (line 224)

**SongCommentRow** (`NowPlaying/SongCommentsViews.swift`)

- spacing 10: `Design.Space.ml` (line 525)
- spacing 3: `Design.NowPlaying.commentRowGap` (line 528)
- padding 7: `Design.NowPlaying.commentReplyVertical` (line 545)
- padding 9: `Design.NowPlaying.commentRowVertical` (line 545)
- corner 12: `Design.Corner.card` (line 547)
- corner 6: `Design.NowPlaying.songCommentRowPadding` (line 547)
- padding 40: `Design.NowPlaying.commentReplyIndent` (line 560)
- spacing 6: `Design.Space.s` (line 567)
- spacing 4: `Design.Space.xs` (line 573)
- spacing 6: `Design.Space.s` (line 581)
- spacing 3: `Design.NowPlaying.iconGap` (line 607)
- spacing 16: `Design.Space.xl` (line 654)
- padding 2: `Design.Space.xxs` (line 672)
- spacing 1: `Design.NowPlaying.commentLikeGap` (line 687)
- size 34: `Design.NowPlaying.commentLikeWidth` (line 698)
- size 40: `Design.NowPlaying.commentLikeHeight` (line 698)

**SongCommentTimeButton** (`NowPlaying/SongCommentsViews.swift`)

- spacing 4: `Design.Space.xs` (line 485)
- padding 12: `Design.Space.l` (line 498)
- size 32: `Design.Control.small` (line 499)

**SongCommentsPane** (`NowPlaying/SongCommentsViews.swift`)

- padding 14: `Design.NowPlaying.commentChipsTop` (line 262)
- padding 20: `Design.Page.side` (line 263)
- spacing 6: `Design.Space.s` (line 306)
- spacing 4: `Design.Space.xs` (line 319)
- size 32: `Design.Control.small` (line 326)
- padding 6: `Design.Space.s` (line 327)
- spacing 6: `Design.NowPlaying.commentChipGap` (line 340)
- size 11: `Design.NowPlaying.commentEqualizerWidth` (line 346)
- size 12: `Design.NowPlaying.commentEqualizerHeight` (line 346)
- padding 12: `Design.Space.l` (line 349)
- size 32: `Design.Control.small` (line 350)
- padding 16: `Design.Space.xl` (line 366)
- padding 48: `Design.NowPlaying.commentEmptyTop` (line 372)
- padding 20: `Design.Page.side` (line 381)
- padding 8: `Design.Space.m` (line 382)
- padding 12: `Design.Space.l` (line 383)
- size 60: `Design.NowPlaying.commentComposerSlot` (line 409)
- padding 12: `Design.Space.l` (line 413)
- padding 6: `Design.Space.s` (line 414)
- size 140: `Design.NowPlaying.commentKeyboardShade` (line 419)
- spacing 6: `Design.Space.s` (line 429)
- spacing 6: `Design.Space.s` (line 431)
- size 26: `Design.NowPlaying.commentReplyX` (line 442)
- size 26: `Design.NowPlaying.commentReplyX` (line 442)
- padding 8: `Design.Space.m` (line 448)

**View** (`NowPlaying/SongCommentsViews.swift`)

- padding 8: `Design.Space.m` (line 737)
- size 22: `Design.NowPlaying.commentBadgeHeight` (line 738)

**TrackJumpPage** (`NowPlaying/TrackDestination.swift`)

- spacing 16: `Design.Space.xl` (line 95)
- font 22: `Design.TextSize.title2` (line 100)

**TrackInfoBody** (`NowPlaying/TrackInfoPopoverView.swift`)

- font 11: `Design.TextSize.caption2` (line 180)

**TrackInfoPopoverView** (`NowPlaying/TrackInfoPopoverView.swift`)

- size 350: `Design.NowPlaying.audioSpecsWidth` (line 63)
- size 480: `Design.NowPlaying.audioSpecsHeight` (line 63)

**UpNextInteractiveRow** (`NowPlaying/UpNextList.swift`)

- constant 74: `Design.NowPlaying.upNextDeleteReveal` (line 350)
- font 16: `Design.NowPlaying.upNextTrashIcon` (line 389)
- size 56: `Design.NowPlaying.upNextDeleteWidth` (line 391)
- size 46: `Design.NowPlaying.upNextDeleteHeight` (line 391)
- padding 24: `Design.Space.xxxl` (line 395)
- size 56: `Design.NowPlaying.upNextRowHeight` (line 417)
- size 52: `Design.NowPlaying.upNextTouchWidth` (line 417)
- padding 18: `Design.NowPlaying.upNextTouchTrail` (line 419)
- corner 10: `Design.Corner.large` (line 439)
- padding 18: `Design.NowPlaying.upNextDragInset` (line 441)
- size 56: `Design.NowPlaying.upNextRowHeight` (line 516)

**UpNextList** (`NowPlaying/UpNextList.swift`)

- padding 18.7: `Design.NowPlaying.upNextListTop` (line 65)
- constant 56: `Design.NowPlaying.upNextRowHeight` (line 132)

**UpNextRow** (`NowPlaying/UpNextList.swift`)

- other 48: `Design.NowPlaying.upNextArtSide` (line 244)
- spacing 2: `Design.Space.xxs` (line 249)
- font 17: `Design.TextSize.body` (line 251)
- size 1: `Design.NowPlaying.upNextRowWidth` (line 257)
- size 1: `Design.NowPlaying.upNextRowHeightUpNextRow` (line 257)
- font 13: `Design.TextSize.footnote` (line 262)
- padding 13: `Design.NowPlaying.upNextTextLead` (line 267)
- font 14: `Design.NowPlaying.upNextHandleIcon` (line 274)
- size 22: `Design.NowPlaying.upNextHandleWidth` (line 276)
- size 11.33: `Design.NowPlaying.upNextHandleHeight` (line 276)
- padding 32: `Design.NowPlaying.upNextRowLead` (line 278)
- padding 35: `Design.NowPlaying.upNextRowTrail` (line 279)
- size 56: `Design.NowPlaying.upNextRowHeight` (line 280)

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

- size 44: `Design.Onboarding.pressRippleSize` (line 323)
- size 44: `Design.Onboarding.pressRippleSize` (line 323)
- size 18: `Design.Onboarding.pressDotSize` (line 325)
- size 18: `Design.Onboarding.pressDotSize` (line 325)

**TourOverlay** (`Onboarding/Tour.swift`)

- corner 22: `Design.Onboarding.spotlightCorner` (line 251)
- spacing 14: `Design.Onboarding.tourCardStack` (line 266)
- font 26: `Design.Onboarding.tourIconSize` (line 268)
- size 56: `Design.Onboarding.tourIconTile` (line 269)
- size 56: `Design.Onboarding.tourIconTile` (line 269)
- spacing 6: `Design.Space.s` (line 271)
- spacing 6: `Design.Space.s` (line 279)
- padding 24: `Design.Space.xxxl` (line 288)
- size 340: `Design.Onboarding.tourCardMaxWidth` (line 289)
- padding 120: `Design.Onboarding.tourEdgeRoom` (line 296)
- padding 20: `Design.Page.side` (line 297)
- padding 62: `Design.Onboarding.tourTopRoom` (line 311)
- padding 20: `Design.Page.side` (line 312)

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

12 values of its own (`Design.Search`).

**SearchView** (`Search/SearchView+FeatureRow.swift`)

- font 14: `Design.Search.chevronSize` (line 39)
- spacing 2: `Design.Space.xxs` (line 50)
- spacing 7: `Design.Search.featureTitleGap` (line 51)
- font 15: `Design.TextSize.subheadline` (line 52)
- font 12.6: `Design.Search.featureSubtitleSize` (line 59)
- spacing 12: `Design.Space.l` (line 77)
- padding 10: `Design.Space.ml` (line 94)

**GenreCardGlass** (`Search/SearchView+Genres.swift`)

- corner 12: `Design.Corner.card` (line 54)
- other 12: `Design.Corner.card` (line 55)

**SearchView** (`Search/SearchView+Genres.swift`)

- spacing 7: `Design.Search.genreGridGap` (line 10)
- spacing 7: `Design.Search.genreGridGap` (line 10)
- spacing 2: `Design.Space.xxs` (line 20)
- font 13: `Design.TextSize.footnote` (line 22)
- font 11: `Design.Search.genreCountSize` (line 26)
- padding 8: `Design.Space.m` (line 30)
- size 62: `Design.Search.genreCardHeight` (line 31)
- corner 12: `Design.Corner.card` (line 33)

**SearchView** (`Search/SearchView+Lyrics.swift`)

- spacing 12: `Design.Space.l` (line 22)
- spacing 2: `Design.Space.xxs` (line 25)
- padding 10: `Design.Space.ml` (line 35)

**SearchView** (`Search/SearchView+Recents.swift`)

- spacing 9: `Design.Search.rowIconGap` (line 43)
- padding 4: `Design.Space.xs` (line 73)

**SearchView** (`Search/SearchView+ResultsList.swift`)

- padding 8: `Design.Space.m` (line 94)

**SearchView** (`Search/SearchView+Rows.swift`)

- spacing 9: `Design.Search.rowIconGap` (line 33)
- font 17: `Design.Search.searchIconSize` (line 35)
- size 16.3: `Design.Search.searchIconWidth` (line 37)
- font 17: `Design.TextSize.body` (line 44)
- size 52: `Design.Search.suggestionRowHeight` (line 50)
- size 32: `Design.Control.small` (line 84)
- size 44: `Design.Control.tap` (line 84)
- spacing 12: `Design.Space.l` (line 97)
- spacing 12: `Design.Space.l` (line 99)
- size 32: `Design.Control.small` (line 125)
- size 44: `Design.Control.tap` (line 125)
- padding 10: `Design.Space.ml` (line 127)
- spacing 12: `Design.Space.l` (line 140)
- spacing 12: `Design.Space.l` (line 158)
- size 32: `Design.Control.small` (line 223)
- size 44: `Design.Control.tap` (line 223)

**SearchView** (`Search/SearchView.swift`)

- padding 2: `Design.Search.searchScopeInset` (line 78)
- padding 2: `Design.Search.searchScopeInset` (line 78)
- padding 20: `Design.Page.side` (line 94)
- padding 12: `Design.Search.searchBarSide` (line 112)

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

- spacing 12: `Design.Space.l` (line 271)
- size 29: `Design.Settings.settingsIconTile` (line 275)
- size 29: `Design.Settings.settingsIconTile` (line 275)
- corner 7: `Design.Settings.settingsIconCorner` (line 276)

**DirectoryListingView** (`Settings/DirectoryListingView.swift`)

- spacing 12: `Design.Space.l` (line 28)
- other 20: `Design.Page.side` (line 49)

**ExportifyImportSheet** (`Settings/ExportifyImportView.swift`)

- padding 12: `Design.Space.l` (line 110)
- padding 8: `Design.Space.m` (line 111)
- padding 6: `Design.Space.s` (line 131)
- padding 12: `Design.Space.l` (line 131)
- padding 6: `Design.Space.s` (line 133)
- padding 12: `Design.Space.l` (line 139)
- padding 6: `Design.Space.s` (line 140)

**ImportServiceIcon** (`Settings/ImportLibraryView.swift`)

- other 29: `Design.Settings.settingsIconTile` (line 50)

**ImportServiceView** (`Settings/ImportLibraryView.swift`)

- spacing 8: `Design.Space.m` (line 79)

**ImportStatusSections** (`Settings/ImportLibraryView.swift`)

- spacing 2: `Design.Space.xxs` (line 237)

**LegalDocView** (`Settings/LegalView.swift`)

- spacing 12: `Design.Space.l` (line 78)
- padding 6: `Design.Space.s` (line 85)

**ModuleReviewSheet** (`Settings/ModuleReviewSheet.swift`)

- spacing 8: `Design.Space.m` (line 10)
- spacing 4: `Design.Space.xs` (line 11)
- padding 24: `Design.Space.xxxl` (line 28)
- padding 24: `Design.Space.xxxl` (line 29)

**ModuleSettingsView** (`Settings/ModulesView.swift`)

- spacing 6: `Design.Space.s` (line 283)

**ModulesScreen** (`Settings/ModulesView.swift`)

- spacing 2: `Design.Space.xxs` (line 67)
- spacing 6: `Design.Space.s` (line 100)
- spacing 10: `Design.Space.ml` (line 115)
- spacing 10: `Design.Space.ml` (line 117)
- size 18: `Design.Settings.moduleRankWidth` (line 121)
- spacing 2: `Design.Space.xxs` (line 122)
- spacing 12: `Design.Space.l` (line 148)
- spacing 2: `Design.Space.xxs` (line 149)
- spacing 6: `Design.Space.s` (line 184)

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

**UnlockCompareView** (`Settings/UnlockSheet.swift`)

- spacing 16: `Design.Unlock.stack` (line 254)
- other 8: `Design.Space.m` (line 255)
- other 10: `Design.Unlock.compareRowGap` (line 255)
- size 64: `Design.Unlock.compareColumn` (line 258)
- size 64: `Design.Unlock.compareColumn` (line 259)
- spacing 2: `Design.Space.xxs` (line 266)
- size 64: `Design.Unlock.compareColumn` (line 272)
- size 64: `Design.Unlock.compareColumn` (line 273)
- padding 14: `Design.Unlock.rowPadding` (line 277)
- corner 18: `Design.Unlock.rowCorner` (line 278)
- padding 20: `Design.Unlock.side` (line 283)
- padding 26: `Design.Unlock.top` (line 284)

**UnlockSheet** (`Settings/UnlockSheet.swift`)

- spacing 16: `Design.Unlock.stack` (line 29)
- padding 20: `Design.Unlock.side` (line 40)
- padding 26: `Design.Unlock.top` (line 41)
- spacing 6: `Design.Unlock.headerGap` (line 56)
- spacing 12: `Design.Space.l` (line 68)
- padding 14: `Design.Unlock.rowPadding` (line 75)
- corner 18: `Design.Unlock.rowCorner` (line 76)
- size 120: `Design.Unlock.planHeight` (line 104)
- spacing 10: `Design.Unlock.planGap` (line 106)
- spacing 12: `Design.Space.l` (line 122)
- spacing 2: `Design.Space.xxs` (line 124)
- spacing 8: `Design.Space.m` (line 125)
- padding 7: `Design.Unlock.badgeSide` (line 135)
- padding 2: `Design.Space.xxs` (line 136)
- spacing 2: `Design.Space.xxs` (line 145)
- padding 14: `Design.Unlock.rowPadding` (line 153)
- corner 18: `Design.Unlock.rowCorner` (line 154)
- corner 18: `Design.Unlock.rowCorner` (line 156)
- other 2: `Design.Unlock.ring` (line 157)
- spacing 8: `Design.Space.m` (line 175)
- spacing 18: `Design.Unlock.linkGap` (line 197)

### Shared

45 values of its own (`Design.Shared`).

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

- constant 90: `Design.Shared.artworkBarPixels` (line 330)
- other 0.4: `Design.Shared.goneCoverOpacity` (line 331)
- constant 90: `Design.Shared.artworkBarPixels` (line 367)

**ArtworkView** (`Shared/ArtworkView.swift`)

- constant 254: `Design.Shared.albumHeaderArtSide` (line 198)
- other 0.4: `Design.Shared.goneCoverOpacity` (line 213)
- font 0.3: `Design.Shared.placeholderNoteShare` (line 288)
- font 0.3: `Design.Shared.placeholderNoteShare` (line 293)

**GlassRim** (`Shared/ArtworkView.swift`)

- other 2: `Design.Shared.pictureGlassRim` (line 145)

**View** (`Shared/ArtworkView.swift`)

- other 16: `Design.List.side` (line 114)

**BackroomWatermark** (`Shared/BackroomWatermark.swift`)

- other 1.5: `Design.Shared.watermarkTracking` (line 14)

**BottomStack** (`Shared/BottomStack.swift`)

- constant 8: `Design.Space.m` (line 71)
- constant 72: `Design.Shared.barAccessoryUnplacedRoom` (line 121)
- constant 10: `Design.Space.ml` (line 127)
- other 16: `Design.Space.xl` (line 128)
- other 16: `Design.Space.xl` (line 128)
- other 16: `Design.Space.xl` (line 128)
- other 16: `Design.List.side` (line 132)
- other 16: `Design.List.side` (line 132)

**ExplicitBadge** (`Shared/ExplicitBadge.swift`)

- corner 2: `Design.Shared.explicitBadgeListCorner` (line 53)
- corner 3: `Design.Shared.explicitBadgeNowPlayingCorner` (line 63)

**HandIconSize** (`Shared/HandIconSize.swift`)

- constant 29.9: `Design.NowPlaying.transportSkipFont` (line 4)
- constant 49: `Design.NowPlaying.transportPauseFont` (line 4)
- constant 43.3: `Design.NowPlaying.transportPlayFont` (line 4)

**InitialLetter** (`Shared/InitialLetter.swift`)

- other 0.42: `Design.Shared.initialLetterShare` (line 12)

**GlassOutline** (`Shared/LoadingRingView.swift`)

- other 1: `Design.Shared.loadingRingRim` (line 73)
- other 1: `Design.Shared.loadingRingRim` (line 75)

**GlassRing** (`Shared/LoadingRingView.swift`)

- other 1: `Design.Shared.loadingRingRim` (line 123)
- other 1: `Design.Shared.loadingRingRim` (line 126)

**LoadingRingView** (`Shared/LoadingRingView.swift`)

- other 20: `Design.Shared.loadingRing` (line 4)
- other 0.18: `Design.Shared.loadingRingBand` (line 22)

**SongLoadingMark** (`Shared/LoadingRingView.swift`)

- other 0.6: `Design.Shared.loadingRingShare` (line 160)
- other 56: `Design.Shared.loadingRingLargest` (line 160)

**WholeNoteRingView** (`Shared/LoadingRingView.swift`)

- other 0.18: `Design.Shared.loadingRingBand` (line 37)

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
- other 24: `Design.Shared.pictureGlassRimFrom` (line 41)
- other 88: `Design.Shared.pictureGlassRimSidePerPoint` (line 42)
- other 26: `Design.List.boxCorner` (line 57)
- other 8: `Design.Shared.picturePadding` (line 61)
- other 44: `Design.Shared.picturePaddingSide` (line 61)
- other 8: `Design.Shared.picturePadding` (line 65)
- other 8: `Design.Shared.picturePadding` (line 65)
- other 44: `Design.Shared.picturePaddingSide` (line 65)

**PictureCardLook** (`Shared/PictureCardLooks.swift`)

- other 22: `Design.Card.chipArt` (line 16)
- spacing 6: `Design.Space.s` (line 17)
- other 40: `Design.Social.repliedArt` (line 19)
- spacing 10: `Design.Space.ml` (line 20)
- spacing 1: `Design.Social.repliedCardGap` (line 20)
- other 36: `Design.Social.sentSongArt` (line 22)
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
- other 56: `Design.Map.bubbleArt` (line 40)
- other 22: `Design.Stats.graphCardCoverSize` (line 41)
- spacing 7: `Design.Stats.cardRowGap` (line 42)
- other 58: `Design.Social.songCodeCardCoverSide` (line 44)
- other 58: `Design.Social.codeFaceSide` (line 45)
- spacing 6: `Design.Space.s` (line 47)
- spacing 6: `Design.Space.s` (line 47)

**SheetBottomStack** (`Shared/SheetHeights.swift`)

- padding 10: `Design.Space.ml` (line 81)

**SongPages** (`Shared/SongPages.swift`)

- padding 20: `Design.Page.side` (line 20)
- padding 20: `Design.Page.side` (line 23)

**GridTile** (`Shared/StatsLook.swift`)

- spacing 6: `Design.Space.s` (line 166)
- spacing 4: `Design.Space.xs` (line 168)
- spacing 4: `Design.Space.xs` (line 183)
- padding 6: `Design.Space.s` (line 194)

**StatNumber** (`Shared/StatsLook.swift`)

- spacing 2: `Design.Space.xxs` (line 9)

**StatNumberRow** (`Shared/StatsLook.swift`)

- spacing 12: `Design.Space.l` (line 29)

**StatsLook** (`Shared/StatsLook.swift`)

- constant 20: `Design.Page.side` (line 124)
- constant 10: `Design.Space.ml` (line 125)
- constant 22: `Design.Shared.statsSectionSpacing` (line 126)

**StatsRow** (`Shared/StatsLook.swift`)

- spacing 12: `Design.Space.l` (line 70)
- size 28: `Design.Shared.statsIconWidth` (line 75)
- spacing 2: `Design.Space.xxs` (line 77)

**StatsShareBar** (`Shared/StatsLook.swift`)

- size 4: `Design.Shared.statsShareBarMinWidth` (line 118)

**TileGrid** (`Shared/StatsLook.swift`)

- constant 20: `Design.Page.side` (line 130)
- constant 12: `Design.Space.l` (line 131)
- constant 16: `Design.Space.xl` (line 132)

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

- size 8: `Design.Space.m` (line 246)

**UniversalButton** (`Shared/UniversalButton.swift`)

- constant 8: `Design.List.rowInset` (line 95)

**View** (`Shared/UniversalButton.swift`)

- padding 6: `Design.Space.s` (line 138)
- padding 6: `Design.Space.s` (line 138)
- spacing 8: `Design.Space.m` (line 155)

### Social

61 values of its own (`Design.Social`).

**CommentNoticeRow** (`Social/CommentNoticeRows.swift`)

- spacing 12: `Design.Space.l` (line 43)
- other 44: `Design.Social.noticeAvatar` (line 44)
- spacing 2: `Design.Space.xxs` (line 45)
- padding 8: `Design.Space.m` (line 58)

**CommentNoticeRows** (`Social/CommentNoticeRows.swift`)

- padding 16: `Design.Space.xl` (line 14)
- padding 4: `Design.Space.xs` (line 15)

**InboxFriendRow** (`Social/InboxNoticeRows.swift`)

- spacing 12: `Design.Space.l` (line 80)
- other 44: `Design.Social.noticeAvatar` (line 81)
- spacing 2: `Design.Space.xxs` (line 82)
- padding 8: `Design.Space.m` (line 93)

**InboxNoticeRows** (`Social/InboxNoticeRows.swift`)

- padding 16: `Design.Space.xl` (line 41)
- padding 4: `Design.Space.xs` (line 42)

**SocialChatPage** (`Social/SocialChatPage.swift`)

- constant 72: `Design.Social.chatTimesWidth` (line 53)
- spacing 6: `Design.Space.s` (line 66)
- padding 12: `Design.Space.l` (line 71)
- padding 6: `Design.Space.s` (line 76)
- padding 12: `Design.Space.l` (line 80)

**SocialMessageRow** (`Social/SocialChatPage.swift`)

- corner 19: `Design.Social.chatBubbleCorner` (line 156)
- spacing 6: `Design.Space.s` (line 161)
- spacing 6: `Design.Space.s` (line 167)
- padding 4: `Design.Social.socialMessageRowTrailingPadding` (line 187)
- padding 14: `Design.Social.chatBubbleSide` (line 195)
- padding 9: `Design.Social.chatBubbleVertical` (line 196)

**SocialPersonTitle** (`Social/SocialChatPage.swift`)

- spacing 8: `Design.Space.m` (line 32)

**SocialInbox** (`Social/SocialInbox.swift`)

- padding 16: `Design.Space.xl` (line 61)
- padding 4: `Design.Space.xs` (line 62)
- spacing 2: `Design.Space.xxs` (line 64)
- padding 6: `Design.Space.s` (line 75)

**SocialReactionRow** (`Social/SocialInbox.swift`)

- constant 58: `Design.Social.reactionCover` (line 262)
- spacing 12: `Design.Space.l` (line 265)
- spacing 2: `Design.Space.xxs` (line 268)
- padding 8: `Design.Space.m` (line 282)

**SocialRecapCard** (`Social/SocialInbox.swift`)

- padding 6: `Design.Space.s` (line 253)

**SocialReplySheet** (`Social/SocialInbox.swift`)

- spacing 16: `Design.Space.xl` (line 139)
- spacing 18: `Design.Social.sectionGap` (line 160)
- other 200: `Design.Social.reactionSheetCover` (line 162)
- font 68: `Design.Social.reactionSheetStamp` (line 165)
- spacing 2: `Design.Space.xxs` (line 170)
- spacing 16: `Design.Space.xl` (line 174)
- font 48: `Design.Social.replyStamp` (line 177)
- padding 12: `Design.Space.l` (line 187)

**SocialPicturesOpen** (`Social/SocialPictureOpen.swift`)

- other 342: `Design.Social.pictureOpenSide` (line 69)

**SocialChartRow** (`Social/SocialProfile.swift`)

- spacing 12: `Design.Space.l` (line 740)
- spacing 2: `Design.Space.xxs` (line 741)
- size 30: `Design.Social.rankWidth` (line 745)
- other 52: `Design.Social.chartArt` (line 746)
- spacing 2: `Design.Space.xxs` (line 747)
- spacing 4: `Design.Social.facesCountGap` (line 751)
- other 26: `Design.Social.chartFace` (line 752)
- padding 6: `Design.Space.s` (line 759)

**SocialChips** (`Social/SocialProfile.swift`)

- spacing 6: `Design.Space.s` (line 909)
- other 10: `Design.Space.ml` (line 912)

**SocialFaces** (`Social/SocialProfile.swift`)

- spacing 0.3: `Design.Social.facesOverlap` (line 650)
- corner 1.5: `Design.Social.facesRing` (line 657)
- size 1.5: `Design.Social.facesRing` (line 658)
- size 1.5: `Design.Social.facesRing` (line 658)
- other 0.3: `Design.Social.facesOverlap` (line 659)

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

- spacing 18: `Design.Social.sectionGap` (line 863)
- spacing 8: `Design.Space.m` (line 864)
- padding 24: `Design.Space.xxxl` (line 874)
- spacing 12: `Design.Space.l` (line 881)
- padding 8: `Design.Space.m` (line 885)
- padding 3: `Design.Social.listenersRankVertical` (line 886)
- padding 12: `Design.Space.l` (line 888)
- spacing 6: `Design.Space.s` (line 891)

**SocialMoveLabel** (`Social/SocialProfile.swift`)

- spacing 2: `Design.Space.xxs` (line 777)

**SocialProfileHeader** (`Social/SocialProfile.swift`)

- spacing 12: `Design.Space.l` (line 64)
- other 84: `Design.Social.profileAvatar` (line 65)
- spacing 4: `Design.Space.xs` (line 67)

**SocialProfilePage** (`Social/SocialProfile.swift`)

- padding 12: `Design.Space.l` (line 486)
- padding 24: `Design.Space.xxxl` (line 503)
- spacing 6: `Design.Space.s` (line 533)
- other 20: `Design.Social.mutualFace` (line 534)

**SocialRank** (`Social/SocialProfile.swift`)

- font 15.33: `Design.Album.dividerNumberFontSize` (line 727)

**SocialSchoolArtistRow** (`Social/SocialProfile.swift`)

- spacing 12: `Design.Space.l` (line 792)
- spacing 12: `Design.Space.l` (line 794)
- size 30: `Design.Social.rankWidth` (line 796)
- other 52: `Design.Social.chartArt` (line 797)
- spacing 2: `Design.Space.xxs` (line 798)
- spacing 4: `Design.Space.xs` (line 800)
- other 16: `Design.Social.topListenerFace` (line 802)
- padding 6: `Design.Space.s` (line 822)

**SocialSchoolPage** (`Social/SocialProfile.swift`)

- padding 24: `Design.Space.xxxl` (line 683)

**SocialTop50Page** (`Social/SocialProfile.swift`)

- padding 6: `Design.Space.s` (line 835)
- padding 24: `Design.Space.xxxl` (line 836)

**SocialTopArtistsPage** (`Social/SocialProfile.swift`)

- padding 6: `Design.Space.s` (line 851)
- padding 24: `Design.Space.xxxl` (line 852)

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

- spacing 24: `Design.Space.xxxl` (line 93)
- spacing 6: `Design.Space.s` (line 100)

**SocialRecapPodium** (`Social/SocialRecapReveal.swift`)

- spacing 28: `Design.Social.podiumGap` (line 176)
- spacing 2: `Design.Space.xxs` (line 177)
- spacing 6: `Design.Space.s` (line 181)
- spacing 14: `Design.Social.podiumSignGap` (line 197)
- spacing 2: `Design.Space.xxs` (line 199)
- padding 14: `Design.Social.podiumSignInset` (line 205)
- corner 22: `Design.Social.podiumSignCorner` (line 206)
- corner 22: `Design.Social.podiumSignCorner` (line 207)
- spacing 13: `Design.Album.dividerNumberGap` (line 215)
- font 15.33: `Design.Album.dividerNumberFontSize` (line 217)
- size 14: `Design.Album.dividerNumberWidth` (line 219)
- spacing 2: `Design.Space.xxs` (line 220)
- padding 10: `Design.Space.ml` (line 226)
- spacing 4: `Design.Space.xs` (line 234)
- size 34: `Design.Social.podiumBadge` (line 240)
- size 34: `Design.Social.podiumBadge` (line 240)
- other 2.5: `Design.Social.podiumBadgeBorder` (line 242)
- padding 18: `Design.Social.podiumMedalBottom` (line 245)
- padding 64: `Design.Social.podiumDrop` (line 254)

**SocialRecapReveal** (`Social/SocialRecapReveal.swift`)

- spacing 12: `Design.Space.l` (line 64)
- padding 12: `Design.Space.l` (line 81)

**SocialRecapTracks** (`Social/SocialRecapReveal.swift`)

- spacing 18: `Design.Social.sectionGap` (line 139)
- spacing 14: `Design.Social.coverTextGap` (line 143)
- size 30: `Design.Social.rankWidth` (line 144)
- other 64: `Design.Card.recapArt` (line 145)
- spacing 2: `Design.Space.xxs` (line 146)

**SocialSchoolSearchPage** (`Social/SocialSchoolSearch.swift`)

- other 6: `Design.Space.s` (line 65)
- spacing 12: `Design.Space.l` (line 98)
- spacing 2: `Design.Space.xxs` (line 99)
- other 6: `Design.Space.s` (line 105)

**SocialFavoriteFourPage** (`Social/SocialSettings.swift`)

- spacing 12: `Design.Space.l` (line 174)
- spacing 2: `Design.Space.xxs` (line 176)

**SocialChatRow** (`Social/SocialView.swift`)

- spacing 12: `Design.Space.l` (line 341)
- spacing 2: `Design.Space.xxs` (line 344)
- padding 8: `Design.Space.m` (line 362)

**SocialFeed** (`Social/SocialView.swift`)

- padding 8: `Design.Space.m` (line 245)

**SocialNotesRow** (`Social/SocialView.swift`)

- constant 84: `Design.Social.noteSide` (line 292)
- constant 32: `Design.Social.noteAvatar` (line 293)
- constant 10: `Design.Social.noteHang` (line 294)
- padding 2: `Design.Space.xxs` (line 305)
- corner 2: `Design.Space.xxs` (line 306)
- padding 4: `Design.Space.xs` (line 308)
- padding 8: `Design.Space.m` (line 332)

**BackroomShareTile** (`Social/SongShareSheet.swift`)

- spacing 7: `Design.Social.backroomShareTileGap` (line 199)
- size 76: `Design.Social.backroomShareTileMinHeight` (line 208)
- corner 22: `Design.Social.backroomShareTileCorner` (line 209)
- corner 22: `Design.Social.backroomShareTileCorner` (line 212)

**SocialSentSongCard** (`Social/SongShareSheet.swift`)

- size 24: `Design.Social.socialSentSongPlaySide` (line 277)
- size 24: `Design.Social.socialSentSongPlaySide` (line 277)
- size 200: `Design.Social.socialSentSongMaxWidth` (line 280)

**SongSendFace** (`Social/SongShareSheet.swift`)

- constant 56: `Design.Social.songSendFaceSide` (line 166)
- spacing 6: `Design.Space.s` (line 169)
- size 22: `Design.Social.songSendFaceBadgeSide` (line 176)
- size 22: `Design.Social.songSendFaceBadgeSide` (line 176)
- other 2: `Design.Social.songSendFaceBadgeOverhang` (line 179)
- other 2: `Design.Social.songSendFaceBadgeOverhang` (line 179)

**SongShareSheet** (`Social/SongShareSheet.swift`)

- padding 24: `Design.Space.xxxl` (line 29)
- padding 12: `Design.Space.l` (line 34)
- padding 20: `Design.Page.side` (line 46)
- padding 24: `Design.Space.xxxl` (line 47)
- padding 20: `Design.Page.side` (line 51)
- padding 20: `Design.Space.xxl` (line 52)
- padding 10: `Design.Space.ml` (line 53)
- padding 20: `Design.Page.side` (line 57)
- padding 22: `Design.Social.songShareTilesTop` (line 58)
- padding 20: `Design.Page.side` (line 62)
- padding 18: `Design.Social.songShareComposerTop` (line 63)
- spacing 12: `Design.Space.l` (line 69)
- spacing 2: `Design.Space.xxs` (line 71)
- padding 20: `Design.Page.side` (line 89)
- size 82: `Design.Social.songShareFacesMinHeight` (line 90)
- spacing 14: `Design.Social.songShareFaceGap` (line 93)
- padding 20: `Design.Page.side` (line 103)
- spacing 10: `Design.Space.ml` (line 110)

### Stats

24 values of its own (`Design.Stats`).

**RadioView** (`Stats/RadioView.swift`)

- spacing 11: `Design.Stats.historyRowGap` (line 200)
- spacing 4: `Design.Space.xs` (line 318)
- font 13: `Design.TextSize.footnote` (line 320)
- font 11: `Design.Stats.periodChevronSize` (line 323)
- padding 12: `Design.Stats.periodPillPadX` (line 326)
- size 32: `Design.Stats.periodPillHeight` (line 328)
- spacing 12: `Design.Space.l` (line 337)
- spacing 10: `Design.Space.ml` (line 338)
- padding 20: `Design.Page.side` (line 348)
- font 14: `Design.Stats.chevronSize` (line 355)
- size 44: `Design.Control.tap` (line 417)
- size 32: `Design.Stats.dotsCellWidth` (line 417)
- spacing 11: `Design.Stats.historyRowGap` (line 428)
- font 13: `Design.TextSize.footnote` (line 438)
- padding 40: `Design.Stats.connectHintSide` (line 442)
- padding 11: `Design.Stats.historyRowGap` (line 443)
- padding 8: `Design.Space.m` (line 446)
- padding 60: `Design.Page.barRoom` (line 447)
- padding 20: `Design.Page.side` (line 455)
- spacing 14: `Design.Stats.rankedPageGap` (line 464)
- padding 8: `Design.Space.m` (line 475)
- padding 60: `Design.Page.barRoom` (line 476)
- spacing 12: `Design.Space.l` (line 496)
- spacing 2: `Design.Space.xxs` (line 498)
- font 15: `Design.TextSize.subheadline` (line 500)
- font 12.6: `Design.Stats.keyRowSubtitle` (line 504)
- padding 10: `Design.Space.ml` (line 511)
- padding 20: `Design.Page.side` (line 515)
- spacing 14: `Design.Stats.rankedPageGap` (line 522)
- padding 8: `Design.Space.m` (line 533)
- padding 60: `Design.Page.barRoom` (line 534)
- padding 20: `Design.Page.side` (line 576)
- spacing 12: `Design.Space.l` (line 582)
- spacing 2: `Design.Space.xxs` (line 584)
- font 15: `Design.TextSize.subheadline` (line 586)
- font 12.6: `Design.Stats.keyRowSubtitle` (line 590)
- font 11: `Design.TextSize.caption2` (line 596)
- padding 10: `Design.Space.ml` (line 600)
- spacing 14: `Design.Stats.rankedPageGap` (line 607)
- padding 8: `Design.Space.m` (line 618)
- padding 60: `Design.Page.barRoom` (line 619)
- spacing 12: `Design.Space.l` (line 626)
- spacing 12: `Design.Space.l` (line 630)
- spacing 2: `Design.Space.xxs` (line 633)
- font 15: `Design.TextSize.subheadline` (line 635)
- font 12.6: `Design.Stats.keyRowSubtitle` (line 639)
- spacing 2: `Design.Space.xxs` (line 644)
- font 13: `Design.TextSize.footnote` (line 646)
- font 11: `Design.TextSize.caption2` (line 649)
- padding 10: `Design.Space.ml` (line 658)
- padding 20: `Design.Page.side` (line 659)
- spacing 12: `Design.Space.l` (line 681)
- spacing 12: `Design.Space.l` (line 685)
- other 56: `Design.Stats.sessionArt` (line 686)
- other 56: `Design.Stats.sessionArt` (line 688)
- spacing 2: `Design.Space.xxs` (line 690)
- font 15: `Design.TextSize.subheadline` (line 692)
- font 12.6: `Design.Stats.keyRowSubtitle` (line 696)
- font 11: `Design.TextSize.caption2` (line 704)
- padding 6: `Design.Space.s` (line 713)
- padding 20: `Design.Page.side` (line 714)
- font 13: `Design.TextSize.footnote` (line 720)
- padding 20: `Design.Page.side` (line 722)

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

- size 7: `Design.Stats.pageDotSize` (line 28)
- size 7: `Design.Stats.pageDotSize` (line 28)
- other 7: `Design.Stats.pageDotSize` (line 29)
- other 7: `Design.Stats.pageDotGap` (line 29)
- spacing 7: `Design.Stats.pageDotGap` (line 44)
- size 7: `Design.Stats.pageDotSize` (line 48)
- size 7: `Design.Stats.pageDotSize` (line 48)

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
- font 15: `Design.TextSize.subheadline` (line 341)
- padding 20: `Design.Page.side` (line 343)
- padding 60: `Design.Page.barRoom` (line 346)
- other 320: `Design.Trackers.versionBannerArt` (line 398)
- padding 26: `Design.Trackers.versionBannerTop` (line 401)
- font 12: `Design.TextSize.caption` (line 418)
- padding 8: `Design.Space.m` (line 421)
- spacing 10: `Design.Space.ml` (line 439)
- font 12: `Design.TextSize.caption` (line 441)
- padding 10: `Design.Space.ml` (line 445)
- spacing 13: `Design.Trackers.trackRowGap` (line 455)
- font 16: `Design.TextSize.callout` (line 457)
- size 14: `Design.Trackers.trackNumberWidth` (line 459)
- font 17: `Design.TextSize.body` (line 461)
- font 12: `Design.TextSize.caption` (line 466)
- spacing 13: `Design.Trackers.trackRowGap` (line 552)
- spacing 13: `Design.Trackers.trackRowGap` (line 559)
- font 16: `Design.TextSize.callout` (line 561)
- size 14: `Design.Trackers.trackNumberWidth` (line 563)
- font 17: `Design.TextSize.body` (line 566)
- font 12: `Design.TextSize.caption` (line 571)
- padding 15.21: `Design.Trackers.trackRowInsetTop` (line 584)
- padding 15.43667: `Design.Trackers.trackRowInsetBottom` (line 585)
- padding 24: `Design.Trackers.trackRowInsetLeading` (line 586)
- padding 20: `Design.Page.side` (line 587)
- size 1: `Design.Line.hairline` (line 591)
- padding 51: `Design.Trackers.trackSeparatorLeading` (line 592)
- padding 20: `Design.Page.side` (line 593)

**EraDownloadConfirmView** (`Trackers/ArtistCatalogView.swift`)

- padding 15: `Design.Trackers.eraCoverTop` (line 678)
- padding 22: `Design.Trackers.eraTitleTop` (line 681)
- padding 20: `Design.Page.side` (line 682)
- font 20: `Design.TextSize.title3` (line 684)
- padding 14: `Design.Trackers.eraArtistTop` (line 688)
- padding 20: `Design.Page.side` (line 689)
- font 11: `Design.TextSize.caption2` (line 691)
- padding 13.7: `Design.Trackers.eraCountTop` (line 693)
- size 1: `Design.Line.hairline` (line 696)
- padding 20: `Design.Page.side` (line 697)
- padding 23: `Design.Trackers.eraRuleTop` (line 698)
- padding 8: `Design.Space.m` (line 699)
- padding 40: `Design.Trackers.scrollBottom` (line 707)
- spacing 13: `Design.Trackers.trackRowGap` (line 744)
- font 16: `Design.TextSize.callout` (line 746)
- size 14: `Design.Trackers.trackNumberWidth` (line 748)
- font 17: `Design.TextSize.body` (line 750)
- font 12: `Design.TextSize.caption` (line 755)
- padding 15.21: `Design.Trackers.trackRowInsetTop` (line 764)
- padding 15.43667: `Design.Trackers.trackRowInsetBottom` (line 765)
- padding 24: `Design.Trackers.trackRowInsetLeading` (line 766)
- padding 20: `Design.Page.side` (line 767)
- size 1: `Design.Line.hairline` (line 770)
- padding 51: `Design.Trackers.trackSeparatorLeading` (line 771)
- padding 20: `Design.Page.side` (line 772)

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
- `Design.NowPlaying.nowPlayingViewTrailingPadding`
- `Design.Settings.directoryRowInsetV`
- `Design.Settings.directoryRowLeading`
- `Design.Shared.pictureGlassRimWide`
- `Design.Shared.pictureGlassFadeBand`
- `Design.Shared.pictureGlassRimHairline`
- `Design.Shared.artworkViewPadding`
- `Design.Shared.viewPadding`
- `Design.Stats.cardNoteFont`
- `Design.Stats.headerStatGap`
- `Design.Stats.sessionGap`
