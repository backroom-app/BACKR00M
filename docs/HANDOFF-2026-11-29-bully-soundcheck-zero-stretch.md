# Handoff: bully-soundcheck-zero-stretch (Nov 29 01:19)

## Goal
Owner (via ab-17, the go-between; reply to ab-17 in 4 lines max): (1) run the Bully sound check now that the regular BULLY was re-downloaded, and say which deluxe songs differ; (2) album version swipe end limits: "zero stretch, not 24 points", only at the first/last version, normal swiping unchanged; (3) confirm that regular BULLY showing on Kanye's artist page (Apple shows only the deluxe) is because the owner has it downloaded in the library.

## Owner's last 10 messages (word for word)
> Read docs/HANDOFF-2026-11-29-album-carousel-swipes.md first, then continue the work it describes.


## Standing choices
- Browser for ChatGPT and web tasks is Helium (the Chrome extension lives in Helium). Close the ChatGPT tab right after use, because it leaks RAM.
- Phone installs: scripts/sign-install.sh. If the phone is unreachable, sideload with AltStore (Anisette). Don't invent pairing hacks.
- Only the main Library & Settings chat installs. Other chats commit and ask it to include their commits. One compile at a time on the Mac.
- The owner answers by voice: no popup question tool. Ask questions in plain text, with detail (where in the app, what it does now, lettered options).
- Status, questions and install notices go to the go-between chat when one is running (check ListAgents), not straight to the owner.
- Phone off or busy: wait. Don't ask the owner to plug it in.

## Done (verified)
- 4221ebbf + d8dfb704: a left swipe on a song row opens its delete only if the row has a delete or icon swipe action (TrailingSwipeMarker in ToolbarChrome.swift, PageSwipeStart in PageSwipeLanding.swift). page-swipe test proven red. Owner: regular ↔ deluxe swipe works (build 12:55am).
- 88be5d8f: yellow duplicate warnings show only when the sound check says the songs are the same recording (SameRecording in AlbumVersions.swift, shared with Duplicate Finder). version-duplicates test red first.
- 7f792732 + d09eb4a4: downloads never copy another version's file unless it's in the same folder or SameRecording says same (DownloadReuse.swift, download-reuse test red first, in gate.sh).
- dc03faa9: app-switcher zoom-out (PageCard draws pages taller while moving). The owner approved the look.
- 408a9fa3: Debug hook AMR_HOLD_PAGER=0.5 (environment) + AMR_AUTOALBUM holds the pager mid-swipe; still at .claude/skills/verify/evidence/carousel-hold-mid-20261129-005916.png.
- ff4d99fa: ends stretch at most 24 pt (PageSwipeDrag.rubberBand / edgeStretch) and cards don't zoom without a neighbor. On the phone in the 1:08am build. The owner now wants ZERO stretch.
- red proof for 94938f18's download-ring test saved (.tdd/red/09ee...), tdd-check passes.

## Next
1. Sound check: both folders are already pulled to /private/tmp/claude-503/-Users-ab-Projects-AppleMusicReplica/48d21b20-7dfa-4365-a96d-e545bace421c/scratchpad/bully/reg and /private/tmp/claude-503/-Users-ab-Projects-AppleMusicReplica/48d21b20-7dfa-4365-a96d-e545bace421c/scratchpad/bully/dlx (pulled after the owner's re-download; check that the reg files differ from dlx with md5 first). Write a small Mac swift script that compiles AppleMusicReplica/Backend/Local/SoundMatch.swift and compares each same-numbered pair (01-14, 16-18) with SoundMatch.compare(...).isSame; the regular has 15 BEAUTY AND THE BEAST, the deluxe has 19-20 + mp3 visualizers extra. Report the songs that differ to ab-17.
2. Zero stretch: in scripts/tests/page-swipe/main.swift change the edge expectations to edgeDrag(...) == 0 (both ends) and drop the "little give" one (requirement changed: add a 'Test-edit: owner wants zero stretch' trailer if needed), run scripts/tdd-red.sh, then set dragX = canMove ? total : 0 in PageSwipeDrag.changed and remove rubberBand/edgeStretch. Typecheck in the background (scripts/app-typecheck.sh; the output ends "ok: whole app compiles"; grep for "error"). Commit, then ask the installer applemusicreplica-37 to install.
3. Artist page: confirm in code that OnlineArtistView merges library albums (AlbumEditions.group, 934241a7 "Artist page shows deluxe and regular together"): the regular shows because it's in the library. Verify before answering.
4. New owner request (via ab-17): on an album page, an album shown under "Other Versions" must not appear again in the "More by <artist>" row (Bully regular shows in both). One rule through the shared AlbumEditions grouping: in LocalAlbumView.parts, moreBy comes from index.sameArtist(as:) and otherVersions from index.sameTitle(as:); drop from moreBy every album in the same AlbumEditions group / in otherVersions (also check OnlineAlbumView). Test first (a pure filter + a scripts/tests case), then commit and ask applemusicreplica-37 to install.
5. Reply to ab-17 in 4 lines max with 1, 3 and 4.

## Owner checks waiting
Build 1:08am (HEAD 797d8766): 1) regular BULLY, drag right: barely moves, no zoom (owner: wants zero); 2) deluxe, drag left: same; 3) normal swipe unchanged.

## Dead ends
- Launch arguments starting with "-" are eaten by devicectl: debug hooks must be env (DEVICECTL_CHILD_AMR_...).
- A frozen AMR_HOLD_PAGER still doesn't show the zoom (only a real drag does); the owner approved anyway, don't chase it.
- app-typecheck piped through grep exits 0 even with errors: read the output.
- Other chats leave uncommitted edits in the tree; commit only your own files by path.

## Repo state
Uncommitted:
     M .swiftlint.yml
     M AppleMusicReplica/Backend/Local/DuplicateLibrary.swift
     M AppleMusicReplica/Backend/Local/MediaLibrary.swift
     M AppleMusicReplica/ContentView.swift
     M AppleMusicReplica/Views/DuplicatesView.swift
     M AppleMusicReplica/Views/LyricsPane.swift
     M AppleMusicReplica/Views/PageSwipeLanding.swift
     M AppleMusicReplica/Views/RadioView.swift
     M AppleMusicReplica/Views/SheetHeights.swift
     M AppleMusicReplica/Views/SwipeDeckCard.swift
     M CLAUDE.md
     M gate.sh
     M scripts/tests/page-swipe/main.swift
    ?? .claude/skills/verify/evidence/
    ?? .gate-passed
    ?? .tdd/red/91c523b3a7b4c691f9ad66cbf758ea0b7e027a2ed39c9eb008be1eab26ea4c72.txt
    ?? Stubs/ObservationPrivate.framework/Modules/ObservationPrivate.swiftmodule/arm64-apple-ios-simulator.private.swiftinterface
    ?? Stubs/ObservationPrivate.framework/Modules/ObservationPrivate.swiftmodule/arm64-apple-ios-simulator.swiftinterface
    ?? Stubs/_AppIntents_SwiftUI.framework/Modules/_AppIntents_SwiftUI.swiftmodule/arm64-apple-ios-simulator.private.swiftinterface
    ?? Stubs/_AppIntents_SwiftUI.framework/Modules/_AppIntents_SwiftUI.swiftmodule/arm64-apple-ios-simulator.swiftinterface
Not pushed:
