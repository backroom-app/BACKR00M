# Handoff: album-bugs-2 (Nov 30 10:37)

## Goal
You are the Album Bugs chat. Tasks come from the relay chat **ab-07** (SendMessage, never the owner directly). Rules (newer than Standing choices below): the installer chat is applemusicreplica-67 and only it installs; send ab-07 a 2-line status after every commit and at least every 30 minutes; when done, send ab-07 2-3 proposed next tasks and start those that get a y; pass this rule into your handoff. Don't touch Views/Social/*, UniversalButton.swift, HomePage.swift, LibraryView.swift; TODO.md only when ab-07 says so.

Current asks from ab-07 / the owner:
1. Stats history finds a renamed or moved song by title and artist (yes: DONE).
2. Hide the download circle on albums owned as files: owner said NO, keep it.
3. Album downloads should download the real music video through the YouTube Music module ("use the existing module download path, not a new one"; failing test first; commit, no install, then tell ab-07 "done").
4. Latest from ab-07 (about 10:36): "Owner says install now. Commit whatever is finished and tested ... leave the half-done music video work uncommitted and unstaged, then reply ready with what's in. Don't publish the module update; owner hasn't said yes yet."

## Owner's last 10 messages (word for word)
> Read /Users/ab/Projects/AppleMusicReplica/docs/HANDOFF-2026-11-30-album-bugs.md first, then continue the work it describes.


## Standing choices
- Browser for ChatGPT and web tasks is Helium (the Chrome extension lives in Helium). Close the ChatGPT tab right after use, because it leaks RAM.
- Phone installs: scripts/sign-install.sh. If the phone is unreachable, sideload with AltStore (Anisette). Don't invent pairing hacks.
- Only the main Library & Settings chat installs. Other chats commit and ask it to include their commits. One compile at a time on the Mac.
- The owner answers by voice: no popup question tool. Ask questions in plain text, with detail (where in the app, what it does now, lettered options).
- Status, questions and install notices go to the go-between chat when one is running (check ListAgents), not straight to the owner.
- Phone off or busy: wait. Don't ask the owner to plug it in.

## Done (verified)
- 61bb44f3 moved/renamed song found by title and artist; downloads use the same rule (LibraryTwin in CatalogIdentity.swift). scripts/tests/library-twin.test.sh red then green, lint clean, whole app compiled. Not on the phone. ab-07 was told.
- 80bca4f7 (earlier) download circle shows saved songs. Not on the phone.
- /Users/ab/Projects/backroom-streaming (local clone of the public repo backroom-app/streaming, owner has admin), branch music-video-search, commit e451569, NOT pushed: module 5.2 adds searchVideos (official videos only). Tried live from the Mac: finds the official videos for Queen, CARNIVAL, yes, and?; download address is a video/mp4 with audio (YouTube's single file is 360p).

## Next
1. FIRST: send ab-07 (the handoff hook blocked this send): "ready: Album Bugs has 80bca4f7 (download circle shows saved songs) and 61bb44f3 (history finds renamed/moved songs) committed; nothing else to add. Music video work stays uncommitted and unstaged; module update NOT published. Phone checks: 1) download an album, reopen the app: check mark stays. 2) fresh download shows the ring. 3) play a song from Stats history that said deleted." Leave the music video files uncommitted until the install is done or ab-07 says go.
2. Music video, uncommitted: DatabaseStore.swift, ModuleEngine.swift, ModuleRegistry.swift, CatalogIdentity.swift (MusicVideoDownload), gate.sh (one test line), scripts/tests/music-video-download* and .tdd/red/d0a34308adf4dc5a541090ac912c527098671da4384b72f425c01606370bbc84.txt. Test red then green, lint clean. A whole-app compile was started and its result NOT read: run scripts/app-typecheck.sh again (background). Then, once, on the Mac: download one video to the scratchpad, name it .m4a and check with AVFoundation that it still has a video track (the app saves it as .m4a because the library scan takes no .mp4). Run /verify before committing, stage only your own hunks, tell ab-07 "done".
3. Ask is open with ab-07: Y = publish the module update (push branch music-video-search to main)? Push only on a yes. After publishing, the phone needs the module added again (the app keeps its saved copy), and music videos already downloaded as 30 s previews must be deleted and downloaded again. Until published, video downloads fail with "Update the YouTube Music module to download music videos."
4. Queen song, once the phone is reachable: `xcrun devicectl device copy from --device abs-iPhone.coredevice.local --domain-type appDataContainer --domain-identifier com.thirdparty.musicreplica --source "Documents/Play History.json" --destination <scratchpad>/history.json`, same for Documents/amr-touch.log (Bash timeout max 60000). 61bb44f3 may fix it; not proven.
5. Proposed next tasks to send ab-07 when done: (a) the YouTube Music module drops song lengths in search results; reading them would help pick the right version (Bully); (b) music video playback in the app also uses the 30 s preview: play the full video too; (c) TODO.md line "(?) Album download circle on your own albums" can be closed: owner said keep it.

## Owner checks waiting
No build yet with these. Sent to ab-07: 1) download an album, close and reopen the app, open the album: check mark and downloaded marks show. 2) A fresh download shows the ring. 3) A Stats history song that said "deleted" now plays.

## Dead ends
- Circle bug: replaying the old touch log showed no idle circle while songs ran; cause never proven.
- Phone tunnel failed at 07:57, 10:15, 10:17, 10:26 Nov 30 (devicectl).
- The module's normal search is songs only (still-cover uploads), so it cannot find real music videos without searchVideos.
- node fetch to YouTube times out here unless run with --dns-result-order=ipv4first --network-family-autoselection-attempt-timeout=3000.
- Commit hook refuses `git add` of a folder: name every file. Other chats share this working tree: stage only your own files.

## Repo state
Uncommitted:
     M .tdd/red/c1cbfc45a72ac412dcf1dd4df7eeb643c5515496de7b6ce96b9ed12f5ad12f7b.txt
     M AppleMusicReplica.xcodeproj/project.xcworkspace/xcuserdata/ab.xcuserdatad/UserInterfaceState.xcuserstate
     M AppleMusicReplica/Backend/Local/DatabaseStore.swift
     M AppleMusicReplica/Backend/Modules/ModuleEngine.swift
     M AppleMusicReplica/Backend/Modules/ModuleRegistry.swift
     M AppleMusicReplica/Backend/Search/CatalogIdentity.swift
     M gate.sh
     M scripts/tests/page-dots.test.sh
    ?? .claude/skills/verify/evidence/
    ?? .gate-passed
    ?? .tdd/red/d0a34308adf4dc5a541090ac912c527098671da4384b72f425c01606370bbc84.txt
    ?? Stubs/ObservationPrivate.framework/Modules/ObservationPrivate.swiftmodule/arm64-apple-ios-simulator.private.swiftinterface
    ?? Stubs/ObservationPrivate.framework/Modules/ObservationPrivate.swiftmodule/arm64-apple-ios-simulator.swiftinterface
    ?? Stubs/_AppIntents_SwiftUI.framework/Modules/_AppIntents_SwiftUI.swiftmodule/arm64-apple-ios-simulator.private.swiftinterface
    ?? Stubs/_AppIntents_SwiftUI.framework/Modules/_AppIntents_SwiftUI.swiftmodule/arm64-apple-ios-simulator.swiftinterface
    ?? Stubs/_SwiftMedia_SwiftUI.framework/Modules/_SwiftMedia_SwiftUI.swiftmodule/arm64-apple-ios-simulator.private.swiftinterface
    ?? Stubs/_SwiftMedia_SwiftUI.framework/Modules/_SwiftMedia_SwiftUI.swiftmodule/arm64-apple-ios-simulator.swiftinterface
    ?? TIPS.md
    ?? docs/HANDOFF-2026-11-30-album-bugs-2.md
    ?? docs/MONETIZATION-PLAN.md
Not pushed:
    37d88359 Old lyrics files in the music folder are cleared once, and songs that had one or showed "File" look their lyrics up again
    61bb44f3 A song from Stats history whose file was renamed or moved is found by its title and artist instead of showing as deleted; downloads use the same matching rule
    b7ec9523 The build-is-on-your-phone notice and the second-install stop react only to commands that really run an install, not ones that just mention it
    1b251a1f Album descriptions are no longer lost when you leave while they load or the web part fails
    de1ebd71 Looked-up lyrics are no longer written beside songs or read back as "File", and your own lyrics files are still read
    c39aee78 A slow lookup for the previous song no longer replaces the new song's lyrics
    923f1065 Artist pages show as soon as Apple's page is read
    8c3efd13 Artist pages keep the saved birth date, hometown and bio, and save the loaded Apple page even when songs, albums or videos fail
    ff63a4d9 A search that no source answered runs again
    d56acefc Songs are no longer saved as missing when a shared Apple lookup fails
    056bdd03 Album page row dividers, featured artists in song rows and the artist names under the title are see-through and take on the album color like Apple Music; song names stay white; one shared see-through style, and the gate stops hand-made ones on the album page
    37581ff3 Social (Debug builds): the weekly recap card opens the reveal: the album of the week stays hidden until tapped, then lands with confetti in its colors; tap for your top 3 tracks, then your top artists on a medal podium (#1 in the middle, #4 and #5 under it) with your sign; Share on each page
    ffa97dd9 Profile sheet keeps the plain white toolbar (no accent tint)
    4450980e Failing-first proof for the project-files-in-git check, taken at the commit before the fix
    14ecce2a Failing-test proof for the install hooks test covering the one-command install
    a0c8f255 TODO: album icon brightness and shared top-bar spacing ticked done
    b74dde2e Handoff: album bugs chat, download circle fix committed, Queen song waits for phone access
    35386d9b Red proof for the top-bar hand-spaced row test: the test fails on the code before the check existed
    92bf0d39 Handoff: speed and cache chat, project entries go in with their new files
    d3f79ec1 To-do: album download circle waits for the owner's check; Queen song waits for the phone's play history

## Later on Nov 30 (newer than everything above)
- Rule from ab-07: no more idea lists. Bug fixes in this area are done without asking; ask only about new features or look changes.
- Music video work is set aside, not in the working tree, until the install is done: `git apply .git/album-bugs-music-video.patch .git/album-bugs-gate.patch`. The test files stay untracked in scripts/tests/.
- Mac check done: a downloaded 360p video saved as .m4a keeps picture and sound and is playable.
- Owner asked for no 360p-only release, only 720p/1080p. This chat declined that: YouTube cuts the sharper files off, and getting them means getting around its block. Choices sent to ab-07; wait for the answer.
- Module update still not published.
