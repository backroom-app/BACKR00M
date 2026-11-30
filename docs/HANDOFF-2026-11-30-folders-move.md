# Handoff: folders-move (Nov 30 15:26)

## Goal
You are the Folders chat. Finish the folder move and merge it (owner's message below; rules in `docs/briefs/organize-folders.md`, plan in `docs/folder-plan.md`).
Changed since that message: other chats DID start, each in its own worktree (`docs/briefs/parallel-during-move.md`; seen: ../amr-cleanup, ../amr-lyric-meanings, ../amr-speed-perf). The working branch is `create-backend` ("main" is an old stub); merge there, in the main folder. Relay is `ab-66` (check ListAgents); sent it one line: branch folders, worktree ../amr-folders, not merged.

## Owner's last 10 messages (word for word)
> You are the Folders chat. Read docs/briefs/organize-folders.md (all rules incl. 6-8) and docs/folder-plan.md, plus the latest Folders handoff notes in docs/. The relay says MOVE: the Mac just restarted, every other chat is closed and all their work is committed (only a harmless file-mode change to scripts/tests/page-dots.test.sh is unsaved; leave it). Files were added since the plan (Social, Lyrics, tests): fold them into the plan first. Do the moves in a worktree on a folders branch with git mv, update the Xcode project (project.yml / xcodegen) and every script, test and gate.sh path, make the whole app typecheck and gate.sh pass, then merge into main in one step. If anything breaks, revert the merge rather than patching. No code changes besides paths, never install. Report to the relay chat (ListAgents, the ab-* session) when merged, or if blocked. No other chat will start until you report.


## Standing choices
- Browser for ChatGPT and web tasks is Helium (the Chrome extension lives in Helium). Close the ChatGPT tab right after use, because it leaks RAM.
- Phone installs: scripts/sign-install.sh. If the phone is unreachable, sideload with AltStore (Anisette). Don't invent pairing hacks.
- Only the main Library & Settings chat installs. Other chats commit and ask it to include their commits. One compile at a time on the Mac.
- The owner answers by voice: no popup question tool. Ask questions in plain text, with detail (where in the app, what it does now, lettered options).
- Status, questions and install notices go to the go-between chat when one is running (check ListAgents), not straight to the owner.
- Phone off or busy: wait. Don't ask the owner to plug it in.

## Done (verified)
SP below = `/private/tmp/claude-503/-Users-ab-Projects-AppleMusicReplica/ee5887da-d230-406d-a1fd-8a11c3dd4e3a/scratchpad` (a restart can wipe it).
- Worktree `/Users/ab/Projects/amr-folders`, branch `folders`, fast-forwarded to 11aaa634.
- Untouched copy (at 6ff19b01) compiled: BUILD SUCCEEDED, with `SP/wt-build.sh` (own build folder `SP/dd`, 673M).
- Plan checked against current files: 317 Swift files, 139 move, 178 stay, none missing or doubled; the 4 new ones sit in staying folders.
- 24 commits on `folders`, one per group, last bd06c9b6: git mv, path rewrites in scripts, tests, lint, baselines, CLAUDE.md; xcodegen; `Test-edit: file paths only`. Done by `SP/apply.py` (already run; do not rerun). `/verify` skill was loaded: it only covers the phone and backend, nothing run.
- NOT verified after the moves: no compile, no gate, no stale-path check. Not merged.

## Next
0. First, send the relay its status (it asked; the old chat was blocked from sending at the handoff point): moved and committed on `folders`, not yet compiled, checked or merged; only handoff notes committed to `create-backend`.
1. `docs/folder-plan.md` (in the worktree): update counts to 317/178; add `Views/BackdropShaders.metal` (non-Swift, missed by the plan; only comments name it) and `git mv` it to Views/NowPlaying, xcodegen, commit.
2. Stale-path check: `python3 -I SP/refs.py code` from the worktree, plus check that every path named in scripts, .swiftlint.yml, baselines and CLAUDE.md exists. Plant a bad line to prove these still catch (a stale path passes silently): home-grid-one-path, search-one-row, search-glass-one-path, home-page-by-name, tile-grid-one-path (4 files), page-swipe-one-path (RadioView, SwipePager, LibraryListsView), share-text-one-path (line 4), swiftlint one_library_publish; also the one_success_haptic, one_sheet_footer and settings_in_settings_file exclusions. `scripts/toolbar-video/capture.py` named a missing PlaceholderViews.swift before the move too.
3. `git merge create-backend` into `folders`; rescan for new files and new path references.
4. Compile with `SP/wt-build.sh` (don't run app-typecheck in the worktree: it shares the main build folder). About 3.4 GB disk free.
5. Gate in the worktree: `git rev-parse create-backend > .tdd/checked` (so the test-first check covers the move commits), then run every gate.sh line except app-typecheck, one by one.
6. Merge in the main folder: `git status --short` (only the xcuserstate and page-dots mode change expected, else stop and tell the relay). The merge touches page-dots.test.sh, so `chmod 644` it, `git merge --no-ff folders`, `chmod 755` it again. Then `./gate.sh`. If anything breaks: `git revert -m 1` the merge, don't patch.
Relay (ab-66) said after the first handoff: `tab-bar-follows-page` already fails on `create-backend` (Social's SocialChatPage; Social fixes it on its own branch). A check that fails identically before and after the move is not ours: prove it by running it on the `create-backend` tip too. Every other check must pass. Don't weaken any check. The move changed that test's exempt paths, so compare its output.
7. Report to the relay. Mention: other chats now rebase per parallel-during-move.md; untracked `scripts/tests/music-video-download.test.sh` (not ours) still names Backend/Local paths.

## Owner checks waiting
None (no build).

## Dead ends
- Bash timeout over 60000 ms is refused by a hook; longer commands go to the background.
- `rmdir` and `rm` ask the owner in a popup. `rmdir` on the two empty leftover folders (worktree Backend/Local, Backend/Audio) was denied when the popup timed out; nothing was deleted. Don't retry or bypass; git ignores empty folders.
- A shell command that names the Apple player port folder and writes a file is refused: use Edit or Write.
- The old "worktree can't compile (LNPopupController header)" note did not happen with a separate build folder.

## Repo state
Uncommitted:
     M AppleMusicReplica.xcodeproj/project.xcworkspace/xcuserdata/ab.xcuserdatad/UserInterfaceState.xcuserstate
     M scripts/tests/page-dots.test.sh
    ?? .claude/skills/verify/evidence/
    ?? .gate-passed
    ?? .tdd/red/d0a34308adf4dc5a541090ac912c527098671da4384b72f425c01606370bbc84.txt
    ?? Stubs/ObservationPrivate.framework/Modules/ObservationPrivate.swiftmodule/arm64-apple-ios-simulator.private.swiftinterface
    ?? Stubs/ObservationPrivate.framework/Modules/ObservationPrivate.swiftmodule/arm64-apple-ios-simulator.swiftinterface
    ?? Stubs/_AppIntents_SwiftUI.framework/Modules/_AppIntents_SwiftUI.swiftmodule/arm64-apple-ios-simulator.private.swiftinterface
    ?? Stubs/_AppIntents_SwiftUI.framework/Modules/_AppIntents_SwiftUI.swiftmodule/arm64-apple-ios-simulator.swiftinterface
    ?? Stubs/_SwiftMedia_SwiftUI.framework/Modules/_SwiftMedia_SwiftUI.swiftmodule/arm64-apple-ios-simulator.private.swiftinterface
    ?? Stubs/_SwiftMedia_SwiftUI.framework/Modules/_SwiftMedia_SwiftUI.swiftmodule/arm64-apple-ios-simulator.swiftinterface
    ?? TIPS.md
    ?? docs/HANDOFF-2026-11-30-folders-move.md
    ?? docs/MONETIZATION-PLAN.md
    ?? docs/briefs/album-look.md
    ?? docs/briefs/artist-photos.md
    ?? docs/briefs/button.md
    ?? docs/briefs/cache.md
    ?? docs/briefs/lyrics-tap.md
    ?? docs/briefs/organize-folders.md
Not pushed:
    11aaa634 To-do list: Social backend piece 4 written, waiting for the owner OK
    0ddb6ba5 Social backend piece 4 written, not on the live database or Cloudflare yet: Sunday weekly recap (sign, top 3 tracks, top 5 artists) built from the week's plays by the server only, landing in Inbox; school charts and artist listeners that leave out people who turned rankings off, hide blocked people, and drop you at once when you opt out; plays older than the recap week deleted; rules test with throwaway users; job test
    6ff19b01 Social backend piece 2 written, not on the live database yet: messages between friends (chat texts, replies and reactions about a listen), notifications for reactions with a seen time for the bell count, Messages from nobody stops texts, a block hides both ways; rules test with throwaway users
    f1ec49ba To-do list: broken saved song match
    77b4cce1 A saved full-song match that stops working is searched again, and the new one replaces it once it plays
    5036a43d To-do list: Social phone bugs fixed, owner to check
    e6536dc1 Social: the feed and Inbox run under the top bar and tab bar instead of stopping at black strips; swiping up past the bottom of Inbox goes back to Social; tapping the name in a chat opened from a profile goes back to that profile, and Message on a profile opened from a chat goes back to that chat, so pages no longer pile up
    49260ace The Social notes row scrolls sideways: a sideways swipe that starts on a row that can still scroll moves the row, and only turns the page once the row is at its end
    216529a0 Handoff notes for the Speed chat: dead saved song match written and tested, not committed
    ccb56b98 Social decisions: keep sensitive data off the backend, store only what Social needs
    617ea31f To-do list: late lyrics, top bar and title checks; owner keeps GitHub history
    f6090f47 Proof that the Find Friends test failed before Find Friends existed
    483fa5e9 Handoff notes for the Toolbar Glass chat
    381692c2 The workflow hooks test keeps its files in its own temp folder
    a1943b00 Proof that the album 3-dot color gate test failed before its rule existed
    04e7dbce Profile pictures in the Social and chat top bars are the same size as the glass buttons beside them; the Inbox reaction page uses the normal top bar (picture, text, system close button) instead of its own header; gate stops hand-sized top-bar pictures and hand-made glass close circles
    042fda7b Social chat: swiping left to show message times uses the shared page swipe, so it follows the finger the same way as every other sideways swipe and springs back when let go
    aa12b61b A lyrics refresh or unpin that finishes after the song changed no longer puts the old song's lyrics on the new one
    23a3c494 The Library's bottom-right button (star, bell, Import audio) draws above the music bar and tab bar, so its press swell no longer goes under them; it hides while another page, tab or Now Playing is in front
    9f00968e Proof that the top-bar gate tests failed before their rules existed
