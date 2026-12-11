# Hand-off: keeping Backroom easy to maintain (Dec 11)

Branch: `claude/back-room-history-versioning-2phpu7`. All current work is here; `main` is far behind and stale.

## What the owner wants (Dec 11, their words)

- "I want the app to be easy to maintain. No sloppy code. No patches. Forever. Minimal intervention from me."
- "Claude rules don't do shit": a rule counts only when the compiler or CI stops the wrong thing.
- "Comments on code usually are Claude explaining why it wrote sloppy code": no code comments.
- "Some files kinda have to be huge": big files are fine when they have to be.

## The plan the owner agreed to

1. GitHub checks every push ("if GitHub is ok with it"). A Linux job runs the whole gate. The Mac IPA job builds the app and runs only what needs a Mac (iOS frameworks, Xcode tools, unit tests). Mac minutes cost more, so keep the Mac job small.
2. Pictures of the screen: Debug builds save a picture of whatever screen the owner is on ("if you can extract pictures of any view while I use the app on any screen regardless of what u screenshot go for it"). Helper chat `session_017c3W6sEA9MA19adFduSUYw` is building it on branch `claude/debug-screen-capture`. Merge it once it is done and green.
3. Make the wrong thing impossible ("Exactly"): types instead of grep guards and baselines. Example: a padding modifier that takes only `Design` values cannot be given a raw number, so no guard is needed.
4. Strict split of logic and screens ("Sure"): views show state and send actions. Logic lives in Foundation-only types whose tests run on Linux, so CI checks them.
5. One branch, one queue ("Sure"): no parallel branches that need a rename script after every merge.

## The gate on Linux today

The gate stops at line 13: `scripts/private-symbols.sh` needs `reverse/wave/ios27-exports.txt`, which was only on the wiped Mac. Running every `|| exit 1` line on its own (with the Linux tools below) gave these failures; every other line passed:

| gate.sh line | Step | Why |
|---|---|---|
| 13 | `scripts/private-symbols.sh` | exports file was on the Mac |
| 68 | install-stamp test | PlistBuddy |
| 80, 81, 83, 85, 275 | lyric-retry, lyric-late, saved-match, history-core tests, `tdd-check.sh` | CryptoKit |
| 82 | dead-link test | AVFoundation |
| 158, 203, 206, 231, 255 | search-glass, pin-menu, song-row-badge, page-swipe, meaning-pages tests | SwiftUI |
| 274 | duplicate-library test | Combine |
| 167 | apple-store-lookup test | Swift 6.1 sendability error on `[[String: Any]]` |
| 172 | module-fetch-bridge test | "a reply whose text is not its exact bytes loses its bytes" |
| 178 | lyric-sidecar test | "a cleared file is moved aside, not deleted" |
| 236 | library-jump test | `sed -i` written for macOS sed |
| 276 | swiftlint | 12 real errors: 11 `no_raw_font_size`, 1 `no_number_offset`, added since Dec 8 when no Mac ran the gate |
| 281 | `scripts/mcui-strict-check.sh` | xcrun, taskpolicy |
| 283 | `scripts/app-typecheck.sh` | `/usr/bin/lockf`, Xcode |

The SwiftUI, Combine and CryptoKit tests are where point 4 pays off: once their logic is in Foundation-only types, they run on Linux too.

## Linux tools

- Swift 6.1: `swift-6.1-RELEASE-ubuntu24.04` from download.swift.org.
- SwiftLint 0.65.1, Linux build from the realm/SwiftLint releases, with `LINUX_SOURCEKIT_LIB_PATH=<swift>/usr/lib`.
- `scripts/linux/setup.sh <folder>` builds the CoreGraphics stand-in (`scripts/linux/CoreGraphics.swift`) and prints a bin folder whose `swiftc` links it. Put that folder first in `PATH`.
- `AMR_GATE_LOCKED=1` skips the macOS `lockf` at the top of gate.sh.
- `scripts/mac-only.sh <command>` runs the command on macOS and prints "skipped off macOS" elsewhere. Nothing uses it yet. Wrap the Mac-only steps with it, and have the Mac job run the full gate, so no step is skipped on both.

## IPA builds

`.github/workflows/ipa.yml` builds on every push to this branch; it moved from `macos-15-intel` to `macos-15` on Dec 11. Since about 17:30 UTC on Dec 11, Mac jobs sit queued with no runner. The last good run is 48799807616 (14:12); 48852476841 is the queued one. The likely cause is Actions minutes or the spending limit on the backroom-app organization; a session cannot read the billing API.

## Done and approved: picture cards

Every boxed picture's size, gaps and fonts live in `Backroom/Views/Shared/PictureCardLooks.swift`. `scripts/picture-cards.py` writes `docs/PICTURE-CARDS.md` from it, and `scripts/picture-card-guard.py` stops new cards that skip it. The owner approved the look ("All good finally"); visualizer: https://claude.ai/artifact/Rqkm3GPFF9Mru9qkQEC2SK. It is the pattern for the rest: one file of values, a generated list, a check. Don't change how anything looks while restructuring.
