# Handoff: pinned-library-5 (Nov 29 23:35)

## Goal
Pinned Library chat (brief docs/briefs/pinned-library.md; earlier handoff docs/HANDOFF-2026-11-29-pinned-library-4.md). All talk goes through the relay chat ab-17 (SendMessage), never the owner directly. Never install: applemusicreplica-94 installs. Tell ab-17 and 94 your session name.

ab-17, word for word (latest, the open task):
> Owner checked the 11:28pm build: E badge fixed, Unpin works, swipe freeze fixed. Push those. One change to the grid names: no "..." at the cut-off. Long names should fade out at the art's edge (a soft fade on the right) and never scroll. Use one shared fade piece in the shared tile, so Library and Stats both get it. Commit, ask applemusicreplica-94 to install, and tell me.

## Owner's last 10 messages (word for word)
> Read /Users/ab/Projects/AppleMusicReplica/docs/HANDOFF-2026-11-29-pinned-library-4.md first, then continue the work it describes.


## Standing choices
- Browser for ChatGPT and web tasks is Helium (the Chrome extension lives in Helium). Close the ChatGPT tab right after use, because it leaks RAM.
- Phone installs: scripts/sign-install.sh. If the phone is unreachable, sideload with AltStore (Anisette). Don't invent pairing hacks.
- Only the main Library & Settings chat installs. Other chats commit and ask it to include their commits. One compile at a time on the Mac.
- The owner answers by voice: no popup question tool. Ask questions in plain text, with detail (where in the app, what it does now, lettered options).
- Status, questions and install notices go to the go-between chat when one is running (check ListAgents), not straight to the owner.
- Phone off or busy: wait. Don't ask the owner to plug it in.

## Done (verified)
- Freeze fix: in aa02497d (swept into a Social commit through the shared git index; don't amend). Owner checked on 11:28pm build.
- E badge, grid names no scrolling, Pin/Unpin: b52d84dd. Tests red first, compile ok. Installed 11:28pm; owner checked badge, unpin, freeze.
- Pushed create-backend up to b52d84dd.
- Fade (UNCOMMITTED, finished): new Views/TrailingFade.swift used by TileLabel (StatsLook.swift) and MarqueeText; gate rule in tile-grid-one-path.sh (+test, red proof d51e2ba3...); CLAUDE.md row. tile-grid and song-row-badge tests pass, lint passes, whole app compiled 23:33, doctor ok, fade checked in a macOS render. TODO.md lines for it already went into 901e7a71 (Social chat swept them in).

## Next
1. Commit the fade (/verify first). git add exact files one by one (a hook refuses folders): AppleMusicReplica.xcodeproj/project.pbxproj (only the 4 TrailingFade lines; check the diff), Views/TrailingFade.swift, Views/NowPlayingView.swift, Views/StatsLook.swift, CLAUDE.md, scripts/tile-grid-one-path.sh, scripts/tests/tile-grid-one-path.test.sh, scripts/tests/song-row-badge.test.sh, .tdd/red/d51e2ba39e67ea1ba6d343c7cc131c2b78b03bab352ddcbfabcc96d7fec0877e.txt. Check `git diff --cached --stat` first: the index is shared with the Social chat. Trailers: `Closes-bug: grid names should not end in dots, fade out at the art's edge` and `Test-edit: song row badge test now compiles the shared fade file`. Don't add scripts/tests/page-dots.test.sh.
2. Ask applemusicreplica-94 to install, then tell ab-17.
3. Pinned Library checks from handoff 3 that are still unanswered (ask ab-17).

## Owner checks waiting
After the fade install: long names in Library, See All and Stats grids fade at the cover's edge, no dots, no scrolling.
Older, on 11:28pm build and not mentioned by the owner yet: turn the phone sideways and back on Settings, then Library (no freeze).

## Dead ends
- Simulator is banned; this chat never installs.
- A commit command naming files is rejected: git add exact files, then commit with a plain message (-F heredoc).
- Foreground Bash timeouts over 60 s are refused.
- `.system(size:` fails lint (use system text styles).
- scripts/tests/page-dots.test.sh mode-only change is not ours: leave it.

## Repo state
Uncommitted:
     M AppleMusicReplica.xcodeproj/project.pbxproj
     M AppleMusicReplica/Views/NowPlayingView.swift
     M AppleMusicReplica/Views/StatsLook.swift
     M CLAUDE.md
     M scripts/tests/page-dots.test.sh
     M scripts/tests/song-row-badge.test.sh
     M scripts/tests/tile-grid-one-path.test.sh
     M scripts/tile-grid-one-path.sh
    ?? .claude/skills/verify/evidence/
    ?? .claude/worktrees/
    ?? .gate-passed
    ?? .tdd/red/d51e2ba39e67ea1ba6d343c7cc131c2b78b03bab352ddcbfabcc96d7fec0877e.txt
    ?? AppleMusicReplica/Views/TrailingFade.swift
    ?? Stubs/ObservationPrivate.framework/Modules/ObservationPrivate.swiftmodule/arm64-apple-ios-simulator.private.swiftinterface
    ?? Stubs/ObservationPrivate.framework/Modules/ObservationPrivate.swiftmodule/arm64-apple-ios-simulator.swiftinterface
    ?? Stubs/_AppIntents_SwiftUI.framework/Modules/_AppIntents_SwiftUI.swiftmodule/arm64-apple-ios-simulator.private.swiftinterface
    ?? Stubs/_AppIntents_SwiftUI.framework/Modules/_AppIntents_SwiftUI.swiftmodule/arm64-apple-ios-simulator.swiftinterface
    ?? Stubs/_SwiftMedia_SwiftUI.framework/Modules/_SwiftMedia_SwiftUI.swiftmodule/arm64-apple-ios-simulator.private.swiftinterface
    ?? Stubs/_SwiftMedia_SwiftUI.framework/Modules/_SwiftMedia_SwiftUI.swiftmodule/arm64-apple-ios-simulator.swiftinterface
    ?? TIPS.md
Not pushed:
    901e7a71 TODO: Social built pieces and what's left
    2cb04b68 Social (Debug builds): every note, chat, bubble, recap card and reaction row responds to a tap with press feedback; tapping a note opens the reply sheet with big stamps and when they listened; holding a note shows Add to Favorites, Go to Artist, Add to Playlist, Share Song, Report; holding a bubble shows Copy and Show Time; Inbox reactions open full screen with the stamp and a Reply button; notes newest first; no send button, the keyboard's send key sends; chat name sits right of the picture; the Social circle is a bell that slides Inbox down from above; swipe pages are Library, Social, Settings
