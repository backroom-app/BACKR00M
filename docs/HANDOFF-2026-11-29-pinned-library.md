# Handoff: pinned-library (Nov 29 02:08)

## Goal
Pinned Library chat (brief: docs/briefs/pinned-library.md). All talk goes through the relay chat ab-17 (SendMessage), never the owner directly. Never install (applemusicreplica-37 installs); tell ab-17 when ready.
Owner-approved design (still v3 + later answers): https://claude.ai/artifact/Hg2psehjjtnWUDepgZW9HS#artboard-Library-v3 and #artboard-Library-v3-edit
- Library page = fixed sections: Pinned (4x2, max 8, mixes albums/playlists/artists, no pin mark, hidden when empty except in Edit), Playlists 3x3, Recently Added 3x3 (always newest first; See All opens the full Albums list), Artists 3x3 round, Songs = sideways pages of 4 (same shared piece as artist Top Songs). Each has "See All ›". No category rows, no toolbars/chips. Sort button only in See All views.
- Edit: round glass pencil top right (same as Trackers' button); while editing it becomes a checkmark icon, tap ends editing. In Edit, Pinned is a drop area: drag albums/playlists/artists in, drag to reorder.
- Context menus: "Pin Album/Playlist/Artist" right above "Add to Playlist"; once pinned, "Unpin X" (pin.slash, not red) at the very bottom with a divider above. Songs can't be pinned.
- Favorites = floating round blue (accent) glass button bottom right above the music bar; swiping Library -> next page morphs it into the Import audio pill.
- No reload button on Library; refresh is automatic. Rename "Regenerate Database" to "Reload Library".

## Owner's last 10 messages (word for word)
> Read docs/briefs/pinned-library.md first, then do the task it describes.


## Standing choices
- Browser for ChatGPT and web tasks is Helium (the Chrome extension lives in Helium). Close the ChatGPT tab right after use, because it leaks RAM.
- Phone installs: scripts/sign-install.sh. If the phone is unreachable, sideload with AltStore (Anisette). Don't invent pairing hacks.
- Only the main Library & Settings chat installs. Other chats commit and ask it to include their commits. One compile at a time on the Mac.
- The owner answers by voice: no popup question tool. Ask questions in plain text, with detail (where in the app, what it does now, lettered options).
- Status, questions and install notices go to the go-between chat when one is running (check ListAgents), not straight to the owner.
- Phone off or busy: wait. Don't ask the owner to plug it in.

## Done (verified)
NOTHING COMMITTED YET. All written, uncommitted, typecheck not yet passed on the final version:
- Backend/Local/LibraryPinList.swift (pin rules) + scripts/tests/library-pins.test.sh (passes). Add it to gate.sh.
- Views/LibraryPins.swift: LibraryPins store (FileDefaults key amr.libraryPins.v1), PinMenuItem (.pin/.unpin spots), PlaylistMenu, ArtistMenu.
- AlbumActionMenu.swift: PinMenuItem in LocalAlbumMenu. PlaylistsView + LibraryArtistsView rows got context menus.
- Views/SongPages.swift shared pager; OnlineArtistView Top Songs switched to it. Gate: scripts/song-pages-one-path.sh + scripts/tests/song-pages.test.sh (pass; add both to gate.sh).
- Views/LibraryHome.swift: sections, LibrarySeeAllHeader, tiles, edit drop area (ReorderGrid + dashed slots + dropDestination).
- LibraryView.swift: nav rows, albums section, LibraryRow enum removed; LibraryHome in; LibraryEditItem toolbar button (page 0 only); navigationDestination to FavoritesView; .floatingCircleButton for Favorites.
- UniversalButton.swift: new floatingCircleButton (uses FloatingBottomRow, inTab: true, so dots sit at the left like on the Files page).
- LibraryListsView LibraryAlbumsView: now uses the shared album sort keys (amr.albumSort.v1 / amr.albumCustomOrder.v1), toolbar LibraryAlbumsTools (sort + pencil custom order + merge). LibraryAlbumOrdering: LibraryAlbumsHeader -> LibraryAlbumsTools, reload button removed.
- QueueFileRows.swift: "Regenerate Database" -> "Reload Library" (title, alert, button, message).
Swiftlint on the touched files: clean.

## Next
1. Run scripts/app-typecheck.sh (a run was in flight, task bnlpw88fc, started before the last edits) and fix errors.
2. LibraryView.swift also holds the Social chat's (applemusicreplica-72) UNCOMMITTED hunks (HomePage/SocialView: SwipePager count, switch, pageTitle). Agreed they commit first. If they still haven't, commit only my hunks (build the index blob with their 3 hunks reverted) or wait. Don't commit project.pbxproj (xcodegen output) or other chats' files.
3. Add library-pins.test.sh, song-pages-one-path.sh, song-pages.test.sh to gate.sh; CLAUDE.md rule rows (SongPages; pins only via LibraryPins/PinMenuItem); TODO.md entry. Commit (plain-words message).
4. Build the circle -> Import audio pill morph while swiping to the next page (one shared overlay driven by the SwipePager slide; Import audio is .floatingUniversalButton in BackendSettingsView).
5. Auto refresh: there's no folder watcher; it refreshes on app open (scenePhase active, forceScan) and after imports. Tell ab-17, ask if that's enough.
6. Message ab-17: ready for the installer, plus phone check list.

## Owner checks waiting
None yet: nothing installed. Planned list: sections and sizes, See All for each, Pin/Unpin in album/playlist/artist menus, Edit pencil -> checkmark and drag to pin/reorder, blue Favorites circle opens Favorites, Albums See All has the sort, Reload Library rename.

## Dead ends
- Hand-placing the circle in its own modifier fails lint (one_sheet_footer: ignoresSafeArea bottom only in UniversalButton/SheetHeights) and breaks the one-floating-row rule: use floatingCircleButton.
- Raw font sizes fail no_raw_font_size: use text styles.
- New code comments are blocked by a hook (no MARK lines).
- The project file is generated by xcodegen (app-typecheck runs it); don't hand-edit pbxproj.

## Repo state
Uncommitted:
     M .tdd/red/1927decff3080c55eca6e2257b5c5827517db24fa7928d626adbebed7103dec4.txt
     M AppleMusicReplica.xcodeproj/project.pbxproj
     M AppleMusicReplica/Backend/Local/DuplicateLibrary.swift
     M AppleMusicReplica/Backend/Search/CatalogIdentity.swift
     M AppleMusicReplica/Backend/Search/PlaybackResolver.swift
     M AppleMusicReplica/Views/AlbumActionMenu.swift
     M AppleMusicReplica/Views/DuplicatesView.swift
     M AppleMusicReplica/Views/LibraryAlbumOrdering.swift
     M AppleMusicReplica/Views/LibraryListsView.swift
     M AppleMusicReplica/Views/LibraryView.swift
     M AppleMusicReplica/Views/OnlineArtistView.swift
     M AppleMusicReplica/Views/PlaylistsView.swift
     M AppleMusicReplica/Views/QueueFileRows.swift
     M AppleMusicReplica/Views/UniversalButton.swift
     M TODO.md
     M scripts/tests/catalog-identity/main.swift
     M scripts/tests/duplicate-library.test.sh
     M scripts/tests/duplicate-library/main.swift
     M scripts/tests/duplicate-library/stubs.swift
    ?? .claude/skills/verify/evidence/
Not pushed:
    45ca63b7 Handoff: Social picks marked, Social page shell waiting to be committed
    1cfcc985 Duplicate Finder: no false "No duplicates" right after launch, the Duplicates page looks like the launch sheet, a song swiped right stays through Keep Best, the sheet fades above its buttons and stays half height, review cards follow the finger, success buzz
    7cde7723 Handoff: Social picks and Debug-only Social page
    23478d9f Handoff: owner picked per-version download audio
    6bd0e32c Handoff: latest phone build noted
    e281bbf6 Handoff: Bully download audio follow-up
    7716c5bc TODO: Bully regular and deluxe download the same audio
    d2e18eee The More by row on an album page leaves out the albums already shown under Other Versions
    40600e09 Swiping past the first or last page no longer moves the page at all
    72f8a36d Handoff: Duplicate Finder changes in progress
    5db1d933 While the Search left-edge swipe drops the keyboard, the tab switcher and results stay where they are; the debug log marks the keyboard steps
    bec9de63 The TV switch on music video rows uses the system small text style
    c3b43fd9 Handoff: add Other Versions / More by rule
    b79cfd25 Handoff: Bully sound check, zero stretch at the ends, artist page answer
