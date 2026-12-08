# Handoff 2026-12-08: Backroom rename

Branch `claude/backroom-rename-access-22gzul`, pushed, built on `38ca7544` (the commit today's chat branches share), not on `main`.

## Updates to the manager (owner's rule, Dec 8)
At the end of every turn, also turns the owner starts in this chat, send the manager session `session_017c3W6tBcPbPrnZug41sr8X` a 2-4 line update with send_message, even when nothing changed. End it with two lines: `NEXT (me): ...` (or idle) and `NEED (user): ...` (the one thing the owner must do or decide, with the recommended answer, or nothing). The owner reads updates there. Builds go through GitHub Actions only; the Mac was wiped.

## Done
- BACKD00R is Backroom again (`e62a72ed`). The home-screen name is BACKROOM, as before Nov 28. README, legal pages, website, onboarding title, permission prompt, brand notes and the `Backroom*` Now Playing types (`BackroomController`, `BackroomItem`, ...) all say Backroom. Help links in the lint fixtures point at joinbackroom.app.
- The Backroom project is now Backroom (`d2ca45d8`): `Backroom/` folder, `Backroom.xcodeproj`, `Backroom` / `BackroomTests` targets and scheme, `Backroom.entitlements`, the Debug product name, the SavedFile log subsystem (`backroom`), lint config and baselines, scripts, tests and notes. Bundle ids are unchanged.
- `scripts/rename-to-backroom.py` made the project rename and is safe to run again. After merging a branch made before the rename, run it and commit. It keeps the Mac checkout folder name in paths, `.tdd/`, `TODO.md` and `ota/manifest.plist`.
- Code comments no longer say Apple (`21c0e749`, `44a6d3dc`). About 350 lines across 68 files now say "the reference app", "the iTunes catalog" / "the store page", "MediaCoreUI" / "the Music binary" or "the system". Every comment keeps its numbers and its provenance words. Code, strings and line counts are unchanged. Code names such as `AppleSearchRanking` and app text such as "Open in Apple Music" stay. Docs were not touched, apart from the "Apple Music replica" descriptions in docs/ponytail.
- TODO.md has a "Backroom rename" section (`4f22c887`) with everything this session could not reach.
- The six Backroom chats from Dec 6-8 were sent the rename and the owner's standing rules (TODO.md is the one list, commit and push everything, keep to the CLAUDE.md guards). The manager chat got a status reply.

## Confirmed by owner
- Backroom, not BACKD00R ("I like backroom more then back door").
- Rename both the app name and the Backroom project, with care for the other chats working at the same time.
- Comments: reword Apple out of the code comments, keep what they say, leave the docs.
- Base: the shared commit of today's branches (38ca7544).
- Tell every chat to use TODO.md, commit and push, work smart and keep the guards.

## Checked, and not
- Linux gate steps give the same results as on 38ca7544. The one difference is `tdd-check.sh`, which here runs the changed test scripts that need swiftc.
- All 111 changed test scripts give the same result on the base and on this branch (14 run on Linux, 97 need Xcode tools).
- A trial merge of `claude/backroom-everyone-rated-songs-1txh49` into this branch had no conflicts. `rename-to-backroom.py` then moved its 13 new files.
- Nothing was compiled for iOS, and nothing was seen on a phone.

## Next
1. On the Mac: `xcodegen generate`, `./gate.sh`, then `scripts/sign-install.sh`. Delete any old `Backroom.xcodeproj` left in the folder.
1. Builds go through GitHub Actions only (the Mac was wiped): the IPA job in `.github/workflows/ipa.yml` builds on each push to this branch. Fix any compile error it lists.
2. Merge order is the manager chat's call. Each branch merged after the rename runs `python3 scripts/rename-to-backroom.py` and commits.
3. The rest of TODO.md "Backroom rename": the `backd00r-weekly-recap` Worker (Cloudflare), the OTA IPA name, the GitHub repo name, bundle ids, the App Store Connect name, and the onboarding door shot (owner's call).
