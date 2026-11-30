# Handoff: pinned-library-4 (Nov 29 21:44)

## Goal
Pinned Library chat (brief docs/briefs/pinned-library.md; earlier handoff docs/HANDOFF-2026-11-29-pinned-library-3.md). All talk goes through the relay chat ab-17 (SendMessage), never the owner directly. Never install: applemusicreplica-5c installs (docs/HANDOFF-2026-11-29-installer-night.md). Tell ab-17 and 5c your session name.

ab-17, word for word (1), TOP PRIORITY:
> Top priority freeze from the owner, on the 3:19am build: swiping from Social to Settings freezes the app. The owner says the landscape turn wasn't the cause. They see the page dots end up half tilted: the rotation never finishes, and they think that's what locks it up. That's the dots and Favorites circle → Import pill animation on the way to Settings. Ask applemusicreplica-5c to pull the hang report and touch log. Prove the cause, write a failing test where you can (the dots and circle state must settle when the swipe lands on Settings), fix it, and ask 5c to install. Reply in 3 lines at most with the cause and the fix.

ab-17, word for word (2):
> After the freeze, three Library bugs from the owner. Same batch, failing tests first where they can be written:
> 1. The explicit "E" badge sits at the end of the song row. It belongs right after the song title, the way Apple does it. Fix it in the shared song row.
> 2. Library grid tiles: the owner finds the scrolling text annoying and doesn't want it there. It also cuts off too early. Titles should run right up to the edge of the album art, then truncate, with no scrolling.
> 3. Unpin an album, and its menu still says "Unpin Album". The menu must read the current pin state: Pin after unpinning, Unpin after pinning. Write a test for this.

## Owner's last 10 messages (word for word)
> Read /Users/ab/Projects/AppleMusicReplica/docs/HANDOFF-2026-11-29-pinned-library-3.md first, then continue the work it describes.


## Standing choices
- Browser for ChatGPT and web tasks is Helium (the Chrome extension lives in Helium). Close the ChatGPT tab right after use, because it leaks RAM.
- Phone installs: scripts/sign-install.sh. If the phone is unreachable, sideload with AltStore (Anisette). Don't invent pairing hacks.
- Only the main Library & Settings chat installs. Other chats commit and ask it to include their commits. One compile at a time on the Mac.
- The owner answers by voice: no popup question tool. Ask questions in plain text, with detail (where in the app, what it does now, lettered options).
- Status, questions and install notices go to the go-between chat when one is running (check ListAgents), not straight to the owner.
- Phone off or busy: wait. Don't ask the owner to plug it in.

## Done (verified)
- 21671e7a: the bottom row ignores a music bar position left over from before the phone was turned (1:57am sideways freeze). Test red first, whole app compiled, installed (3:06am; also in 3:19am). Likely fixed, not proven on the phone.
- New freeze cause PROVEN (not fixed yet): log .claude/skills/verify/evidence/freeze-0319/touch.log (grep -a). Session lines 76978-78810 has 50-73 "stats dots" updates inside single milliseconds (t=94.777-95.027) and dies at 95.325 on a page swipe; session 78811-79986 stops mid-swipe at t=73.447. No hang report newer than 02:32 exists. Loop: StatsPageDots places the dots from the Favorites button's measured width -> FloatingBottomRow pushes the button by the dots' right edge -> the button width changes -> the dots move.
- Failing test written and shown red (uncommitted): scripts/tests/page-dots/main.swift, 9988 of 10001 swipe points do not settle in one pass; proof .tdd/red/ebe228f0...txt. It calls the new PageDotsPlacement.dotsButton(measured:morph:lane:), which for now returns `measured` unchanged (uncommitted).

## Next
URGENT (11:05pm): ab-17 asked word for word: "Status check: the swipe Social -> Settings freeze (dots stuck half tilted) and the three Library bugs (E badge placement, no scrolling grid titles, Unpin Album label) were handed off at 1083d46a with \"cause found, test written\". Is anyone finishing them? If you're the chat for them, continue now. The freeze is top priority. Reply in 2 lines: who has it, and when it'll be ready to install." Reply first (with step 0), then fix. Since the handoff the Social chat added an Inbox page (HomePage now has 4 Debug pages, eefbd0e2 plus uncommitted edits in HomePage/LibraryView/Social files, not yours); the settle test draws 3 dots, so also cover HomePage.shown.count.
0. First, send two messages (the old chat's were blocked by the handoff hook). To ab-17: cause proven, the page dots and Favorites button keep resizing each other mid-swipe; fix not finished; this new chat finishes it plus the 3 Library bugs. To applemusicreplica-5c (uds:/tmp/cc-socks/79622.sock): don't install yet, PageDotsPlacement.swift and the page-dots test have unfinished uncommitted edits (test red on purpose); the 8d4664a2 follow-up is not the cause.
1. Finish the freeze fix. In PageDotsPlacement.dotsButton: when morph, lane and measured are present, height = measured.height, widest = max(0, lane.maxX - lane.minX - besideRoom - height), width = height + widest * morph, return CGRect(x: lane.maxX - width, y: measured.minY, width:, height:); else measured. Wire it: FloatingButtonFrame (UniversalButton.swift) also holds `morph: CGFloat?`, set by FloatingMorphButton (onChange of morph.pill, initial) and nil on disappear and for other rows; StatsPageDots (RadioView.swift ~880) passes dotsButton(...) into spot(button:). The button's real frame must never feed the dots' sideways position or turn. Run scripts/tests/page-dots.test.sh and scripts/app-typecheck.sh, /verify, commit with `Closes-bug:` (git add only your files, never page-dots.test.sh mode change), ask 5c to install, reply to ab-17 in 3 lines max with cause and fix, update TODO.md.
2. Library bug 1: E badge right after the title in the shared LibrarySongRow (LibraryHome.swift; FittedMarquee takes all the width, so the badge is pushed to the end). Check other song rows share it.
3. Library bug 2: Library grid tiles: no scrolling text, title runs to the art's edge then truncates (GridTile in StatsLook.swift is shared with Stats and Radio; MarqueeText + badgeWidth/edgeFade cause the early cut). The Nov 29 earlier ask for scrolling names on Library tiles is replaced by this. Check scripts/tile-grid-one-path.sh and CLAUDE.md wording.
4. Library bug 3: after Unpin the album menu still says "Unpin Album" (PinMenuItem must observe LibraryPins; test first).
5. Tell ab-17 when each is committed; ask 5c to install the batch.

## Owner checks waiting
- On the 3:06am build and later, sent through ab-17 / 5c: turn the phone sideways and back on Settings, then on Library; no freeze.
- Pinned Library checks 1-11 listed in docs/HANDOFF-2026-11-29-pinned-library-3.md (ask ab-17 which are answered).

## Dead ends
- Simulator is banned by a hook; this chat never installs.
- The 5c follow-up 8d4664a2 (BottomStack.lane) is not the dots loop; the loop is in the dots/button pair.
- Uncommitted red test makes gate.sh fail until step 1 is done: expected.
- A commit command that names files gets rejected by the commit-message hook: git add first, then commit with a plain message.
- Foreground Bash timeouts over 60 s are refused: run long things in the background.
- scripts/tests/page-dots.test.sh shows a mode-only change that is not this chat's: leave it.

## Repo state
Uncommitted:
     M .tdd/red/ebe228f0ded80fcd61db772b5a2971a7a3e6f79dc87694f8b6b3cbf9ceb7cdb0.txt
     M AppleMusicReplica/Views/PageDotsPlacement.swift
     M scripts/tests/page-dots.test.sh
     M scripts/tests/page-dots/main.swift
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
    ?? docs/HANDOFF-2026-11-29-pinned-library-4.md
    ?? docs/MONETIZATION-PLAN.md
    ?? docs/briefs/
    ?? ota/manifest-50-settings.plist.bak
    ?? ota/manifest-91.plist.bak
    ?? scripts/hooks/__pycache__/
Not pushed:
    c967d8be TODO: Social reworked to look like Library
    cc281566 Social item pages use the Settings song row and stacked name-and-text rows for comments and messages; Social See All and item pages use Library's small title and toolbar look
    89456e73 TODO: lyric tap logging is on the phone
    5651b759 Debug builds can open the Library tab on Library, Social or Settings at launch (AMR_HOME_PAGE)
    e8d7f08e TODO: lyric tap logging committed
    a0c88255 Debug log records taps, holds, presses, scrolling and the shown screens in Now Playing lyrics
    09c7dadb TODO: tapping a lyric line usually does nothing
    727c6f76 Handoff: lyrics tap, phone log findings and uncommitted touch logging
    8d4664a2 The bottom row keeps the music bar's edges and spacing when nothing is playing or the bar is docked
    21671e7a The bottom row ignores a music bar position left over from before the phone was turned
    ed8a137e Handoff: installer night, bug sweep findings
    aa92a6c0 Handoff: Social reworked to look like Library, screenshots and install next
    08897e57 Social (Debug builds) looks like Library: Listening Now, Inbox, Activity and Communities are tile grids under section headers with See All, long-press menus like Library's, and a settings-style page for each item with Play, a reaction, comments (100 characters) and Message
    11cf00f9 TODO: landscape-and-back freeze on Library
    47a6ea65 Handoff: Pinned Library batch committed; landscape freeze to check next
    2bf8df5a Debug log lists the tab bar's parts and their frames whenever its frame changes, to find its visible glass
    459bd989 Handoff: artist photos done and saved, two status messages left to send
    c67c03be Every song length and play time is written the same way everywhere in the app
    13aa6215 Red proofs for the page dots and page-by-name tests
    3251f42b TODO: download circle and song lengths back
