# Handoff: album-bugs (Nov 30 08:04)

## Goal
You are the Album Bugs chat. Task: docs/briefs/small-bugs.md, cut down by relay chat ab-13 (owner update, Nov 30) to two bugs:
1. "A Queen song from Stats history won't play."
2. "Album download circle stays on the arrow while the songs download" (owner, Nov 28, Bully deluxe); check shows only after tapping again.

Skip (reported fixed): Donda 2 showing Bully's cover, yellow warnings and "deleted" songs after a fresh install. The album page opening slowly is also reported fixed.

Brief rules: status and questions go to ab-13 with SendMessage, short and plain. Prove the cause from the phone log or code, failing test first, commit each fix. Never install: ask applemusicreplica-7d (installer; this replaces the installer named under Standing choices), then tell ab-13 what to check. Don't touch Views/Social/*, UniversalButton.swift, HomePage.swift, LibraryView.swift, TODO.md: send ab-13 the exact change.

New standing rule from the owner (via ab-13): when the task is done, don't stop or idle. Send ab-13 2 or 3 proposed next tasks or features in your area, one plain line each; the owner answers y or n; start on whichever get a y. Pass this rule into your handoff.

## Owner's last 10 messages (word for word)
> Read docs/briefs/small-bugs.md first, then do the task it describes.


## Standing choices
- Browser for ChatGPT and web tasks is Helium (the Chrome extension lives in Helium). Close the ChatGPT tab right after use, because it leaks RAM.
- Phone installs: scripts/sign-install.sh. If the phone is unreachable, sideload with AltStore (Anisette). Don't invent pairing hacks.
- Only the main Library & Settings chat installs. Other chats commit and ask it to include their commits. One compile at a time on the Mac.
- The owner answers by voice: no popup question tool. Ask questions in plain text, with detail (where in the app, what it does now, lettered options).
- Status, questions and install notices go to the go-between chat when one is running (check ListAgents), not straight to the owner.
- Phone off or busy: wait. Don't ask the owner to plug it in.

## Done (verified)
- No code changed, no bug fixed yet. Only this handoff is committed.
- Told ab-13 the scope was received and the phone was unreachable.

## Next
1. Pull from the phone (it showed "unavailable" at 07:57 Nov 30): `xcrun devicectl device copy from --device abs-iPhone.coredevice.local --domain-type appDataContainer --domain-identifier com.thirdparty.musicreplica --source "Documents/Play History.json" --destination <scratchpad>/history.json`, and the same for Documents/amr-touch.log. Bash timeout max is 60000.
2. Queen: find the Queen entries in the history and their source type (local file path, streamed row, tracker link). Facts so far:
   - TODO line dates from ea6282c3 (Nov 24 12:19). Earlier that morning 42afb268 made history load current-install file paths and 470b4d58 made a failed Stats tap show its reason under the Stats header. May already be fixed; not proven.
   - Path: RadioView.playStatsSong -> PlaybackCoordinator.play. Missing local file -> libraryTwin by file name, else "Audio file was deleted."
   - Untested guesses: tracker rows play their saved link directly (could be expired); PlayHistoryStore.tally picks the first entry with artwork for a top song, which can be an older dead copy.
3. Download circle: facts so far (log: .claude/skills/verify/evidence/noclick-2310/touch.log, Nov 28 3:25pm to Nov 29 11:09pm):
   - The report came before circle logging reached the phone (11:49pm Nov 28 build). In later logs every "shown=idle" line has running=0.
   - The long stuck session after that was every song failing ("HTTP -1") with the circle held on downloading. 9bbecb0b (Nov 29 00:15, after the report) fixed that and made waiting songs count as downloading. One later download went arrow -> ring -> check correctly. So it may already be fixed; not proven.
   - Lead to replay: log lines 22042-24066 (11:05pm build). Bully deluxe is added to the library at 504.7s, the online page finds its library page at 504.9s (OnlineAlbumView then swaps to LocalAlbumView, a new page whose tapped state starts empty), 26 songs finish at 519.8s. Whether this left the arrow showing is not proven.
   - Second lead (earlier helper): on library albums the circle sits in AnyView(thirdButton) inside ActionWheel in a List header; it might not redraw. Not proven.
   - Found: two ways to do one job. The album page uses its own AlbumRowDownload.statuses (AlbumDetailView.swift) while Library/artist rows use AlbumDownloads.statuses (Backend/Local/AlbumDownloads.swift, which checks the saved download list). Per CLAUDE.md merge them and ban the old way in gate.sh.
   - AlbumDetailView.swift has another chat's uncommitted edits (top bar buttons, dimmer icons). Don't commit their lines; arrange it through ab-13.
4. When both are done, tell ab-13, then send the 2 or 3 next-task ideas.

## Owner checks waiting
None from this chat.

## Dead ends
- Two Sonnet helpers read the download code on Nov 28 and found no cause (ids match, jobs change on the main thread, nothing else writes the circle's tapped state). Don't repeat that reading.
- No Queen song in the saved log, nor in the old September copy reverse/deviceart/Play History.json.
- Searching all past chat transcripts takes over 60s; filter by file first.

## Repo state
Uncommitted (all from other chats, none from this one):
     M AppleMusicReplica.xcodeproj/project.pbxproj
     M AppleMusicReplica/Backend/Search/CatalogProviders.swift
     M AppleMusicReplica/Theme.swift
     M AppleMusicReplica/Views/AlbumActionMenu.swift
     M AppleMusicReplica/Views/AlbumDetailView.swift
     M AppleMusicReplica/Views/ArtistCatalogView.swift
     M AppleMusicReplica/Views/HomeExploreView.swift
     M AppleMusicReplica/Views/HomePage.swift
     M AppleMusicReplica/Views/LibraryListsView.swift
     M AppleMusicReplica/Views/LibraryView.swift
     M AppleMusicReplica/Views/NowPlayingView.swift
     M AppleMusicReplica/Views/ToolbarChrome.swift
     M AppleMusicReplica/Views/UniversalButton.swift
     M CLAUDE.md
     M TODO.md
     M gate.sh
     M scripts/tests/page-dots.test.sh
     M scripts/tests/top-bar-one-button.test.sh
     M scripts/top-bar-one-button.baseline
     M scripts/top-bar-one-button.sh
