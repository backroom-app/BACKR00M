# Hand-off: keeping Backroom easy to maintain (Dec 11, updated that evening)

Branch: `claude/back-room-history-versioning-2phpu7`. All current work is here. Commit and push only there. No pull requests unless the owner asks.

## What the owner wants (their words)

- "I want the app to be easy to maintain. No sloppy code. No patches. Forever. Minimal intervention from me."
- "Claude rules don't do shit": a rule counts only when the compiler or CI stops the wrong thing.
- "Comments on code usually are Claude explaining why it wrote sloppy code": no code comments.
- "Some files kinda have to be huge": big files are fine when they have to be.
- Work as if a lead dev who rarely opens the code will read it, point out everything big and small, and hand back a month-long to-do list. That lead dev is very picky about maintainability.
- The measure, checked in a month: how many times the owner had to say "we fixed this a week ago", "I thought cache/thread/state was fixed and unified" or "don't we have an existing thing for this". Target: zero.
- Don't change how anything looks while restructuring. The picture cards (`Backroom/Views/Shared/PictureCardLooks.swift`) are done and approved.
- The owner can't read code or judge numbers, only what shows on the phone: show pictures. Short, plain replies.

## The plan the owner agreed to

1. GitHub checks every push. A Linux job runs the whole gate. The Mac IPA job builds the app and runs only what needs a Mac.
2. Pictures of the screen, so the agent sees what the owner sees. The owner then raised it: "it should be able to capture any view, like with the app in the background."
3. Make the wrong thing impossible: types instead of grep guards and baselines.
4. Strict split: views only show state and send actions. Logic lives in Foundation-only types whose tests run on Linux.
5. One branch, one queue: no parallel branches, no rename scripts.

## Where it stands

Done:

- The gate's steps are data: `scripts/gate/portable.txt` (every machine) and `scripts/gate/mac.txt` (Mac only). `gate.sh` runs them in parallel, prints every failure and the count, and refuses a step listed twice.
- `.github/workflows/gate.yml` runs the portable list on every push in the `swift:6.2.4-noble` container; tools come from `scripts/ci-tools.sh`. First green run: 48864471369 (commit 37c1656d, 355 steps). A step that skips for a missing tool fails in CI (`scripts/skip-step.sh`).
- `.github/workflows/ipa.yml` runs on every push to any branch, builds the app, runs the Mac list, then packages the IPA. No workflow names a branch.
- Debug screen pictures are merged: every screen the owner visits is saved (see the Screen pictures section of TODO.md). The UIKit side has not been compiled for iOS yet.

- Pushes build on GitHub's Intel Macs (`macos-15-intel`, the IPA job's default since Dec 11): the arm64 images (macos-15, macos-26) dropped every job unacquired from 17:30 UTC Dec 11. arm64 is faster and can be picked per manual run (the `runner` input); switching the default back is optional, for speed only.

Not done:

- No Mac job has run since about 17:30 UTC on Dec 11. GitHub drops them after 15 minutes with "The job was not acquired by Runner of type hosted" and "Due to capacity constraints, jobs targeting macOS arm64 runners may experience longer queue times". The repository is public, so this is not billing; there is nothing for the owner to click. Check the newest IPA run before each unit.
- So nothing after run 48799807616 (14:12 UTC, Dec 11) has been compiled for iOS: the Mac step list, the screen pictures, and `scripts/private-symbols.sh` reading Apple's exports from the Xcode SDK.
- Points 3, 4 and 5 below.

The owner's new Mac (Apple silicon, 32 GB) arrives within days. Linux is temporary.

## Xcode and CI limits (Dec 12)

- A push is green when Gate, the IPA job (Build, Package and upload, Mac list), the Release build and Mutations are all green on the same commit. Screens joins that list once its macos-15 leg has been green for a day. Its macos-26 leg (newest Xcode) runs with `continue-on-error`: its failure shows on that leg and leaves the run green.
- The stubs in `Stubs/` are what `Stubs/gen.sh` makes with the pinned Xcode: `scripts/stubs-fresh.sh` (Mac list) runs gen.sh on a copy and fails with a patch to apply when they differ. Moving the Xcode pin therefore regenerates the stubs in the same commit (apply the patch the Mac list prints). `scripts/stubs-pair.sh` (portable) keeps the device and simulator slices of each module alike.
- The IPA job and the Screens macos-15 leg use Xcode 26.3 by name and fail with a plain message when the image no longer has it. Moving the pin is its own commit, made after the Screens macos-26 leg (newest Xcode on that image, our early warning for the owner's new Mac) builds green.
- Xcode 26.6 could not type-check Views/MCUI/MCUIWaveform.swift:973 until it was split into two statements (Screens run 48937239510).
- Known limit: a commit that edits `.github/` can drop the Gate's extra test-first step, and nothing in the repository stops a direct push before its checks run; only a required status check in GitHub's settings would. tdd-check lists every commit in range that touches `.github/`, `gate.sh` or `scripts/gate/`, so a reviewer sees each one.

## One writer at a time

Only one session writes to the branch at any moment. The long work runs in its own cloud session, so a message from the owner in the main chat cannot stop it. The main chat reviews and talks to the owner. Before pushing, fetch and merge if the branch moved; never force-push.

## Target shape

- `Backroom/Core/`: every piece of logic that needs only Foundation. A `Package.swift` at the repository root builds this folder as the `BackroomCore` target, with tests in `Tests/BackroomCoreTests/` (swift-testing). The gate runs `swift build` and `swift test` on Linux. A Core file that imports SwiftUI, UIKit, Combine or AVFoundation does not compile there, so no guard is needed to keep logic Foundation-only. The iOS app compiles the same files as part of the app (xcodegen picks up everything under `Backroom/`), so nothing in the app changes and nothing needs `public`.
- `Backroom/Backend/`: code tied to Apple frameworks (player, artwork decoding, Keychain, StoreKit). It calls Core.
- `Backroom/Views/`: screens. A screen shows a state value and sends actions; the state and the actions are Core types with tests.
- One wrong-thing-stopper per rule, picked in this order: a type (the only way to make the value is the approved function), `private` next to the one approved entry point, a module fence, one SwiftLint rule with an empty baseline. Bespoke grep scripts, their tests and their baseline files go away as each rule moves.
- Behavior is proven by tests that run code. A test that greps source text for a spelling is replaced by a type or a behavior test, then deleted.
- CLAUDE.md's rule table shrinks with every rule the compiler takes over.

## Order of work

Each unit ends pushed with the Gate run green. Say in the commit what was proven and how.

### The queue from Dec 12 (main chat; the owner re-sent points 3, 4 and 5)

The units keep their numbers below; this is the order they now run in. Every report and review reads the numbers from `scripts/scoreboard.sh` (guard scripts, baseline files and entries, custom SwiftLint rules and lint-baseline entries, tests that grep app source, CLAUDE.md rule rows).

- Q1, unit 10 (point 3). The ladder per rule, best first: (1) a type whose only way to exist is the approved function; (2) `private` / `fileprivate` next to the one approved entry point; (3) for an Apple API nobody may call directly, a same-named `@available(*, unavailable, message: "use X")` declaration in one file, approved callers writing the module-qualified name; (4) a module fence; (5) one SwiftLint rule with an empty baseline. A rule that moves deletes its guard, test, baseline, step-list line and CLAUDE.md row in the same commit and updates its ledger row. Order: family F (release-nslog, one_timing_log), settling first what rung 3 can do; then family C's cache, save, thread, state, settings and Keychain rules (one-store, one-file-store, one-work, one-state, settings_in_settings_file, one-keychain and their lint siblings); then family A, then family B. A rule whose type is in Core is proven by a must-not-compile snippet on Linux. Families D and E wait for Q2's pictures.
- Q2, unit 14 moved up and run on GitHub's Mac (not the owner's): a workflow builds the Debug app for the simulator, seeds a made-up library, tours every screen from one list, and fails when a picture differs from the last green run unless the commit names the screen. Built in steps, each its own green commit, alongside Q1.
- Q3, unit 11 (point 4): logic out of mixed files into Core with swift-testing suites; pure moves now, anything that could change a screen after Q2.
- Dec 12 update (replaced on Dec 12, 10:45 UTC by the queue in `docs/HANDOFF-2026-12-12-maintainability-state.md`): T1 (tdd-check holes: runs-B1, runs-B2, quality-q5-1, runs-F1, missed-5) → one-state (a) → H1 (one hashing path) → family A → family B; Q2 steps and G1 (gate time) fill CI waits. The review of 8b and 0d is `docs/maintainability-map/review-2026-12-12.tsv`; rows outside T1, H1 and G1 are parked for the test-tooling units and the burn-down (plants-B1 first).
- Later: 15, 12, 13, then 9b, 9c, 9.
- Rules for the queue: one writer; one rule per commit; up to four rule commits of one family per push; the next push after the last one is green (Gate; IPA Build, Package and upload; Mac list red only at private-symbols for the two UIKit names). No look or behavior change: a rule whose migration would change a screen is marked "waits for pictures" in the ledger.

Stage 1 needs no Mac (what the iOS build compiles does not change):

1. Delete the guards the map marks DELETE, after checking each is dead (0 live hits, nothing reads its output). `scripts/design-map.sh` stays: the owner uses the design map page.
2. Root `Package.swift`, `Backroom/Core/`, `Tests/BackroomCoreTests/`, one gate step that builds and tests it. Move in the first Foundation-only files (moves inside `Backroom/` cannot change the iOS build; fix every path that scripts and notes name). `.build/` goes in `.gitignore`; the gate step builds in its own temp folder like every other test.
3. The test-first check follows the tests: `scripts/tdd-red.sh` and `scripts/tdd-check.sh` accept a test file in `Tests/BackroomCoreTests/`, so a bug fix there still needs its red proof.
4. Convert the 32 tests the map lists as ready (`docs/maintainability-map/SUMMARY.md`, section 3) from hand-rolled `main.swift` files to swift-testing cases; delete each old script, its folder and its line in the step list. Keep every check: the count of checks per test must not drop, and for each converted test plant one bug in the code under test and see the new test fail.
5. The 59 tests that compile code and also grep: move the compiled half the same way. A grep check stays where it is until its replacement (type or behavior test) lands.
6. Run the TrackerKit package tests in the gate.
7. Keep `docs/maintainability-map/ledger.tsv` current: one row per guard, lint rule and test with its state (old, moved, replaced by a type, deleted) and the commit.

Stage 2 starts when one IPA run on the branch head is green (GitHub's Mac runners return, or the owner's Mac arrives):

8. Fix whatever the first Mac run reports for the work since 14:12 UTC Dec 11 (also never run anywhere yet: `scripts/tests/trackerkit.test.sh`). Expect `scripts/private-symbols.sh` first: it checks private names against the Xcode SDK's .tbd files, and seven of the twelve names are in MediaCoreUI, a private framework the public SDK may ship no .tbd for; if so the step always fails and must read the names from somewhere the Mac has (unverified, found by the review of the gate commits).
8b. swift-crypto on Linux (main chat's decision, Dec 11; right after unit 8): use the version `scripts/tests/lantern.test.sh` already pins (`exact: "3.10.0"`), one pin for the repo, named in TODO.md. Declare the dependency only on Linux (`#if os(Linux)` around the dependency and the product in each Package.swift), so the app's package graph stays the same; check on the next Mac run that the app's resolved packages did not change. One file per package holds `#if canImport(CryptoKit) import CryptoKit #else import Crypto #endif`: HTTPCache.swift in TrackerKit, and in Core one hashing file the others call (Store.swift's `fileName`, HistoryHash and the files that only hash then import Foundation alone). Files that seal or sign (KeychainStore, Lantern, CredentialsFile) stay in Backend with CryptoKit. Prove the names do not change: fixed inputs with their expected SHA-256 hex, run on Linux and in the Mac list (or BackroomTests). Then move `scripts/tests/trackerkit.test.sh` to the portable list and fold in track-downloader-file and track-downloader-size.
9b. Red proofs replayed by CI (main chat's decision, Dec 11): today a hand-written `.tdd/red/<sha>.txt` with any text passes the test-first check. CI replays each proof itself: for a commit that adds or changes a test, a worktree at the commit's parent with the commit's test files copied in; the test must build and fail there, then pass at the commit. After that, the proof files and tdd-red.sh's file writing are deleted.
9c. Generated mutants (main chat's design, Dec 12; after 9b). `scripts/mutate-gen.py` flips binary operators with whitespace on both sides only (so generics and `->` never match): `<`/`<=`, `>`/`>=`, `==`/`!=`, `&&`/`||`, `..<`/`...`; `true`/`false` and `min`/`max` only if the first sweep shows they earn their noise. Measure first: build it, run one full local sweep over `Backroom/Core` and report mutants, killed, survived, unbuilt, timed out, seconds per mutant, and survivors by operator class and by file. One mode: a full sweep on every push that touches Core, its tests or the tool, sharded across Linux jobs, if that fits in about 15 minutes of wall time (schedules never run from this branch); only if it cannot, changed lines over the tdd-check range (`ci-last-green.sh`, with `-M`), never HEAD~1. A mutant runs the suites that name its file's types first, and counts as a survivor only after the whole Core test target also passed against it; each mutant has a time limit, and a timeout counts as killed but is reported as its own number. Equivalent mutants live in a list keyed like `scripts/mutations.tsv` (file, exact text, mutation, why), reviewed by the main chat; a row whose text is gone or whose mutant is now killed fails the run. If the first sweep leaves too many survivors to kill or justify inside the unit, a list of survivor ids that may only shrink (a new survivor fails, a listed one now killed must be removed) is a temporary baseline with its own unit that ends by deleting the file. `scripts/mutations.tsv` keeps only rows that hold a CLAUDE.md rule.
9. Run the 83 `BackroomTests` files on a simulator in the Mac job. They have never run in CI. Done when song-row-badge renders the real LibrarySongRow on the simulator and its cut-and-stub test is deleted. The hidden names become a closed list in `PrivateSymbol.swift` (an enum the lookup takes instead of a string), and a simulator test asserts every case resolves through the real `dlsym` in the real runtime; then the nm reading, the literal-name grep and their 7 minutes leave the gate (`scripts/private-symbols.sh` stays only as a tool if its near-miss explanation is still wanted). Unit 9 is not done until the two UIKit names below are settled.

Interim bar (main chat, Dec 12): ended with bb045ec5 (IPA run 48932201323, Mac list fully green). `_UIRectEdgeFromDirectionalRectEdge` is ported as `uiRectEdgeFromDirectionalRectEdge` (Core/Shared/RectEdge.swift, RectEdgeTests); `_UIEnhancedLandscapeEnabled` is marked device-only in `PrivateSymbol.deviceOnly` and answers false when the OS lacks it. Every hidden name is a `PrivateSymbol` case: callers get `isPresent` or `resolved(_:absent:)`, never an optional, so a lookup cannot be force-unwrapped. From now on a push is green only when Gate and the whole IPA job (Build, Package, upload, Mac list) are green.
10. Type fixes in the map's order, cheapest first: F (2 rules), A (22), B (24), then C, E and D. One rule per commit: the type, the migrated call sites, then delete the guard, its test, its baseline and its CLAUDE.md row.
11. Pull logic out of mixed files into Core (the 43 tests that need a source change first), then move their tests.
12. Burn the SwiftLint baseline down to zero (156 entries since six stale font-size entries were dropped on Dec 11: 57 fixed sleeps, 26 settings reads, 9 font sizes, 14 raw colors, 11 offsets, 9 delayed calls). Each fixed sleep is a timing patch: replace it with the event it was waiting for, with a test.
13. Stop keeping `Backroom.xcodeproj` in git if xcodegen always regenerates it (check what reads the committed copy first); done also needs a CI build label without "+dirty" (today `ea528e6+dirty`: xcodegen rewrites the committed project before `scripts/stamp-build.sh` reads the tree).

Owner's bug-fix branch `claude/quirky-brahmagupta-qxvkcv` (main chat, Dec 12) lands through the main chat as one merge commit, its own unit. Until then no unit moves, renames or restructures Views/Social/SocialView.swift, Views/Shared/SwipePager.swift, Views/Settings/ImportLibraryView.swift, BackendSettingsView.swift, LibraryView.swift, Views/Album (AlbumDetailView, AlbumSongRow, SongVideoSwitch, OnlineAlbumView) or Design.swift without asking the main chat first.

Stage 3 needs the owner's Mac:

14. Pictures of any screen without the owner opening it: a Mac drives the app in the simulator through every screen and saves the pictures. Check first that the app runs in the simulator. Its commit must carry `Closes-bug: screen capture is pointless if I can't use the app` with a red-proven test, or a `No-test:` line with the reason: that owner report (Dec 11) stays open in the test-first hook until then.
15. Split screens from logic one screen at a time (622 `.shared` lines in 102 view files, 32 model classes inside view files, one reducer today: `LibraryState.apply`). Before and after pictures of the screen must match.

## Open decisions

- Should the app import Core as a real module (every used name becomes `public`, and module fences can replace about ten more guards), or keep compiling the same files into the app? Recommended: keep the same files until a fence would delete a guard; then try one folder on the Mac and count the cost.
- One branch: `main` has nothing this branch lacks (0 ahead, 286 behind), so it can be moved up to this branch without force. 21 of the 29 other branches hold nothing new; 8 hold one or two commits (`claude/focus-album`, `claude/debug-screen-capture`, `review/dataB-base`, `review/uiA-base`, `spike/lnpopup-native-morph-unsplit`, `worktree-agent-af49894e39df2c3a9`, `review/dataB`, `review/uiA`). The default branch is still `spike/lnpopup-native-morph`. Moving `main`, changing the default and deleting branches wait for the owner's OK. `scripts/rename-to-backroom.py` can go once no old branch will be merged.

## Progress on the order of work

`docs/maintainability-map/ledger.tsv` has the state of every guard, lint rule and test, with the commit that set it (47224973 means unchanged since the survey). `docs/maintainability-map/decisions.tsv` has every choice made and why.

- Unit 1 done: seven dead or compiler-enforced guards deleted (mcui-parse, mcui-single-types, favorites-one-path, header-trailing-icon-one-path, header-icon-glass-search-only, action-pill-one-path, mcui-strict-check). shared-pieces-left stays until the last baseline goes; design-map stays.
- Unit 2 done: root `Package.swift` (target `BackroomCore`, path `Backroom/Core`, no test target yet: unit 4 adds it with the first converted tests), 33 Foundation-only files moved from `Backend/<area>/` to `Core/<area>/` and from `Views/Shared` or `Views/Search` to `Core/Shared` and `Core/Search`. `scripts/core-package.sh` builds it with `-warnings-as-errors` in a temp folder; `scripts/tests/core-package.test.sh` proves a SwiftUI, UIKit, Combine or AVFoundation import fails it. Path-scoped checks were widened so no moved file left a guard's sight: SwiftLint `included`/`excluded` read `(Backend|Core)/`, and design-map, one-design-file, release-nslog, db-flush-outside-lock, artwork-download-one-path, create-own-session, search-glass-one-path and two grep tests now read Core too. How that was proven: every gate step ran under strace before and after the move, and the files each step opened were compared (`grep -r` opens by bare name, so names were matched too); every step that lost a moved file was fixed and checked with a planted violation in Core. Checks that look only for SwiftUI code (tile-grid, tab-bar-follows-page) were left on Views: such code cannot build in Core. Reuse that trace for every later move.
- Unit 3 done: `scripts/test-run.sh` runs one test of either kind (a Swift file runs as `swift test --filter 'BackroomCoreTests\.<Name>/'`, so its tests sit in `struct <Name>`); `scripts/tdd-red.sh` uses it, and `scripts/tdd-check.sh` and `scripts/hooks/tdd-open-bugs.py` count a changed `Tests/BackroomCoreTests/*.swift` like a changed shell test. tdd-check does not rerun Core tests at HEAD: the gate's Core step runs all of them.

- Unit 4 done: 30 of the 32 ready tests are swift-testing suites in `Tests/BackroomCoreTests/` (73 tests), run by `scripts/core-package.sh` (`swift test -warnings-as-errors`, fails when 0 tests run). Each converted file kept its check count (counted against the old main.swift), and one planted bug per file made its suite fail. The two TrackerKit download tests wait for TrackerKit to build on Linux (swift-crypto, Stage 2) and still run as before.
- Unit 5, first half done: 41 more Foundation-only files moved into Core (those the compile-and-grep tests build), with the same before/after trace; one-playlist-diff, play-history's seconds rule and no-placeholder-sections now read Core too (each caught a violation planted there). Not moved: PlaybackRules (refers to `PlaybackCoordinator.RepeatMode`; its four tests queue-rows, preload-order, play-tap and song-loading build a stand-in for it, so moving it needs an app change: Stage 2), the Debug files of freeze-log (compiled with -D DEBUG, outside the lint), TrackerArtistMatch (imports TrackerKit).
- Unit 5 done: the compiled half of 52 tests is now swift-testing suites (141 tests in 82 suites at that commit, run by the Core step; 146 in 84 after unit 0b); each kept its check count against the old main.swift and fails on one planted bug; each .test.sh keeps only its greps. NowPlayingPlacement moved into Core with its test. Left for later: queue-rows, preload-order, play-tap and song-loading (PlaybackRules, Stage 2), freeze-log (Debug files), tracker-artist-photo (TrackerKit, unit 8b). SessionPlacesTests reads `Backroom/Resources/PlaceNames.tsv` from the repo.
- Unit 6, as far as Linux allows: TrackerKit's own XCTest suite (13 tests) runs in the Mac step list through `scripts/tests/trackerkit.test.sh`. It cannot build on Linux (HTTPCache.swift imports CryptoKit) and no Mac has run it yet, so it is unproven: unit 8 checks it. When swift-crypto lands (Stage 2, main chat's decision), move it to the portable list and fold in track-downloader-file and track-downloader-size.
- Unit 0 (the review of the gate commits, from the main chat): see the list below.
- Unit 8b done: swift-crypto 3.10.0 (exact) is a dependency only on Linux, in the root Package.swift and in TrackerKit's (`#if os(Linux)`), so the app's packages do not change. `Backroom/Core/Shared/Hashing.swift` is the one Core file that imports CryptoKit or Crypto (`sha256`, `sha256Hex`, `md5Hex`); Store's `fileName`, HistoryHash, AppDataRegistry, ImageStore, PreloadStore, AnimatedArtworkService, AlbumQuality, CreateService's token mark and LastFM's signature call it and import Foundation alone; Hex.swift moved to Core/Shared. Files that seal, sign or MAC (KeychainStore, CredentialsFile, Lantern, ModuleEngine) keep CryptoKit. Names cannot change: `Tests/Fixtures/hash-vectors.tsv` (SHA-256 and MD5 of fixed inputs) is checked by `HashingTests` on Linux and by `scripts/tests/hashing.test.sh` in the Mac list. Tests that build Store or HistoryHash with swiftc use `scripts/tests/lib/swift-crypto-build.sh` (swiftc with CryptoKit on a Mac, a scratch SwiftPM package with swift-crypto on Linux); the SHA-256 stand-ins in store-restore and apple-store-lookup are gone (app-data-registry keeps a counting Hashing double: it checks how many files get hashed). history-core and trackerkit moved to the portable list; track-downloader-file and track-downloader-size are TrackerKit XCTest cases now (`TrackDownloaderTests`; a plant that moves the source and one that drops the size check fail them; dropping the per-chunk byte limit alone is caught by neither the old scripts nor the new tests, since the size check after the download still refuses the file). On Linux an `async` XCTest of the download hung, so the test waits on a semaphore with a 30 s limit like the old script.

### Unit 0d: review of 0c (main chat, Dec 12)
The review's own 88 plants: 45 killed, 40 survived the Core tests and 38 everything that runs on Linux, so a hand-kept list measures the list, not the tests; generated mutants (9c step a) come next.
1. Done: the 11 red proofs 0c added (made against uncommitted plants) are deleted, and 8b's two the same way; tdd-red writes a proof only while nothing but the test and the step lists differs from HEAD; a commit that changes tests and no code needs no proof, its rows are the proof.
2. Left as is until 9b: tdd-red still reads the test's output for missing scripts.
3. Done: every dropped limit has a test at it and one past it, with a row flipping the comparison (ZIP entries, store ids, email codes, tag length, motion size, tracker length, StableJSON key order); CleanRun, CleanPlan, HomePage, SearchSwipeModel, FavoritesFile, TagText, StableJSON and ShareText have rows (43 new). motionPieces is compared only in Backend (AnimatedArtworkService), so it has no Core row.
4. Done: the weak tests are fixed (ListeningSession's new session is required, ScrubSnap's repeat checks the buzz on return, FLACTags pins every cut and gains two comment blocks, a second front cover, the ID3 0x7F mask and non-ASCII keys; the empty-key expectation is gone); the two equivalent HistoryModels rows and their restating checks are removed; the duplicate suites are merged (ListenClockEdge into PlayHistory, EmailCodePaste into EmailCode, ZipOverlap into ZipLimits with one set of byte builders, ListeningSessionEdge into HistorySessions).
5. Done: mutations-rows.sh refuses duplicates, no-op plants, plants outside app code, rows with no why, suites that name nothing in the file, and number- or string-only plants without a CLAUDE.md rule; eight old rows became logic plants.
6. Done: ci-last-green takes full commit ids only, says re-run the job when GitHub fails, starts from the repository variable AMR_TDD_START when no green run is in the clone; tdd-check's AMR_TDD_SINCE path is deleted; the record says what the old fallback did.
7. Done: no comments anywhere in Backroom/Core or Tests/.
8. Done: the Mutations workflow runs the row checker.
9. Done: ledger rows name commits; counts below.
10. Reported, not changed (each its own unit after 0d, with a red test first): SessionArtists.artists sorts only by seconds (equal times come out in Dictionary order); ItemDelta.applied removes two songs for removal indexes [1, 1]; LibraryImportFile.spotifyPlaylistID accepts any host ending in "spotify.com", so notspotify.com passes.
Counts at 0d: 151 rows, all killed on Linux (local sweep); 231 Core tests; tests-only rows replace proofs for 8b's Hashing tests (MD5 swapped for SHA-1, hex without zero padding).

### Unit 0c: third review (main chat, Dec 12)
1. Done: edge tests for the six plants the review found surviving (ListenClock, EmailCode, ZIPDirectory, WorkSafeWords, ListeningSession, the morning hours) and for FolderTrim and TagFold, plus new suites for FLACTags, OperationText, HistoryModels and SessionArtists; each with a mutation row.
2. Done: rows that only changed a tuning number or a string were dropped (16); a kept constant row names the CLAUDE.md rule it holds.
3. Done: generated mutants are unit 9c above.
4. Done: tdd-red refuses a test script that does not parse or is missing (exit 2), instead of taking the shell's error as red.
5. Done: `scripts/ci-last-green.sh` fails with its reason when GitHub cannot be asked or answers garbage, and the Gate workflow no longer falls back (corrected in 0d: the old fallback checked every commit no other remote branch has, not nothing).
6. Done: `scripts/mutations-rows.sh` (gate) checks every row of `scripts/mutations.tsv` without building: five fields, the file exists, the text occurs once, the suite file exists.
7. Done: block comments (`/* */`) are caught by `no_comments_in_cleaned_files` like line comments.
8. Done: a plant that does not build or crashes counts as "did not build", not as killed, and fails the run.
Nits done: TagText's 15 MB check is timed, SessionPlaces and ScrubSnap expectations read one fact each.
Counts at 0c: rows 91, then 75 after dropping 16, then 103, all killed; Core tests 146 to 219 (the review found 38 of its own 85 plants surviving: see 0d).

### Unit 0b: second review (main chat, Dec 11 evening)
1. Done: core-package.test.sh skips its UI-import probe on a Mac (the Linux job enforces it).
2. Done: a timed-out step's whole process group is stopped (perl runner in gate.sh).
3. Done: edge tests for the three plants that survived, and `scripts/mutations.sh` over `scripts/mutations.tsv` (91 plants then: the review's nine and every conversion plant; all killed by a named check; 151 rows after units 0c and 0d). Its workflow `.github/workflows/mutations.yml` runs by hand and nightly; GitHub runs schedules only on the default branch, so the nightly run starts once this branch's work is on the default branch.
4. Done: suites require a count before indexing a result (HistorySessions, PlayHistory, DemucsLayout, DuplicateFinder).
5. Done: `.timeLimit(.minutes(1))` on ArtistCredits and TitleFeature; it does not stop a synchronous hang on Linux, the gate's step limit does.
6. Done: test-run.sh fails a suite that runs no test.
7. Done: a Swift test that does not build is refused by tdd-red (a), every Test-edit / Not-a-bug / No-test use shows in the Gate log and a closing quote must sit on the trailer line (b), red proofs replayed by CI is unit 9b (c), the check starts from every green Gate head on any branch (d).

### Unit 0: review findings
1. Done: `scripts/swift-parse.sh` parses every Swift file under Backroom with `swiftc -parse` on Linux (3 s); the old mcui-parse did nothing on Linux.
2. Done: tdd-check fails on a changed test that is in no step list; `module-storage-sealed.test.sh` (never listed since it was added) is in the portable list.
3. Done: CI passes the heads of the green Gate runs on any branch (`scripts/ci-last-green.sh`); since 0d, with none in the clone it starts from the repository variable `AMR_TDD_START` or fails and names it. A cancelled run's commits are checked by the next run.
4. Flagged in unit 8 below (needs a Mac): private-symbols and MediaCoreUI's .tbd.
5. Done: the IPA job packages and uploads the IPA before the Mac list runs, and keeps build.log and gate.log when it fails.
6. Done: a run says how many steps of the other list it did not run; `.gate-passed` (no reader in the repo) is written only when both lists ran.
7. Done: every step stops after `AMR_STEP_SECONDS` (900 s, perl alarm, so it works on macOS too) and a failure prints as soon as its step ends. Since unit 0b the step's whole process group is stopped with it.
8. Done: no_raw_font_size also catches a number inside a nested size argument (`max(Design.T.h2, 12)`); six stale baseline entries for it are gone (156 left).
Nits done: Gate and IPA read with contents-read permissions and keep no checkout token; an empty step list fails; a step listed twice under another spelling (`zsh x` and `x`) is refused; INT and TERM clean up the temp folder.

## The map

`docs/maintainability-map/` holds a survey of commit 47224973: every guard, lint rule, test and source file, each with its class and proposed fix. `SUMMARY.md` has the numbers and the guard families (A to F). Lines marked [unverified] were not checked by running code. Delete the folder when the work is done.

## Linux tools

- Swift 6.2.4 (the version Xcode 26.3 on GitHub's Mac image ships): `https://download.swift.org/swift-6.2.4-release/ubuntu2404/swift-6.2.4-RELEASE/swift-6.2.4-RELEASE-ubuntu24.04.tar.gz`, unpacked anywhere, its `usr/bin` first in `PATH`.
- Everything else: `scripts/ci-tools.sh` (SwiftLint 0.65.1, Deno, Node, zsh, rsync, Postgres). SwiftLint needs `LINUX_SOURCEKIT_LIB_PATH=<swift>/usr/lib`.
- `./gate.sh` then runs the portable list in under two minutes and prints the step count.
- `dpkg` may stop on zsh's config prompt inside `scripts/ci-tools.sh`; `dpkg --force-confold --configure -a` and a second run of the script finish it.

## Who does what (Dec 12)

- Main chat ("Fable", session_017c3W6qyRrRaqpP6wzEsRrJ): plans, reviews every push with independent reviewers, and talks to the owner.
- Worker (session_017c3W6qCe4yDRKWuVJ3tfPz, from Dec 12 03:32 UTC): the one writer on `claude/back-room-history-versioning-2phpu7`. It runs the queue above and reports to the main chat with send_message. When the owner gives it a bug report or a phone result, it sends it word for word, with the build it was seen on, straight to the bug chat, and tells the main chat in one line.
- Bug chat ("Bug dump", also titled "Music app performance and UI bugs"; session_017c3W6rLdoT5771zXub1z8E, branch `claude/quirky-brahmagupta-qxvkcv`): the owner's bug chat and the only place bug reports go. Its IPA is the one the owner installs. It merges this branch before each push; its batches land here as one merge each, through the worker, when the main chat says so.
- Earlier worker ("1", session_017c3W6rMW9RWSmnJoKsWDe6): retired; it writes nothing to any branch. If a commit of its appears on origin after eef6f808, the worker stops and tells the main chat before merging anything.
- Standing rule (owner, Dec 12): whenever a chat is given work or taken off its work, the main chat tells the owner itself, right away, in plain words: which chat now does what, and why. The owner found out about the Dec 12 hand-off only after bringing bugs to the retired chat.
- If the main chat is gone, a new chat takes its place from this file and TODO.md's Maintainability section: look at the worker by its id, review what it pushed, answer its questions.

## Decided so far (Dec 11)

By the owner:

- The long work runs in a separate cloud session.
- Old branches: clean up. A cloud session cannot delete branches (GitHub answers 403), so the deletions, moving `main` up and making it the default wait for the owner's Mac. Two branches hold features that never reached the app (`claude/focus-album`, `worktree-agent-af49894e39df2c3a9`); they stay until the owner says drop or bring in.
- Pictures of any screen: a Mac drives the app (the new Mac has 32 GB).
- Nothing in this work has been confirmed on the phone: no build exists since 14:12 UTC Dec 11.

By the main chat:

- Red proofs are replayed by CI (Stage 2 unit 9b), then the `.tdd/red` files go; until then a proof file is trusted as written.

- Core stays in place under `Backroom/` (Target shape above); a real imported module is decided later, on the Mac.
- Tests blocked by CryptoKit run on Linux through Apple's swift-crypto, on Linux only, with one file per package holding the conditional import. It edits code the iOS build compiles, so it is a Stage 2 unit, right after the first green Mac build. `scripts/tests/lantern.test.sh` already pins that library.
- An independent review of the gate and CI commits found one check that passed on Linux without checking anything (`scripts/mcui-parse.sh`) and seven smaller issues (the test-first check's blind spots, the Mac list running before the IPA is packaged, a Linux run not saying it skipped the Mac steps, no time limit per step, a font-size lint gap). The worker fixes them as unit 0.
- The test-first stop hook gets a way to close an owner message as not a bug.
- The main chat's decision trail is `docs/maintainability-map/decisions-main-chat.tsv`; the worker's is `docs/maintainability-map/decisions.tsv`.
