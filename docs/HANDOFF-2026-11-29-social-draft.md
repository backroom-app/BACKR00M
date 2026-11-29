# Handoff: social-draft (Nov 29 00:22)

## Goal
Side chat (applemusicreplica-34). Report to ab-17 (go-between). Installer is applemusicreplica-0b.
Current task from ab-17 (owner): draft Backroom's social features, draft only, no app code. Owner wants it "the best thing you've ever seen".
- Where: a new Social tab between Library and Settings (same page swipe and page dots as Library <-> Settings).
- Inputs: old draft https://claude.ai/artifact/4NkeL53CmPPw9SXk7f4PNG (profile, Friends with Listening Now + Activity, Send to Friend in the 3-dot menu, uses the Create account; dark page, 3 phones, notes under each; read it with Artifact read).
- ChatGPT review key points: Friends split into Listening Now / Activity / Inbox (songs sent to you). Play a friend's song or queue it from the feed (later Listen Along, Follow Session). Match a friend's song to your own copy or a module, never the wrong version (biggest technical gap; reuse CatalogMerge.matchKey + AlbumEditions). Feed is discovery not a log (group bursts, hide follows and private playlists). Friends = mutual follows; block, mute, report. Privacy split: live listening, recent listening, stats, plus private session. Timestamped song comments and album discussions on a shared track identity. Send to Friend on songs, albums, playlists, artists, with inbox, reactions, light replies (not full messaging). Profile: top artists/songs/albums from Stats, featured playlists, listening compatibility. Share cards for Stories. Order: identity+privacy -> core (Listening Now, Activity, Send, Inbox) -> comments + compatibility -> Listen Along + collaborative playlists with Git-style history.
- Deliver: 2-4 phone-style stills of the Social tab (owner's dark Apple Music look, real app style: black background, big bold page title, glass circle buttons, white Play pill, glass mini bar at the bottom; accent only for toggles/selection/button fill, owner's accent is currently blue) plus a one-page plan: first version vs later, and questions for the owner. Use the old draft's page style. Publish as an Artifact and send the link to ab-17, not the owner. One planner only. If ChatGPT in Helium is used, close the tab right after.

## Owner's last 10 messages (word for word)
> Read docs/HANDOFF-2026-11-28-search-album-editions.md first, then continue the work it describes.


## Standing choices
- Browser for ChatGPT and web tasks is Helium (the Chrome extension lives in Helium). Close the ChatGPT tab right after use, because it leaks RAM.
- Phone installs: scripts/sign-install.sh. If the phone is unreachable, sideload with AltStore (Anisette). Don't invent pairing hacks.
- Only the main Library & Settings chat installs. Other chats commit and ask it to include their commits. One compile at a time on the Mac.
- The owner answers by voice: no popup question tool. Ask questions in plain text, with detail (where in the app, what it does now, lettered options).
- Status, questions and install notices go to the go-between chat when one is running (check ListAgents), not straight to the owner.
- Phone off or busy: wait. Don't ask the owner to plug it in.

## Done (verified)
- Regular + deluxe as one row with every version in Search and artist pages (dfd3241d), shared grouping AlbumEditions.group in CatalogIdentity.swift (used by Library's AlbumVersions too). Test: scripts/tests/catalog-identity.test.sh. Owner confirmed BULLY on Ye's page downloadable.
- Artist page Apple shelf cards carry every version; same-title albums from one store both stay (934241a7). Compiles; not yet on phone.
- Search switcher: white text (owner pass), swipe direction, slower shrink/grow (f0156a4f); height regression fixed (8a3faabb, screenshot from phone confirmed).
- Search close swipe lag: 11:52pm log proved every frame ~53 ms; fixed per-frame mini bar tree walk + logging (efcaceb5). Not yet on phone.
- TODO closes: album open lag, slow lyrics, library reload loop (93973eb1).

## Latest from ab-17 (12:15am build)
- Search close swipe: owner says very smooth now (pass), but a small jiggle/catch right at the start, like it sticks for a moment. Likely the keyboard-drop freeze at swipe start (225 ms hitch in the 11:52pm log, from hideKeyboard() in SearchView.pullChanged when the edge swipe begins). Prove with the frame log, then fix.
- Social: front end only, no backend. Draft the Social tab screens with made-up sample data; send to ab-17, who goes through it with the owner.

## Next
1. Build the Social draft artifact (quickstart intent other, then artifact-design), send link to ab-17.
2. After 0b installs efcaceb5 + 934241a7 and the owner swipes: pull Documents/amr-touch.log (xcrun devicectl device copy from --device abs-iPhone.coredevice.local --domain-type appDataContainer --domain-identifier com.thirdparty.musicreplica --source Documents/amr-touch.log --destination touch.log) and check "search edge swipe frames" (should be ~8-16 ms worst) and "search mini bar ... (N ms)".

## Owner checks waiting
Next build (efcaceb5 + 934241a7, via 0b): 1) Ye's artist page, open a deluxe album card and swipe: the regular version is there. 2) Swipe Search closed from the left edge a few times: smooth.

## Dead ends
- The shell's grep is ugrep and silently prints nothing on some patterns: use /usr/bin/grep.
- Uncommitted Search backend edits (SearchService.swift:728, CatalogProviders.swift) from another chat don't compile; not ours, ab-17 is finding the owner.

## Repo state
Uncommitted:
    ?? .claude/skills/verify/evidence/
    ?? .gate-passed
    ?? .tdd/red/07de9df4fc99c73a4ca8d5ac96921f05fc07b03412b3d9b724feec31ecab251f.txt
    ?? .tdd/red/3bc7b9fe0cd189d98ef4f1f4c1926fcb38277ccd80e44044875a002c0b378a8b.txt
    ?? .tdd/red/66f74bd8d6d3f79288922eefe4f98b5caec274b118b00a9f3ca81083e11fde31.txt
    ?? .tdd/red/8caf91e6bacb2f7439f34ae3b377e901d6a2697b94a0ae4a86379117d11f33f3.txt
    ?? .tdd/red/ccb81f4189b579153a70666ed173cd1732f583cde0f1ad71824939387ba7125f.txt
    ?? .tdd/red/f273f2216bfe2ae50aae3b4c047869ef40e50d964d81d9ae69d5fc6bc2386e6e.txt
    ?? .tdd/red/f311d785dde30eef19bb15679f30efb80498589501b110333d4c4f497380bfad.txt
    ?? Stubs/ObservationPrivate.framework/Modules/ObservationPrivate.swiftmodule/arm64-apple-ios-simulator.private.swiftinterface
    ?? Stubs/ObservationPrivate.framework/Modules/ObservationPrivate.swiftmodule/arm64-apple-ios-simulator.swiftinterface
    ?? Stubs/_AppIntents_SwiftUI.framework/Modules/_AppIntents_SwiftUI.swiftmodule/arm64-apple-ios-simulator.private.swiftinterface
    ?? Stubs/_AppIntents_SwiftUI.framework/Modules/_AppIntents_SwiftUI.swiftmodule/arm64-apple-ios-simulator.swiftinterface
    ?? Stubs/_SwiftMedia_SwiftUI.framework/Modules/_SwiftMedia_SwiftUI.swiftmodule/arm64-apple-ios-simulator.private.swiftinterface
    ?? Stubs/_SwiftMedia_SwiftUI.framework/Modules/_SwiftMedia_SwiftUI.swiftmodule/arm64-apple-ios-simulator.swiftinterface
    ?? TIPS.md
    ?? docs/HANDOFF-2026-11-29-social-draft.md
    ?? docs/MONETIZATION-PLAN.md
    ?? ota/manifest-50-settings.plist.bak
    ?? ota/manifest-91.plist.bak
Not pushed:
