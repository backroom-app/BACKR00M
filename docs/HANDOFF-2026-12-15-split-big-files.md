# Hand-off: split big files (Dec 15, writer A, branch claude/split-a)

## Done
- `scripts/split-check.py BASE OLD.swift [NEW...]` proves a split is a pure move: top-level declarations and type members are byte-identical before and after. Allowed, and printed: private/fileprivate/private(set) dropped (also on several lines of one #if unit and on a `private extension` header), new plain `extension X {` wrappers, imports the old file had. Test: `scripts/tests/split-check.test.sh` (portable list).
- All 8 files over 1,000 lines are split (one commit each, `No-test: pure move`; access changes listed in each commit message):
  - PopupTransition 1653 -> 424 + Tick 637 + EarlyAnnounce 238 + Morph 154 + ContentView 121 + FlightLog 118
  - BackdropEngine 1618 -> 356 + DrawFrame 623 + ArtworkBlur 395 + Draw 263
  - SharedGlassController 1160 -> 354 + Apply 438 + BarLift 170 + Clip 138 + Debug 79
  - PlaybackCoordinator 1596 -> 322 + Preload 225 + Engine 224 + QueueEdits 181 + Transport 171 + NowPlayingInfo 128 + Crossfade 125 + Ticker 105 + Session 84 + Interruptions 79 + RateAndSleep 57
  - Writer B2 (session_017c3W6tXTExV8Mge8zeWx3a): AlbumDetailView, NowPlayingView, SearchView, OnlineArtistView (cherry-picked onto this branch).
  - Over 400 lines only where one function is that long: tick 612, drawLocked 605, apply 432.
- Gate rule `scripts/tests/file-size.test.sh` (portable list): no Swift file in Backroom/ or Tests/ over 1,000 lines, except Views/MCUI. Red-proven on B2's four files before they landed.
- Tests that grepped PlaybackCoordinator.swift now read all PlaybackCoordinator*.swift joined (Test-edit trailer). The swiftlint baseline entries and scripts/lnpopup-allowed.txt follow the moved code.
- Branch rebuilt after the Google-key history rewrite: tip 0b7a822e1 on build-dec14 5a8df526f, 15 commits, force-pushed with lease (manager OK). Old pre-rewrite version kept only locally (`split-a-local-backup`).

## Not confirmed
- Nothing compiled for iOS: about 230 dropped access words, `@objc tick()` and the MTKViewDelegate methods now in extensions. The IPA job on this branch is the first proof.
- Portable gate on Linux: only `module-song-length` fails, and it fails the same on build-dec14 (Favorites, routed by the manager).
- Not covered by the size rule: Packages/LNPopupController SettingsViewController.swift (1342, vendored) and scripts/tests/lantern/device/main.swift (1003).

## Next
- Watch the IPA build of claude/split-a; fix any access or extension compile error in its own commit.
- Merge claude/split-a into the next build branch; then tick the TODO "split big files" item.
- Environment notes: the clone may be shallow (`git fetch --unshallow`), the push hook needs zsh, SwiftLint needs `LINUX_SOURCEKIT_LIB_PATH=/opt/swift/usr/lib` with a Swift toolchain in /opt/swift.
