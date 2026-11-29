# Handoff: bottom-stack (Nov 29 01:01)

## Goal
Owner talks through ab-17 (go-between); this chat is THE installer. Owner rule (Nov 29): install as soon as committed work is ready, don't wait for the phone to be free; only relaunches for screenshots/debug holds need the owner's OK. Downloads belong to applemusicreplica-91/d3, not us.
Current ask (owner calls it foundational, via ab-17): (1) the gap between Import audio (+ dots pill) and the music bar must equal the gap between the music bar and the tab bar; (2) the Import audio + dots row's left and right edges must line up exactly with the music bar's. Every device size, never tuned to one phone. One shared layout source (side inset + stack gap) that the music bar, tab bar and floating row all read. Test first across device sizes (small/no home indicator, standard, Pro, Plus, Pro Max), show it failing, fix, add a gate rule so floating bottom rows can't set their own inset or gap, install, then send ab-17 a check list.

## Owner's last 10 messages (word for word)
> Read docs/HANDOFF-2026-11-28-downloads-artist-link.md first, then continue the work it describes.


## Standing choices
- Browser for ChatGPT and web tasks is Helium (the Chrome extension lives in Helium). Close the ChatGPT tab right after use, because it leaks RAM.
- Phone installs: scripts/sign-install.sh. If the phone is unreachable, sideload with AltStore (Anisette). Don't invent pairing hacks.
- Only the main Library & Settings chat installs. Other chats commit and ask it to include their commits. One compile at a time on the Mac.
- The owner answers by voice: no popup question tool. Ask questions in plain text, with detail (where in the app, what it does now, lettered options).
- Status, questions and install notices go to the go-between chat when one is running (check ListAgents), not straight to the owner.
- Phone off or busy: wait. Don't ask the owner to plug it in.

## Done (verified)
- Open Artist Page in the library artist list's 3-dot menu (ad762456): owner passed (instant 2nd time). Music bar shrink on that list (8f83361e): passed.
- Dots glass stays pill-sized + Import audio pushed by the pill (3a0f029b, test scripts/tests/page-dots.test.sh red first): owner passed ("awesome").
- Debug "download failed ..." log line (f2d6ebfa). Download bug handed to 91/d3; their fixes installed; Bully regular downloads (owner).
- Red proof for 58b829cb's sliding title test (40b22f54), made in a worktree at 58b829cb^.
- Tests use a per-run mktemp folder (d6603036) + gate rule scripts/tests-own-temp.sh + test (a5011414, CLAUDE.md row).
- Installs: 12:04, 12:09, 12:15, 12:42 (Debug, for 61), 12:55am (d8dfb704 version swipe fix + 04c113fc Duplicate Finder).

## Next
1. Install ff4d99fa for applemusicreplica-61 right away (stops swipes past the first/last album version), tell 61 and ab-17. The tree is clean of my edits now.
2. Bottom stack work, UNCOMMITTED, saved as docs/WIP-bottom-stack.patch. Re-apply: `git apply --exclude='.tdd/*' docs/WIP-bottom-stack.patch` (its red proof .tdd/red/9a833da6...txt is already on disk, untracked: commit it with the fix). Contents: new AppleMusicReplica/Views/BottomStack.swift (Lane minX/maxX/maxY from the measured music bar + tab bar frames; gap = tabBar.minY - bar.maxY, remembered when docked; with the bar docked or absent the row uses the tab bar's edges; Insets for the floating row), PageDotsPlacement.spot/turn now take the lane (buttonInset removed), MiniBarFrame (Tips.swift) gets tabBar/tabFrame/lane + debug log "bottom stack bar= tab= gap= lane=", TabBarStripBlocker sets MiniBarFrame.shared.tabBar, RadioView dots use bar.lane, UniversalButton's FloatingUniversalButton places the row from BottomStack.insets (FloatingRowPlacement; fallback = system default padding when no bars). Test scripts/tests/bottom-stack.test.sh (5 devices) was red (31 FAIL) and is green; page-dots test updated to the lane API (needs a `Test-edit:` trailer).
   Not done yet: run scripts/app-typecheck.sh (not compiled yet!), add bottom-stack.test.sh to gate.sh, add a gate rule (e.g. scripts/floating-row-one-layout.sh + test) blocking hand-set insets/gaps in floating bottom rows (no numeric .padding in FloatingUniversalButton, no buttonInset constants), CLAUDE.md row, commit, install.
   Risk to check on the phone: in iOS 26 the UITabBar view's frame may be wider/taller than its visible glass pill, which would make the docked/no-music lane and the measured gap wrong. Install Debug, pull the touch log, read the "bottom stack" lines and compare with a screenshot (verify skill) before telling the owner it's done.
3. Owner checks waiting (below).

## Owner checks waiting
Build 12:55am: 1 Bully swipe left goes to deluxe (song-row left swipe still opens delete); 2 Queue → Duplicates lists songs saved twice, best checked; 3 Keep Selected moves unchecked to Deleted Songs; 4 half sheet after launch (Review / Keep Best), swipe down stays away; 5 Review cards tilt, right keeps, left archives.
Earlier, skipped by the owner: download circle cancel, ring on tiles; album sort flip + Most Listened + Color (80ff6880).

## Dead ends
- The phone touch log has binary bytes: use grep -a or you'll see nothing.
- app-typecheck takes >2 min: run it in the background, never under `timeout 115`.
- Other chats' uncommitted edits break builds (93's Duplicate Finder once). Ask the owner chat to get them committed; sign-install builds only from the main repo path (no worktree support).
- tdd-red on a brand-new API: add stubs that copy the current behavior, so the red is the bug, not a compile error.

## Repo state
Uncommitted:
     M AppleMusicReplica.xcodeproj/project.pbxproj
    ?? .claude/skills/verify/evidence/
    ?? .gate-passed
    ?? .tdd/red/9a833da6e5395ef77f25119b61717cd54a86ae299842f2d00076e41259afcb2a.txt
    ?? Stubs/ObservationPrivate.framework/Modules/ObservationPrivate.swiftmodule/arm64-apple-ios-simulator.private.swiftinterface
    ?? Stubs/ObservationPrivate.framework/Modules/ObservationPrivate.swiftmodule/arm64-apple-ios-simulator.swiftinterface
    ?? Stubs/_AppIntents_SwiftUI.framework/Modules/_AppIntents_SwiftUI.swiftmodule/arm64-apple-ios-simulator.private.swiftinterface
    ?? Stubs/_AppIntents_SwiftUI.framework/Modules/_AppIntents_SwiftUI.swiftmodule/arm64-apple-ios-simulator.swiftinterface
    ?? Stubs/_SwiftMedia_SwiftUI.framework/Modules/_SwiftMedia_SwiftUI.swiftmodule/arm64-apple-ios-simulator.private.swiftinterface
    ?? Stubs/_SwiftMedia_SwiftUI.framework/Modules/_SwiftMedia_SwiftUI.swiftmodule/arm64-apple-ios-simulator.swiftinterface
    ?? TIPS.md
    ?? docs/HANDOFF-2026-11-29-bottom-stack.md
    ?? docs/MONETIZATION-PLAN.md
    ?? docs/WIP-bottom-stack.patch
    ?? ota/manifest-50-settings.plist.bak
    ?? ota/manifest-91.plist.bak
    ?? scripts/hooks/__pycache__/
Not pushed:
    d5f3a499 Handoff: Duplicate Finder progress, sample data, Bully answer
    b2c6b3e3 TODO: album version swipe approved; end stretch to check
    ff4d99fa Swipes at the first or last page only stretch a little (at most 24 points) instead of following the finger toward a page that isn't there; album version cards don't zoom out when there is no version that way
    d657a724 Duplicates page shows "Checking N of M songs" while it listens and "Looking for songs saved twice" before; the touch log lists skipped regular/deluxe pairs, each sound verdict and the result; Debug switch AMR_SAMPLE_DUPLICATES (or Documents/sample-duplicates-flag.txt) fills the sheet, page and review with sample duplicates
    a5011414 Gate blocks fixed temp paths in tests; three tests keep one cleanup for their temp folder
    d6603036 Tests build in their own temp folder each run, so two gate runs at once never share files
    408a9fa3 Hold-mid-swipe Debug hook is read from the environment variable AMR_HOLD_PAGER
    d8dfb704 Album version swipe works again: a left swipe goes to the next version everywhere except on a song row that has a delete or icon swipe action
    3922fbee TODO: Duplicate Finder built, owner to check
    04c113fc Duplicate Finder: Queue › Duplicates lists songs saved twice (sound-checked), checked copies are kept, Keep Selected / Keep Best archive the rest; a half sheet at launch lists what Keep Best would archive; Review swipes one card per copy (right keeps, left archives) on the shared page swipe; audio format reading shared by album quality and duplicates
    e526e72c TODO: Social draft with the owner's decisions and open questions
    40b22f54 Red proof for the sliding page title gate test (run against the code before 58b829cb)
    123f3b23 Red proof for the download ring test (old Library slider and Queue bar caught)
    cf63dbd9 TODO: album version swipe, sound-check duplicates and download copies
    dc03faa9 Album version swipe zooms out like the app switcher: each page is drawn taller while it moves, so the shrunk card shows more songs below and space above instead of a cropped window; Debug hook -AMR_HOLD_PAGER holds the swipe mid-way for a still
    d09eb4a4 Download version check compiles (song id read from the shared localID)
    298c3c43 Duplicate Finder groups come from the same rule as the yellow warning (same name, sound check says same recording); picked copies to keep can be changed
    c14affab TODO: Duplicate Finder still 2 and swipe card plan
    7f792732 Downloading one version of an album never copies another version's file unless the sound check already says it is the same recording; otherwise it downloads that version's own audio
    88be5d8f Yellow duplicate warnings show only when the sound check says two same-name songs are the same recording; the album page runs the check and updates when it finishes; one shared sound-check memory (SameRecording) for versions and duplicates
