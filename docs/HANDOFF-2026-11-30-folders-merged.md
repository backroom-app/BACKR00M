# Handoff: folders-merged (Nov 30 16:04)

Folder move is finished and merged into `create-backend` (03c0bd9d). Not pushed, nothing installed. This replaces `docs/HANDOFF-2026-11-30-folders-move.md`. Nothing left for the Folders chat.

## Checked in the main folder after merging
- `scripts/app-typecheck.sh`: whole app compiles.
- Every other `gate.sh` line run one by one: 171 of 174 pass.
- The 3 failures have 2 causes: `tab-bar-follows-page` on SocialChatPage (`tdd-check` fails only because of it) and `toolbar-no-tint` on `Views/Social/SocialInbox.swift` line 39. Social merges first and fixes both (relay `ab-66`). `./gate.sh` stops on them until then.
- Planted bad lines in a temp copy: the path-naming checks listed in the old handoff still catch them.

## For chats rebasing
- Rules: `docs/briefs/parallel-during-move.md`, one at a time, ask the relay for a turn. Old → new paths: `docs/folder-plan.md`.
- A worktree needs `reverse/wave/ios27-exports.txt` copied from the main folder for `scripts/private-symbols.sh`.
- `scripts/tests/page-dots.test.sh` is saved in git without run permission; the main folder has it locally (unsaved mode change). Before a merge that touches it: `chmod 644`, merge, `chmod 755`.

## Left over
- Untracked `scripts/tests/music-video-download.test.sh` (not ours) still names Backend/Local paths.
- Already missing before the move: `scripts/toolbar-video/capture.py` names `Views/PlaceholderViews.swift`; `.swiftlint-baseline.json` names `Views/Settings/DebugEraStaging.swift`.
- Worktree `../amr-folders` and branch `folders` are merged and can be removed (nothing removed here).
- Plan questions in `docs/folder-plan.md` kept their defaults.
