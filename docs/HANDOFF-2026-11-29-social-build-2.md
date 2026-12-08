# Handoff: social-build-2 (Nov 29 02:05)

## Goal
You are the Social chat only. Report to the go-between ab-17 (SendMessage), not the owner. First action: send ab-17 one line with your session name.
Task from ab-17 (owner), word for word:
> Start moving Social now: 1. Decide the 4 open Communities questions and Nearby yourself with your recommended answers (Nearby: not in the second release, no map or location ever). Mark them as your picks in the draft so the owner can override them. 2. Then build the front end only, with no backend: a Social page between Library and Settings with placeholder data, Debug-only so it doesn't affect anything else. Start with Listening Now and Inbox, following the v4 draft. Use shared pieces and follow CLAUDE.md and gate.sh. Commit each piece and don't install. Tell me when something is ready for the installer. 3. Don't touch the Library page (the Pinned Library chat is on it), Duplicates, or the album carousel.

## Owner's last 10 messages (word for word)
> Read docs/HANDOFF-2026-11-29-social-build.md first, then continue the work it describes.


## Standing choices
- Browser for ChatGPT and web tasks is Helium (the Chrome extension lives in Helium). Close the ChatGPT tab right after use, because it leaks RAM.
- Phone installs: scripts/sign-install.sh. If the phone is unreachable, sideload with AltStore (Anisette). Don't invent pairing hacks.
- Only the main Library & Settings chat installs. Other chats commit and ask it to include their commits. One compile at a time on the Mac.
- The owner answers by voice: no popup question tool. Ask questions in plain text, with detail (where in the app, what it does now, lettered options).
- Status, questions and install notices go to the go-between chat when one is running (check ListAgents), not straight to the owner.
- Phone off or busy: wait. Don't ask the owner to plug it in.

## Done (verified)
- Draft picks marked: https://claude.ai/artifact/UM8k5oxysUsGnt7KCtHD6v version 5 (communities A, Communities as 4th tab, 1:1 chat, no stranger messages, no Nearby/map/location). ab-17 was told. Published with exact-string replaces; page not re-screenshotted (script unchanged). TODO.md Social line not yet updated with the picks.
- Nothing committed yet for the app.

## Next
1. URGENT, the Pinned Library chat (applemusicreplica-c6) is waiting: commit the Social shell, then message c6 AND ab-17 that it is in. c6 said: "Go ahead: make your ~5-line Social page change (page count 2->3 plus the title), commit it now, and message me when it's in. I'll start my LibraryView edits on top of your commit." Reply to c6 with your new session name.
   Files (written, uncommitted): AppleMusicReplica/Views/Social/SocialView.swift (HomePage enum + Debug-only SocialView shell) and my only hunks in Views/LibraryView.swift (check `git diff` holds only the SwipePager switch + pageTitle).
   Compile: scripts/app-typecheck.sh (the old chat's background run had passed lint + page-swipe/title/segmented/tint guards; compile result unseen, run again; run /verify before committing; no phone steps, no install).
   pbxproj: commit only the SocialView lines. Main-tree pbxproj also holds other chats' files. Way that worked: scratch worktree at HEAD, copy my 2 files, `xcodegen generate --quiet`, diff showed only SocialView + a Social group. Stage that blob through a temp GIT_INDEX_FILE (read-tree HEAD, add 2 files, update-index --cacheinfo for pbxproj), commit, then `git reset -q HEAD -- <those 3 paths>`. HEAD moved since (1cfcc985), so regenerate. Remove the old worktree: .../468f1ac7-*/scratchpad/social-wt (`git worktree remove --force`).
2. Fill Listening Now and Inbox in new files under Views/Social/ (don't touch LibraryView again; c6 owns it after step 1). Follow the draft: friend cards (avatar, playing/ago, cover, title, artist - album, source line, Play/Up Next or Preview/Album, comment thread with 100-char limit on first card); Inbox (New row with quote, 4 emoji reactions, Message -> 1:1 chat, comments, Earlier rows). Placeholder data only, everything under #if DEBUG. Segmented picker already there (system .segmented). Buttons .universalCompact; cards not in a List Section; covers/avatars with system colors (no raw colors, no accent text, no new comments). Commit each piece.
3. Tell ab-17 when ready for the installer; update TODO.md Social line (commit only your hunk).

## Owner checks waiting
None given from this chat. Search keyboard tweak (5db1d933) check is owned by ab-17.

## Dead ends
- zsh/ugrep: use /usr/bin/grep. Headless Chromium hangs on #hash URLs.
- SourceKit "Cannot find ... in scope" notices after editing are single-file noise; trust app-typecheck.

## Repo state
Uncommitted:
     M AppleMusicReplica.xcodeproj/project.pbxproj
     M AppleMusicReplica/Views/AlbumActionMenu.swift
     M AppleMusicReplica/Views/LibraryListsView.swift
     M AppleMusicReplica/Views/LibraryView.swift
     M AppleMusicReplica/Views/OnlineArtistView.swift
     M AppleMusicReplica/Views/PlaylistsView.swift
    ?? .claude/skills/verify/evidence/
    ?? .claude/worktrees/
    ?? .gate-passed
    ?? AppleMusicReplica/Backend/Local/LibraryPinList.swift
    ?? AppleMusicReplica/Views/LibraryPins.swift
    ?? AppleMusicReplica/Views/Social/
    ?? AppleMusicReplica/Views/SongPages.swift
    ?? Stubs/ObservationPrivate.framework/Modules/ObservationPrivate.swiftmodule/arm64-apple-ios-simulator.private.swiftinterface
    ?? Stubs/ObservationPrivate.framework/Modules/ObservationPrivate.swiftmodule/arm64-apple-ios-simulator.swiftinterface
    ?? Stubs/_AppIntents_SwiftUI.framework/Modules/_AppIntents_SwiftUI.swiftmodule/arm64-apple-ios-simulator.private.swiftinterface
    ?? Stubs/_AppIntents_SwiftUI.framework/Modules/_AppIntents_SwiftUI.swiftmodule/arm64-apple-ios-simulator.swiftinterface
    ?? Stubs/_SwiftMedia_SwiftUI.framework/Modules/_SwiftMedia_SwiftUI.swiftmodule/arm64-apple-ios-simulator.private.swiftinterface
    ?? Stubs/_SwiftMedia_SwiftUI.framework/Modules/_SwiftMedia_SwiftUI.swiftmodule/arm64-apple-ios-simulator.swiftinterface
    ?? TIPS.md
Not pushed:
    1cfcc985 Duplicate Finder: no false "No duplicates" right after launch, the Duplicates page looks like the launch sheet, a song swiped right stays through Keep Best, the sheet fades above its buttons and stays half height, review cards follow the finger, success buzz
    7cde7723 Handoff: Social picks and Debug-only Social page
    23478d9f Handoff: owner picked per-version download audio
    6bd0e32c Handoff: latest phone build noted
    e281bbf6 Handoff: Bully download audio follow-up
    7716c5bc TODO: Bully regular and deluxe download the same audio
    d2e18eee The More by row on an album page leaves out the albums already shown under Other Versions
    40600e09 Swiping past the first or last page no longer moves the page at all
    72f8a36d Handoff: Duplicate Finder changes in progress
    5db1d933 While the Search left-edge swipe drops the keyboard, the tab switcher and results stay where they are; the debug log marks the keyboard steps
    bec9de63 The TV switch on music video rows uses the system small text style
    c3b43fd9 Handoff: add Other Versions / More by rule
    b79cfd25 Handoff: Bully sound check, zero stretch at the ends, artist page answer
