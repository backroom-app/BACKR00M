# Handoff: duplicate-finder (Nov 29 00:29)

## Goal
Duplicate Finder (owner via ab-17): one page in the Queue tab listing every song saved twice; pick which copy to keep, archive the rest (archive only, never delete). Owner rule: duplicates are decided by the actual audio (applemusicreplica-d3's sound checker); name/tag matches only suggest candidates. Reuse the one rule behind the yellow warning; true versions (deluxe/remix that sound different) are not duplicates. Show the owner a still first (send to ab-17), then build. Tests for the grouping logic. One compile at a time; applemusicreplica-0b installs (this chat never builds or installs).

## Owner's last 10 messages (word for word)
> make it so in library if an albums title instead of being 2 lines (artist included) it rotates like it does in now playing/music bar.

> what to test?

> make it scroll 10x less often. it gets annoying after the first time

> ok u dont build only main agent builds ok

> bitch im talking with the other chat


## Standing choices
- Browser for ChatGPT and web tasks is Helium (the Chrome extension lives in Helium). Close the ChatGPT tab right after use, because it leaks RAM.
- Phone installs: scripts/sign-install.sh. If the phone is unreachable, sideload with AltStore (Anisette). Don't invent pairing hacks.
- Only the main Library & Settings chat installs. Other chats commit and ask it to include their commits. One compile at a time on the Mac.
- The owner answers by voice: no popup question tool. Ask questions in plain text, with detail (where in the app, what it does now, lettered options).
- Status, questions and install notices go to the go-between chat when one is running (check ListAgents), not straight to the owner.
- Phone off or busy: wait. Don't ask the owner to plug it in.

## Done (verified)
- Library album names one line + scrolling (MarqueeText shared from NowPlayingView, FittedMarquee in LibraryListsView): 1-line, cut at the edge, tiles top-aligned (9101505d), first scroll at 4s then every 40s (96881f1b). Owner checked; pushed.
- Album sort flip + Most Listened + Color (80ff6880): AlbumSortChoice/CoverShade in AlbumOrder.swift, CoverColors.swift (Store cache), PlayHistoryStore.albumPlayCounts. Tests in scripts/tests/album-order. Owner checked on 12:15am build; pushed.
- Duplicate Finder still published: https://claude.ai/artifact/5FwemBEAk8STsWHKBPcNtg (not yet sent to ab-17: the send was blocked by the handoff point).

## Next
1. Send ab-17 the still link and summary (Queue page 'Duplicates'; sound-checked groups; best copy pre-picked, tap to change; 'Archive N Copies' under each song moves others to Deleted Songs; 'Keep Best for All' at top; progress strip while listening). Wait for the owner's OK.
2. Wait for applemusicreplica-d3's answer (asked which piece decides the yellow warning and which says two copies truly differ). Known pieces: MediaLibrary.computeDuplicateCopies / duplicateCopies(of:) -> VersionDuplicates.copies (AlbumVersions.swift) decide the yellow badge by title+artist key; AlbumVersions sound check: SoundMatch.load/compare via private sameSound + 'SoundMatch' Store verdicts. Archive one copy: LibraryScanner.archiveFile(at:) + EmptiedFolderPrompt.offer + MediaLibrary.refresh(forceScan: true) (see LocalAlbumView.archiveCopy). Queue tools list: QueueFileRows.swift (linkRow + NavigationLink).
3. Write a failing grouping test first (scripts/tdd-red.sh), then build the page; compile only when no xcodebuild runs; commit; ask applemusicreplica-0b to install.

## Owner checks waiting
Items 1-12 (album names and sorts) all passed. No open check list.

## Dead ends
- A Bash call with timeout over 60000 is rejected whole (an append inside it never ran, so a commit shipped without FittedMarquee). Keep timeouts <= 60000 or run in background.
- Gate failures in SongVideoSwitch (accent capsule) and BackendSettingsView (NavigationStack without .tint(nil)) belong to other chats; left alone.
- Uncommitted LibraryListsView 'Open Artist Page' edits belong to another chat (0b); don't commit them.

## Repo state
Uncommitted:
     M scripts/tests/page-swipe/main.swift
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
    ?? docs/HANDOFF-2026-11-29-duplicate-finder.md
    ?? docs/MONETIZATION-PLAN.md
    ?? ota/manifest-50-settings.plist.bak
Not pushed:
    b992da64 Handoff: add the sound-check duplicate rule
    795e106e Handoff: album carousel seam, app-switcher zoom, row swipe priority, Bully sound check
    298108a7 Downloads fetch the song's own audio, never a same-title file from another album (the regular Bully had byte copies of the deluxe songs)
    2a2aaba2 Album artist line shows the lead artist once when some songs credit a guest with & (Kanye West, not Kanye West, Kanye West & Travis Scott)
    71830d2f Album version swipe: pages no longer draw their own background (the shared blended blur shows through), cards are only cut at the sides so songs run under the toolbar and tab bar, and the toolbar follows the page on screen
