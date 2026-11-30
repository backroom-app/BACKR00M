# Handoff: speed-cache-4 (Nov 30 10:40)

## Goal
You are the Speed chat (docs/briefs/cache.md, docs/briefs/resume-nov30.md): faster artist pages and app cache edge cases, plus the lyrics bug in the owner's words (via ab-07): "sometimes it says there's lyrics already, it labels the title 'File', and it loads the wrong lyrics."
Relay chat: ab-07 (SendMessage, short and plain, never the owner directly). First action: tell ab-07 your session name, then send item 1 below.

## Owner's last 10 messages (word for word)
> Read /Users/ab/Projects/AppleMusicReplica/docs/HANDOFF-2026-11-30-speed-cache-3.md first, then continue the work it describes.


## Standing choices
- Browser for ChatGPT and web tasks is Helium (the Chrome extension lives in Helium). Close the ChatGPT tab right after use, because it leaks RAM.
- Phone installs: scripts/sign-install.sh. If the phone is unreachable, sideload with AltStore (Anisette). Don't invent pairing hacks.
- Only the main Library & Settings chat installs. Other chats commit and ask it to include their commits. One compile at a time on the Mac.
- The owner answers by voice: no popup question tool. Ask questions in plain text, with detail (where in the app, what it does now, lettered options).
- Status, questions and install notices go to the go-between chat when one is running (check ListAgents), not straight to the owner.
- Phone off or busy: wait. Don't ask the owner to plug it in.

## Done (verified)
All committed; app compiled (scripts/app-typecheck.sh) and each small test green at commit time; nothing checked on the phone.
- d56acefc failed shared Apple lookup no longer saves songs as missing
- ff63a4d9 a search no source answered runs again
- 8c3efd13 artist page keeps born/from/bio and saves the Apple page when songs/albums/videos fail
- 923f1065 artist page shows as soon as Apple's page is read
- c39aee78 slow lyrics lookup no longer lands on the next song
- de1ebd71 lyrics no longer written beside songs or read back as "File"
- 1b251a1f album description no longer lost
- 37d88359 old .lrc files cleared once on first launch (owner via ab-07: none are theirs, delete fine; moved to Documents/Lyrics/Old app copies anyway), those songs look lyrics up again; starred lyrics kept
ab-07 was told "ready" (up to 37d88359) when the owner said install now.

## Next
1. NOT SENT YET (context limit blocked it): send ab-07 this, which answers its request for sharper ideas 6-8. Owner said don't build yet.
   "Speed chat: sharper ideas 6-8, nothing built (from reading the code, not seen on the phone).
   6) Wrong lyrics. Where: Now Playing > lyrics. Now: two of the lookups can accept another song's words (one never checks the song name, one takes the first search hit if nothing matches). After: the automatic pick is thrown out ONLY when song name or artist doesn't match; a different length alone never throws it out. The next source is tried. If none match you see "no lyrics", and the refresh button still offers the thrown-out ones, so you choose and nothing is lost. y/n
   7) Retry. Where: same screen. Now: any failure looks like "no lyrics" for 30 min (until app is closed). After, retries next time you open lyrics: no internet, timed out, a lyrics site down/erroring/too busy (also if some sites failed and the rest had nothing). No retry (remembered 30 min as now): every site answered and none has the song. You'd see "Couldn't load lyrics" vs "No lyrics". y/n
   8) Dead stream link. Where: tapping a song that isn't downloaded. Now: if its link dies early, the song doesn't play and the same dead link is reused until the app is closed. After, even with only ONE provider: that same provider is asked once for a fresh link and the song plays. If the fresh one fails too, an error shows, no loop. Never switches providers. y/n
   Note: 6 and 7 also change the online lyrics add-on, so it has to be published too."
   Code facts behind it: lyrics add-on source https://raw.githubusercontent.com/backroom-app/web-catalog/main/modules/web.js (biniSearch has no title/artist check; searchISRC falls back to any result with a code; getText/safe swallow every error, so the app can't tell offline from no lyrics). "refresh still offers rejected ones" needs mode "all" to keep them. App side: ModuleRegistry.answer swallows errors; LyricsService sheets store keeps nil 30 min in memory; ModuleRegistry.streamLinkFailed has no caller and PlaybackCoordinator watches no item failure.
2. After the combined build is on the phone (installer applemusicreplica-67 announces to ab-07): pull Documents/amr-touch.log (command in docs/HANDOFF-2026-11-29-installer-night.md; copy failed with tunnel errors twice on Nov 30), grep -a "timing artist" (compare "artist part page early" with "artist part page"; before: first paint 61-290 ms, Apple page 1.2-4.3 s) and "lyrics old copies" (how many files were cleared).
3. Not proposed yet: dead saved full-song match kept up to a year (PlaybackResolver "ResolvedMatches"); artist page could show the disk copy in the first frame after relaunch.
4. TODO.md lines were sent to ab-07 (don't edit TODO.md yourself).

## Owner checks waiting
On the combined build (not confirmed installed): 1) a song that said "File" shows fresh lyrics 2) an artist page appears sooner, also the second time.

## Dead ends
- Album page speed: dropped by owner.
- "File is a placeholder title" guess: wrong; "File" was the label for a lyrics file beside the song.
- Matching only app-format .lrc files for cleanup: replaced after the owner said all are the app's.
- Phone log copy: CoreDevice tunnel errors.
- scripts/tests/lyric-sidecar.test.sh forbids appendingPathExtension("lrc"/"ttml") anywhere in the app; go through LyricSidecar.

## Repo state
Uncommitted:
     M .tdd/red/c1cbfc45a72ac412dcf1dd4df7eeb643c5515496de7b6ce96b9ed12f5ad12f7b.txt
     M AppleMusicReplica.xcodeproj/project.xcworkspace/xcuserdata/ab.xcuserdatad/UserInterfaceState.xcuserstate
     M AppleMusicReplica/Views/AlbumDetailView.swift
     M AppleMusicReplica/Views/FloatingCircle.swift
     M AppleMusicReplica/Views/LibraryView.swift
     M scripts/tests/floating-circle/main.swift
     M scripts/tests/page-dots.test.sh
     M scripts/tests/tile-grid-one-path.test.sh
     M scripts/tile-grid-one-path.sh
    ?? .claude/skills/verify/evidence/
    ?? .gate-passed
    ?? .tdd/red/946268517263b3475bed28fa5888970e7c56e5f43fc8e09ee3368668d51d49ed.txt
    ?? .tdd/red/d0a34308adf4dc5a541090ac912c527098671da4384b72f425c01606370bbc84.txt
    ?? Stubs/ObservationPrivate.framework/Modules/ObservationPrivate.swiftmodule/arm64-apple-ios-simulator.private.swiftinterface
    ?? Stubs/ObservationPrivate.framework/Modules/ObservationPrivate.swiftmodule/arm64-apple-ios-simulator.swiftinterface
    ?? Stubs/_AppIntents_SwiftUI.framework/Modules/_AppIntents_SwiftUI.swiftmodule/arm64-apple-ios-simulator.private.swiftinterface
    ?? Stubs/_AppIntents_SwiftUI.framework/Modules/_AppIntents_SwiftUI.swiftmodule/arm64-apple-ios-simulator.swiftinterface
    ?? Stubs/_SwiftMedia_SwiftUI.framework/Modules/_SwiftMedia_SwiftUI.swiftmodule/arm64-apple-ios-simulator.private.swiftinterface
    ?? Stubs/_SwiftMedia_SwiftUI.framework/Modules/_SwiftMedia_SwiftUI.swiftmodule/arm64-apple-ios-simulator.swiftinterface
    ?? TIPS.md
Not pushed:
    0685c2c8 Handoff: album bugs chat, moved-song fix committed, music video download waits uncommitted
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
