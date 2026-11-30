# Handoff: speed-cache-2 (Nov 30 08:16)

## Goal
You are the Speed chat (docs/briefs/cache.md). Album page speed is DROPPED (already fixed). Do: artist pages load slowly (cache/speed them), and review the app cache for edge cases. Measure before/after from the phone log. Status and questions go to ab-13 (uds:/tmp/cc-socks/46983.sock) with SendMessage, short. Don't touch Views/Social/*, UniversalButton.swift, HomePage.swift, LibraryView.swift, TODO.md. Installer is applemusicreplica-7d (never install yourself).
Owner via ab-13 (Nov 30 about 8:12): PAUSE all Xcode builds and compile checks (app-typecheck, gate) until ab-13 says go. Keep editing; hold commits that need a compile. Small Mac-only swiftc tests are allowed.
New standing rule: when the list is done, send ab-13 2-3 one-line next-task ideas (owner answers y/n), start the y ones. Pass this rule on in any handoff.
A Social backend task was offered to this chat and then withdrawn: not ours.

## Owner's last 10 messages (word for word)
> Read /Users/ab/Projects/AppleMusicReplica/docs/HANDOFF-2026-11-30-speed-cache.md first, then continue the work it describes.


## Standing choices
- Browser for ChatGPT and web tasks is Helium (the Chrome extension lives in Helium). Close the ChatGPT tab right after use, because it leaks RAM.
- Phone installs: scripts/sign-install.sh. If the phone is unreachable, sideload with AltStore (Anisette). Don't invent pairing hacks.
- Only the main Library & Settings chat installs. Other chats commit and ask it to include their commits. One compile at a time on the Mac.
- The owner answers by voice: no popup question tool. Ask questions in plain text, with detail (where in the app, what it does now, lettered options).
- Status, questions and install notices go to the go-between chat when one is running (check ListAgents), not straight to the owner.
- Phone off or busy: wait. Don't ask the owner to plug it in.

## Done (verified)
- 421f3121: Debug timing lines for the artist page (web, parse, facts, module bio, total). Swift compile passed (only link error was another chat's unfinished floating-circle work). Not yet installed (installer queued it, then paused).
- Cache review (Sonnet helper, code reading only), 8 findings, below. #5, #7, #8 fixed (uncommitted).

Written, UNCOMMITTED, tests red then green, app NOT compiled:
A. Offline search retries: SearchRepeat.swift, SearchService.swift (`answered`), scripts/tests/search-repeat/main.swift; red proof .tdd/red/29c970bc...
B. Songs no longer saved as missing when a shared Apple lookup fails: AppleStoreLookup.swift, new scripts/tests/apple-store-lookup(.test.sh); red proof .tdd/red/28d5e015...
C. Artist page keeps saved born/from/bio when those lookups fail, and a loaded Apple page is saved even when songs/albums/videos all fail: new Backend/Search/ArtistPage.swift (page types moved out of CatalogProviders.swift), SearchService.swift, SearchLogicTests.swift, new scripts/tests/artist-page-kept(.test.sh); red proof .tdd/red/781a8f8d...
D. Speed: the artist page is published as soon as Apple's page is parsed, before facts and module bio (AsyncStream, `parsedPage` in SearchService.swift, `parsed:` closure on AppleArtistPageFetch.fetch). No test.

## Next
1. Send ab-13 this (the send was blocked by the context hook): "Speed chat: 4 changes written, waiting for your go to compile: offline search retries; songs no longer vanish; artist page keeps born/bio and shows before the extra facts finish. For whoever edits LyricsPane.swift: after a skip, a slow lookup for the previous song can replace the new song's lyrics. In load(), take the result into a local, then `guard !Task.isCancelled else { return }` before assigning `lyrics` (and don't clear `loading` for a cancelled load). Or tell me it's free."
2. On "go": scripts/app-typecheck.sh in background (Bash timeout over 60s only with run_in_background). Run /verify before each commit. Commit A, B, C, D separately, only your files. SearchService.swift holds A, C and D: split with `git apply --cached` (copies of the pre-D versions: scratchpad of the old chat /private/tmp/claude-503/-Users-ab-Projects-AppleMusicReplica/0c75928f-f4e6-41a0-9ca2-508ecb23adf4/scratchpad/snap/; may be gone). Add the two new tests to gate.sh in the same commits, staging only your lines (gate.sh has other chats' edits). Include the .tdd/red proof files. Add `Closes-bug:` or `No-test:` trailers (D: No-test).
3. Ask applemusicreplica-7d to install, pull the touch log (command in docs/HANDOFF-2026-11-29-installer-night.md, --source Documents/amr-touch.log), grep -a "timing artist". Compare "artist part page early" vs "artist part page". Before (Nov 29 logs): first paint 61-290 ms, Apple page 1.2-4.3 s (typically 3 s). Then tell ab-13 what to check: open a few artists not opened lately.
4. If the web page itself is the slow part, consider showing the disk copy in the first frame after relaunch (OnlineArtistView.init reads memory only; SearchService artistPages.restore).
5. Remaining findings (fix with red test first, or propose as next tasks):
   #1 failed lyrics lookup remembered as "no lyrics" 30 min (LyricsService.swift:16; ModuleRegistry.firstAnswer swallows errors; meanings same, kept until restart).
   #2 lyrics pane shows previous song after skip (LyricsPane.swift load(); file was being edited by another chat).
   #3 library album description lost for good if you leave while it loads or the web part fails (AppleSearchSuggestions.albumFacts(forTrackID:) returns `facts ?? AlbumFacts()`, LocalAlbumView ~501 saves with no cancel check; AlbumFactsStore.save).
   #4 dead stream link reused: ModuleRegistry.streamLinkFailed has no caller; PlaybackCoordinator.startEngine never watches item failure.
   #6 dead saved full-song match kept up to a year (PlaybackResolver.swift:28, no way to forget one).
6. TODO.md lines to send ab-13 at the end (don't edit): "Artist pages take forever to load: cache them" and "Review the whole app cache...".

## Owner checks waiting
None given yet.

## Dead ends
- Album page speed: dropped by owner.
- Old logs: "artist init cached=false" bursts are cheap (Similar Artists building destinations); ignored.
- `async let html = ... html(artistID:)` name clash fails to compile; it is `web` now.
- doctor.sh once said "app not installed": installer says the phone was unreachable.

## Repo state
Uncommitted:
     M .tdd/red/c1cbfc45a72ac412dcf1dd4df7eeb643c5515496de7b6ce96b9ed12f5ad12f7b.txt
     M AppleMusicReplica.xcodeproj/project.pbxproj
     M AppleMusicReplica.xcodeproj/project.xcworkspace/xcuserdata/ab.xcuserdatad/UserInterfaceState.xcuserstate
     M AppleMusicReplica/Backend/Local/AlbumDownloadSummary.swift
     M AppleMusicReplica/Backend/Local/AlbumDownloads.swift
     M AppleMusicReplica/Backend/Search/AppleStoreLookup.swift
     M AppleMusicReplica/Backend/Search/CatalogProviders.swift
     M AppleMusicReplica/Backend/Search/SearchRepeat.swift
     M AppleMusicReplica/Backend/Search/SearchService.swift
     M AppleMusicReplica/ContentView.swift
     M AppleMusicReplica/Views/AlbumDetailView.swift
     M AppleMusicReplica/Views/FloatingCircle.swift
     M AppleMusicReplica/Views/LibraryView.swift
     M AppleMusicReplica/Views/LyricsPane.swift
     M AppleMusicReplica/Views/SearchView.swift
     M AppleMusicReplica/Views/Social/SocialSample.swift
     M AppleMusicReplica/Views/Social/SocialView.swift
     M AppleMusicReplica/Views/ToolbarChrome.swift
     M AppleMusicReplicaTests/SearchLogicTests.swift
     M CLAUDE.md
Not pushed:
    3e632475 Handoff: installer paused on the owner's order, one-command install ready, build reuse next
    421f3121 Debug builds log how long each part of an artist page takes to load
    7024e50c Installs of a commit wait their turn before switching the clean copy, so a second install can't change the code under a running build
    7ee66538 Album page dots, E badges, track numbers and downloaded marks brighten the album color behind them like Apple Music instead of painting flat gray; album, Trackers, artist and artist-group top bars use the shared top-bar buttons side by side with system spacing; gate stops hand-spaced top-bar rows and the old round 3-dot button
    14baf0bc One command installs a commit from the clean copy and lists what's new since the build on the phone; installs wait up to an hour for an unreachable phone instead of failing
    46584472 Social backend plan approved; phone alerts wait for the paid Apple account
    fb0bc046 Handoff: Queen song and download circle bugs, what is known and what to check next
    10453745 TODO: bottom-right circle checks for the owner
    47fd8b57 Bottom-right circle: swiping from Settings to Social turns the pill into the bell, not the star; the symbol follows the page you land on; the bell is an outline with no notifications and filled with the count next to it when there are; the Library star is filled only when you have favorites
    572287ae Social brief: propose next tasks when done; backend waits for the owner's OK
    eb1f447a Social decisions: backend plan waiting for the owner's OK
    eb33cb28 Social (Debug builds): tapping a song (chat song card, reaction cover, the song row in the reply sheet) plays it: from the library when it's there, otherwise the full song through online playback (Debug treats everyone as paid)
    bfaf3815 Handoff: speed and cache chat, artist page timings and next steps
    ee0fd1bd Bug-report check at the end of each reply reads all commit messages in one go (under a second instead of over 50)
    a040fe2d Social (Debug builds): swipe down at the top of Social opens Inbox and swipe up at the bottom of Inbox goes back; Inbox keeps a count of new notifications that clears when opened; tapping a name or picture opens a profile placeholder; bigger reaction circles, three per row; more room around the reply field; no 'Only <name> sees your reply' line
    b5da7197 Library and Stats grid names fade out at the art's edge instead of ending in dots
    52052473 Handoff: grid name fade ready to commit
    901e7a71 TODO: Social built pieces and what's left
    2cb04b68 Social (Debug builds): every note, chat, bubble, recap card and reaction row responds to a tap with press feedback; tapping a note opens the reply sheet with big stamps and when they listened; holding a note shows Add to Favorites, Go to Artist, Add to Playlist, Share Song, Report; holding a bubble shows Copy and Show Time; Inbox reactions open full screen with the stamp and a Reply button; notes newest first; no send button, the keyboard's send key sends; chat name sits right of the picture; the Social circle is a bell that slides Inbox down from above; swipe pages are Library, Social, Settings
