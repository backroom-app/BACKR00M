# Handoff: duplicate-finder-3 (Nov 29 01:23)

## Goal
Duplicate Finder (owner via go-between chat ab-17, SendMessage to uds:/tmp/cc-socks/53242.sock; reply in 3-4 lines max). Latest relayed owner requests, in order: (A) tried sample duplicates, likes them ("duplicates found, that's awesome", Review "great"). (B) five changes: fade above the launch sheet's 2 buttons; bottom padding exactly like the Lyric Meanings sheet (shared piece); sheet stays half height; review cards follow the finger in any direction (left/right still decides, else springs back); success haptic when Review finishes and on Keep Best. (C) The Duplicates page (Queue/Settings) is "pointless": show the launch half-sheet design full screen there, one shared view for both (sheet stays half), remove the old page layout; Review cards stay as they are. Commit: the owner has NOT said "go"; ab-17 asked them. Don't commit the test folder until ab-17 passes the go on.

## Owner's last 10 messages (word for word)
> Read /Users/ab/Projects/AppleMusicReplica/docs/HANDOFF-2026-11-29-duplicate-finder-2.md first, then continue the work it describes.


## Standing choices
- Browser for ChatGPT and web tasks is Helium (the Chrome extension lives in Helium). Close the ChatGPT tab right after use, because it leaks RAM.
- Phone installs: scripts/sign-install.sh. If the phone is unreachable, sideload with AltStore (Anisette). Don't invent pairing hacks.
- Only the main Library & Settings chat installs. Other chats commit and ask it to include their commits. One compile at a time on the Mac.
- The owner answers by voice: no popup question tool. Ask questions in plain text, with detail (where in the app, what it does now, lettered options).
- Status, questions and install notices go to the go-between chat when one is running (check ListAgents), not straight to the owner.
- Phone off or busy: wait. Don't ask the owner to plug it in.

## Done (verified)
- No code committed by this chat. All below is uncommitted.
- Sample duplicates switched ON on the phone 1:12am (Documents/sample-duplicates-flag.txt copied and listed back). Phone build 1:07am Debug (by applemusicreplica-37) has d657a724.
- False "No duplicates" fix (launch check ran before the library scan: log showed check at 1.298s, scan done at 1.724s): DuplicateLibrary waits for MediaLibrary.refresh() + new indexed(), looking stays until the newest check, leaving sample mode resets. scripts/tests/duplicate-library.test.sh was red then green; added with duplicate-finder and version-duplicates tests to gate.sh.
- Request B, all five: done. SheetBottomStack + Haptics in SheetHeights.swift (Meaning sheet and ContentView switched; swiftlint one_sheet_footer, one_success_haptic; CLAUDE.md rows), sheet .medium only, swipe-down footnote moved above the buttons, CardSwipe.sideways + pageSwipe(onVertical:) in RadioView.swift, card buzz via PageSwipeHaptic. Page-swipe, guard, one-path, meaning-pages, sheet checks passed; whole app typecheck passed after these. Not seen on a screen. Tell ab-17: Review opened from the popover now stays half height too (card smaller).

## Next
1. Make the red test green (duplicate-library, 2 new failing expects, red proof saved): move `offerShown = false` from archive() into keepBest() (today the first left swipe in Review closes the popover); add refresh(offering: Bool = false), set offerShown only when offering (sample path too); only DuplicateOffer passes true.
2. Request C. Plan: one view DuplicateOverview(inSheet:) in DuplicatesView.swift used by the sheet and by DuplicatesView. Sheet: SheetBottomStack, footnote only there. Page: generalize FloatingUniversalButton (UniversalButton.swift) into a floating bottom row taking content so placement still comes from BottomStack, with content ending above the row so the fade sits above the buttons (update scripts/floating-row-one-layout.sh names + its test). Empty page keeps "Checking N of M songs" / "No duplicates", no buttons. Remove old list, toolbar, Keep Selected, DuplicateLibrary.choose/keepSelected, DuplicateCopyRow isBest/picked. Run python3 scripts/text-button-universal.py.
3. Update TODO.md Duplicate Finder line (false "No duplicates" fix, five changes, new page, samples on), run tests and scripts/app-typecheck.sh (in background; check no other compile).
4. Only after ab-17 passes "go": commit naming each file. Ours: DuplicateLibrary.swift, MediaLibrary.swift, gate.sh, scripts/tests/duplicate-library.test.sh, scripts/tests/duplicate-library/main.swift and stubs.swift, .tdd/red/91c523b3...txt, .swiftlint.yml, CLAUDE.md, ContentView.swift, DuplicatesView.swift, LyricsPane.swift, PageSwipeLanding.swift, RadioView.swift, SheetHeights.swift, SwipeDeckCard.swift, scripts/tests/page-swipe/main.swift, TODO.md. NOT ours: SearchView.swift, SongVideoSwitch.swift, .tdd/red/691ef2cb...txt (check shared files' diffs for others' edits). Trailer for the fix: "Closes-bug: Listening for matches then No duplicates".
5. Ask the installer (applemusicreplica-37, check ListAgents) to install; send ab-17 the check list. To prove the real check and the regular/deluxe Bully question, delete the flag (tell ab-17 first, the owner likes the samples) and grep Documents/amr-touch.log for "duplicates:". The earlier Bully explanation is unproven.
6. Still waiting: the owner's storage cleaner look for the swipe card badge.

## Owner checks waiting
Build 1:07am: close and reopen the app, check the sample half sheet, Queue › Duplicates, Review swipes (done: the owner liked them; requests B and C came from it).

## Dead ends
- Hooks: git add of a folder is blocked; shell commands whose text mentions the MCUI views folder are blocked (use Edit); any Bash command containing the install script's name trips the one-install hook; Bash timeout over 60000 is blocked.
- 1:22am background gate failure (album-edition-key.swift modified during build) was a stale run from before d6603036; nothing to fix. Gate lint also failed on SongVideoSwitch (another chat's).

## Repo state
Uncommitted:
     M .swiftlint.yml
     M .tdd/red/691ef2cb9a6d1835161986bda0eb531bf046f08262d40ab3f472ddc383645b7d.txt
     M AppleMusicReplica/Backend/Local/DuplicateLibrary.swift
     M AppleMusicReplica/Backend/Local/MediaLibrary.swift
     M AppleMusicReplica/ContentView.swift
     M AppleMusicReplica/Views/DuplicatesView.swift
     M AppleMusicReplica/Views/LyricsPane.swift
     M AppleMusicReplica/Views/PageSwipeLanding.swift
     M AppleMusicReplica/Views/RadioView.swift
     M AppleMusicReplica/Views/SearchView.swift
     M AppleMusicReplica/Views/SheetHeights.swift
     M AppleMusicReplica/Views/SongVideoSwitch.swift
     M AppleMusicReplica/Views/SwipeDeckCard.swift
     M CLAUDE.md
     M gate.sh
     M scripts/tests/page-swipe/main.swift
    ?? .claude/skills/verify/evidence/
    ?? .gate-passed
    ?? .tdd/red/91c523b3a7b4c691f9ad66cbf758ea0b7e027a2ed39c9eb008be1eab26ea4c72.txt
    ?? Stubs/ObservationPrivate.framework/Modules/ObservationPrivate.swiftmodule/arm64-apple-ios-simulator.private.swiftinterface
Not pushed:
    c3b43fd9 Handoff: add Other Versions / More by rule
    b79cfd25 Handoff: Bully sound check, zero stretch at the ends, artist page answer
