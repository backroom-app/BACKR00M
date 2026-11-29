# Handoff: bully-audio-followup (Nov 29 01:39)

## Goal
Continue the Nov 29 Bully handoff (owner via ab-17, the go-between; reply to ab-17 in 4 lines max): Bully sound check, zero stretch at the first/last album version, why regular BULLY shows on Kanye's artist page, and no repeat between "Other Versions" and "More by". All four are done or answered; two owner answers and the phone build are pending.

## Owner's last 10 messages (word for word)
> Read /Users/ab/Projects/AppleMusicReplica/docs/HANDOFF-2026-11-29-bully-soundcheck-zero-stretch.md first, then continue the work it describes.


## Standing choices
- Browser for ChatGPT and web tasks is Helium (the Chrome extension lives in Helium). Close the ChatGPT tab right after use, because it leaks RAM.
- Phone installs: scripts/sign-install.sh. If the phone is unreachable, sideload with AltStore (Anisette). Don't invent pairing hacks.
- Only the main Library & Settings chat installs. Other chats commit and ask it to include their commits. One compile at a time on the Mac.
- The owner answers by voice: no popup question tool. Ask questions in plain text, with detail (where in the app, what it does now, lettered options).
- Status, questions and install notices go to the go-between chat when one is running (check ListAgents), not straight to the owner.
- Phone off or busy: wait. Don't ask the owner to plug it in.

## Done (verified)
- 40600e09: zero stretch at the first/last page (all swipe pages). page-swipe test proven red, then green; whole app compiled.
- d2e18eee: album page "More by" drops albums already under "Other Versions" (AlbumEditions.otherAlbums). catalog-identity test red first; compiled. OnlineAlbumView has no such rows.
- The committed tree alone passed both tests; tdd-check passed.
- Bully check: the 1:15am regular re-download is byte-identical (md5) to deluxe for 01-14 and 16-18, so SoundMatch was not run. The touch log shows all 18 were matched fresh through the module search (PlaybackResolver.resolveViaModule searches "artist title"; bestMatch ignores album and length). iTunes lookup (1888707282 regular, 6782267796 deluxe) lengths differ: 11 I CAN'T WAIT 127.0 vs 137.1, 17 LAST BREATH 186.3 vs 177.5, 08 166.8 vs 165.0, 06 119.3 vs 117.6, 15 105.7 vs 107.1, 18 181.7 vs 180.5, 16 122.6 vs 123.6. TODO updated (7716c5bc).
- Artist page: OnlineArtistView never reads the library. Apple's web Albums shelf lists only BULLY - DELUXE. The regular can come from the iTunes fallback rail (albums land about 100 ms, Apple's page 2-4 s later; from code and log, not seen on screen). The Library artist page (LocalArtistCatalogView) does list downloads.
- Sent to ab-17 (answers + both questions) and to applemusicreplica-37 (include 40600e09 + d2e18eee in the next phone build). No reply read yet.

## Next
1. applemusicreplica-23 (Duplicate Finder chat) owns the remaining uncommitted CardSwipe edits in Views/PageSwipeLanding.swift and scripts/tests/page-swipe/main.swift (they go with its SwipeDeckCard.swift). A stop hook asked the last chat to commit them; they are not ours. Tell applemusicreplica-23 to commit them (that message was blocked by the handoff hook, not sent). Do not commit them.
2. Wait for the owner's answers (via ab-17): A) downloads pick the upload whose length matches that edition, or B) leave it; and which artist page showed regular BULLY.
3. If A: test first on PlaybackResolver.bestMatch (length breaks ties / rejects far-off lengths), then fix. Matches are saved per module + song id and old "same" sound checks are saved (SameRecording), so check that a re-download doesn't reuse old answers.
4. applemusicreplica-37 confirmed build 1:39am has 40600e09 + d2e18eee and is sending the check list to ab-17; don't resend it.

## Owner checks waiting
On the phone in build 1:39am:
1) regular BULLY album, drag right: nothing moves; 2) deluxe, drag left: nothing moves; 3) normal swipe between them unchanged; 4) either Bully page: the other Bully is not in "More by".

## Dead ends
- Re-downloading the regular BULLY does not change its audio (same source result for both editions).
- Phone build hooks react to the script's name appearing anywhere in a command; the last chat put nothing on the phone.
- To commit only your hunks in a shared file, build HEAD + your edit with git hash-object / update-index.
- The gate's two duplicate-library failures were the Duplicates chat mid-fix; they pass now.

## Repo state
Uncommitted:
     M .swiftlint.yml
     M AppleMusicReplica/Backend/Local/DuplicateLibrary.swift
     M AppleMusicReplica/Backend/Local/MediaLibrary.swift
     M AppleMusicReplica/ContentView.swift
     M AppleMusicReplica/Views/DuplicatesView.swift
     M AppleMusicReplica/Views/LyricsPane.swift
     M AppleMusicReplica/Views/PageSwipeLanding.swift
     M AppleMusicReplica/Views/RadioView.swift
     M AppleMusicReplica/Views/SheetHeights.swift
     M AppleMusicReplica/Views/SwipeDeckCard.swift
     M AppleMusicReplica/Views/UniversalButton.swift
     M CLAUDE.md
     M TODO.md
     M gate.sh
     M scripts/floating-row-one-layout.sh
     M scripts/tests/floating-row-one-layout/bad/A.swift
     M scripts/tests/page-swipe/main.swift
    ?? .claude/skills/verify/evidence/
    ?? .claude/worktrees/
    ?? .gate-passed
Not pushed:
    7716c5bc TODO: Bully regular and deluxe download the same audio
    d2e18eee The More by row on an album page leaves out the albums already shown under Other Versions
    40600e09 Swiping past the first or last page no longer moves the page at all
    72f8a36d Handoff: Duplicate Finder changes in progress
    5db1d933 While the Search left-edge swipe drops the keyboard, the tab switcher and results stay where they are; the debug log marks the keyboard steps
    bec9de63 The TV switch on music video rows uses the system small text style
    c3b43fd9 Handoff: add Other Versions / More by rule
    b79cfd25 Handoff: Bully sound check, zero stretch at the ends, artist page answer
