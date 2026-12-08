# Handoff: duplicate-finder-2 (Nov 29 01:01)

## Goal
Duplicate Finder (owner via the go-between chat ab-17): find songs saved twice, decided by the sound check (SameRecording), never by names alone; keep the best copy, archive the rest (archive only). Owner OK'd still 2 (https://claude.ai/artifact/D5h8NsnG1G6B9KtdiMue7B) with changes: 'Keep Best' instead of 'Archive All', short swipe-down text, no long dashes, no 'best copy kept' line, and the swipe card's Keep badge is a placeholder (the owner will show a storage cleaner app's look).

## Owner's last 10 messages (word for word)
> Read /Users/ab/Projects/AppleMusicReplica/docs/HANDOFF-2026-11-29-duplicate-finder.md first, then continue the work it describes.


## Standing choices
- Browser for ChatGPT and web tasks is Helium (the Chrome extension lives in Helium). Close the ChatGPT tab right after use, because it leaks RAM.
- Phone installs: scripts/sign-install.sh. If the phone is unreachable, sideload with AltStore (Anisette). Don't invent pairing hacks.
- Only the main Library & Settings chat installs. Other chats commit and ask it to include their commits. One compile at a time on the Mac.
- The owner answers by voice: no popup question tool. Ask questions in plain text, with detail (where in the app, what it does now, lettered options).
- Status, questions and install notices go to the go-between chat when one is running (check ListAgents), not straight to the owner.
- Phone off or busy: wait. Don't ask the owner to plug it in.

## Done (verified)
- Grouping on the yellow-warning rule: VersionDuplicates.recordings + DuplicateFinder (groups, keeping, Review deck, songProgress); tests in scripts/tests/duplicate-finder.test.sh and version-duplicates.test.sh (298c3c43, 04c113fc, d657a724). Whole app compiled at 04c113fc.
- Screens (04c113fc, on the phone in build 12:55am): Queue › Duplicates (DuplicatesView), launch half sheet (DuplicateOfferSheet via .duplicateOffer() in BackroomApp), swipe review (DuplicateReviewView + SwipeDeckCard on PageSwipeDrag/.pageSwipe; 61 owns PageCard/SwipePager, don't touch them). Shared AudioFileFormat.read for album quality and duplicates.
- d657a724 (committed, NOT installed, NOT compiled: the tree has another chat's half-done RadioView/PageDotsPlacement BottomStack edit that fails): 'Checking N of M songs' progress, touch-log lines ('duplicates: ...'), Debug sample data (AMR_SAMPLE_DUPLICATES or Documents/sample-duplicates-flag.txt, in docs/DEBUG-HOOKS.md).

## Next
1. Send applemusicreplica-0b: install d657a724 and copy the flag file (echo 1 > /tmp/f.txt && xcrun devicectl device copy to --device abs-iPhone.coredevice.local --domain-type appDataContainer --domain-identifier com.thirdparty.musicreplica --source /tmp/f.txt --destination Documents/sample-duplicates-flag.txt). Check list: sample songs on the page and launch sheet; swipe review on sample cards; real progress text after deleting the flag. (The send was blocked by the handoff point; resend.)
2. Send ab-17 the answers (also blocked; resend): progress fixed; sample switch; Bully: regular and deluxe of one album are excluded on purpose (same rule as the yellow warning; those pairs are never listened to). Not proven from the log yet: the phone didn't answer the log pull, and 12:55 had no duplicate logging. The new build logs 'duplicates: N same-name pairs skipped as versions of one album' plus each pair. Owner choice: (a) keep excluding regular/deluxe, or (b) count byte copies between them (archiving would drop the song from one album page).
3. After the install, pull Documents/amr-touch.log (devicectl copy from, grep -a 'duplicates:') to prove the Bully answer.
4. Wait for the owner's storage cleaner look for the swipe card badge.

## Owner checks waiting
Build 12:55am (04c113fc): 1. Queue › Duplicates lists sound-checked songs saved twice, best copy checked. 2. Tap to choose, Keep Selected archives the rest. 3. Launch half sheet with Review / Keep Best; swipe down hides it until new duplicates. 4. Review cards: drag tilts, right keeps, left archives. Owner feedback: page showed only 'Listening for matches' then 'No duplicates' (fixed in d657a724, not installed).

## Dead ends
- git apply --3way of a patch that includes .tdd/red files aborts silently; use --exclude='.tdd/*'.
- Phone log pull at 00:59 failed (socket closed); retry after the install.
- Gate failure from 58b829cb and 94938f18 (other chats' tests with no red proof) reported to ab-17; not ours.

## Repo state
Uncommitted:
     M AppleMusicReplica.xcodeproj/project.pbxproj
     M AppleMusicReplica/Views/PageDotsPlacement.swift
     M AppleMusicReplica/Views/RadioView.swift
     M AppleMusicReplica/Views/TabBarStripBlocker.swift
     M AppleMusicReplica/Views/Tips.swift
     M scripts/tests/page-dots.test.sh
     M scripts/tests/page-dots/main.swift
    ?? .claude/skills/verify/evidence/
    ?? .gate-passed
    ?? AppleMusicReplica/Views/BottomStack.swift
    ?? Stubs/ObservationPrivate.framework/Modules/ObservationPrivate.swiftmodule/arm64-apple-ios-simulator.private.swiftinterface
    ?? Stubs/ObservationPrivate.framework/Modules/ObservationPrivate.swiftmodule/arm64-apple-ios-simulator.swiftinterface
    ?? Stubs/_AppIntents_SwiftUI.framework/Modules/_AppIntents_SwiftUI.swiftmodule/arm64-apple-ios-simulator.private.swiftinterface
    ?? Stubs/_AppIntents_SwiftUI.framework/Modules/_AppIntents_SwiftUI.swiftmodule/arm64-apple-ios-simulator.swiftinterface
    ?? Stubs/_SwiftMedia_SwiftUI.framework/Modules/_SwiftMedia_SwiftUI.swiftmodule/arm64-apple-ios-simulator.private.swiftinterface
    ?? Stubs/_SwiftMedia_SwiftUI.framework/Modules/_SwiftMedia_SwiftUI.swiftmodule/arm64-apple-ios-simulator.swiftinterface
    ?? TIPS.md
    ?? docs/HANDOFF-2026-11-29-duplicate-finder-2.md
    ?? docs/MONETIZATION-PLAN.md
    ?? ota/manifest-50-settings.plist.bak
Not pushed:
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
    4221ebbf Album version swipe: swiping left on a song row opens its delete action instead of turning the page; swiping right still turns it
    9909fc96 TODO: Duplicate Finder status

## Also waiting
- ab-17 asked (after this was written): which Duplicate Finder changes are in the latest build, how the owner turns on sample duplicates, what we need from the owner. Reply in 4 lines: check if the build has d657a724 (progress text) or only 04c113fc; sample needs Documents/sample-duplicates-flag.txt copied by devicectl (no switch on the phone); need the owner's a/b on regular-vs-deluxe and later the storage cleaner look.
