# open4a present-p1: reads of Music.app decompiled functions

Source: `/home/user/ghidra-out/batches/open4a/present-p1.c` (Ghidra output from Apple's iOS 27 Music.app). Swift self is `unaff_x20` where it appears. `_TtC5Music...::name` are field names as Ghidra shows them (their numeric offsets are not in the file). `objc_stub::sel` are ObjC message sends.

Note: none of the 16 functions in this file presents a view controller. The reads below describe what each one does; "inferred" marks guesses.

## 0x10005604c (FUN_10005604c)

- Does: Thunk-like closure call. Reads a function pointer and a context from the object passed in, retains the context, calls the function pointer, then releases the context.
- Fields: `param_1 + 0x20` (function pointer, code*), `param_1 + 0x28` (context object).
- Calls: `_swift_retain`, indirect call to the function pointer, `_swift_release`. A pointer-auth check on `unaff_x30` followed by a `SoftwareBreakpoint` trap.
- Values: offsets 0x20, 0x28. Trap code 0xc471 at 0x100056098 (inferred: pointer-auth failure trap).
- Unsure: What closure it runs. No Now Playing names here.

## 0x1002a1d8c (FUN_1002a1d8c)

- Does: Wrapper. Forwards its argument to `FUN_1002a1fb8` with two fixed data addresses.
- Fields: none.
- Calls: `FUN_1002a1fb8(param_1, &DAT_101317570, &DAT_101317598, &DAT_1010fdfb0, &DAT_1010fdfb8)`.
- Values: data addresses 0x101317570, 0x101317598, 0x1010fdfb0, 0x1010fdfb8. Their meaning is not resolved in this file.
- Unsure: What the four data addresses are (metadata or function pointers, inferred).

## 0x1002a1f7c (FUN_1002a1f7c)

- Does: Second wrapper, same shape as the one above, with different fixed data addresses.
- Fields: none.
- Calls: `FUN_1002a1fb8(param_1, &DAT_101317520, &DAT_101317548, &DAT_1010fdf90, &DAT_1010fdf98)`.
- Values: data addresses 0x101317520, 0x101317548, 0x1010fdf90, 0x1010fdf98.
- Unsure: Same as above.

## 0x1002a1fb8 (FUN_1002a1fb8)

- Does: Starts an unstructured Task on the main actor (inferred). It builds a closure context holding `MainActor.shared` and the closure's argument, reads an optional task priority (nil gives the default), and calls `swift_task_create`. The task's executor is the main actor's unowned executor when one exists.
- Fields: none directly. Context object fields: `+0x10` = `MainActor.shared`, `+0x18` = Actor witness table (`PTR___sScMScAsWP_10139afe8`). Second context: `+0x10` = `param_4`, `+0x18` = the first context.
- Calls: `FUN_100005760` (type metadata, twice), `FUN_1000f5e60` (destroy stack temp), `__sScPMa` (TaskPriority metadata), `__sScMMa` (MainActor metadata), `__sScM6sharedScMvgZ` (MainActor.shared), `_swift_allocObject` (twice), `__sScP8rawValues5UInt8Vvg` (TaskPriority.rawValue), `_swift_getObjectType`, `_swift_unknownObjectRetain` / `_swift_unknownObjectRelease`, `__sScA15unownedExecutorScevgTj`, `_swift_task_create`, `_swift_release_x19`, and the value-witness calls.
- Values:
  - Stack buffer size: `metadata size + 0xf`, rounded down with `& 0xfffffffffffffff0` (16-byte aligned).
  - Value-witness slots: `+0x30` = getEnumTagSinglePayload, `+0x38` = storeEnumTagSinglePayload, `+0x40` = size (inferred from standard VWT layout).
  - `storeEnumTagSinglePayload(buf, 1, 1, meta)` stores a nil optional (inferred).
  - Object alloc sizes `0x20`, alignment mask `7` (both allocations).
  - Context offsets `+0x10`, `+0x18`.
  - Task flags `0x1c00`. With a priority set, flags = `(rawValue & 0xff) | 0x1c00` (inferred: priority in the low byte).
  - Options struct when an executor exists: two zero words, then the executor at local_70 (inferred TaskCreateOptions).
  - Trap in the unreachable branch: `SoftwareBreakpoint` not shown here (the shape is not visible in this function; the block is removed by Ghidra).
- Unsure: Which closure is started (the function pointer comes from the caller). Whether the main-actor hop is intended.

## 0x1002a2398 (FUN_1002a2398)

- Does: Refreshes the mini player's reverse button. Loads the weak reference to the `BottomPlayerViewController` (`self`) at `param_2 + 0x10`. If `self.reverseButtonConfiguration` has entries, it calls the entry chosen by `thunk_FUN_1005be11c(0)`. Then it reads `self.reverseButton.packageView` and calls its vtable slot `0x110` with the chosen index. Returns 0.
- Fields:
  - `param_2 + 0x10`: weak reference to `BottomPlayerViewController`.
  - `BottomPlayerViewController::reverseButtonConfiguration`: an array. Count at `+0x10`, element data at `+0x38`, element stride `0x10` (function pointer and context).
  - `BottomPlayerViewController::reverseButton`: a `NowPlayingTransportButton`.
  - `NowPlayingTransportButton::packageView`: an object whose vtable slot `+0x110` is called.
- Calls: `_swift_beginAccess`, `_swift_unknownObjectWeakLoadStrong`, `thunk_FUN_1005be11c`, `_swift_retain_x20` / `_swift_release_x20`, `_objc_retain_*` / `_objc_release_*` (fixups).
- Values: offsets `0x10`, `0x38`, `0x10` (stride), `0x110` (vtable slot), flag bit `& 1` on the chooser's second word, breakpoint code `1` at 0x1002a24b8 if `reverseButton` is nil, return value `0`.
- Unsure: What the reverse button is (inferred: a transport button in the mini bar). This is about the mini player's button content, not presentation.

## 0x1002a5888 (FUN_1002a5888)

- Does: Calls `FUN_100050744()` to get a retained object (plus an auxiliary pointer). If the object is non-nil, it reads two fields from the context at `param_2 + 0x18` and `param_2 + 0x20`, computes a value with `FUN_10000ab18(param_2, field1)`, calls `FUN_1003561f8` with that value, the object type, `field1`, and two values taken from the auxiliary pointer and from `field2`, then releases the object.
- Fields: `param_2 + 0x18` (object), `param_2 + 0x20` (object whose `+8` word is read).
- Calls: `FUN_100050744`, `_swift_getObjectType`, `FUN_10000ab18`, `FUN_1003561f8`, `_swift_unknownObjectRelease`.
- Values: offsets `0x18`, `0x20`, `+8` reads on the auxiliary pointer and on `field2`.
- Unsure: What `FUN_100050744` returns and what `FUN_1003561f8` does. This is the most plausible hand-off point in this file for a presentation call (inferred), but nothing in the file confirms it.

## 0x1002a7c8c (FUN_1002a7c8c)

- Does: Thunk. Takes the context in `unaff_x20` and calls `FUN_1002a5888` with its first field and the address of its second field.
- Fields: context `+0x10`, context `+0x18`.
- Calls: `FUN_1002a5888`.
- Values: offsets `0x10`, `0x18`.
- Unsure: Which context this is.

## 0x1002a7cf0 (FUN_1002a7cf0)

- Does: Lazily caches a witness table in a global. If `DAT_10142db28` is zero it calls `_swift_getWitnessTable` and stores the result.
- Fields: global `DAT_10142db28`.
- Calls: `_swift_getWitnessTable(TargetProtocolConformanceDescriptor_1011153f8, DAT_1013332e0)`.
- Values: none beyond the addresses.
- Unsure: Which protocol conformance (not named in the file).

## 0x1002a7d4c (FUN_1002a7d4c)

- Does: Thunk to `FUN_1002a2398` (weak-load plus reverse-button refresh).
- Calls: `FUN_1002a2398()`.
- Values: none.

## 0x1002fbefc (FUN_1002fbefc)

- Does: Initializer of `NowPlayingQueueViewController`, the queue page of Now Playing (inferred from the class name). It sets every stored field to its default, builds its helpers (a prefetching controller, a history request controller, a rigid haptic generator), reads a user-default, builds a request for the "History" playlist, and inserts the up-next tracklist range into the player's Now Playing configuration. It calls `super initWithNibName:bundle:` with nil and nil.
- Fields (all stored fields of `NowPlayingQueueViewController`, set to 0 or defaults): `prefetchingController`, `___lazy_storage___collectionView`, `delegate` (weak, nil), `bottomContentInset`, `playerResponseSubscription`, `_playerResponse`, `historyRequestController`, `_historyResponse`, `dataSource`, `bindings` (empty array), `useListeningHistoryObserver`, `sharedListeningCancellable`, `applicationCapabilitiesSubscription`, `headerSizingView`, `autoPlayHeaderSizingView`, `dragDropController`, `upNextSectionMinY`, `sharedListeningParticipantsCount`, `didAppearOnce` = 0, `didScrollToUpNext` = 0, `previousContentSize` (2 words, 0), `feedbackGenerator`, `currentSection` = 3, `wantsPlayingItemHeader` = 0, `needsEmptyState` = 0, `___lazy_storage___emptyStateLabel`, `_hasSeenSharedListeningQueueItemRemoveAlert` (from a user default, see Values), `lastSeenBounds` (4 words, 0), `initialDraggingOffset` (2 words, 0), `shouldPlayHapticFeedback` = 0, `onEndContextMenuInteraction` (2 words, 0), `canPresentTooltip` = 1.
- Calls: `_objc_allocWithZone`, `objc_stub::init`, `_swift_unknownObjectWeakInit`, `_swift_once` with `FUN_100009860` (for `DAT_101430cf8`), `FUN_1004515e4`, `FUN_10023f58c`, `FUN_1002fa454`, `_objc_msgSendSuper2` (`initWithNibName:bundle:`), `FUN_1002d39d4`, `FUN_100005e48`, `FUN_1002fbd64`, `FUN_100005760`, `FUN_100008ed8`, `FUN_1000236c8`, `_swift_allocObject`, `__sSa10FoundationE19_bridgeToObjectiveCSo7NSArrayCyF`, `__sSS10FoundationE19_bridgeToObjectiveCSo8NSStringCyF`, `__sSo14MPMediaLibraryC9MusicCoreE6deviceABvgZ`, `__sSo15MPModelPlaylistC9MusicCoreE07defaultC4KindSo0abF0CvgZ`, `__sSo30MPCPlayerRequestTracklistRangea9MusicCoreE18upNextPlayingItemsABvau`, `__s9MusicCore6PlayerC23NowPlayingConfigurationV6insertyySo30MPCPlayerRequestTracklistRangeaF`, ObjC sends `init`, `setLabel:`, `setDelegate:`, `setRequest:`, `setItemKind:`, `setItemProperties:`, `standardUserDefaults`, and a vtable call on `DAT_1014d28b8` at slot `0x1b0` (for `_playerResponse`) and slot `0x2f0` (for the Now Playing insert).
- Values:
  - Feedback generator style `3` (inferred: `UIImpactFeedbackStyle.rigid`).
  - `currentSection` = `3`.
  - `_hasSeenSharedListeningQueueItemRemoveAlert` default `local_a1` = `2`.
  - User-default key: a Swift String with length word `0xd00000000000002a` (42 units) and tag `0x800000010107fe00`. Inferred to be a `UserDefaults` key.
  - Request label `0x79726f74736948` + `0xe700000000000000` = small string "History" (7 bytes).
  - Item properties `FUN_1000236c8(4)`: argument `4` (inferred: an item-properties mask).
  - Array object: alloc size `0x28`, count `1` at `+0x10`, `3` at `+0x18` (inferred: flags/capacity), element at `+0x20`.
  - Super-send stack offset `register0x8 - 0xb8`.
  - Vtable slots `0x1b0` and `0x2f0`.
  - The insert's closure call passes `0` as its second argument (inferred: a flag, not named).
- Unsure: Which user default and which queue behavior the `FUN_1002fbd64` and `FUN_1002d39d4` helpers do. Whether `NowPlayingQueueViewController` is the same queue page the mini player or Now Playing opens.

## 0x10030a134 (FUN_10030a134)

- Does: Thunk to `FUN_10030655c`.
- Calls: `FUN_10030655c()`.
- Values: none.
- Unsure: What `FUN_10030655c` is.

## 0x100927100 (FUN_100927100)

- Does: Creates a `UIColor` that depends on the interface style. Dark (style `2`) gives white 1.0 at alpha 0.24. Any other style gives white 0.0 at alpha 0.25 (inferred mapping of args to `UIColor(white:alpha:)`).
- Fields: none.
- Calls: `_objc_allocWithZone`, `objc_stub::userInterfaceStyle`, `objc_stub::FUN_10101f160` (inferred: `initWithWhite:alpha:`), `SoftwareBreakpoint` in an unreachable branch.
- Values:
  - Style `2` (dark).
  - Dark: `0x3ff0000000000000` = 1.0, `0x3fceb851eb851eb8` = 0.24.
  - Light: `0` = 0.0, `0x3fd0000000000000` = 0.25.
  - Trap code `0xc471`.
- Unsure: Which view the colour is for. A scrim or shadow is likely (inferred).

## 0x10092d950 (FUN_10092d950)

- Does: Wrapper. Forwards its two arguments to `FUN_10092d990` with fixed data addresses.
- Calls: `FUN_10092d990(param_1, param_2, &DAT_10133f488, &DAT_101124318)`.
- Values: data addresses `0x10133f488`, `0x101124318`.

## 0x10092d970 (FUN_10092d970)

- Does: Wrapper. Same as above with other fixed data addresses.
- Calls: `FUN_10092d990(param_1, param_2, &DAT_10133f460, &DAT_101124308)`.
- Values: data addresses `0x10133f460`, `0x101124308`.

## 0x10092d990 (FUN_10092d990)

- Does: Starts a task (inferred: `Task { ... }` with no priority) that runs a closure with a `Bool` (`param_1`) and a `String` (`param_2`). It builds a 0x38-byte context: main actor, Actor witness table, `unaff_x20`, the Bool, and the bridged string.
- Fields (context): `+0x10` = `MainActor.shared`, `+0x18` = Actor witness table, `+0x20` = `unaff_x20`, `+0x28` = `param_1` (1 byte), `+0x30` = `param_2` (bridge object).
- Calls: `FUN_100005760`, `FUN_1000f5e60`, `FUN_1003569b4` (task start, with nil priority buffer, inferred), `__sScPMa`, `__sScMMa`, `__sScM6sharedScMvgZ`, `_swift_allocObject`, `_swift_bridgeObjectRetain`, `_swift_release`, `_swift_release_x27`, `_swift_retain_x25`, the value-witness store.
- Values: context size `0x38`, alloc alignment `7`, offsets `+0x10`, `+0x18`, `+0x20`, `+0x28`, `+0x30`; stack buffer `0x80`; alignment mask `0xf` and `& 0xfffffffffffffff0`; store-enum tag `1`.
- Unsure: What the Bool and String mean, and what the closure does.

## 0x1009856fc (FUN_1009856fc)

- Does: Creates a `CAMediaTimingFunction` with a cubic Bezier curve and stores it in global `DAT_1014d3728`.
- Fields: global `DAT_1014d3728`.
- Calls: `_objc_allocWithZone`, `objc_stub::FUN_10101dee0` (inferred: `initWithControlPoints::::`).
- Values (float32): `0x3f1eb852` = 0.62 (c1x), `0` = 0.0 (c1y), `0x3f4ccccd` = 0.8 (c2x), `0x3f800000` = 1.0 (c2y). Shape: inferred ease-in-out-like.
- Unsure: Which animation uses the global. No reader of `DAT_1014d3728` is in this file, and no `swift_once` guard is here.

## Summary

Is Now Playing presented with a stock UIKit transition (modal style, `UIViewControllerTransitioningDelegate`, custom animator)? This file does not show it. None of the 16 functions here calls `present(_:animated:completion:)`, sets `modalPresentationStyle` or `transitioningDelegate`, or implements `animationController(forPresented:...)` or any presentation controller. So the question stays open after this file.

What this file does show about the mini player and Now Playing:

- The only animation value is the timing curve at `0x1009856fc` (control points 0.62, 0.0, 0.8, 1.0; float32). Its global has no reader in this file. It is the one transition-like constant here.
- The mini player's own code touches Now Playing only through the reverse-button refresh at `0x1002a2398` (weak `BottomPlayerViewController`, reverse button content) and its thunk at `0x1002a7d4c`. This is button content, not presentation.
- The likeliest hand-off point for a presentation call (inferred) is `0x1002a5888`, which calls `FUN_1003561f8` with objects from its context. It is reached through the thunk at `0x1002a7c8c`. The file does not show what `FUN_1003561f8` does.
- Async starts that could kick off presentation (inferred): `0x1002a1fb8` (main-actor task with an optional priority, fed by wrappers `0x1002a1d8c` and `0x1002a1f7c`) and `0x10092d990` (task with a Bool and a String, fed by wrappers `0x10092d950` and `0x10092d970`).
- `0x1002fbefc` is the initializer of `NowPlayingQueueViewController`, the queue page built inside Now Playing (inferred). It does not present anything itself.
- `0x100927100` picks a light or dark scrim colour (white 0.0 at 0.25, or white 1.0 at 0.24). It may be used by a presentation or a backdrop (inferred, unsure).
- Dismissal: no dismissal code is in this file.

Next file needed: the callers of `0x1002a5888`, `0x1003561f8`, `0x10000ab18` and `0x100050744`, plus whatever calls `0x1009856fc`'s global `DAT_1014d3728`, and the tap handler on `BottomPlayerViewController`.
