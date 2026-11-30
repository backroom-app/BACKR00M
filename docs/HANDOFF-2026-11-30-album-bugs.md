# Handoff: album-bugs (Nov 30 10:24)

## Goal
You are the Album Bugs chat. Task: docs/briefs/small-bugs.md cut down to two bugs:
1. "A Queen song from Stats history won't play."
2. "Album download circle stays on the arrow while the songs download" (owner, Nov 28, Bully deluxe); check shows only after tapping again.

Current rules from the relay chat (these replace ab-13 and the older installer under Standing choices):
- Relay chat is ab-07. Installer is applemusicreplica-67. See docs/briefs/resume-nov30.md.
- Owner rule: no installs until every chat is done; there will be one combined build. Commit as usual, don't ask the installer.
- Send ab-07 a 2-line status (done / doing / blocked) after every commit and at least every 30 minutes.
- When the task is done, don't stop: send ab-07 2 or 3 proposed next tasks in your area, one plain line each; start whichever get a y. Pass this rule into your handoff.
- Don't touch Views/Social/*, UniversalButton.swift, HomePage.swift, LibraryView.swift; send ab-07 the exact change. TODO.md only when ab-07 says so.

## Owner's last 10 messages (word for word)
> Read docs/briefs/resume-nov30.md first, then read docs/HANDOFF-2026-11-30-album-bugs.md (you are the Album Bugs chat), then continue the work.


## Standing choices
- Browser for ChatGPT and web tasks is Helium (the Chrome extension lives in Helium). Close the ChatGPT tab right after use, because it leaks RAM.
- Phone installs: scripts/sign-install.sh. If the phone is unreachable, sideload with AltStore (Anisette). Don't invent pairing hacks.
- Only the main Library & Settings chat installs. Other chats commit and ask it to include their commits. One compile at a time on the Mac.
- The owner answers by voice: no popup question tool. Ask questions in plain text, with detail (where in the app, what it does now, lettered options).
- Status, questions and install notices go to the go-between chat when one is running (check ListAgents), not straight to the owner.
- Phone off or busy: wait. Don't ask the owner to plug it in.

## Done (verified)
- 80bca4f7 download circle: album page and Library read download state through AlbumDownloads, which counts saved downloads. download-phase and download-status-one-path tests pass, whole app compiled. Not on the phone. Cause of the owner's report NOT proven.
- d3f79ec1 TODO.md: circle line now waits for the owner's check; Queen line says it needs the phone's play history (ab-07 asked for this edit).
- Sent ab-07: done, owner check steps, 3 next ideas, and that scripts/tdd-check.sh fails on 7ee66538 (another chat's commit: top-bar-one-button.test.sh has no red proof).

## Next
1. Send ab-07 the status that the handoff hook blocked: TODO lines committed (d3f79ec1); waiting on the combined build and y/n on the ideas.
2. Queen song, once the combined build gives phone access: `xcrun devicectl device copy from --device abs-iPhone.coredevice.local --domain-type appDataContainer --domain-identifier com.thirdparty.musicreplica --source "Documents/Play History.json" --destination <scratchpad>/history.json`, same for Documents/amr-touch.log (Bash timeout max 60000). Prove the cause, failing test first.
   - Path: RadioView.playStatsSong -> PlaybackCoordinator.play. Missing local file -> libraryTwin (matches by file name only, in LocalSearchIndex.shared.songs), else "Audio file was deleted." So a renamed or moved file reads as deleted; OfflineDownloadManager.localMatch already matches by title, artist and album.
   - Untested guesses: PlayHistoryStore.tally shows the newest copy WITH artwork for a top song, which can be a dead copy; tracker rows play their saved link (may be expired); 42afb268 and 470b4d58 (Nov 24) may already have fixed it.
3. Start whichever ideas get a y: (1) Stats history finds a renamed or moved song by title and artist instead of saying it was deleted. (2) Hide the download circle on albums already owned as files. (3) Album downloads skip music videos.

## Owner checks waiting
Not yet given as a build check list (no build). Sent to ab-07 for the combined build:
1. Download an album, close and reopen the app, open the album: the circle shows the check and songs show the downloaded mark.
2. During a fresh download the circle shows the ring.

## Dead ends
- Replayed .claude/skills/verify/evidence/noclick-2310/touch.log: no case of the circle idle while songs were running; the stuck sessions were every song failing "HTTP -1" (fixed by 9bbecb0b). Two earlier helpers read the download code and found no cause.
- Phone connection failed at 07:57, 10:15 and 10:17 Nov 30 (devicectl tunnel error).
- No newer copy of Play History.json on the Mac; only the old September one in reverse/deviceart, with no Queen song.
- A commit safety hook refuses `git add` of a folder: name every file. gate.sh and CLAUDE.md carry other chats' lines: stage only your own hunks (`git apply --cached`).

## Repo state
Uncommitted:
     M .tdd/red/c1cbfc45a72ac412dcf1dd4df7eeb643c5515496de7b6ce96b9ed12f5ad12f7b.txt
     M AppleMusicReplica.xcodeproj/project.pbxproj
     M AppleMusicReplica.xcodeproj/project.xcworkspace/xcuserdata/ab.xcuserdatad/UserInterfaceState.xcuserstate
     M AppleMusicReplica/Backend/Lyrics/LyricsService.swift
     M AppleMusicReplica/Backend/Modules/ModuleSearchFanout.swift
     M AppleMusicReplica/Backend/Search/AlbumFactsStore.swift
     M AppleMusicReplica/Backend/Search/AppleStoreLookup.swift
     M AppleMusicReplica/Backend/Search/CatalogProviders.swift
     M AppleMusicReplica/Backend/Search/SearchRepeat.swift
     M AppleMusicReplica/Backend/Search/SearchService.swift
     M AppleMusicReplica/Views/LocalAlbumView.swift
     M AppleMusicReplica/Views/LyricsPane.swift
     M AppleMusicReplica/Views/OnlineAlbumView.swift
     M AppleMusicReplica/Views/SearchView.swift
     M AppleMusicReplicaTests/SearchLogicTests.swift
     M docs/HANDOFF-2026-11-30-album-bugs.md
     M gate.sh
     M scripts/hooks/after-install.py
     M scripts/hooks/one-install-per-batch.py
     M scripts/hooks/workflow_transcript.py
Not pushed:
    92bf0d39 Handoff: speed and cache chat, project entries go in with their new files
    d3f79ec1 To-do: album download circle waits for the owner's check; Queen song waits for the phone's play history
    c6374ad4 Project file no longer lists a file that isn't in git; gate checks that every Swift file the project lists is in git
    996b2cfd Handoff: speed and cache chat, seven fixes compiled and waiting to be committed
    80bca4f7 Album page download circle and song rows show songs already saved on the phone as downloaded; the album page and the Library read download state the same way, and the gate stops a second way
    dd76f5f5 To-do: Social top bar picture is in
    e4492f08 Project file lists only files that are in git
    bb9e9cd4 Social page top bar shows only your profile picture (Debug builds)
    aab02958 Settings › Social (Debug builds): show me in school rankings switch with its note, School, Friend requests, Messages from, Profile song and Favorite four (pick up to four); gate checks the top-bar glyph under its new name
    3b3ba8ef Library tab shows the notification count; the Library star shows how many favorites there are
    09adaf25 Social (Debug builds): tapping a name or picture opens their profile: Add Friend or Message, profile song, Favorites, shared friends, and what they're known for, which opens the school page (top songs, top artists with their #1 listener, Top 50, each artist's listeners with medals, plays, time and songs); your own profile has Ghost mode (1 hour, 24 hours, 48 hours, until turned off)
    fd209557 Handoff: speed and cache chat, four uncommitted fixes waiting for builds to resume
    3e632475 Handoff: installer paused on the owner's order, one-command install ready, build reuse next
    421f3121 Debug builds log how long each part of an artist page takes to load
    7024e50c Installs of a commit wait their turn before switching the clean copy, so a second install can't change the code under a running build
    7ee66538 Album page dots, E badges, track numbers and downloaded marks brighten the album color behind them like Apple Music instead of painting flat gray; album, Trackers, artist and artist-group top bars use the shared top-bar buttons side by side with system spacing; gate stops hand-spaced top-bar rows and the old round 3-dot button
    14baf0bc One command installs a commit from the clean copy and lists what's new since the build on the phone; installs wait up to an hour for an unreachable phone instead of failing
    46584472 Social backend plan approved; phone alerts wait for the paid Apple account
    fb0bc046 Handoff: Queen song and download circle bugs, what is known and what to check next
    10453745 TODO: bottom-right circle checks for the owner
