# Library import audio and top bar (Dec 8)

Branch `claude/library-import-audio-bugs-rypn32`. Not merged to main: the manager session decides merge order.

## Reporting rule (owner, Dec 8, via the manager session)

At the end of every turn, also turns the owner starts in this chat, send a 2-4 line update to the manager session `session_017c3W6tBcPbPrnZug41sr8X` with send_message, even when nothing changed. The last two lines are always:

- `NEXT (me):` what this chat does next, or `idle`.
- `NEED (user):` the one exact thing the owner must do or decide, with the recommended answer, or `nothing`.

The owner reads updates there, not in each chat.

## Builds

The owner's Mac was wiped (Dec 8): builds go through GitHub Actions only. The IPA workflow (`.github/workflows/ipa.yml`) runs on push only for the personality branch; on this branch start it by hand:

    gh api -X POST repos/backroom-app/BACKR00M/actions/workflows/445573860/dispatches -f ref=claude/library-import-audio-bugs-rypn32

The unsigned app is the run's `Backroom-ipa` artifact; on a failure the `error:` lines are in the job log and the `build-log` artifact.

## What the branch has

- Import Audio opens the file picker in an empty Library (one shared `AudioImportPicker`, used by Library and Settings).
- With no music bar ever shown, the bottom row (favorites circle, Import Audio, page dots) takes its edges from the tab bar's glass and sits `BottomStack.unmeasuredGap` above it (`scripts/tests/bottom-stack.test.sh`).
- Pulling down in an empty Library opens Search (`PullDownToOpen` bounces when the content is too short to scroll); the empty text says so.
- Library, Social and Settings top bar works like Stats: one trailing group whose buttons cross-fade at the halfway point of a page swipe (`HomePage.toolbarPage`).
- Top-bar buttons draw the hand-drawn icons through `Image(barIcon:)` (merged from the personality branch, e790e254).

Last IPA build: run 48101292997 on e82117ec, passed. Nothing above has been checked on the phone yet.
