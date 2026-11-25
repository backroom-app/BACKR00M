# Handoff 2026-11-25: Now Playing porter 2 (overnight)

Now Playing work continues in the ab-7f chat (owner's choice). This chat stood down at 11:50.

## Done (committed)
- Apple field names replace placeholders (sheetGlass, companionGlassView, videoPlayerDelegate, videoFullscreenObserver); gate bans `f_0x` names (`scripts/mcui-no-placeholder-fields.sh` + test).
- Phone build data-race errors fixed. Root cause: the quick Swift 6 check only typechecked and skipped the data-race pass. `scripts/mcui-strict-check.sh` now runs it in the gate. Values crossing tasks go through `MCUI.Unchecked` / `MCUI.UncheckedWeak`.
- Private video API stub names now match Apple's real symbols (fromExperience, toExperience, TransitionResult), so the app links.
- Launch hooks (`-AMR-cycle`, freeze open, capture) open and close the new player when it is switched on.

## Confirmed by owner
- Phone unlocked; developer profile trusted in Settings (a new signing profile was made Nov 25, valid to Dec 2).

## Found, handed to ab-7f
- Launch crash "No Observable object of type Presentation" (fixed by ab-7f: 3ce3a835, c184d152).
- Log at launch: "NowPlayingInstallation: hideMiniPlayer". The new mini bar hides itself; not yet fixed.
- Crash capture that works: launch with `-AMR-crash`, then `xcrun devicectl device copy from --domain-type appDataContainer --domain-identifier com.thirdparty.musicreplica --source tmp/amr-crash.txt`. The phone keeps no system crash report for these. Attaching lldb is too slow to reach the crash.

## Dead end
- Direct calls to `_UIEnhancedLandscapeEnabled` / `_UIRectEdgeFromDirectionalRectEdge`: a stub using UIKitCore's name hides all of UIKit at link time, and `-Wl,-U` still left them undefined. Both are real UIKitCore exports, so the current lookup works the same. Leave it.

## Next
1. ab-7f: mini bar shown in the tab accessory, then open/close without crashing (`-AMR-cycle`), then compare with Apple Music.
2. Owner choice still open: delete the ~300 captured network files and DONE_* markers in the repo root?
