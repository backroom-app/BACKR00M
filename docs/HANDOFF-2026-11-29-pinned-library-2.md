# Handoff: pinned-library-2 (Nov 29 02:31)

## Goal
Pinned Library chat (brief: docs/briefs/pinned-library.md; first handoff docs/HANDOFF-2026-11-29-pinned-library.md has the design). All talk goes through the relay chat ab-17 (SendMessage), never the owner directly. Never install: applemusicreplica-37 installs; tell ab-17 when it's ready.
Current batch the owner asked for (via ab-17), all to ship together:
1. Library grids (Playlists, Recently Added, Artists, Pinned) must look exactly like the Stats tab grids (sizes, spacing, corners, labels, round artist photos), as one shared piece, with a gate rule banning one-off grids.
2. App FREEZES when swiping between Library pages (from 37's hang reports): the main thread re-lays out forever. Cause: LibraryHome sized its cells from a width it measured itself. Fix = no self-measured width (done in the working tree, see Next). Add a gate rule against grids sizing themselves from their own measured width.
3. Top-bar buttons on Library / Albums See All (sort + pencil, and the Library edit pencil) have glass that's too small next to Stats: use one shared system-sized button like Stats. TDD: the test is written and proven red.
4. Edit mode: ONE dashed drop box instead of 8 spots, lights blue while dragging over it, drop anywhere pins it; pinned items still reorder (max 8).
5. Drag-to-pin never worked on the phone. The log has no drop, and settings.json has no amr.libraryPins.v1. Most likely the dashed outlines only caught drops on the stroke. New logic test is red-proven and now green. The box now logs drag began / box entered/left / drop.
6. NEW, not started: the music bar shrinks on scroll but no longer grows back at the top. Probably the new Library page and See All pages aren't hooked into the shared music-bar scroll tracking. Failing test if possible, fix with the shared piece.
7. CORRECTION to 6: the music bar never shrinks at all on the new Library page (so it never grows either). Hook the page's scroll into the shared music-bar scroll tracking. Check the See All pages too.
8. Songs See All must use the same compact song row as the Library page's Songs section (LibrarySongRow in LibraryHome.swift): one shared row piece.
9. BEFORE asking 37 to install (owner is frustrated: "jeez this is so bad"; don't use the owner as the tester): compare the new Library page with the old one (git show 2033d067^:AppleMusicReplica/Views/LibraryView.swift) for every behavior: music bar collapse/expand, swiping between pages (no freeze), context menus, See All lists, reordering. Mark each one same or different. Take screenshots of the Library page and Songs See All next to Stats (verify skill / phone screen capture). Send ab-17 that list together with the install request.
Dropped by the owner: album/artist reorder changes (reordering stays exactly as it was).

## Owner's last 10 messages (word for word)
> Read docs/HANDOFF-2026-11-29-pinned-library.md first, then continue the work it describes.


## Standing choices
- Browser for ChatGPT and web tasks is Helium (the Chrome extension lives in Helium). Close the ChatGPT tab right after use, because it leaks RAM.
- Phone installs: scripts/sign-install.sh. If the phone is unreachable, sideload with AltStore (Anisette). Don't invent pairing hacks.
- Only the main Library & Settings chat installs. Other chats commit and ask it to include their commits. One compile at a time on the Mac.
- The owner answers by voice: no popup question tool. Ask questions in plain text, with detail (where in the app, what it does now, lettered options).
- Status, questions and install notices go to the go-between chat when one is running (check ListAgents), not straight to the owner.
- Phone off or busy: wait. Don't ask the owner to plug it in.

## Done (verified)
- 2033d067 Pinned Library page (on the phone in the 2:23am build).
- 9852baee Favorites circle morphs into the Import audio pill on swipe (one FloatingMorph overlay on the SwipePager in LibraryView; BackendSettingsView takes `importing:` and hides its own pill). Whole app compiled. Not on the phone yet.
- 5dde32b0 Music folder watch (MusicFolderWatch NSFilePresenter on Documents, filter MusicFolderChange + test in gate; Work.mainOperations). Owner wanted no manual reload. Compiled. Not on the phone yet.

## Next
UNCOMMITTED in the working tree (mine): StatsLook.swift (new TileGrid / TileGridView / GridTile / ArtworkGridTile = the Stats grid as one piece; TileGrid.side uses the screen width, like Stats), RadioView.swift (Stats artist/album/song grids switched to it), LibraryHome.swift (rewritten on TileGridView, no measured width, LibraryAlbumTile/PlaylistTile/ArtistTile on GridTile, a single pinDropBox with dropDestination + isTargeted + logs, pinDrag helper), LibraryPinList.swift (+accepts/dropping), LibraryPins.swift NEEDS `func drop(_ payloads: [String]) -> Bool { let next = LibraryPinList.dropping(payloads, in: pins); guard next != pins else { return false }; save(next); return true }` (not written yet), scripts/tests/library-pins/main.swift (drop tests, red proof in .tdd/red), scripts/top-bar-one-button.sh + .baseline + scripts/tests/top-bar-one-button.test.sh + bad/Views/A.swift (red proof saved: 7dc7e179...).
NOT MINE in LibraryView.swift: the Social chat's hunks (HomePage.shown / SocialView / pageTitle). Commit LibraryView with them reverted (build the blob with python + git update-index --cacheinfo, as done for 2033d067 / 9852baee / 5dde32b0). Don't commit project.pbxproj or other chats' files (CatalogIdentity, PlaybackResolver, AlbumVersions, DatabaseStore, PreloadStore, catalog-identity test, Social/).
1. Add LibraryPins.drop. Check that LibraryHomeShelf.sideInset and LibraryTileLabels have no users left, and delete them if so (LibraryTileLabels is still defined in LibraryHome.swift).
2. Top-bar fix: add `TopBarButton(systemName:label:action:)` (Button { Image(systemName:).foregroundStyle(.white) }.accessibilityLabel) and `TopBarMenu` to ToolbarChrome.swift. Use them in StatsToolbar (RadioView, share + ellipsis), LibraryEditItem (LibraryView: drop circularEllipsisChrome; set sharedBackgroundVisibility(hidden ? .hidden : .visible) like Stats), and LibraryAlbumsTools (LibraryAlbumOrdering: sort Menu label + pencil). Run scripts/tests/top-bar-one-button.test.sh to green. Add it to gate.sh and a CLAUDE.md row.
3. Gate rule for the grids: a script banning `LazyVGrid(` in LibraryHome.swift and RadioView.swift, and `onGeometryChange(...size.width` feeding a cell width in LibraryHome.swift (grids go through TileGridView / TileGrid.side). Script + test + gate.sh + CLAUDE.md row.
4. Music bar grow-back (item 6 above): find the shared music-bar scroll tracking the old Library scroll used (grep MiniBar / tabBarMinimize / tabBarFollowsShownPage / onScrollGeometryChange in LibraryView history: git show 2033d067^:AppleMusicReplica/Views/LibraryView.swift). Red test first if it's testable.
5. swiftlint on the touched files, scripts/app-typecheck.sh (run in the background; it queues on a lock), then commit one fix per commit (grids+freeze, top bar, drop box+drop fix, music bar), with Closes-bug: trailers for the bug fixes (freeze, drop, top bar, music bar).
6. Update TODO.md (Pinned Library line: morph is built now, plus the batch). SendMessage ab-17: the commits, ready for installer 37, and the phone check list below. Tell applemusicreplica-4c (Artist Photos chat) the files are free; the round case of ArtworkGridTile in StatsLook.swift is the one place for their ArtistPhotoView.

## Owner checks waiting
On the 2:23am build (2033d067): sections, See All, Pin/Unpin menus, edit pencil, blue Favorites circle, Albums See All sort, Reload Library. Owner feedback is the batch above.
To send with the next build: 1) Library grids look like Stats. 2) No freeze when swiping Library -> Settings. 3) Top-bar buttons are the same size as Stats'. 4) Edit: one drop box, lights blue, drop pins. 5) Circle -> Import pill while swiping. 6) Add a song in the Files app with the app open, and it shows up. 7) Music bar grows back at the top.

## Dead ends
- Measuring the grid width in LibraryHome (onGeometryChange -> @State width -> cell size) = the page-swipe freeze. Use the screen width (TileGrid.side).
- The 8 dashed strokeBorder spots as drop targets: the drop never arrived (only the outline is hit-testable).
- `git add <folder>` is blocked by a hook: list the files.
- Hand-placed floating circles fail lint: use FloatingBottomRow-based modifiers (floatingMorphButton).
- Raw font sizes fail no_raw_font_size: TileGrid labels use .caption / .caption2 (same as Stats' 12/11 at default size).
- Touch log pull: xcrun devicectl device copy from --device abs-iPhone.coredevice.local --domain-type appDataContainer --domain-identifier com.thirdparty.musicreplica --source Documents/amr-touch.log --destination touch.log

## Repo state
Uncommitted:
     M AppleMusicReplica.xcodeproj/project.pbxproj
     M AppleMusicReplica/Backend/Artwork/ArtworkCache.swift
     M AppleMusicReplica/Backend/Local/LibraryPinList.swift
     M AppleMusicReplica/Backend/Search/AppleSearchSuggestions.swift
     M AppleMusicReplica/Views/ArtworkView.swift
     M AppleMusicReplica/Views/LibraryHome.swift
     M AppleMusicReplica/Views/LibraryView.swift
     M AppleMusicReplica/Views/PageDotsPlacement.swift
     M AppleMusicReplica/Views/RadioView.swift
     M AppleMusicReplica/Views/Social/SocialView.swift
     M AppleMusicReplica/Views/StatsLook.swift
     M scripts/tests/library-pins/main.swift
     M scripts/tests/page-dots.test.sh
     M scripts/tests/page-dots/main.swift
    ?? .claude/skills/verify/evidence/
    ?? .claude/worktrees/
    ?? .gate-passed
    ?? .tdd/red/0f981ac006a019d455319496b6eb53d00c58b13253fced6b9d05baf57514be9b.txt
    ?? .tdd/red/7dc7e1794ecc197366285cbbc477c0b59d9020cbeaeefdc0da2c613b15a94b74.txt
    ?? .tdd/red/84eab4c567831de639ad1d05250f6be473fac21cfd74a16c6a0be3e14e02cac2.txt
Not pushed:
    5dde32b0 Songs and album folders added, moved or removed in the music folder show up in the Library by themselves while the app is open
    9852baee The blue Favorites circle on Library turns into the Import audio pill while swiping to Settings, and back
    ec5f7609 TODO: Social picks and the built Listening Now and Inbox screens
    4ce46fee Social (Debug builds) shows sample screens: Listening Now has friend cards with Play / Up Next or Preview / Album and a comment thread (100 characters) on the first card; Inbox has a sent song with a quote, 4 emoji reactions, comments, Message opening a one-to-one chat, and Earlier rows
    aec70f88 Debug builds get a Social page between Library and Settings, with a Listening Now / Inbox switch
    2523c8a0 Downloading the regular or deluxe of an album picks that version's own upload, never reuses the other version's file without the sound check, and notes single-upload songs in the touch log
    2033d067 Library page is fixed sections: Pinned, Playlists, Recently Added, Artists and Songs in sideways pages, each with See All; the pencil turns into a checkmark and lets you drag albums, playlists and artists into Pinned; album, playlist and artist menus have Pin and Unpin; a blue Favorites circle sits bottom right; the album sort lives in Albums See All; Regenerate Database is now Reload Library; artist Top Songs and Library Songs share one sideways song pager
    b93ca800 A song swiped right to keep stays kept after the app is closed and installed again, and the launch sheet and Queue count skip songs with nothing left to remove
    ac3ee7e1 Handoff: per-version download audio fix, written and tested, not yet committed
