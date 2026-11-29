# Handoff: album-carousel-swipes (Nov 29 00:28)

## Goal
Owner (via ab-17, the go-between): fix the download bugs (done), then the album versions carousel (regular + deluxe swipe): (a) "one continuous view where only the content moves": no hard cut at the toolbar or tab bar, and the two full-screen blurs merge; (b) zoom-out = "the whole screen scaled down, not a cropped window... reveal content that was off-screen (more songs below, more space above)... like the iOS app switcher". Show a still of mid-swipe BEFORE installing; (c) song-row swipe actions must win when the finger starts on a row, and only one swipe runs at a time, using PageSwipeDrag + deleteSwipeAction; add a test for which gesture wins; (d) run the sound check on Bully and tell ab-17 which deluxe songs differ. Reply to ab-17 after each piece.

## Owner's last 10 messages (word for word)
> Read /Users/ab/Projects/AppleMusicReplica/docs/HANDOFF-2026-11-29-download-bugs.md first, then continue the work it describes.


## Standing choices
- Browser for ChatGPT and web tasks is Helium (the Chrome extension lives in Helium). Close the ChatGPT tab right after use, because it leaks RAM.
- Phone installs: scripts/sign-install.sh. If the phone is unreachable, sideload with AltStore (Anisette). Don't invent pairing hacks.
- Only the main Library & Settings chat installs. Other chats commit and ask it to include their commits. One compile at a time on the Mac.
- The owner answers by voice: no popup question tool. Ask questions in plain text, with detail (where in the app, what it does now, lettered options).
- Status, questions and install notices go to the go-between chat when one is running (check ListAgents), not straight to the owner.
- Phone off or busy: wait. Don't ask the owner to plug it in.

## Done (verified)
- d8f9e963 a song file already on the phone is copied instead of failing with "HTTP -1" (test track-downloader-file, proven red). On phone (build 12:15am).
- 9bbecb0b tapping the album circle mid-download cancels both versions; the circle goes back to the arrow when every song fails; songs waiting their turn count as downloading (download-phase test, red first). On phone.
- 94938f18 one shared DownloadRing; Library tiles keep their names (no slider); Queue uses the ring; gate download-ring-only.sh. On phone.
- 71830d2f carousel: pages skip their own AlbumBackdrop when the pager draws it (env pagerDrawsBackground); PageCard only cuts the sides (CardShape removed); ShownPageScrollTracker sets the content scroll view for top and bottom. Typechecked, NOT installed.
- 2a2aaba2 leadCredit also splits " & ", and the fallback artist line uses it (lead-credit test, red first). Typechecked, not installed.
- 298108a7 resolveStreamURL (downloads) no longer uses a same-title local file (localMatches: false). Typechecked, not installed. Reason: the regular BULLY files on the phone are byte copies of the deluxe ones (md5 checked), so the sound check would call everything "same".

## Next
1. Row swipe vs carousel: the test is written and proven red (scripts/tests/page-swipe/main.swift calls PageSwipeStart.pagerTakes(vx:vy:onRowWithTrailingActions:); red file .tdd/red/66f74bd8...). Add `enum PageSwipeStart` in Views/PageSwipeLanding.swift: not horizontal -> false; on a row and vx < 0 -> false (the row's trailing delete wins); else true. Use it in HorizontalPageSwipe.Coordinator.gestureRecognizerShouldBegin (RadioView.swift ~849): hit-test pan.location in pan.view, walk superviews for a UICollectionViewCell. Commit the test file + red file with the fix (they're uncommitted now).
2. App-switcher zoom (b): while the pager drags, give each card page a frame height of screenHeight / PageCard.scale anchored at the top, so scaling around the screen centre shows more rows below. Watch for List safe-area/scroll jumps. Owner wants a still of mid-swipe before install: no simulator allowed; ask ab-17 whether a debug hook that holds the pager mid-swipe + screen.sh capture is OK.
3. Ask applemusicreplica-0b to install 71830d2f 2a2aaba2 298108a7 (+ the swipe fixes). Then the owner removes the regular BULLY download and downloads it again so it fetches real audio, then run the sound check: pull both folders (devicectl copy from .../Documents/Kanye West/BULLY and 'BULLY - DELUXE') and compare with SoundMatch on the Mac, or read the app's verdict.
4. Reply to ab-17 with results. ab-01 (Duplicate Finder chat) asked which pieces decide duplicates. My reply did NOT go through. Send: duplicateCopies (AlbumDetailView, filled by LocalAlbumView) + VersionDuplicates; SoundMatch.compare(...).isSame via AlbumVersions.extras/cachedExtras; AlbumVersions.versions / AlbumEditions.group; and warn that the regular BULLY files are copies.
6. New owner rule (via ab-17, 12:30am): yellow duplicate warnings must come from the sound check (SoundMatch), not names and tags. Two songs are duplicates only if the sound check says they are the same recording. Change duplicateCopies to use it, tell ab-01 to use the same shared piece, and reply to ab-17 with the Bully sound-check result (not run yet: the regular files are copies, see step 3).
5. ab-17 also said regular-card rows looked blank in the 12:23 screenshot: that is just the off-screen left half of the card (number and title are on the hidden side). Tell ab-17.

## Owner checks waiting
Build 12:15am (via 0b): 1) Download BULLY: songs fill in, no "HTTP -1"; 2) tap the circle while downloading: it stops and shows the arrow; 3) Library tiles show a ring while downloading, never a slider. Owner reported that Bully is fully downloaded (both versions) and the duplicate toolbar is gone.

## Dead ends
- No simulator (hook blocks it). screen.sh is read-only; don't drive the phone. A capture while the owner was in another app showed their private app: delete such captures right away.
- Mid-swipe capture at 12:23 (.claude/skills/verify/evidence/carousel-now-20261129-002309.png) showed the cut: each card had its own grey backdrop and the songs were cut at the safe area. CardShape's safe-area outset didn't help.
- A background `( ... ) &` typecheck inside one Bash call gets queued behind the build lock; use run_in_background instead.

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
    ?? docs/HANDOFF-2026-11-29-album-carousel-swipes.md
    ?? docs/MONETIZATION-PLAN.md
    ?? ota/manifest-50-settings.plist.bak
Not pushed:
    298108a7 Downloads fetch the song's own audio, never a same-title file from another album (the regular Bully had byte copies of the deluxe songs)
    2a2aaba2 Album artist line shows the lead artist once when some songs credit a guest with & (Kanye West, not Kanye West, Kanye West & Travis Scott)
    71830d2f Album version swipe: pages no longer draw their own background (the shared blended blur shows through), cards are only cut at the sides so songs run under the toolbar and tab bar, and the toolbar follows the page on screen
