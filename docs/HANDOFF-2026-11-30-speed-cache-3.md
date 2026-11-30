# Handoff: speed-cache-3 (Nov 30 10:23)

## Goal
You are the Speed chat (docs/briefs/cache.md, docs/briefs/resume-nov30.md): faster artist pages and app cache edge cases, plus two lyrics bugs given by the relay chat. Owner's words (via ab-07): "sometimes it says there's lyrics already, it labels the title 'File', and it loads the wrong lyrics."
Relay chat: ab-07 (SendMessage, short, never the owner directly). Installer: applemusicreplica-67. Owner rule: NO installs until every chat is done; commit, then tell ab-07 "done" for one combined build. Status to ab-07 (done / doing / blocked, 2 lines) after every commit and at least every 30 minutes. When done, send ab-07 2-3 one-line next-task ideas (y/n).

## Owner's last 10 messages (word for word)
> Read docs/briefs/resume-nov30.md first, then read docs/HANDOFF-2026-11-30-speed-cache-2.md (you are the Speed chat), then continue the work.


## Standing choices
- Browser for ChatGPT and web tasks is Helium (the Chrome extension lives in Helium). Close the ChatGPT tab right after use, because it leaks RAM.
- Phone installs: scripts/sign-install.sh. If the phone is unreachable, sideload with AltStore (Anisette). Don't invent pairing hacks.
- Only the main Library & Settings chat installs. Other chats commit and ask it to include their commits. One compile at a time on the Mac.
- The owner answers by voice: no popup question tool. Ask questions in plain text, with detail (where in the app, what it does now, lettered options).
- Status, questions and install notices go to the go-between chat when one is running (check ListAgents), not straight to the owner.
- Phone off or busy: wait. Don't ask the owner to plug it in.

## Done (verified)
Nothing committed yet. All of it compiles: scripts/app-typecheck.sh said "whole app compiles" for this working tree (about 10:22). Small tests green: search-repeat, apple-store-lookup, artist-page-kept, album-facts-kept, lyric-sidecar; one-store, one-file-store, one-work pass. Red proofs in .tdd/red/ (29c970bc, 28d5e015, 781a8f8d, adb5ed8d, 922b4c9f). /verify skill was loaded; doctor.sh: phone available, backend ok, "app not installed" (device listing, probably the same flaky tunnel that blocks log copies).

## Next
0. From ab-07 (10:2x): commit 09adaf25 / e4492f08 removed the project entries for ArtistPage.swift, AlbumFactsRules.swift and LyricSidecar.swift because the files weren't in git. Commit each file together with its project entries in the same commit (new gate check scripts/project-files-in-git.sh). Never leave anything staged between commits: another chat's commit sweeps it in. Reply to ab-07 that you got this.
1. Commit, in this order, ONLY these files/hunks (other chats have uncommitted edits and may have staged ones: build each commit with a temporary index, GIT_INDEX_FILE, then `git reset -q HEAD -- <your paths>`). Attribution lines as the system reminder says. Do not edit any test .sh (the red proof is tied to its exact text).
   a. Songs no longer saved as missing when a shared Apple lookup fails: AppleStoreLookup.swift, scripts/tests/apple-store-lookup(.test.sh), proof 28d5e015, gate line. Closes-bug.
   b. A search no source answered runs again: SearchRepeat.swift, ModuleSearchFanout.swift, SearchView.swift (whole diff is mine), search-repeat/main.swift, proof 29c970bc, SearchService.swift = version A. Closes-bug.
   c. Artist page keeps saved born/from/bio, loaded Apple page saved even if songs/albums/videos fail: new Backend/Search/ArtistPage.swift, CatalogProviders.swift = version C, SearchService.swift = version C, SearchLogicTests.swift, artist-page-kept test, proof 781a8f8d, gate line, pbxproj lines for ArtistPage.swift (e4492f08 removed untracked files from the project list; scripts/app-typecheck.sh's xcodegen puts them back; stage only your lines). Closes-bug.
   d. Artist page shows as soon as Apple's page is read: rest of CatalogProviders.swift and SearchService.swift. No-test.
   e. A slow lookup for the previous song no longer replaces the new song's lyrics: LyricsPane.swift (whole diff). No-test (lives in a view task).
   f. Looked-up lyrics are no longer written beside songs, and such a copy is no longer read back as "File": LyricsService.swift, new Backend/Lyrics/LyricSidecar.swift, lyric-sidecar test, proof 922b4c9f, gate line, pbxproj lines. Closes-bug: it labels the title 'File', and it loads the wrong lyrics.
   g. Album description no longer lost when you leave while it loads or the web part fails: new Backend/Search/AlbumFactsRules.swift, AlbumFactsStore.swift, LocalAlbumView.swift, OnlineAlbumView.swift, album-facts-kept test, proof adb5ed8d, gate line, pbxproj lines. Closes-bug.
   Versions A and C: `python3 ~/.claude/tasks/ab/handoffs/speed-split.py <your scratch folder>` writes SearchService.A.swift, SearchService.C.swift, CatalogProviders.C.swift (from HEAD + current files; run before committing any of those two). Put them in with `git hash-object -w` + `git update-index --cacheinfo`.
   gate.sh: stage only the four lines for apple-store-lookup, artist-page-kept, album-facts-kept, lyric-sidecar. The download-status lines are another chat's.
2. Tell ab-07: commits done. Tell it the "File" cause: every looked-up lyric was saved as a file beside the song, then read back first, labeled "File", forever (not a missing title). Old copies identical to the app's saved copy are now ignored; a wrong guess already saved keeps showing under its real source until the refresh button picks another. Ask for one song name where it happened.
3. Proof from the phone still wanted: copying Documents/amr-touch.log failed twice (tunnel error). Command in docs/HANDOFF-2026-11-29-installer-night.md. Also list Documents with `xcrun devicectl device info files ... --recurse` and read the .lrc beside a wrong song, to see how the wrong match got fetched (lyrics module "best" result is not checked against the song).
4. After the combined build: pull the log, grep -a "timing artist", compare "artist part page early" with "artist part page". Before (Nov 29): first paint 61-290 ms, Apple page 1.2-4.3 s (typically 3 s).
5. Left from the cache review (fix with red test first, or propose): #1 failed lyrics lookup remembered as "no lyrics" 30 min (LyricsService sheets store; ModuleRegistry.answer swallows errors; meanings same); #4 dead stream link reused (ModuleRegistry.streamLinkFailed has no caller); #6 dead saved full-song match kept up to a year (PlaybackResolver.swift:28). Also: lyric files left beside a deleted or re-downloaded song still apply to a new file with the same name; artist page could show the disk copy in the first frame after relaunch.
6. At the end send ab-07 TODO.md lines (don't edit): "Artist pages take forever to load: cache them", "Review the whole app cache...".

## Owner checks waiting
None given yet. Nothing from this chat is on the phone since 421f3121 at most.

## Dead ends
- Album page speed: dropped by owner.
- "File is a placeholder title" guess: wrong; "File" is the source label for a lyrics file beside the song.
- Phone log copy: CoreDevice tunnel error twice around 10:19.

## Repo state
Uncommitted:
     M .tdd/red/c1cbfc45a72ac412dcf1dd4df7eeb643c5515496de7b6ce96b9ed12f5ad12f7b.txt
     M AppleMusicReplica.xcodeproj/project.pbxproj
     M AppleMusicReplica.xcodeproj/project.xcworkspace/xcuserdata/ab.xcuserdatad/UserInterfaceState.xcuserstate
     M AppleMusicReplica/Backend/Local/AlbumDownloadSummary.swift
     M AppleMusicReplica/Backend/Local/AlbumDownloads.swift
     M AppleMusicReplica/Backend/Lyrics/LyricsService.swift
     M AppleMusicReplica/Backend/Modules/ModuleSearchFanout.swift
     M AppleMusicReplica/Backend/Search/AlbumFactsStore.swift
     M AppleMusicReplica/Backend/Search/AppleStoreLookup.swift
     M AppleMusicReplica/Backend/Search/CatalogProviders.swift
     M AppleMusicReplica/Backend/Search/SearchRepeat.swift
     M AppleMusicReplica/Backend/Search/SearchService.swift
     M AppleMusicReplica/Views/AlbumDetailView.swift
     M AppleMusicReplica/Views/LocalAlbumView.swift
     M AppleMusicReplica/Views/LyricsPane.swift
     M AppleMusicReplica/Views/OnlineAlbumView.swift
     M AppleMusicReplica/Views/SearchView.swift
     M AppleMusicReplicaTests/SearchLogicTests.swift
     M CLAUDE.md
     M gate.sh
Not pushed:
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
    47fd8b57 Bottom-right circle: swiping from Settings to Social turns the pill into the bell, not the star; the symbol follows the page you land on; the bell is an outline with no notifications and filled with the count next to it when there are; the Library star is filled only when you have favorites
    572287ae Social brief: propose next tasks when done; backend waits for the owner's OK
    eb1f447a Social decisions: backend plan waiting for the owner's OK
    eb33cb28 Social (Debug builds): tapping a song (chat song card, reaction cover, the song row in the reply sheet) plays it: from the library when it's there, otherwise the full song through online playback (Debug treats everyone as paid)
    bfaf3815 Handoff: speed and cache chat, artist page timings and next steps
    ee0fd1bd Bug-report check at the end of each reply reads all commit messages in one go (under a second instead of over 50)
