# controls-3-p3 notes

Source: /home/user/ghidra-out/batches/small/controls-3-p3.c (772 lines, read in full)
Scope: 14 functions. No CarPlay (MCD*, CPUI*, Car*) symbols in this batch.

## 0x100008098 _$s14MusicUtilities9WhitetailO7BindingC_25needsInitialConfiguration18configurationBlock...fc (Binding init)
- Does: Swift designated init of `MusicUtilities.Whitetail.Binding` taking an array of trigger elements, a Bool `needsInitialConfiguration`, and a `configurationBlock` closure. It stores the closure and flag, maps each trigger element through its witness closure into a result array, then optionally runs the configuration block (on the main thread, or async on main if not already there).
- Fields r/w (Apple names not given; offsets on self): w +0x10 (param_3), w +0x18 (param_4, the closure), w +0x20 (u32 = 0), w +0x24 (u8 = 0), w +0x28 (result array, initialised to empty storage then replaced with mapped array). Reads array param_1: count at +0x10, elements at +0x20, stride 0x28; element fields +0x18 and +0x20 (witness table).
- Calls out: `__s8Dispatch0A13WorkItemFlagsVMa`, `__s8Dispatch0A3QoSVMa`, `__s8Dispatch0A3QoSV11unspecifiedACvgZ` (QoS .unspecified), `__sSo17OS_dispatch_queueC8DispatchE4mainABvgZ` (DispatchQueue.main), `__sSo17OS_dispatch_queueC8DispatchE5async5group3qos5flags7execute...` (async dispatch with QoS/flags), `NSThread::isMainThread` / `objc_stub::isMainThread`, `__Block_copy`/`__Block_release`, `_swift_allocObject`, `_swift_weakInit` (weak ref to self in per-element closure box), `__sSa34_makeUniqueAndReserveCapacity...` and `__sSa37_appendElementAssumeUniqueAndCapacity...` (array append). Closures: `thunk_FUN_100dfa8cc` (per-element closure), `FUN_10000ab18`, `FUN_10005604c` (block body), `thunk_FUN_10004d6c4` (block thunk), `FUN_1000328d8`, `FUN_100005760`, `FUN_100032a5c`, `FUN_1000391d4(0)`, `_$ss10SetAlgebra...` (Set construction on the mapped result).
- Values: no UI constants. Dispatch QoS = unspecified. Block descriptor word 0x42000000 is block-ABI flags, not a UI value (ignored).
- Behaviour from code: if flag bit0 == 0, only releases the closure (no callback). If bit0 == 1 and on main thread, calls the stored configuration closure at self+0x10 directly (`(**(self+0x10))()`) then releases. If bit0 == 1 and not on main thread, dispatches a block to DispatchQueue.main async (unspecified QoS) that runs the configuration with self captured, then releases.
- Unsure: exact meaning of the trigger array element type (Swift `Trigger` protocol existential per symbol name). Whether self+0x10 closure is the same as the configurationBlock param is inferred from the store at line 72-73.

## 0x1001ca320 FUN_1001ca320
- Trivial getter: returns constant 0x1013f4c90 (metadata/global pointer) as a 16-byte value.

## 0x1001ca5cc FUN_1001ca5cc
- Trivial lazy witness-table cache: if *param_1 is 0, calls param_2(0xff) for metadata, then `_swift_getWitnessTable`, stores result in *param_1. Value 0xff is the metadata request argument.

## 0x1001b37b4 FUN_1001b37b4 (bottomButtonsConfiguration lazy getter)
- Does: lazy getter for `MusicNowPlayingControlsViewController.bottomButtonsConfiguration`. Creates a `UIImageSymbolConfiguration` on first access and caches it in the lazy storage slot.
- Fields r/w: r/w `MusicNowPlayingControlsViewController.__lazy_storage___bottomButtonsConfiguration` (offset resolved from that symbol).
- Calls out: `objc_stub::FUN_101019300` (ObjC message to `UIImageSymbolConfiguration`, selector not visible in decompile), `_objc_retain` family (fixup injections).
- Values: point size 0x4034000000000000 = 20.0 (double). Second argument 6 (integer enum, meaning unknown).
- Unsure: the selector name and the meaning of the int 6 (weight or scale enum). Inferred: symbol configuration for bottom control buttons at 20 pt.

## 0x100237840 FUN_100237840
- Trivial thunk: forwards param_1 with `DAT_101429c80` and `TargetClassDescriptor_101183c38` to `FUN_1000057d4`.

## 0x100198184 FUN_100198184
- Does: if `self.presentedViewController` is non-nil, walks that controller's view hierarchy (`UIViewController.MusicUtilities.traverseViewHierarchy`) with predicate `FUN_1001d1320`, collecting a single result. If a result is found, it runs `FUN_1001cac1c()` and releases the result. Otherwise (no presented VC, or no match) it calls `FUN_100776d20()`. Both paths use the lazy-once global `DAT_101424a60` (init `FUN_100027528`).
- Fields r/w: none named (local storage only).
- Calls out: `objc_stub::presentedViewController`, `traverseViewHierarchy` (MusicUtilities extension), `FUN_1001d1320` (predicate), `FUN_1001cac1c`, `FUN_100776d20`, `_swift_unknownObjectRelease`, `_swift_once`.
- Values: none.
- Unsure: what FUN_1001cac1c and FUN_100776d20 do. Inferred: dismiss-or-fallback handling for a presented controller.

## 0x100b4fa8c _$sSo15MPModelPlaylistC9MusicCoreE22hasJoinedCollaborationSbvg (getter)
- Does: getter for `MPModelPlaylist.hasJoinedCollaboration` (Bool). Calls an ObjC accessor and returns true when the result is 3 or 4.
- Fields r/w: none (reads the playlist via ObjC).
- Calls out: `objc_stub::FUN_101018e60`.
- Values: enum/int result compared with `(x - 3) < 2`, so raw values 3 and 4 map to true, others false.
- Unsure: enum name of the collaboration state (inferred: the values 3 and 4 are "joined" states).

## 0x1001bc234 FUN_1001bc234
- Does: if `FUN_1001bc048()` returns a non-nil object that casts to `MPModelPlaylist`, it builds a closure capturing a local result, passes it as a block to an ObjC class method on `MPModelObject` (`objc_stub::FUN_101022cc0`), checks the closure is not escaping, and returns the captured value. Otherwise returns 0.
- Fields r/w: none named.
- Calls out: `FUN_1001bc048`, `_swift_dynamicCastObjCClass(MPModelPlaylist)`, `FUN_1001cec70` (closure body), `FUN_10004d6bc`/`FUN_10004d6ec` (block helpers), `objc_stub::FUN_101022cc0`, `_swift_isEscapingClosureAtFileLocation`, `__Block_copy`/`__Block_release`.
- Values: none.
- Unsure: the ObjC selector, and what the captured value means (inferred: fetches a playlist-related property through a block callback).

## 0x1001bc048 FUN_1001bc048
- Does: returns the model object for the currently selected index path. It gets an index path via `objc_stub::FUN_101023240`, bridges it to Swift `IndexPath`, reads `IndexPath.section` (UIKit extension), gets the section via `sectionAtIndex:` on a collection object from `FUN_1010208e0`, takes its `metadataObject`, and returns the value from `FUN_10101c540` and `FUN_101017700`. Returns nil if any step is nil.
- Fields r/w: none named.
- Calls out: `__s10Foundation9IndexPathV36_unconditionallyBridgeFromObjectiveC...`, `__s10Foundation9IndexPathV5UIKitE7sectionSivg`, `__s10Foundation9IndexPathVMa`, `objc_stub::FUN_101023240`, `objc_stub::FUN_1010208e0`, `objc_stub::sectionAtIndex:`, `objc_stub::metadataObject`, `objc_stub::FUN_10101c540`, `objc_stub::FUN_101017700`.
- Values: none.
- Unsure: the exact ObjC messages (inferred: selected index path in a collection view, section metadata lookup).

## 0x1001bb318 FUN_1001bb318 (now-playing navigation menu builder)
- Does: reads `playingItemNavigationStyle` and sets up the "go to" menu item (`goToMenu`) from that style, then writes an action pair into a view-model object returned by `FUN_1001b33e8`. Always returns 0. The switch on the style tag has four cases:
  - tag 0: builds a `UIAction` with empty title and a weak-self handler closure (`FUN_1001d122c`), stores goToMenu = 0, calls `FUN_100068894` with lazy global `DAT_10142f748` (init `FUN_1000687d0`), then jumps to the common tail.
  - tag 1: stores the payload `local_b0` into goToMenu and uses it as the action value.
  - tag 2: builds a `UIAction` with empty title and a closure (`FUN_10004d6c4`) capturing the payload (two words), sets goToMenu = 0, calls `FUN_100068894`, releases, and returns through the tail.
  - tag 3 and above: sets goToMenu = 0, then calls `FUN_100068894` and continues to the tail.
- Fields r/w: r `MusicNowPlayingControlsViewController.playingItemNavigationStyle` (accessed under `_swift_beginAccess`); w `MusicNowPlayingControlsViewController.goToMenu`; w view-model fields at +0x48, +0x50, +0x58 (unnamed object from `FUN_1001b33e8`, written via its vtable slot +0x100).
- Calls out: `MusicCore.NowPlaying.UIE.TrackTitleStackView.Label.Attributes.Action(primary:menu:disabledColor:)` init (arguments 0,0), `__sSo8UIActionC5UIKitE5title8subtitle5image...` (UIAction init), `FUN_100112ac4` (reads enum payload), `FUN_100005e48` (UIAction class helper), `FUN_10000803c`, `FUN_100068cb4`, `FUN_100068894`, `FUN_100008748`, `FUN_1001b33e8`, `FUN_10003fde0` (releases old values), `_swift_unknownObjectWeakInit`.
- Values: UIAction title is the empty Swift small-string literal (0xe000000000000000, length 0). Action args (primary, menu, disabledColor) = nil/0. Case tags 0, 1, 2 as above.
- Unsure: the names of the enum cases of `playingItemNavigationStyle` (decompile shows only raw tags 0-3+). The meaning of `goToMenu` values is inferred from the naming.

## 0x1001d101c FUN_1001d101c
- Does: generic value-copy thunk. Looks up a type through `FUN_100005760(param_3, param_4)`, then calls the value-witness slot +0x18 (inferred: initialize-with-copy) to copy param_1 into param_2, returns param_2.
- Calls out: `FUN_100005760`.

## 0x1003d5784 FUN_1003d5784 (radio-station classification into output struct)
- Does: writes into `param_1` (an output struct). If `param_3` is 0 (no index path), zeroes fields [0..4] and sets the byte at +0x28 to 0xff (a none marker), returns param_2. Otherwise it gets the section metadata object, takes its innermost model object, and dynamic-casts to `MPModelRadioStation`. If the cast works and `type == 4` and `subtype == 2`, it calls `FUN_1003d65d0(param_1, station)` and returns 0. If not, it calls `FUN_1003d5920(param_2)` and `FUN_10030463c()` and returns `FUN_1003d7bdc(param_1, ...)`.
- Fields r/w: w output struct param_1 [0]..[4] and byte +0x28 (0xff sentinel).
- Calls out: `objc_stub::FUN_1010208e0`, `IndexPath.section` getter, `objc_stub::sectionAtIndex:`, `objc_stub::metadataObject`, `objc_stub::innermostModelObject`, `_swift_dynamicCastObjCClass(MPModelRadioStation)`, `objc_stub::type`, `objc_stub::subtype`, `FUN_1003d65d0`, `FUN_1003d5920`, `FUN_10030463c`, `FUN_1003d7bdc`.
- Values: radio-station match requires `type == 4` and `subtype == 2`. Byte sentinel 0xff.
- Unsure: enum names for the type/subtype values (inferred: MPModelRadioStation kind).

## 0x10077736c FUN_10077736c (container resign-active removal)
- Does: given `param_1` (a container identity) and `param_2` (an object whose field +0x20 is an array of 0x10-byte entries), finds the entry whose first word equals param_1. If found, it logs "Resign active container=%{public}s" at default log type, removes that entry from the array (`FUN_100855040` with -index), stores the new array back at +0x20, and releases the old one (`FUN_10007dc7c`). Otherwise it returns with no change.
- Fields r/w: r/w `param_2 +0x20` (array of containers). Reads entries at +0x20 + i*0x10.
- Calls out: `__s2os6LoggerVMa`, `_$s2os6LoggerV9logObjectSo03OS_a1_C0Cvg`, `__os_log_impl`, `_os_log_type_enabled`, `_swift_once` with `FUN_100148e94` (logger init), `FUN_100005f84`, `FUN_100012840` (string bridging), `FUN_100855040`, `FUN_10007dc7c`, `FUN_100008748`, `_swift_slowAlloc`/`_swift_slowDealloc`.
- Values: log format string "Resign active container=%{public}s"; log type default (0x8220102 encoded header). Logger category string at `DAT_101424990` (not decoded).
- Unsure: the object type of param_2 and the identity of param_1. Inferred: an active-container list that drops a container when it resigns active.

## 0x10041f850 FUN_10041f850
- Trivial thunk: forwards param_1 and param_2 with `DAT_101426710` and `UIView` class to `FUN_1004204f0`.

## Summary

Classes covered:
- `MusicUtilities.Whitetail.Binding` (init with trigger array, needsInitialConfiguration flag, configuration closure)
- `MusicNowPlayingControlsViewController` (bottomButtonsConfiguration lazy getter, playingItemNavigationStyle, goToMenu, presentedViewController traversal)
- `MPModelPlaylist` (hasJoinedCollaboration getter)
- Unnamed helpers for index-path/section model lookup, radio-station classification, value copy, and container removal

Flows seen:
- Binding init maps trigger elements to results, then runs the configuration closure on the main thread (async dispatch if not on main), gated by the flag.
- Now-playing controls build the "go to" UIAction menu from the navigation style tag (cases 0, 1, 2, 3+).
- Index path -> section -> model object lookup, then radio-station match (type 4, subtype 2).
- Container resign-active removes the entry from a list and logs it.
- Presented-controller view hierarchy walk (`FUN_100198184`).

Most important addresses:
1. 0x100008098: Whitetail.Binding init (configuration closure and main-thread dispatch).
2. 0x1001bb318: now-playing "go to" menu builder keyed on playingItemNavigationStyle.
3. 0x1003d5784: radio-station classification (type 4, subtype 2).
4. 0x10077736c: container resign-active removal and log string.
5. 0x1001b37b4: bottom buttons UIImageSymbolConfiguration (20.0 point size).
6. 0x1001bc048: selected index path -> section -> model object lookup.
