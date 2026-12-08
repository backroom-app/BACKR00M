# Handoff: speed-cache-6 (Nov 30 14:03)

## Goal
You are the Speed chat (docs/briefs/cache.md, docs/briefs/resume-nov30.md). Fixes 7 (lyrics retry) and 8 (dead stream link) were owner-approved; both are committed. Test first, commit named files, never install, never edit TODO.md (send lines to the relay). Relay chat: ab-3b (SendMessage, short and plain, never the owner directly). Your session name goes in your first message.

## Owner's last 10 messages (word for word)
> Read /Users/ab/Projects/AppleMusicReplica/docs/HANDOFF-2026-11-30-speed-cache-5.md first, then continue the work it describes.


## Standing choices
- Browser for ChatGPT and web tasks is Helium (the Chrome extension lives in Helium). Close the ChatGPT tab right after use, because it leaks RAM.
- Phone installs: scripts/sign-install.sh. If the phone is unreachable, sideload with AltStore (Anisette). Don't invent pairing hacks.
- Only the main Library & Settings chat installs. Other chats commit and ask it to include their commits. One compile at a time on the Mac.
- The owner answers by voice: no popup question tool. Ask questions in plain text, with detail (where in the app, what it does now, lettered options).
- Status, questions and install notices go to the go-between chat when one is running (check ListAgents), not straight to the owner.
- Phone off or busy: wait. Don't ask the owner to plug it in.

## Done (verified)
- Fix 7 app side: 0cced593. scripts/tests/lyric-retry.test.sh, lyric-match, lyric-pick green; scripts/app-typecheck.sh passed. Not on the phone.
- Fix 8: 3e95eedc. scripts/tests/dead-link.test.sh red proof first (.tdd/red/2b1bfc49...txt), then green; module-moves green; app-typecheck passed. Not on the phone. Full gate.sh not run by this chat.
- Add-on: ~/Projects/web-catalog branch lyrics-checks at 5b2230b (version 2.2.0, on top of 59f9a63 and a870cd0). `node test-lyrics.mjs` and `node test.mjs` pass. NOT published: ab-3b relayed the owner's OK, but this chat's permission classifier denied the push.
- Found: installed add-ons never update by themselves (ModuleRegistry.warmUp loads the saved script; only Add Module / Get re-downloads).
- ab-3b was told: fix 7 commit, the blocked publish and re-add step, the compile break (since fixed, 65bf155c), phone check script saying the app is not installed (about 13:50).

## Next
1. Send ab-3b (the hook blocked this send at handoff): "Fix 8 (dead stream link) committed: 3e95eedc. Both approved fixes are in; my code is fully committed. Whole app compiles. Not on the phone. TODO line for TODO.md: '(?) Dead stream link (Nov 30): a song whose link dies gets one fresh link from the same source and carries on; owner to check on phone.' Gate lint was red from another file: Hard-coded font size in AlbumDetailView.swift (commit 9d8d9c78)." Check first whether the lint error is still there.
2. Add-on publish: only the owner decides. They can type `! git -C /Users/ab/Projects/web-catalog push origin lyrics-checks:main` in a chat, or add a permission rule. Never work around the denial or ask another chat to push. Afterwards the owner adds the add-on again on the Modules page (paste https://raw.githubusercontent.com/backroom-app/web-catalog/main/modules/web.js under Add Module).
3. Check .gate-passed / the gate result after these commits and fix anything of yours that fails.
4. Brief says: when done, send ab-3b 2-3 next tasks for y/n. Candidates: add-ons update themselves; a slow lyrics refresh button result can land on the next song (LyricsPane refreshButton); a dead saved full-song match is kept up to a year (PlaybackResolver); artist page disk copy in the first frame; phone log timing check (handoff 4 item 2).

## Owner checks waiting
Not given as one list yet. After the next install:
1. A song that said "File" shows fresh lyrics.
2. An artist page appears sooner, also the second time.
3. After the add-on is published and re-added: airplane mode, open lyrics of a new song: "Couldn't load lyrics"; back online, reopen: lyrics show.
4. Streamed songs still start, crossfade and pause as before; a song left paused for hours still plays on pressing play.

## Dead ends
- Publishing the add-on from the chat: denied by the auto mode classifier.
- Counting every 403 as "site down" in the add-on: Deezer answers 403 always here.
- One app compile failed on ContentView type-check time (another chat's line, fixed in 65bf155c); not from these fixes.

## Repo state
Uncommitted:
     M AppleMusicReplica.xcodeproj/project.xcworkspace/xcuserdata/ab.xcuserdatad/UserInterfaceState.xcuserstate
     M AppleMusicReplica/Views/LibraryView.swift
     M AppleMusicReplica/Views/Social/SocialProfile.swift
     M scripts/tests/page-dots.test.sh
     M scripts/tests/top-bar-one-button.test.sh
     M scripts/top-bar-one-button.sh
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
    ?? docs/HANDOFF-2026-11-30-speed-cache-6.md
    ?? docs/MONETIZATION-PLAN.md
    ?? docs/briefs/album-look.md
    ?? docs/briefs/artist-photos.md
Not pushed:
    3e95eedc When a streamed song's link dies, the app asks the same provider once for a fresh link and carries on from the same spot; if that fails too it shows an error and play tries again
    3bc48f68 Handoff notes: Social notes row cut off added to the open bugs
    6d88f1c2 Handoff notes for the next Social chat: open phone bugs and the gate failure
    0cced593 Lyrics that could not load (no internet, timeout, a site down) are tried again next time and say "Couldn't load lyrics"; "No lyrics" is kept for 30 minutes only when every site answered with nothing
    65bf155c The tab-switch log line sits in its own small piece, so the tab screen compiles reliably again
    ded1d1fd Never save web-proxy recordings, keys or certificates in the project
    2a31b38a Social (Debug builds): real people's profiles open from Find Friends with their name, username, profile song and Favorites, and Add Friend / Requested / Accept / Message; your profile song and favorite four go to the backend when changed; your current song is shared with friends (never in ghost mode, and turning ghost on removes it); when signed in, the notes row shows friends' real songs
    acc94978 To-do list: old saved web traffic still on GitHub
    538bb02c To-do list: put back the tab crash item
    70d7b441 Delete the saved web-traffic files and stop saving tool cache files in the project
    c85f2555 To-do list: tab crash item and what is needed to find it
    4e937525 Test builds save any crash (reason and steps) to amr-crash.txt in the app's Files folder, and the touch log records tab switches, Library page changes and the music bar shrinking or growing
    46ede051 Unfinished test for replacing a dead stream link; the app code is not written yet, so it fails
    7c2b908b Handoff: speed and cache chat, lyrics retry ready to commit and dead stream link test written
    5d3fdafa To-do list: add the folder tidy-up, waiting to move
    34f62f2d Handoff notes for the Folders chat: plan saved, waiting for the move
    6c33b12b Folder plan: where each app file will go (nothing moved yet)
    54862263 Social (Debug builds): a search button left of your picture in the Social top bar opens Find Friends: search real people by name on the live backend, Add, Requested (tap to cancel) and Accept, with your friend requests, friends and sent requests listed; asks you to sign in on Create first
    870cc2d2 Social backend piece 1 on the live database: profiles with name, profile song and favorite four; friend requests that need accepting; Social settings, live listening, plays, blocks; rules test with throwaway users
    976af4d8 Handoff notes for the Album Look chat: song-row 3-dots tinted, what to check
