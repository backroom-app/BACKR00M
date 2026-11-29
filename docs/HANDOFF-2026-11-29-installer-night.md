# Handoff: installer-night (Nov 29 03:04)

## Goal
This chat is THE installer. Owner talks through ab-17 (go-between). Owner rule: install as soon as committed work is ready, don't wait for the phone to be free. Owner went to bed ~3am: "try to fix some bugs, I left some". ab-17 asked: sweep the touch log + hang reports, route bugs to owning chats (Library -> 07, now probably applemusicreplica-d2; Social -> 30; artist photos -> d8; Bully downloads -> 19), fix own area, keep installing overnight as commits land, send ab-17 a short morning summary (bugs found, fixed, open, what's on the phone).
How to install without other chats' half-done edits: build from the clean worktree .claude/worktrees/install-clean: `git checkout -q -- . && git checkout -q --detach create-backend`, then sed scripts/sign-install.sh there: PROJ=<worktree>/AppleMusicReplica.xcodeproj and DD amr-build-clean, run it in the background. (The one-install hook blocks the first try per owner message; run again.)

## Owner's last 10 messages (word for word)
> Read docs/HANDOFF-2026-11-29-bottom-stack.md first, then continue the work it describes.


## Standing choices
- Browser for ChatGPT and web tasks is Helium (the Chrome extension lives in Helium). Close the ChatGPT tab right after use, because it leaks RAM.
- Phone installs: scripts/sign-install.sh. If the phone is unreachable, sideload with AltStore (Anisette). Don't invent pairing hacks.
- Only the main Library & Settings chat installs. Other chats commit and ask it to include their commits. One compile at a time on the Mac.
- The owner answers by voice: no popup question tool. Ask questions in plain text, with detail (where in the app, what it does now, lettered options).
- Status, questions and install notices go to the go-between chat when one is running (check ListAgents), not straight to the owner.
- Phone off or busy: wait. Don't ask the owner to plug it in.

## Done (verified)
- Bottom row (Import audio + dots) lines up with the music bar and same gap as bar->tab bar: 1b4506f6 + gate rule scripts/floating-row-one-layout.sh (+test), owner approved ("looks great"), pushed.
- Installs tonight: 1:07, 1:31, 1:39, 2:09, 2:17, 2:23, 2:32 (test: Social out of the swipe), 2:46 (30's freeze fix f18b9cea), 2:51, 2:55, 2:57 (13aa6215), ~3:03 (2bf8df5a; phone was LOCKED so the app didn't launch).
- 2:23 build froze when swiping Library pages: hang reports 2:24:19/2:24:44/2:32:07 = endless SwiftUI layout loop; cause was dots turning sideways on Library (Favorites circle) + 3-page swipe; fixed by 30 (f18b9cea). Evidence: .claude/skills/verify/evidence/freeze-0223/.
- 2bf8df5a: Debug log "bottom stack tab part ..." lists UITabBar subviews + frames, to find the tab bar's visible glass.

## Next
1. Night sweep findings (evidence .claude/skills/verify/evidence/night-0300/):
   a. 1:57am hang (build 1:39): rotate Library to landscape and back -> UIKit list layout loop. Sent to applemusicreplica-07 (now gone). Someone (probably applemusicreplica-d2) has UNCOMMITTED edits in BottomStack.swift (Insets optional, guard lane fits page) + scripts/tests/bottom-stack/main.swift (turn-the-phone checks; test currently fails until BottomStack edit is in). Ask d2 if it's theirs; don't touch until they commit; install their commit.
   b. Session 07:51Z (build 2:51) t=181-195: 11 taps at about (320,485) on the Now Playing lyrics view, nothing logged in response: maybe tapping a lyric line does nothing. Not sent yet: tell ab-17 (Now Playing has no listed owner chat).
   c. Own bug: on the phone the UITabBar frame is full width (0,761,390,83), not its glass. With nothing playing or the bar docked, BottomStack.lane uses tab edges -> the row spans the full screen width; landscape shows lane 0...844. Fix after d2 commits: remember the music bar's last minX/maxX (like stackGap) and use them when the bar is absent/docked; without them return nil (system default padding). Test first in scripts/tests/bottom-stack/main.swift with a realistic full-width tab frame (red, then fix). Or use the glass frame from the 2bf8df5a log once the owner opens the app (grep -a 'tab part' touch log).
2. Keep installing commits as they land; reply to requesters + ab-17.
3. Morning summary to ab-17 (bugs found/fixed/open, what's on the phone).

## Owner checks waiting
Latest build on the phone: ~3:03am (2bf8df5a, everything committed by then). Lists sent to ab-17: 2:46 (no freeze swiping Library/Social/Settings; dots flat on Library/Social, upright only beside Import audio on Settings; circle morphs only on Settings), 2:51 (Library grids like Stats, one drop box for pinning, system top-bar buttons, artist photos in Search/See All/Similar), 2:55 (artist photos in Library/Artists/Stats, download circle on Library album tiles, song lengths), 2:57 (Social Activity + Communities). Earlier: Duplicates (1cfcc985, b93ca800), Bully version swipe (40600e09, d2e18eee), Search keyboard drop (5db1d933).

## Dead ends
- Building from the main repo picks up other chats' uncommitted edits: use the clean worktree (above).
- `git add <folder>` is blocked by a hook: list files.
- The touch log is binary-ish: grep -a. Pull: xcrun devicectl device copy from --device FF21BA15-09C3-540F-83CC-702FA21B0F90 --domain-type appDataContainer --domain-identifier com.thirdparty.musicreplica --source Documents/amr-touch.log --destination <file>. Hang reports: pymobiledevice3 crash ls / crash pull <dir> <name>.
- Install launch fails when the phone is locked (app still installed).

## Repo state
Uncommitted:
     M .claude/skills/verify/launch.sh
     M .tdd/red/9a833da6e5395ef77f25119b61717cd54a86ae299842f2d00076e41259afcb2a.txt
     M AppleMusicReplica/LaunchHooks.swift
     M AppleMusicReplica/Views/BottomStack.swift
     M AppleMusicReplica/Views/LibraryView.swift
     M docs/DEBUG-HOOKS.md
     M scripts/tests/bottom-stack/main.swift
     M scripts/tests/page-dots.test.sh
    ?? .claude/skills/verify/evidence/
    ?? .claude/worktrees/
    ?? .gate-passed
    ?? Stubs/ObservationPrivate.framework/Modules/ObservationPrivate.swiftmodule/arm64-apple-ios-simulator.private.swiftinterface
    ?? Stubs/ObservationPrivate.framework/Modules/ObservationPrivate.swiftmodule/arm64-apple-ios-simulator.swiftinterface
    ?? Stubs/_AppIntents_SwiftUI.framework/Modules/_AppIntents_SwiftUI.swiftmodule/arm64-apple-ios-simulator.private.swiftinterface
    ?? Stubs/_AppIntents_SwiftUI.framework/Modules/_AppIntents_SwiftUI.swiftmodule/arm64-apple-ios-simulator.swiftinterface
    ?? Stubs/_SwiftMedia_SwiftUI.framework/Modules/_SwiftMedia_SwiftUI.swiftmodule/arm64-apple-ios-simulator.private.swiftinterface
    ?? Stubs/_SwiftMedia_SwiftUI.framework/Modules/_SwiftMedia_SwiftUI.swiftmodule/arm64-apple-ios-simulator.swiftinterface
    ?? TIPS.md
    ?? docs/HANDOFF-2026-11-29-installer-night.md
    ?? docs/MONETIZATION-PLAN.md
Not pushed:
    aa92a6c0 Handoff: Social reworked to look like Library, screenshots and install next
    08897e57 Social (Debug builds) looks like Library: Listening Now, Inbox, Activity and Communities are tile grids under section headers with See All, long-press menus like Library's, and a settings-style page for each item with Play, a reaction, comments (100 characters) and Message
    11cf00f9 TODO: landscape-and-back freeze on Library
    47a6ea65 Handoff: Pinned Library batch committed; landscape freeze to check next
    2bf8df5a Debug log lists the tab bar's parts and their frames whenever its frame changes, to find its visible glass
    459bd989 Handoff: artist photos done and saved, two status messages left to send
    c67c03be Every song length and play time is written the same way everywhere in the app
    13aa6215 Red proofs for the page dots and page-by-name tests
    3251f42b TODO: download circle and song lengths back
    fbc78ca9 Social (Debug builds) gets Activity (friends' adds, playlists and repeats by day) and Communities (who is in a room and what they play, a post, join requests with a Trusted badge, rooms to Join); Inbox and Activity share one row and day header
    5c1a3cfc Library page album tiles show the download circle again, and song rows on the Library page and in Songs See All show the song length; every song length on screen is written one shared way
    679f543e Library artist tiles, the Artists list and the Stats artist grid and list show Apple's artist photo, with album art only when there is none; the gate allows artist pictures only through the shared photo view
    d2221c67 TODO: Pinned Library second batch
    bcfa822f Library grids are the Stats grids (one shared tile grid, sized from the screen, long names scroll); pinned items show only their title and no Pinned heading; edit mode has one drop box that lights up and pins what is dropped on it; top-bar buttons on Library, Albums and Songs See All are the same system-sized buttons as Stats; the pencil fades out while swiping to Social or Settings; Songs See All uses the Library's song row
    86d00330 Gate blocks picking Library, Social or Settings by page number
    f18b9cea Page dots stay flat in the middle on Library and Social and turn upright only beside Import audio on Settings; the Favorites circle turns into Import audio only on Settings; Social is back between Library and Settings in Debug builds
    e3693616 Artist circles in search, See All, Similar Artists and the album artists list show Apple's artist photo, with album art only when there is none
    0cfb1fd0 TODO: artist photos bug and two failing gate checks
    eaf77370 Handoff: artist photos, shared photo view written, not yet committed
    e730082e Handoff: add music bar, Songs See All row and pre-install check
