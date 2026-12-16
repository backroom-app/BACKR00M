# Hand-off: r6 downloads, loading ring (Dec 16)

Written by the cloud session that took the manager's (session_017c3W6sNFaCHC3JTbrvgDv9) r6 download and spinner tasks.

## Done (pushed, not compiled for iOS)

| Branch | Tip | What |
|---|---|---|
| claude/r6-download-spinner | c4241963 | One loading ring per song: the tapped row's ring stays, the music bar's ring shows only while no row or card shows that song (`LoadingSong.barShows`, `.countsAsLoadingRing()`). Merged by the manager into build-dec14 (1ba866d). |
| claude/r6-downloads | 9bfddee | Queue › Now lists running downloads and Recent the finished ones (`ActivityKind.download`). Batch downloads: 8 at once on Wi-Fi, 4 cellular/unknown, 2 Low Data; links looked up one window ahead; at most 6 per service (`DownloadLanes`, `DownloadHostGate`). Simulated 200 songs: 227 s before, 105 s Wi-Fi. Debug logs "download timing" per song. The background keep-alive was built and then reverted (owner: downloads already continue). |
| claude/r6-spinner-morph | 724a1c2d | Loading ring morphs ring ↔ whole note (`NoteMorph` in Core, `WholeNoteRingView`), Reduce Motion spins only; Debug › Loading ring preview and switch. |
| claude/r6-download-live-activity | this commit | Download Live Activity (`DownloadLive` in Core, `DownloadLiveActivity`, `DownloadActivityAttributes`, new widget extension target `BackroomLiveActivity` in project.yml, `NSSupportsLiveActivities`). Built on r6-downloads. |

Every fix has a Core test proven red first plus mutation rows (all killed). Portable gate: only the 3 failures already on 1ba866d (list-box-gap, play-failure-toast, listener-facing-error), left to the branches that added them.

## Confirmed by the owner

- Downloads already continue in the background (so the keep-alive was reverted).
- Nothing else is confirmed on a phone yet.

## Next

1. The IPA run for claude/r6-download-live-activity (49749335152) was cancelled at 08:20 with every other branch's run; re-run it (needs the manager's or owner's OK) and fix any compile error in the new extension target. Nothing else has compiled it.
2. Owner steps for the Live Activity: the signing or sideload tool must sign the extension (bundle id = app's + `.downloads`, one more App ID on a free account); Live Activities on in Settings › Backroom.
3. Owner to look at Settings › Debug › Loading ring and say whether the whole note replaces the ring.
4. Phone numbers for download speed: share amr-touch.log ("download timing" lines) after a big import.

## Working here

Linux cloud container: install Swift 6.2.4 to /opt/swift and run `sh scripts/ci-tools.sh` for the gate; the test-first check needs `AMR_TDD_GREEN=1ba866d66...` (full id) because GitHub has no green start point.
