# Hand-off: playback writer, Dec 15 fix round

Branch `claude/fix-playback` (reset onto build-dec14 3e51fa036). Plan: docs/owner-requests/PLAN.md on claude/wizardly-allen-z1pay2.

## Done (merged into build-dec14 unless noted)
- #44: a module failure toast names the module and the cause, with a Modules button (`PlainReason.report(fromModule:)`, `reportPlayFailure`). Offline shows no button.
- #45: Apple and Deezer preview addresses never play for a song (`PreviewAudio`, Core/Playback/PlayedSource.swift); a saved file of 31 s or less for a long song is skipped for the full stream; Track Info shows what really played (`PlayedSources`, `AudioSpecs.source`).
- #46 and section 1 lines 82-84: a song the player pauses by itself is a stall (`StallWatch`). It shows as loading, plays again once buffered, and gives up after 20 s with an error. Unplugging headphones pauses. The length follows the real audio.
- Section 1 line 89: the lock screen's rate mirrors the app's play button.
- Section 8: YouTube Music and Web Catalog install by default in every build.
- #43: Now Playing's `TallCoverKey` (nowplaying writer) is the one cover rule.
- Randomized harness: Tests/BackroomCoreTests/PlaybackInvariantTests.swift (1000 random sequences).
- "Can't reorder modules": one saved list order (`ModuleRank.listOrder` / `roleOrder` / `moving`, `ModuleRoles.listed` / `move`). Commit f5659ede, pushed and not merged yet.

## Confirmed by the owner
Nothing yet: every item above waits for the merged IPA on the phone.

## Next
- Fix any compile errors the manager's merged build reports (nothing here was compiled for iOS).
- On the phone: a streamed song never pauses by itself; tapping play never pauses it again; Track Info's Source says "YouTube Music"; a module failure toast has a Modules button; dragging a module across roles stays put.
- Known: scripts/tests/ci-last-green.test.sh fails on build-dec14 itself (AMR_TDD_GREEN in the environment).
