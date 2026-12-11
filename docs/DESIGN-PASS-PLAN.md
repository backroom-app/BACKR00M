# Design pass plan

Written Dec 11 at 1488a7e6, before the six helpers' fixes for docs/BUGS-2026-12-11.md landed. File and line numbers are from that commit. Nothing in this plan has been done yet.

What the owner asked:
- "Combine padding, font sizes and buttons that should be the same, and remove duplicate buttons." (last line of the bug list)
- "We have so many song list UIs now. I just want like 3 or 4 max." (bug 62)
- Six button links on the buttons board (Dec 10): each linked group shares one look (size, padding, corners, text size); colors may differ.

Ground rules:
- Tuned numbers stay. A value measured against Apple Music (the album wheel's 14.33 spacing, the 15.33 track numbers, the 5.66 badge gap, Now Playing's per-glyph sizes) is never swapped for a round number or an Apple default.
- A screen the owner already approved changes only when two values do the same job, differ by under about 1 point and the change can't be seen, or when the owner linked the pieces (the six links) or asked for it (bug 62).
- Numbers live in `Backroom/Views/Shared/Design.swift`; every change there regenerates docs/DESIGN-MAP.md (`python3 scripts/design-map.py --write`). A new shared section also goes into the shared list on line 10 of scripts/design-map.py. A new Swift file also gets its four lines in Backroom.xcodeproj/project.pbxproj (as Design.swift did in 732fd24a).
- Nothing here can be built on Linux. Each batch goes through the GitHub Actions IPA job, then one phone install.
- The pass starts only after all six helpers have merged: bugs 7, 11, 21-25, 32-38, 40-49, 57-72 and 77-79 change many of the same places. Step 0 refreshes this plan first.

The biggest wins for the fewest changes: 16 song-row pieces become 4 shared rows; six hand-made button looks and two style branches go away; about 55 Design names (plus raw 320, 254 and 169 copies) become about 20, with nothing moving on screen.

## 1. Song lists

### Today: 16 pieces of code, 12 looks

| # | Code (file:line) | Screens | What it shows |
|---|---|---|---|
| 1 | `SongRow`, Album/AlbumSongRow.swift:8 | Album pages (AlbumDetailView `row(for:)`, `lightRow`), playlists, Favorites, online playlists | Track number 15.33 in a 14 column (a 40 cover in playlists), title 16 on up to 2 lines, artist line 13 when it differs, E/C badge, playing bars, download ring (length in playlists), rule at 51; 51 or 59.65 tall |
| 2 | `popularRow` / `popularBlock`, AlbumDetailView.swift:1785-1818 | None: no caller passes `popularSongs:` | Dead code |
| 3 | `LibrarySongRow`, Library/LibraryHome.swift:405 | Library home Songs pages, Songs See All (LibraryListsView.swift:167) | 48 cover, title 17 that scrolls when long, `ExplicitBadge.song` 6 after the title, artist 12, length; 56 tall |
| 4 | `topSongRow`, Artist/OnlineArtistView.swift:342 | Artist page Top Songs pages | 48 cover, title 17 ending in "…", `ExplicitBadge.list` 7 after, album 12, •••; 56 tall |
| 5 | `TopSongsSeeAllView.row`, Artist/AppleSeeAllViews.swift:56 | Top Songs See All | Row 4 with title 15 and 8 above and below (64 tall), lines at 80. Its own note says it meant to be row 4 on a 56 pitch |
| 6 | `featureRow` / `featureTexts`, Search/SearchView.swift:1455-1470 (song case inline at 1097-1135) | Every Search section | 56 cover (round for artists), title 15, E 7 after, gray line 12.6, chevron or •••; 76 tall |
| 7 | Lyric hits, SearchView.swift:900-920 | Search Lyrics scope | Hand copy of 6 with a lyric line |
| 8 | `artistsList` 506, `albumListRow` 598, `songsList` 642, `recentRow` 719 in Stats/RadioView.swift | Stats Recently Played and ranked lists | Four hand copies of 6 (56 / 15 / 12.6 / 10), own chevron at 366 |
| 9 | `HistorySongRow`, History/HistoryPieces.swift:3 | Session songs (HistorySongSection.swift:79), in a list box | 44 cover, title 17, gray line 15, length, dimmed when gone; raw 12 and 2 spacing |
| 10 | `SettingsSongRow` / `SettingsArtRow`, Settings/SettingRow.swift | Archive (ArchiveView.swift:92), Trim (TrimManagerView.swift:266), Files (DirectoryListingView.swift:47), album edit leaving songs (AlbumEditPanel.swift:325) | 44 cover (corner 6), title 17, gray line 13, end slot, at least 44 tall |
| 11 | `DuplicateCopyRow`, QueueTab/DuplicatesView.swift:25 | Duplicate review | 44 cover, title 17 medium, gray line 13 |
| 12 | `trackRow`, Library/LocalArtistCatalogView.swift:469 | Library artist page era lists | Older copy of 1: number 16, title 17 on one line, length, •••, padding 15.21 / 15.44 |
| 13 | `trackRow` 575, `pendingRowBody` 487, `confirmRow` 782 in Trackers/ArtistCatalogView.swift | Tracker artist eras, pending, confirm | Same older copy as 12, with tokens and a selection mark |
| 14 | `SocialChartRow`, Social/SocialProfile.swift:620 | School Top songs (601), Top 50 (723) | Rank (title3 bold in 30), 52 cover, title 17, gray line 15, friends' faces, plays |
| 15 | `SocialFavoriteFourPage` row, Social/SocialSettings.swift:160 | Favorite four picker | 44 cover, title 17, gray line 15, check |
| 16 | `UpNextRow`, NowPlaying/UpNextList.swift:226 | Now Playing queue (UpNextList.swift:413, QueueListView.swift:492) | Apple's queue row: 48 cover (8.5 corner), 17 semibold, 13 at 60%, drag handle, 56 tall |

Not song lists, left alone: Social song cards (profile song SocialProfile.swift:462, sent song SongShareSheet.swift ~270, replied card SocialChatPage.swift:178, share sheet header SongShareSheet.swift:69, note SocialView.swift:244), the recap slides (SocialRecapReveal.swift:142), Queue tab status lines (`StatsRow`), and rows of albums, artists, playlists and pins.

### After: four shared rows

- **A. Track row**: `SongRow`, stays in Album/AlbumSongRow.swift. Songs in order inside one album, era or playlist: number or cover, title on up to 2 lines, E/C, playing bars, download ring or length, ••• from the page.
- **B. Song row**: `SongListRow`, new file Views/Shared/SongListRow.swift, made from `LibrarySongRow`. Songs from many albums: 48 cover, title 17 (`FittedMarquee(hugs: true)`, so it scrolls when long), `ExplicitBadge.list` 7 after the title, one gray 12 line (artist or album, the caller picks), an end slot (length, ••• or plays), and an optional rank in front in the album number's look, white (bug 65). It takes plain values (cover address, title, line, song id), not a model, so Library, artist and Social songs all fit.
- **C. Search row**: `FeatureRow`, new file Views/Shared/FeatureRow.swift, lifted as-is from SearchView. Results and rankings that open something: 56 cover (round for artists), title 15, E 7 after, gray 12.6 line or a custom second line, chevron or ••• at the end, 76 tall.
- **D. Box row**: `BoxSongRow` / `BoxArtRow`, today's `SettingsSongRow` / `SettingsArtRow` moved to Views/Shared/BoxSongRow.swift. Songs inside list boxes (tools, history details, pickers): 44 cover, title 17, gray 13 line, end slot, optional dimmed state.

Now Playing's queue keeps `UpNextRow`: it is Apple's queue (the Now Playing port), owned by that work.

### Which screen moves where, and what the owner will see

| Step | Screen | Row | On screen |
|---|---|---|---|
| R1 | (dead `popularRow`) | deleted | Nothing |
| R2 | Search, every section | C (same code, moved) | Nothing |
| R3 | Search lyric hits | C with a custom second line | Nothing |
| R3 | Stats (History after bug 78) Recently Played and ranked lists | C | Nothing: same 56 / 15 / 12.6 / 10. The History helper's "not counted" mark goes in C's end slot |
| R4 | Library Songs pages, Songs See All | B | The E badge becomes the gray 12-point list badge (was the 11.33 see-through one) and sits 7 after the title (was 6): hard to see |
| R4 | Artist Top Songs pages | B | Long titles scroll instead of ending in "…" |
| R4 | Top Songs See All | B | Title 15 → 17, rows 64 → 56 tall: the same row as the Top Songs pages above it; its lines stay |
| R5 | Archive, Trim, Files, album edit leaving songs | D (rename only) | Nothing |
| R5 | Duplicate review | D | Title medium → regular weight |
| R5 | History session songs | D | Gray line 15 → 13; the row's own spacing instead of raw 12 / 2; dimmed state kept |
| R5 | Favorite four picker | D | Gray line 15 → 13 |
| R6 | Library artist page era lists | A | Number 16 → 15.33, title 17 → 16 (the album page's tuned sizes); long titles wrap to 2 lines like albums; length and ••• kept |
| R7 | Tracker eras, pending, confirm | A | Same as R6; tokens and selection mark kept |
| R8 | School Top songs, Top 50 | B with rank | Cover 52 → 48, gray line 15 → 12, rank in the album number's look, white (bug 65) |

Badge choice: rows with covers (B and C) use the list badge, album track rows (A) keep the see-through one, so each row type has one badge.

Three instead of four (owner, D2): fold D into B, so songs in list boxes use B. The seven box screens get 48 covers instead of 44 and 56-point rows instead of about 52. Recommended: four, because D follows the 44-point rhythm every Settings box uses. Three only if the owner counts Now Playing's queue as a fifth look.

## 2. Buttons

### Today

| Style | Look | Uses |
|---|---|---|
| `.universal` (UniversalButton.swift) | Accent capsule, full width, 17 medium, 14 padding | 13 |
| `.universalCompact` | Same, 6 / 14 padding, as wide as its text | 8 |
| `.universalCircle` | Accent circle, 8 padding around the glyph | 1 (`ArtistPlayButton`) |
| `.appleSignIn` | White capsule, black text | 1 (CreateView.swift:71) |
| Raw `SolidGlassButtonStyle(...)` | Create's send arrows (CreateView.swift:132, 147: 36 circles), Create's gray email capsule (176), the floating star / Import audio (UniversalButton.swift:229) | 4 |
| `.glassPill` / `.glassPillCompact` | White text on a glass capsule; red text when the role is destructive | 26 / 9. The Sheets helper is making it look like the top-bar glass button (bug 49) |
| `DestructiveButton` | System red capsule (`.borderedProminent`) | 6. The Sheets helper is making it glass with a warning icon (bug 7) |
| `TopBarButton` / `TopBarMenu`, `look: .system` (ToolbarChrome.swift) | Drawn by iOS | Most top bars |
| `TopBarLook .clearGlass` / `.blueGlass` | Hand-sized 30 glass circles | Search Recent Searches remove X and pencil / check (SearchView.swift:426, 437), recap close X (SocialRecapReveal.swift:32) |
| `TopBarLook .plain` | Bare 22 × 21 glyph | Lyrics pane header (LyricsPane.swift:135, 168, 193) |
| `PopoverStepButtonStyle` (ArrowPopover.swift:26) | Steps inside arrow popovers | 1 |
| `GlassSwitcher` (ToolbarChrome.swift) | Sliding glass bubble | Search scopes |
| Album wheel (`ActionPill`, `CircleActionButton`) | Approved carousel | Album page |
| Now Playing presses (PressStyles.swift) and the port's own styles (Views/MCUI) | Apple's | Now Playing |

System styles used straight: `.glass` (Onboarding Skip, OnboardingView.swift:39; End Tour X, Tour.swift:278) and `.glassProminent` with amber (Onboarding Continue, OnboardingView.swift:74).

Hand-made button looks with no style:
- Album edit dot (AlbumEditPanel.swift:333, 66 glass circle); album cover edit pills (AlbumEditPieces.swift:42-51, clear glass, 18 / 11 padding).
- History month steps (HistoryMonthView.swift:55-63, raw 36 glass circles); History filter pill (SessionsHeader.swift:92: footnote and chevron, gray fill, raw 32 tall); undo bar (HistoryPieces.swift:103-126, glass capsule around a compact Undo).
- Stats period menu (RadioView.swift:307: footnote and up-down chevron, gray fill, 32 tall): the same pill as History's filter.
- Social reaction stamps (SocialView.swift:264-272, glass circles), profile code link bar (SocialProfileCode.swift:213), profile song play (44 white circle), sent-song play (30 white circle).
- Now Playing queue star (QueueListView.swift:128-150, 32 circle, white 15%), the four mode pills (205-226, one `modePill` function at 528), comment count, chips and reply X (SongCommentsViews.swift:15-30, 236-255, 336).
- Lyrics "Attach Lyrics…" (LyricsPane.swift:376-386, white 16% capsule).
- Library artist page chips (LocalArtistCatalogView.swift:167-195).
- Section header links, three copies: Library "See All ›" (`LibrarySeeAllHeader`, LibraryHome.swift:3), artist `sectionHeader` / `sectionHeaderLink` (OnlineArtistView.swift:246, 257), Trackers `sectionHeader` (HomeExploreView.swift:140).

Being changed now by the helpers (Step 0 re-checks them): Now Playing star, •••, mode pills and comment button (Playing, bug 11); artist chips and the album dock (Pages, bugs 32-35); profile song play and Social words turned into icons (Social, bugs 57, 61, 71); X buttons and the top-bar checkmark (Sheets, bugs 25, 38); See All → arrow (Home, bugs 46-47); undo bar → glass toast (History, bug 79).

### After: five families

1. **Accent** (solid app color, the main action on a page): `.universal` (full width), `.universalCompact` (small), `.universalCircle` (36 round, one 16-point glyph box), the floating star / Import audio (approved Dec 8). Sign-in keeps `.appleSignIn` plus a named gray style for Create's email button (same look, only named).
2. **Glass** (see-through, everything else): top-bar buttons (`TopBarButton` / `TopBarMenu`, drawn by iOS, no `look:`), `.glassPill` / `.glassPillCompact` (the top-bar glass after the Sheets change), a new `.glassCircle` (round glass icon button away from the top bar; the caller gives the size), and the album wheel (approved, its own).
3. **Danger**: `DestructiveButton` only (glass with a warning icon after the Sheets change).
4. **Pickers**: `GlassSwitcher` (one of several, sliding highlight: Search scopes, artist chips after bugs 34-35, comment sort chips) and a new `MenuPill` (small gray pill that opens a menu: Stats period, History filter, `Design.Control.small` tall).
5. **Kept apart on purpose**: `PopoverStepButtonStyle` (no glass on glass in arrow popovers, an existing rule), Now Playing's port presses, Onboarding Continue (amber, the onboarding's own colors; owner D4).

### The owner's six links

| Link | Places | Difference found | Change | Owner sees |
|---|---|---|---|---|
| 1. Top bar + Skip | Top-bar buttons (ToolbarChrome.swift:86, 107); Skip (OnboardingView.swift:39, `.buttonStyle(.glass)`) | Skip is a free-standing system glass button; top-bar buttons are drawn by iOS in a bar | Skip uses `.glassPillCompact`, which is the top-bar glass after the Sheets change (one line). If it doesn't measure like a top-bar button (44 tall, 17-point text), give the onboarding a real top bar and put Skip in it | Skip looks like a top-bar button |
| 2. Red buttons | Queue tab (QueueFileRows.swift:108, QueueTabView.swift:80); Archive, Sign out, Disconnect, Remove Module (ArchiveView.swift:84, BackendSettingsView.swift:121, 334, ModulesView.swift:293) | Already one style (`DestructiveButton`). The board drew the Queue tab's 20-point side gap as if it were inside the button | Nothing in the button: the Sheets helper's change (bug 7) gives all six the same glass and warning icon. Each lines up with the rows or boxes above it | All red buttons alike |
| 3. Undo + Restore (full-width accent) | Text: Undo/Redo (LibraryChangesView.swift:244), Agree (OnboardingView.swift:414), Connect (BackendSettingsView.swift:131, 341), Use current song (301), Import Audio (UniversalButton.swift:133), Add Module (ModulesView.swift:62), Reply (SocialInbox.swift:55). Icon and text: Restore This Version (PlaylistHistoryView.swift:339), Resume / Play from Here Again (SessionDetailView.swift:35), Open in Genius (LyricsPopovers.swift:97) | Same style; only 3 have an icon | Recommended: text only, the 3 lose their icon. Or icons on all 11 (owner D1). The empty Library's two side-by-side pills keep their icons (UI library pick, Dec 8) | One look |
| 4. Clear + Undo (compact accent) | Icon: Clear (QueueListView.swift:390), Use automatic (ArtworkManagerView.swift:161). Text: Merge, Unmerge (AlbumMergerView.swift:206, 229), Undo (HistoryPieces.swift:120), Show All (`ShowAllButton`, HistoryPieces.swift:137), Clear (BackendSettingsView.swift:286), Get (ModulesView.swift:165) | Same style; only 2 have an icon | Same answer as link 3 | One look |
| 5. Circle arrows | Create's send arrows (CreateView.swift:132, 147: raw style, padding 10, 36 circle, 16 glyph box); artist play (`ArtistPlayButton`, `.universalCircle`, padding 8, footnote glyph: about 32) | 4 points of size and a smaller, lighter glyph | `.universalCircle` draws a fixed 36 circle with a 16-point bold glyph (Create's tuned numbers move into the shared style); Create's arrows use it | Artist play button 4 points bigger (owner D6: 36 or 32) |
| 6. Queue mode pills | QueueListView.swift:205 (shuffle), 213 (repeat), 218 (repeat.1), 223 (waveform), all through `modePill` (528) | Already one function and one capsule (71.67 wide, up to 38 tall). The board read each glyph's inner box (15.3 / 15 / 10.3 / 12.7). The glyphs are 19 / 18 / 22 / 17.3 points so the four symbols look equally big | After the Playing helper's glass (bug 11): the eight raw numbers in the calls move into one table in `Design.NowPlaying` (they slipped past the Design check because they are arguments). Keep the per-glyph sizes (recommended) or one size for all (owner D3) | Four pills alike |

### Duplicates to delete

- `TopBarLook` `.clearGlass` / `.blueGlass` / `.plain`, the hand-sized branch of `TopBarGlyph` and `Design.Shared.topBarGlassSize`. Search's Recent Searches buttons become `.glassCircle` plus the shared glass checkmark (bug 38); the X buttons go with bug 25; the Lyrics header's three glyphs get a private Lyrics glyph with the same 22 × 21 numbers until Apple's lyrics header replaces them. Then `TopBarButton` has no `look:`.
- The red-text branch of `GlassPillButtonStyle`. Its only two users are the same action with two labels: "Reset to Embedded File Tags" (TagEditorPopoverView.swift:103) and "Reset to File Tags" with an icon (AlbumEditPanel.swift:297). One label, `DestructiveButton`.
- Create's three raw `SolidGlassButtonStyle(...)` calls (`.universalCircle` and the named gray style).
- `.buttonStyle(.glass)` on Skip and End Tour (link 1; End Tour also loses its X with bug 25).
- Stats period menu and History filter pill, the same pill twice: one `MenuPill`.
- Hand-made glass and flat circles (History month steps, reaction stamps, and whatever the Playing and Social helpers leave of the queue star, comment reply, profile and sent-song play): `.glassCircle`.
- Small hand-made capsules (album cover edit pills, Attach Lyrics…, comment count): `.glassPillCompact`.
- Three section header links: one `SectionHeader` (title and arrow, the whole row tappable), built after bug 46 gives Library the arrow.
- The dead `popularRow` / `popularBlock` / `popularSongs` and `Design.Album.relatedRowTop`.

## 3. Numbers

Most font-size combining happens through the rows in part 1 (five screens' titles and gray lines take their row's sizes). The rest are Design.swift values that do the same job on the same kind of element.

### Same value, same job, different names (rename to one; nothing moves)

| Group | Names today | Keep | Why one |
|---|---|---|---|
| Two-across tile grid | `Create.dropsSide`, `Library.playlistsSide`, `Trackers.exploreGridSide` (21.33); `Create.dropsTop`, `Library.playlistsTop` (18.33); `Create.dropTileBottom`, `Library.playlistTileBottom` (18); `Create.dropTileSize`, `Library.playlistTileSide` and raw 169 at HomeExploreView.swift:34-35 (169) | A new shared `Design.TwoAcross`: side 21.33, top 18.33, bottom 18, tile 169 | Same 2-across grid in Library playlists, Create drops and Trackers explore |
| Era cover | `Library.eraCoverSide`, `Trackers.versionBannerArt`, raw 320 at ArtistCatalogView.swift:428, 431 | 320, one name | Same big era cover |
| Album header cover | `Shared.albumHeaderArtSide`, raw 254 at ArtistCatalogView.swift:720, 721 | `Shared.albumHeaderArtSide` 254 | Trackers copies the album header |
| Now Playing pane header | `Lyrics.lyricsSubheadTop` / `NowPlaying.queueSubheadTop` (20.3), `lyricsSubheadHeight` / `queueSubheadHeight` (21), `lyricsSideInset` / `queueSubheadSide` (33), `lyricsLinesTop` / `upNextListTop` (18.7), `lyricsEmptyTop` / `queueEmptyTextTop` (106) | One set of `Design.NowPlaying.pane…` values | The lyrics and queue panes swap in the same slot and share a header |
| Album action button | `Album.actionCircle`, `actionPillHeight`, `actionWheelHeight`, `dockFlyerSide` (48) | `Album.actionSide` 48 | One button; the flyer is that button moving to the top bar |
| Stat numbers gap | `QueueTab.queueStorageStatGap`, `Stats.headerStatGap` (28) | 28, one name | The same row of big numbers; the History helper's session numbers (bug 23) should use it too |
| Empty message side inset | `Library.favoritesEmptyInset`, `QueueTab.duplicateEmptyInset` (40) | 40, one name | Same empty-state text |
| New-item tile icon | `Create.newDropIconSize`, `Library.newPlaylistIcon` (34) | 34, one name | Same "+" tile |
| Glass card corner | `Social.songCardCorner`, `Social.backroomShareTileCorner`, `Social.podiumSignCorner`, `Shared.glassSwitcherCorner` (22) | `Corner.glass` 22 | Glass cards and bars; the comment bar joins if the Playing helper makes it glass (bug 10). After the Social helper's card fixes |
| Chat bubble | `Social.chatBubbleCorner`, `Social.socialSentSongCorner` (19); `Social.repliedCardGap`, `Social.socialSentSongTextGap` (1) | 19 and 1, one name each | A sent song is a chat bubble |
| Art outline | `Shared.artworkViewPadding`, `Shared.viewPadding` (6, the 1/6-point inset) and the same outline drawn twice (ArtworkView.swift:186-198, Theme.swift:58-77) | One helper, one value | Same hairline on every cover |
| Search row | `Search.featureSubtitleSize`, `Stats.keyRowSubtitle` (12.6); `Search.chevronSize`, `Stats.chevronSize` (14) | `FeatureRow`'s own, with R3 | The Stats rows are copies of the Search row |
| Old album-row copies | `Library.artistTrack…` (number width 14, gap 13, rule 51, top 15.21, bottom 15.44) and `Trackers.track…` (the same plus leading 24) | Gone with R6 and R7. If D5 skips R6, the Library ones point at the `Album` names | Copies of the album row's numbers |

### Under 1 point apart, same job (one moves; can't be seen)

- Title-to-badge gap in rows with covers: `Artist.songBadgeGap`, `Search.featureTitleGap` (7) and Library Songs' `Space.s` (6) → 7, with R4. Album track rows keep `Album.dividerBadgeGap` 5.66 (tuned to Apple's album list).

### Left apart on purpose

- Now Playing glyph fonts 20.3 / 20.6 / 21 (AirPlay, lyrics, queue glyphs) and speaker 13.9 / 14.2: each measured against Apple's own glyph.
- `NowPlaying.transportPlayGap` 69.66 and `transportPrevGap` 69.67: each gives a measured ink gap (69.33 and 73), equal only by chance.
- The album page's tuned values: 15.1 description, 15.33 track numbers, 15.67 footer, 16.36 / 14.2 / 1.94 paddings, 1.97 line spacing, 14.33 wheel spacing.
- Queue art corner 8.5 and album header corner 9: different covers, both measured.
- Comment bubble 18 (Now Playing) and chat bubble 19 (Social): each from its own approved design page.
- Page dots 7 (Stats) and 8 (Onboarding): the onboarding has its own design.
- `Page.side` 20 and `List.side` 16: page margin and list box margin are different jobs.
- Cover corners: `ArtworkView.corner` (4% of the side, rows) and `TileGrid.corner` (4% + 1, measured on grid tiles) both stay. `SocialCover` uses the tile formula for its row covers; the Social helper's "too square" fixes (bugs 71-72) may settle that.
- The three two-across grids use fixed 169 tiles tuned on one phone width. `TileGridView(columns: 2)` would fit every phone but moves tiles by about 6 points: ask the owner later, not in this pass.

### Raw numbers still outside Design.swift

- History's 60 (in scripts/one-design-file.baseline): into a `Design.History` section once the History helper's fixes land (TODO item), reusing shared values only where the job and the value are the same.
- About 60 cover sizes passed as arguments (`ArtworkView(url: …, size: 48)` and the like) and the queue mode pills' 8 numbers: the Design check doesn't read arguments (part 4). The rows in part 1 absorb most of them.
- Values nobody uses: `Design.List.side`, `Design.TextSize.largeTitle`, plus the names the steps above free.

## 4. Checks

Each new check gets a CLAUDE.md table row, a gate.sh line ending in `|| exit 1`, and a test in scripts/tests that builds in its own `tmpdir=$(mktemp -d)` with good and bad fixtures. Existing cases go in a baseline file, like the other one-path checks.

1. **Four song rows** (`scripts/one-song-row.py`, `scripts/tests/one-song-row.test.sh`, `scripts/one-song-row.baseline`). Under Backroom/Views (MCUI and Chroma exempt), outside the four row files, it fails when:
   - `ExplicitBadge.song(` or `ExplicitBadge.list(` is called (only rows show the badge; Now Playing uses `.nowPlaying`);
   - `Palette.trackNumber` is used outside Views/Album and ExplicitBadge.swift (the number column belongs to the track row);
   - a cover (`ArtworkView`, `SocialCover`) is 40 to 64 points, given as a number or a Design name (read the way scripts/design-map.py reads Design.swift).
   Cards and pickers that stay go in the baseline. CLAUDE.md row: "Song lists use the four shared rows: `SongRow` (albums, playlists, artist eras), `SongListRow` (Library Songs, Top Songs, charts), `FeatureRow` (Search, History lists), `BoxSongRow` (songs in list boxes); Now Playing's queue keeps `UpNextRow`." Existing tests to update in the same steps: scripts/tests/song-row-badge.test.sh (extract `SongListRow` from its new file), scripts/search-one-row.sh (Search uses `FeatureRow`), scripts/tests/pin-playing-bars.test.sh (EqualizerBars stays in AlbumSongRow.swift), scripts/album-snapshots/workflow.py if it names rows.
2. **Shared button styles only** (swiftlint, test `scripts/tests/one-button-style.test.sh` running swiftlint on fixtures). Widen `one_action_button` to also catch `SolidGlassButtonStyle(`, `GlassPillButtonStyle(`, `.buttonStyle(.glass)`, `.buttonStyle(.glassProminent)`, `.buttonStyle(.bordered)` and `.buttonStyle(.borderedProminent)` outside UniversalButton.swift (Onboarding Continue goes in `.swiftlint-baseline.json` if D4 keeps it). Add `one_button_style_type`: a new `ButtonStyle` or `PrimitiveButtonStyle` type only in UniversalButton.swift, ArrowPopover.swift and NowPlaying/PressStyles.swift. Fix `one_destructive_settings_button`'s message: it still says `.universal`, the rule is `DestructiveButton`.
3. **No hand-made glass buttons** (`scripts/no-hand-glass-button.sh`, test, baseline): `.glassEffect(` with `.interactive()` outside the shared button files (UniversalButton.swift, ToolbarChrome.swift, the album wheel's files) fails. Share tiles, chat bubbles and the toast go in the baseline.
4. **Accent buttons and icons**: once D1 is answered, scripts/text-button-universal.py also fails on a `.universal` / `.universalCompact` button whose label has an icon (`Image`, `icon:`, `systemImage:`), with the empty Library's pair as the one exception (or the opposite rule, if the owner picks icons).
5. **Top-bar looks**: deleting `TopBarButton`'s `look:` makes any hand-sized top-bar glass a compile error; scripts/top-bar-one-button.baseline loses its glass entries.
6. **Numbers**:
   - scripts/one-design-file.py also reads cover and grid sizes: `size:` / `side:` of `ArtworkView`, `SocialCover`, `SocialAvatar`, `AvatarImage`, `ArtistPhotoView`, `ArtworkGridTile`, and `GridItem(.fixed(...))`. What's left after the row steps goes in its baseline.
   - `scripts/design-twins.py`, `scripts/design-twins.allow` and a test: a value added to Design.swift after the pass (a name not in `scripts/design-names.baseline`) fails when another value of the same kind (corner, font size, cover side, control height) is within 1 point, unless the allow file lists the pair with a reason. That keeps the merged groups from growing back without listing today's look-alikes by chance. Last step; drop it if it turns out noisy.

## 5. Order of work

Small commits, each with the gate green. Steps are installed in batches (one IPA build and one phone install per batch, per the repo's rule); each step names what the owner checks on the phone.

### Step 0: before any code
- All six helpers' fixes merged; work on top of them, never alongside.
- Refresh the lists in this file (a song-row grep for `ExplicitBadge`, `Palette.trackNumber` and 40-64 covers; `.buttonStyle(` counts; `ButtonStyle` types; `.glassEffect(.regular.interactive`; `python3 scripts/design-map.py --write`) and commit the changes to this file.
- Ask the owner D1-D6 in one message, with the recommended answers.
- Add a "Design pass" section to TODO.md that points here.

### Batch 1: nothing should look different
| Step | What | Owner checks |
|---|---|---|
| 1 | R1: delete the dead popular rows, the `popularSongs` parameter (its test at AlbumDetailView.swift:1582 is always true) and `Album.relatedRowTop` | Album page as before |
| 2 | R2: lift Search's row into `FeatureRow`; scripts/search-one-row.sh points at it | Search as before |
| 3 | R3: Stats / History lists and lyric hits use `FeatureRow` | Stats / History lists and Lyrics search as before |
| 4 | Part 3's same-value groups (not the old album-row copies), the raw 320 / 254 / 169, the one outline helper; regenerate DESIGN-MAP | Library playlists, Create, Trackers, Now Playing lyrics and queue panes, Social cards and chats, covers as before |
| 5 | Name Create's gray email button style | Create sign-in as before |

### Batch 2: song rows
| Step | What | Owner checks |
|---|---|---|
| 6 | R4: `SongListRow` for Library Songs, Songs See All, artist Top Songs, Top Songs See All | Rows look alike in all four; badge right after the title; See All rows like the Top Songs pages |
| 7 | R5: `BoxSongRow` for Archive, Trim, Files, album edit, Duplicates, History session songs, Favorite four | Duplicate titles regular; History and Favorite four gray lines smaller |
| 8 | R6: Library artist page eras use `SongRow` (only if D5 keeps that page) | Era rows look like album rows |
| 9 | R7: Tracker eras, pending and confirm use `SongRow` | Same, with tokens and the selection mark |
| 10 | R8: School charts use `SongListRow` with the white rank (after the Social helper's bugs 62 and 65) | School Top songs match Library Songs, ranks white |
| 11 | Check 1 and the cover-size part of check 6; update the four existing tests | (gate only) |

### Batch 3: buttons
| Step | What | Owner checks |
|---|---|---|
| 12 | Links 3 and 4 (D1) and check 4 | Every accent button with or without icons, as picked |
| 13 | Link 5: `.universalCircle` 36 with a 16-point glyph; Create's arrows use it | Artist play button next to Create's send arrow |
| 14 | Link 1: Skip | Skip next to a top-bar button |
| 15 | Link 2 and the two Reset to File Tags buttons → `DestructiveButton`; delete the red-text branch | Every red button; both Reset to File Tags |
| 16 | Link 6: mode pill glyph table (after the Playing helper's bug 11) | Four queue pills |
| 17 | `TopBarLook` gone: Search Recent Searches buttons, Lyrics header glyphs | Recent Searches edit, Lyrics header |
| 18 | `.glassCircle`: History month steps, reaction stamps, leftover flat circles | History month arrows, reactions |
| 19 | `MenuPill`: Stats period and History filter | Both pills alike |
| 20 | `.glassPillCompact` for album cover edit pills, Attach Lyrics…, comment count | Those three |
| 21 | `SectionHeader` for Library, artist page and Trackers headers (after bug 46) | Section titles and arrows alike, whole row opens See All |
| 22 | Checks 2, 3 and 5 | (gate only) |

### Batch 4: numbers and leftovers (should look the same)
| Step | What | Owner checks |
|---|---|---|
| 23 | History's 60 raw numbers into `Design.History` | History screens as before |
| 24 | Cover sizes the rows didn't absorb into Design.swift | (gate only) |
| 25 | Delete unused names (`List.side`, `TextSize.largeTitle`, the freed ones) | (gate only) |
| 26 | Check 6's twins check | (gate only) |
| 27 | TODO.md: close the design pass items | |

### Owner decisions (ask in Step 0)
- **D1** Links 3 and 4: text only (recommended: 5 buttons lose an icon) or icons on all (14 gain one).
- **D2** Four song rows (recommended) or three (songs in boxes use the song row).
- **D3** Queue mode pills: keep the per-glyph sizes that make the four symbols look equal (recommended) or one size.
- **D4** Onboarding Continue: keep the amber glass (recommended; the onboarding's own colors) or `.universal`.
- **D5** Bug 36, which artist page stays: step 8 runs only if the Library artist page stays.
- **D6** Link 5: both circles 36 (recommended; Create's tuned size) or 32.
