# Handoff: social-build (Nov 29 23:10)

## Goal
Read docs/social-decisions.md first. You are the Social chat only; report to the go-between ab-17 (SendMessage), not the owner; first action: send ab-17 one line with your session name. The owner approved the Social design ("we're basically ready to put it on the device"): BUILD Social in Views/Social/ (Debug builds only) from the stills (https://claude.ai/artifact/BsuAzWLUJMfyzjkcfpo29Z, one page, every approved screen) and docs/social-decisions.md, using the app's shared glass, fonts, spacing and corners. Build in pieces, commit each, check each piece on the phone against the stills, then ask installer chat applemusicreplica-5c to install. Tell ab-17 when the first piece is on the phone, with a short check list. Never the simulator (hook blocks it).

## Owner's last 10 messages (word for word)
> Read docs/HANDOFF-2026-11-29-social-round7.md first, then continue the work it describes.


## Standing choices
- Browser for ChatGPT and web tasks is Helium (the Chrome extension lives in Helium). Close the ChatGPT tab right after use, because it leaks RAM.
- Phone installs: scripts/sign-install.sh. If the phone is unreachable, sideload with AltStore (Anisette). Don't invent pairing hacks.
- Only the main Library & Settings chat installs. Other chats commit and ask it to include their commits. One compile at a time on the Mac.
- The owner answers by voice: no popup question tool. Ask questions in plain text, with detail (where in the app, what it does now, lettered options).
- Status, questions and install notices go to the go-between chat when one is running (check ListAgents), not straight to the owner.
- Phone off or busy: wait. Don't ask the owner to plug it in.

## Done (verified)
- Notes picture moved to bottom-left, podium B no animation, page shows only the approved design with every earlier approved screen (screenshots in shots/), old rounds archived in docs/social-stills-archive/ (08d5425b). Checked in browser.
- Decisions file: approval, reveal A hidden until tapped, message icon not "Send", "Favorites" wording, no stranger footer, listen row behind menu/sheet, reply sheet uses big stamps, big reactions Inbox only, recap keeps sign + top 3 tracks + podium B (8a7b12a5, fixed contradictions in the piece-1 commit).
- Piece 1 (commit 'Social (Debug builds) in the approved design...'): HomePage now Library, Social, Inbox, Settings (Debug). SocialView = notes row (GridTile, SocialCover 84 with SocialAvatar 32 bottom-left) + chat rows. SocialInbox = recap card + reaction rows with SocialStampView. Sample data in SocialSample.swift (SocialReference holds the stills link and decisions path, since comments are banned). Old Library-look SocialItemPage deleted. Whole app compiles; NOT yet seen on the phone.
- Piece 2 (8cbce931): SocialChatPage, chat rows open it: glass bubbles, replied-song card, swipe left for times, message.fill send button. Compiles; not on phone.
- Install asked of applemusicreplica-5c (no reply yet). Then capture with .claude/skills/verify/screen.sh (relaunch with AMR_HOME_PAGE=social via launch.sh needs AMR_OK_TO_RELAUNCH=1; tell ab-17 first since it closes the app).

## Next
1. When 5c says installed: capture Social, Inbox and a chat on the phone, compare to the stills, fix, then send ab-17 the check list (notes row look and corner, chats with no dots, tap chat opens it, swipe left shows times, Inbox list + recap card, page order Library Social Inbox Settings).
2. Piece 3: tap a note/listen -> reply half sheet (pull up to full) with big stamps grid (round 5 'Pick a reaction'), "Only <name> sees your reply", message icon send; long-press -> Add to Favorites, Go to Artist, Add to Playlist, Share Song, Report; the listen row (heart + reply) shows behind both. Tap a reaction row in Inbox -> cover fills the screen with the stamp, Reply button.
3. Piece 4: profile picture top right on Social (only top-bar item) -> your profile with Ghost mode (1 h, 24 h, 48 h, until off); profile of someone you haven't added (no footer); school page, school Top 50, artist listeners; Settings > Social rows (school rankings switch, friend requests, who can message, profile song, Favorites (wording!)).
4. Piece 5: recap reveal A hidden until tapped (cover face-down/blurred, then lands with A's animation and confetti), then sign, top 3 tracks, podium B (no rise animation).
5. Pull down on Social = find friends; on chats = search chats.

## Owner checks waiting
None yet: pieces 1-2 are not on the phone.

## Dead ends
- Simulator: blocked by hook. Phone only.
- `git add -u` / folder adds: blocked by hook; list exact files (a failed add once left a commit with only the deletion).
- Raw font sizes fail swiftlint no_raw_font_size: use text styles (SocialStampView takes a Font).
- Hard-coded .offset(x: 6) is banned: use alignment guides/padding.
- Design dead ends: see docs/social-decisions.md (big covers, unread dots, grids for Inbox, Library look).

## Repo state
Uncommitted:
     M .tdd/red/ebe228f0ded80fcd61db772b5a2971a7a3e6f79dc87694f8b6b3cbf9ceb7cdb0.txt
     M AppleMusicReplica/Views/PageDotsPlacement.swift
     M AppleMusicReplica/Views/RadioView.swift
     M AppleMusicReplica/Views/UniversalButton.swift
     M docs/HANDOFF-2026-11-29-social-build.md
     M scripts/tests/page-dots.test.sh
     M scripts/tests/page-dots/main.swift
     M scripts/tests/tile-grid-one-path.test.sh
     M scripts/tile-grid-one-path.sh
    ?? .claude/skills/verify/evidence/
    ?? .claude/worktrees/
    ?? .gate-passed
    ?? .tdd/red/c38530fd66d9bcc748b47f625276ec5bf34025e65bdc7b987a85d1f098940bfa.txt
    ?? .tdd/red/c5f8bfe7df829c4a8272d8636052b672fd2a94437ae2f9f0871c84721a68775d.txt
    ?? .tdd/red/d18e6e2fdf6135ac3073c5e5ed363659a79b988e84355ecef2ea3a3211157e6c.txt
    ?? Stubs/ObservationPrivate.framework/Modules/ObservationPrivate.swiftmodule/arm64-apple-ios-simulator.private.swiftinterface
    ?? Stubs/ObservationPrivate.framework/Modules/ObservationPrivate.swiftmodule/arm64-apple-ios-simulator.swiftinterface
    ?? Stubs/_AppIntents_SwiftUI.framework/Modules/_AppIntents_SwiftUI.swiftmodule/arm64-apple-ios-simulator.private.swiftinterface
    ?? Stubs/_AppIntents_SwiftUI.framework/Modules/_AppIntents_SwiftUI.swiftmodule/arm64-apple-ios-simulator.swiftinterface
    ?? Stubs/_SwiftMedia_SwiftUI.framework/Modules/_SwiftMedia_SwiftUI.swiftmodule/arm64-apple-ios-simulator.private.swiftinterface
Not pushed:
    8cbce931 Social (Debug builds): tapping a chat opens it: glass bubbles with no names, your reply shows the song it was about, swipe left to see each message's time, a message icon sends
    a0261695 Handoff: add the status check on the freeze and Library bugs
    5f09cb7f Social (Debug builds) in the approved design: Social page with friends' notes (song cover, friend's picture on its corner, song and artist) and chats below; new Inbox page after Social with the weekly recap card and reactions stamped on song covers; decisions say reveal A everywhere
    eefbd0e2 Social (Debug builds) in the approved design: Social page with friends' notes (song cover, friend's picture on its corner, song and artist) and chats below; new Inbox page after Social with the weekly recap card and reactions stamped on song covers; decisions say reveal A everywhere
    8a7b12a5 Social decisions: approved for building, reveal A hidden until tapped, message icon for send, Favorites wording, no stranger footer
    08d5425b Social: round 7 approved, notes picture bottom-left, podium B, one page with every approved screen, old rounds archived
    50d9ff26 Social: owner decisions in one file, TODO points to it, notes row shows song covers
    12f1118b Handoff: Social round 7 on the single link, bubble tweak to publish and send
    3dc76d2b Social: two pages (Social with chats, Inbox), all design rounds on one link
    c02e29f6 Handoff: Social round 5 checked, fixed and sent to ab-17
    37d13739 Handoff: Social stills round 5, check it in a browser and send to ab-17
    ba195335 TODO: Social design decisions from the owner's still-flow review
    1f270001 Handoff: add the two messages still to send
    24faf1e3 TODO: Social to Settings freeze and three Library bugs
    1083d46a Handoff: dots freeze cause found, test written, three Library bugs queued
    c967d8be TODO: Social reworked to look like Library
    cc281566 Social item pages use the Settings song row and stacked name-and-text rows for comments and messages; Social See All and item pages use Library's small title and toolbar look
    89456e73 TODO: lyric tap logging is on the phone
    5651b759 Debug builds can open the Library tab on Library, Social or Settings at launch (AMR_HOME_PAGE)
    e8d7f08e TODO: lyric tap logging committed
