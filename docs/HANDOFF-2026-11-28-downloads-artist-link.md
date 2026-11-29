# Handoff: downloads-artist-link (Nov 28 23:59)

## Goal
Owner talks through ab-17 (send every install notice and question there). This chat is the only installer; other chats send commits to include. Current owner asks (via ab-17): (1) HIGH: downloads got clunky since the album versions commits (c852f1d6, 6bd9a9eb, 8c694f4c): Bully (regular) download got stuck, restarted by itself, cancel didn't stop it, now only one song is downloaded. "Pull the phone log, prove each cause, fix with tests first; fix the cause, not symptoms; work with applemusicreplica-91." (2) From a library album, tapping the artist shows the local artist album list; its 3-dot menu should offer the real artist page, saved on the phone (names, covers, album list, never music) so it loads instantly. (3) Music bar didn't shrink on scroll on that local artist view.

## Owner's last 10 messages (word for word)
> Read docs/HANDOFF-2026-11-28-bully-dots.md first, then continue the work it describes.


## Standing choices
- Browser for ChatGPT and web tasks is Helium (the Chrome extension lives in Helium). Close the ChatGPT tab right after use, because it leaks RAM.
- Phone installs: scripts/sign-install.sh. If the phone is unreachable, sideload with AltStore (Anisette). Don't invent pairing hacks.
- Only the main Library & Settings chat installs. Other chats commit and ask it to include their commits. One compile at a time on the Mac.
- The owner answers by voice: no popup question tool. Ask questions in plain text, with detail (where in the app, what it does now, lettered options).
- Status, questions and install notices go to the go-between chat when one is running (check ListAgents), not straight to the owner.
- Phone off or busy: wait. Don't ask the owner to plug it in.

## Done (verified)
- Turning page dots (Library->Settings): ea136fc9, test scripts/tests/page-dots.test.sh; installed 11:49pm, owner hasn't commented on it yet.
- Donda 2 header showed Bully: 1ae170db (OnlineAlbumView keeps the album it opened with, @State). Owner checked 11:52pm: passes. Cause never proven (two Sonnet helpers found nothing; see below).
- Debug logs: 2d27699d ("album download started=... shown=... matched=" lines from AlbumDownloadHost + "album download tapped"), 0f959848 ("online album tracks landed").
- Music bar shrink on local artist view: 8f83361e (adds tabBarFollowsShownPage; new gate test scripts/tests/tab-bar-follows-page.test.sh proven red). NOT installed yet.
- Installs: 11:49pm (everything up to 1ae170db + other chats' c852f1d6, 6bd9a9eb, 8c694f4c, f0156a4f, 9101505d, dfd3241d) and 11:52pm (8a3faabb Search switcher height).
- Yellow warning icons on Bully songs + song moved to Archive: applemusicreplica-91 says it's its "also in another album" badge (menu = Move to Archive); fixing in its next commit. The archived song can be restored from Archive; tell the owner.

## Next
1. UNCOMMITTED in the working tree (mine): "Open Artist Page" in the local artist view's 3-dot menu. Files: AppleMusicReplica/Views/LibraryListsView.swift (LocalArtistCatalogView: linkedArtist/openArtistPage state, menu, navigationDestination, .task warming), AppleMusicReplica/Backend/Search/SearchService.swift (new ArtistPageLink enum at file end: Store "ArtistPageIDs" name->iTunes artist id via musicArtist search, warm() preloads SearchService.artistContent which is already a disk Store "ArtistPages"), AppleMusicReplica/Backend/Search/CatalogIdentity.swift (CatalogMerge.artistID(named:among:)) + 4 checks in scripts/tests/catalog-identity/main.swift (pass). Typecheck FAILS: SearchService.swift ~line 728 uses `.int`/`.string` dictionary helpers that are fileprivate in CatalogProviders.swift — move the lookup into CatalogProviders.swift as `ITunesProvider.artistID(named:)` (or make the helpers internal), re-run scripts/app-typecheck.sh, commit.
2. Download regression (high): pull Documents/amr-touch.log (command in docs/HANDOFF-2026-11-28-search-close-3.md) — the 11:49 build logs "album download ..." lines. Compare with behavior before c852f1d6. Suspects: AlbumVersionsPage / SwipePager building several LocalAlbumView pages (each with its own download state / onDownloadAlbum), OnlineAlbumVersionsPage, pending-batch resume (OfflineDownloadManager.savePendingBatch / resuming) restarting cancelled batches, AlbumDownloadHost ignoring AlbumDownloadSummary.tap (tap while downloading restarts instead of cancel). Coordinate with applemusicreplica-91. Tests first (scripts/tdd-red.sh).
   applemusicreplica-91 (23:59): the album page now builds BOTH version pages at once (two LocalAlbumViews scanning), and the deluxe page ran the sound check (decoding both files per song) while songs were downloading; failed reads were cached as "different" forever (fix coming). Library's one tile covers only the regular's download circle. It never touched OfflineDownloadManager. If the log points at two pages being built at once, tell it and it will build the neighbor page only during a swipe.
3. Earlier bug, still open: album download circle stays on the arrow while songs download (TODO.md). The owner skipped this check; the 2d27699d log lines should answer it.
4. Install 1-3 + 8f83361e + whatever applemusicreplica-91 sends; message ab-17 with the check list.

## Owner checks waiting
Build 11:52pm on the phone. 11:49pm list sent: 1 Donda 2 header (passed), 2 Bully download circle (skipped), 3 Library regular+deluxe one tile + version swipe, 4 Search BULLY / eternal sunshine regular version, 5 dots turn upright beside Import audio, 6 tile names cut off (passed), 7 Search switcher. 11:52pm: Search switcher slim again.

## Dead ends
- Two Sonnet helpers read the download and Donda 2 code paths; neither found a cause on paper (job ids match song sourceIDs; Apple artist page cards parse correctly; Donda 2 tracks not in library). Don't repeat static reading — get the phone log.
- The phone touch log pulled at ~23:40 was from an old 1:47pm Debug session; check the "touchlog started ... Build" line before trusting it.
- grep on scripts/sign-install.sh trips the one-install-per-batch hook; read it with the Read tool.

## Repo state
Uncommitted:
     M AppleMusicReplica/Backend/Local/AlbumVersions.swift
     M AppleMusicReplica/Backend/Local/MediaLibrary.swift
     M AppleMusicReplica/Backend/Search/SearchService.swift
     M AppleMusicReplica/Views/AlbumDetailView.swift
     M AppleMusicReplica/Views/LibraryListsView.swift
     M AppleMusicReplica/Views/LocalAlbumView.swift
     M AppleMusicReplica/Views/OnlineAlbumView.swift
     M AppleMusicReplica/Views/SwipePager.swift
    ?? .claude/skills/verify/evidence/
    ?? .gate-passed
    ?? .tdd/red/07de9df4fc99c73a4ca8d5ac96921f05fc07b03412b3d9b724feec31ecab251f.txt
    ?? .tdd/red/3bc7b9fe0cd189d98ef4f1f4c1926fcb38277ccd80e44044875a002c0b378a8b.txt
    ?? .tdd/red/66f74bd8d6d3f79288922eefe4f98b5caec274b118b00a9f3ca81083e11fde31.txt
    ?? .tdd/red/69b31ec809a026af279f38a756f8f9fd46e80b47a2b9c537cf2337de138c35fc.txt
    ?? .tdd/red/8caf91e6bacb2f7439f34ae3b377e901d6a2697b94a0ae4a86379117d11f33f3.txt
    ?? .tdd/red/ccb81f4189b579153a70666ed173cd1732f583cde0f1ad71824939387ba7125f.txt
    ?? .tdd/red/f273f2216bfe2ae50aae3b4c047869ef40e50d964d81d9ae69d5fc6bc2386e6e.txt
    ?? .tdd/red/f311d785dde30eef19bb15679f30efb80498589501b110333d4c4f497380bfad.txt
    ?? Stubs/ObservationPrivate.framework/Modules/ObservationPrivate.swiftmodule/arm64-apple-ios-simulator.private.swiftinterface
    ?? Stubs/ObservationPrivate.framework/Modules/ObservationPrivate.swiftmodule/arm64-apple-ios-simulator.swiftinterface
Not pushed:
