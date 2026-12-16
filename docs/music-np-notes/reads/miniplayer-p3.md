# miniplayer-p3 read notes

Source: /home/user/ghidra-out/batches/small/miniplayer-p3.c (1188 lines, read in full).
Functions: 15. Facts are from the decompiled C; anything not directly shown is marked "inferred".

## 0x1000f5e60 FUN_1000f5e60 (unnamed)

- Does: Thin helper. Resolves a Swift type metadata via FUN_100005760, then calls the value witness at offset 8 of its VWT (destroy, inferred) on param_1, and returns param_1.
- Fields r/w: none.
- Calls out: FUN_100005760; indirect VWT call.
- Values: none.
- Unsure: Witness slot identity (destroy) is inferred from the offset and from its use in cleanup paths.

## 0x1002a10b0 BottomPlayerViewController::init (FUN_1002a10b0, returns ID)

- Does: Programmatic designated init. Zeroes/initializes all stored properties of BottomPlayerViewController, builds the child views (two UIButtons, a transport-controls object, a title stack view placeholder), calls `super initWithNibName:bundle:` with nil/nil, takes `view`, disables group blending on `view.layer`, and sets the trait-override playActivityData.
- Fields r/w (Apple names, all `_TtC5Music26BottomPlayerViewController::`):
  - w `artworkView` = nil; `artworkFrame` = zero CGRect (4 doubles)
  - w `nowPlaying` = nil; `nowPlayingPath` = nil
  - w `playActivityFeature` = rawValue of `MusicUI.Metrics.FeatureName.miniPlayer` (2-word String)
  - w `autoMixTransitionInformation` = 0 (2 words)
  - w observers = nil: `prefersActionSliderAlternativeDidChangeObserver`, `invertColorsStatusDidChangeObserver`, `motionRestrictionsObserver`, `videoArtworksObserver`
  - w `motionArtworkManager` = result of FUN_1002cc2a8 on an allocated FUN_1002d178c object
  - w `sharePlayTogetherParticipantsSubscription` = nil; `sharePlayTogetherSession` = nil
  - w `lastKnownViewBounds` = zero CGRect; byte at +0x20 = 1
  - w `glissandoDataSource` = new allocated object (0x38 bytes); inside: string "Swipe Gesture" (bytes at +0x20..+0x30) and a pointer from `DAT_1014d28b8` at +0x10 (inferred: gliss data source named "Swipe Gesture")
  - w `___lazy_storage___glissCoordinator` = nil
  - w `routeButton`, `mediaControls`, `___lazy_storage___nowPlayingItemStackView`, `routeLabel`, `skipButton`, `playPauseButton`, `reverseButton`, `sharedListeningParticipantsLabel` = nil
  - w `playerSubscriptions` and `cancellables` = empty Set singleton (`PTR___swiftEmptySetSingleton`)
  - w `shuffleButton` = UIButton (buttonWithType:, type 0) after FUN_10003a008
  - w `repeatButton` = UIButton (buttonWithType:, type 0) after FUN_10003a394
  - w `playbackCancellationGesture` = nil
  - w `transportControlsController` = new object (0x68 bytes, 11 zeroed words, inferred)
  - w `reverseButtonConfiguration`, `playPauseButtonConfiguration`, `skipButtonConfiguration` = zeroed (3 words each)
  - w `contextMenuButton`, `lyricsButton`, `queueButton`, `trailingButtonsStackView` = nil
  - w `dragDropController` = nil
  - w `isPreviewing` = 0; `isSharedListeningLoading` = 0
  - w `sharedListeningParticipantsCount` = 3
  - w `lastSpecifiedTabAccessoryEnvironment` = nil (value 0, flag byte 1)
  - w `contentMode` = 1 (byte)
  - w `springLoadedInteraction` = nil
  - r `view` (via objc_stub::view on the result of super init)
- Calls out:
  - Swift: `_swift_getObjCClassFromMetadata`, `_swift_allocObject`, `_swift_once`, `_swift_bridgeObjectRetain/Release`, `_swift_getObjectType`
  - FUN_10003a008, FUN_10003a394 (button class/metadata helpers), FUN_10068e1b4 (transport controls class), FUN_10098fc20 (gliss data source class), FUN_1002d178c, FUN_1002cc2a8 (motion artwork manager), FUN_10004f5f0 / FUN_10004d9c4 (bridge retain/release of playActivity strings), FUN_1002cc2a8
  - `__s7MusicUI0A7MetricsO11FeatureNameOMa`, `...FeatureNameO10miniPlayer...WC` (case value), `...FeatureNameO8rawValueSSvg` (rawValue getter)
  - `__s9MusicCore16PlayActivityDataV12defaultValue...`, `...PlayActivityDataV9appending_014recommendation...` (builds playActivityData from the feature string)
  - `__sSo30MPCPlayerRequestTracklistRange...neighboringItems...`, `__s9MusicCore6PlayerC23NowPlayingConfigurationV6insert...` (inserts into a NowPlayingConfiguration; inferred: neighboring-items config for the gliss source)
  - `__s5UIKit15UIMutableTraitsP9MusicCoreE16playActivityData...` setter and `__sSo16UIViewControllerC5UIKitE14traitOverrides...` getter/setter (trait override write-back)
  - ObjC: `_objc_msgSendSuper2` ("initWithNibName:bundle:", nil, nil), `objc_stub::view`, `objc_stub::layer`, `objc_stub::setAllowsGroupBlending_:` (arg 0 = NO), `objc_stub::buttonWithType:` x2
  - SoftwareBreakpoint if `view` is nil (trap path; not a UI value)
- Values:
  - `sharedListeningParticipantsCount` = 3
  - `contentMode` = 1
  - `lastSpecifiedTabAccessoryEnvironment` flag = 1 (nil optional)
  - `lastKnownViewBounds` flag = 1
  - `setAllowsGroupBlending:` = 0 (NO)
  - buttonWithType: argument = 0 (UIButtonTypeCustom, inferred)
  - playActivity `appending(...)` extra args: `0`, `0xf000000000000000` (Swift nil/empty-string sentinel, inferred)
- Unsure:
  - The `FeatureName.miniPlayer` construction path (witness call at `lVar13+0x68`) is inferred to be "case to value".
  - Which of the two UIButtons is shuffle vs repeat is taken from the stored field names, not from the code.
  - `DAT_1014d28b8` and the object at +0x10 of the gliss data source are not named in this file.

## 0x1002a6118 BottomPlayerViewController::init(coder:) (FUN_1002a6118, void)

- Does: Coder-based init path. Does the same field initialization as `init` (0x1002a10b0) but does NOT call super init. It ends in a fatal assertion. Inferred: this is the `required init?(coder:)` that traps with "Fatal error" (see Unsure).
- Fields r/w: same set as 0x1002a10b0 (writes only, same zero/nil values, same playActivityFeature, sharedListeningParticipantsCount = 3, contentMode = 1, etc.).
- Calls out: same as 0x1002a10b0 minus the super-init/view/layer path, plus `$ss17_assertionFailure__4file4line5flagss5NeverOs12StaticStringV_SSAHSus6UInt32VtF`.
- Values:
  - Assertion message "Fatal error" (length 11), file "Music/BottomPlayerViewController.swift", line 0x26 = 38, flags 2
  - an extra StaticString-length word 0x4e (78) is stored on the stack before the call (purpose unclear)
- Unsure:
  - The trap is inferred to be fatalError inside `init?(coder:)`. The decompile does not show the function name or an explicit coder argument.
  - The 0x4e word is not explained by the code shown.

## 0x10003d63c BottomPlayerViewController.nowPlayingItemStackView getter (FUN_10003d63c, lazy)

- Does: Lazy getter for `___lazy_storage___nowPlayingItemStackView`. If nil, it builds two label-attribute sets, creates a TrackTitleStackView (`NowPlaying.TrackTitleStackView`, inferred from symbol names) with title and subtitle attributes, stores it, and returns it.
- Fields r/w: r/w `___lazy_storage___nowPlayingItemStackView` (read; written once when nil).
- Calls out:
  - `UIColor::labelColor` (ObjC `objc_stub::labelColor`)
  - `NowPlaying.TrackTitleStackView.Label.Attributes.init(font:color:isHidden:marquee:action:)`
  - `NowPlaying.TrackTitleStackView.Label.Attributes.Marquee.init(isEnabled:contentGap:fadeInsets:)`
  - `NowPlaying.TrackTitleStackView.init(titleAttributes:subtitleAttributes:)`, `...TrackTitleStackView.Ma` (metadata)
  - `_objc_allocWithZone`, `_objc_opt_self`, `_swift_once` (two once tokens: `DAT_10142da80` with `FUN_1002a0d90`, `DAT_10142da88` with `FUN_1002a0dac`)
  - `DAT_1014d2740` (color/ font global used in the second attribute set)
- Values:
  - Marquee args: isEnabled = 1 (true); contentGap-like = 32.0 (0x4040000000000000); two more CGFloat-like values 8.0 (0x4020000000000000) and 40.0 (0x4044000000000000), each paired with 0 (edge-like). Exact labels are inferred from the symbol.
  - Label Attributes: isHidden = 0 (false), action = nil, marquee passed by value.
- Unsure:
  - In the first Attributes call the font slot receives the `PTR__OBJC_CLASS___UIColor` pointer (`self`), which looks like a decompiler artifact. The true font argument is not clear.
  - Which of the two attributes sets is title vs subtitle is inferred from the init argument order.

## 0x1002a5cb4 thunk: initWithFrame: (FUN_1002a5cb4, unnamed; used by RouteButtonWorkaround and loadView.View)

- Does: Super-init thunk. Calls `initWithFrame:` on the superclass with the passed metadata and frame.
- Fields r/w: none.
- Calls out: `_objc_msgSendSuper2("initWithFrame:")`.
- Values: none.

## 0x1002a5d48 thunk: initWithCoder: (FUN_1002a5d48, returns ID; used by RouteButtonWorkaround and loadView.View)

- Does: Super-init thunk. Calls `initWithCoder:` on the superclass.
- Fields r/w: none.
- Calls out: `_objc_msgSendSuper2("initWithCoder:")`.
- Values: none.

## 0x1002a6798 BottomPlayerViewController::interaction:didChangeWithContext: (FUN_1002a6798)

- Does: Spring-loaded-interaction state handler. Reads a state integer from the context (`objc_stub::state`) and sets the view background color or runs a "blink" animation on `view.layer`.
- Fields r/w: reads `view` (via `objc_stub::view`) and `view.layer`. No ivar writes in this function.
- Calls out:
  - `objc_stub::state`, `objc_stub::view`, `objc_stub::setBackgroundColor:`, `objc_stub::clearColor`, `objc_stub::CGColor`
  - `objc_stub::animationWithKeyPath:` on `CABasicAnimation`, `objc_stub::setDuration:`, `objc_stub::addAnimation:forKey:`, `objc_stub::layer`
  - Unnamed ObjC/CA helpers: `objc_stub::FUN_101028440`, `objc_stub::FUN_10102c260`, `objc_stub::FUN_1010267a0`, `objc_stub::FUN_10102aa40`, `objc_stub::FUN_10102a9e0`
  - `_$sSS10FoundationE19_bridgeToObjectiveCSo8NSStringCyF` (String to NSString) x2
  - `DAT_10142daf0` / `FUN_1002a0f60` (once), `DAT_1014d2760` (a global UIColor)
- Values:
  - State mapping (inferred from code): 0 = clear background; 1 = set background to global color `DAT_1014d2760`; 2 = blink animation; 3 = clear background; other values return unchanged (no-op).
  - Animation keyPath = "backgroundColor" (15 chars)
  - Animation duration = 0.1 s (0x3fb999999999999a)
  - Animation fromValue color = `UIColor.clearColor.CGColor`
  - FUN_10102aa40 receives 2.0 as a float (0x40000000) (inferred: repeatCount or similar)
  - FUN_1010267a0 receives 1, FUN_10102a9e0 receives 1 (meaning unclear)
  - Layer animation key = "blink" (5 chars)
  - FUN_101028440 receives 0
- Unsure:
  - Enum case names are not in the code; state meanings are inferred.
  - The animation object is reassigned in the decompile, so `addAnimation:forKey:` shows `0` as the animation argument. The blink add call may be mis-read.
  - The `FUN_10102xxxx` helper names are not identified.

## 0x1002a7014 BottomPlayerViewController::contextMenuInteraction:willPerformPreviewActionForMenuWithConfiguration:animator: (FUN_1002a7014, void)

- Does: Preview-action handler. Gets a value through FUN_1002a5574. If that value is nil it just calls the animator helper with nil. Otherwise it wraps a closure in a block and passes the block to the animator (inferred: an `addCompletion`-style call).
- Fields r/w: none directly.
- Calls out: FUN_1002a5574, FUN_100068cb4, FUN_10000803c, FUN_100008748, FUN_1000f5e60, FUN_1002a7c8c (closure function), FUN_10005604c (block helper), `objc_stub::FUN_101016b00`, `objc_stub::FUN_10102a300`, `__Block_copy`, `__Block_release`, `_swift_allocObject`, `_swift_release_x22`.
- Values:
  - Block flags = 0x42000000 (BLOCK_HAS_COPY_DISPOSE | BLOCK_HAS_SIGNATURE, inferred from bit pattern)
  - Closure context: 0x40 bytes
- Unsure:
  - Which ObjC method `FUN_101016b00` and `FUN_10102a300` are is not shown.
  - Block layout slots (invoke vs closure fn) are ambiguous in this decompile; the invoke for the block may be FUN_10005604c rather than FUN_1002a7c8c.

## 0x1002a7148 BottomPlayerViewController::contextMenuInteraction:configurationForMenuAtLocation: (FUN_1002a7148, returns ID)

- Does: Builds a UIContextMenuConfiguration for a long press at a location. Returns nil early in several cases: no view, no hit view of the excluded class, no `nowPlaying`, no playing item, no metadata object. Otherwise it creates a PlaybackContext (controller, intent, playActivityData, issuer) and an ActionMenuBuilder menu, then returns a configuration built from two blocks.
- Fields r/w: r `view`; r `nowPlaying`; r `nowPlaying.tracklist` (`objc_stub::tracklist`); r `playingItem`, `metadataObject`, `innermostModelObject`. No direct ivar writes.
- Calls out:
  - `objc_stub::view`, `objc_stub::FUN_10101d0a0` (hit test at location, inferred), `FUN_10003949c` (class lookup for cast, excluded type inferred)
  - `objc_stub::tracklist`, `objc_stub::playingItem`, `objc_stub::metadataObject`, `objc_stub::innermostModelObject`
  - `MusicKitInternal.GenericItem.init(MPModelObject)` (`...GenericItemO01_abC12_MediaPlayer...cfC`)
  - `MusicCore.MetricsEvent.Page` metadata, `MusicCore.PlaybackIntentDescriptor.DescriptorType` metadata
  - `MusicCore.ActionMenuBuilder.menu(excluding:includeUnsupported:)` (`...ActionMenuBuilderV02uiD09excluding18includeUnsupported...`)
  - `MusicCore.Actions.PlaybackContext.init(controller:intent:playActivityData:issuer:)`
  - `MusicCore.ItemState` observer helper `FUN_1001c7fdc`; `FUN_100112ac4` (inferred: intent setup)
  - `UITraitEnvironment.playActivityData` getter (`...UITraitEnvironmentP9MusicCore...playActivityDataAC04...vg`)
  - `_swift_dynamicCast`, `_swift_dynamicCastClass`, `_swift_once` (`DAT_101430cf0` with `FUN_10000944c`)
  - `__Block_copy` x2, `__Block_release` x2
  - `objc_stub::FUN_1010192a0(UIContextMenuConfiguration class, nil, previewBlock, actionBlock)` (inferred: `configurationWithIdentifier:previewProvider:actionProvider:`)
  - Block invokes: FUN_100909710 (block 1, context captures self and a closure), FUN_100909758 (block 2, captures the built menu)
  - Swift closure fns: FUN_1002a7b98, FUN_1002a7c8c
  - `__s9MusicCore10NowPlayingO13TrackMetadataV14underlyingItem...` symbol is assigned to a local, but used as a label (decompiler artifact, unsure)
- Values:
  - Block flags = 0x42000000 (inferred, as above)
  - Early return value: 0 (nil)
- Unsure:
  - The returned configuration is inferred to be a UIContextMenuConfiguration with a preview and an action provider.
  - Which of FUN_100909710 and FUN_100909758 is preview vs action is not clear.
  - `FUN_10101d0a0` is inferred to be a hit-test; the excluded class (FUN_10003949c) is not named.
  - The `NowPlaying` item state and Combine `observers` label is attached to `FUN_1001c7fdc` by the decompiler, so the call is not clear.

## 0x10006c40c _$s11MusicCoreUI2HIO9SizeClassO6margin...vg (SizeClass.margin getter)

- Does: Returns a CGFloat from a lookup table indexed by the SizeClass raw byte (`DAT_101144550 + (sizeClass & 0xff) * 8`).
- Fields r/w: none.
- Values: table contents are not in this file.
- Unsure: enum case order is not in the file.

## 0x100005760 FUN_100005760 (unnamed, lazy type metadata accessor)

- Does: Resolves a Swift type metadata by mangled name in context (`_swift_getTypeByMangledNameInContext2`) and caches it in the first argument. Used by most of the functions above.
- Fields r/w: writes `*param_1` (cache), only if it is zero or has low bit set.
- Calls out: `_swift_getTypeByMangledNameInContext2`.
- Values: none.

## 0x100005e48 FUN_100005e48 (unnamed, lazy ObjC class metadata accessor)

- Does: If `*param_2` is zero, stores `_swift_getObjCClassMetadata(*param_3)` into it.
- Fields r/w: writes `*param_2` (lazy cache) once.
- Calls out: `_swift_getObjCClassMetadata`, `_objc_opt_self`.
- Values: none.

## 0x100d073fc FUN_100d073fc (unnamed, static once-guarded getter)

- Does: Once-guarded read of an 8-byte static value. Runs `_swift_once` if the token is not -1, then returns `*param_2`.
- Fields r/w: reads `*param_2`; once token `*param_1`.
- Calls out: `_swift_once`.
- Values: none in this function. Callers are `BottomPlayer` static getters (buttonSpacing, contentHorizontalPadding, Ornament.overlappingHeight), per the header.
- Unsure: the static's actual value is not visible here (inferred: CGFloat).

## 0x100d0a174 FUN_100d0a174 (unnamed, lazy witness table for SwiftUI.DynamicTypeSize)

- Does: Lazily fetches a witness table for `SwiftUI.DynamicTypeSize` (metadata `FUN_...DynamicTypeSizeOMa(0xff)`) and caches it in `DAT_101460bd0`.
- Fields r/w: writes `DAT_101460bd0` once.
- Calls out: `__s7SwiftUI15DynamicTypeSizeOMa`, `_swift_getWitnessTable`.
- Values: 0xff passed to the metadata accessor.

## 0x100033484 BottomPlayerViewController.updateControls (unnamed FUN_100033484, returns Bool-like ulong)

- Does: Layout/state update for the shuffle, repeat and route controls. Hides shuffle/repeat when `contentMode < 2`; otherwise sets their types and enabled states from the tracklist and shows/hides them by view width. Then, if the MediaRemote feature flag is on, makes sure `routeButton` is a subview of `view`.
- Fields r/w:
  - r `contentMode` (byte)
  - r `shuffleButton`, `repeatButton`, `nowPlaying`, `routeButton`
  - w `NowPlayingShuffleButton.shuffleType` (instance field `_TtC5Music23NowPlayingShuffleButton::shuffleType`); FUN_10003a02c on change
  - w `NowPlayingRepeatButton.repeatType` (static `_TtC5Music22NowPlayingRepeatButton::repeatType`); FUN_10003a3b8 on change
- Calls out:
  - `objc_stub::setAlpha:`, `objc_stub::tracklist`, `objc_stub::view`, `objc_stub::bounds`, `_CGRectGetWidth`
  - `objc_stub::shuffleType`, `objc_stub::repeatType`, `objc_stub::shuffleCommand`, `objc_stub::repeatCommand`, `objc_stub::setEnabled:`
  - `objc_stub::superview`, `objc_stub::addSubview:`
  - `FUN_1000394d8`; `__s12FeatureFlags0aB3KeyP14MusicUtilitiesE9isEnabledSbvg` on `MusicUtilities.Feature.MediaRemoteON`
  - `_swift_unknownObjectRelease`
  - `FUN_10003a02c`, `FUN_10003a3b8`
- Values:
  - Alpha when `contentMode < 2`: 0.0 for shuffle and repeat
  - Alpha otherwise: 1.0 (0x3ff0000000000000) if view width > 594.0, else 0.0; same alpha applied to both buttons
  - Feature gate: `MediaRemoteON`; returns false (0) when disabled
- Unsure:
  - The `setEnabled:` receiver for the repeat command is lost in the decompile (receiver arg is 0), so it is not clear which button it applies to.
  - The `FUN_1000394d8` helper is not identified.
  - `contentMode` enum cases beyond 0/1/2+ are not named here.

## Summary

- Classes covered: BottomPlayerViewController (init, init(coder:), title stack view lazy getter, interaction handler, context-menu config and preview, updateControls); route-button and loadView.View thunks (initWithFrame:, initWithCoder:); NowPlayingShuffleButton and NowPlayingRepeatButton state writes; SizeClass and DynamicTypeSize helpers; lazy metadata accessors.
- Flows seen:
  1. Construction: `init` sets every stored property to a default, builds the two buttons and the transport controller, calls super init, and sets the playActivityData trait. `init(coder:)` skips super and traps.
  2. Context menu: `configurationForMenuAtLocation:` checks `nowPlaying`, its tracklist and playing item, builds a PlaybackContext and ActionMenuBuilder menu, and returns a UIContextMenuConfiguration. `willPerformPreviewAction` runs a closure through the animator.
  3. Spring-loaded state: `interaction:didChangeWithContext:` maps a state integer to a background color, clear, or a 0.1 s "blink" animation.
  4. Layout: `updateControls` hides shuffle/repeat when `contentMode < 2`, and otherwise shows them only when the view width is over 594.0.
- Most important addresses:
  1. 0x1002a10b0 BottomPlayerViewController::init (field defaults, super init, playActivityData)
  2. 0x1002a6118 BottomPlayerViewController::init(coder:) (fatal path, no super init)
  3. 0x1002a7148 contextMenuInteraction:configurationForMenuAtLocation: (menu build)
  4. 0x1002a6798 interaction:didChangeWithContext: (state to color/blink, 0.1 s)
  5. 0x100033484 updateControls (594.0 width threshold, MediaRemoteON gate)
  6. 0x10003d63c nowPlayingItemStackView lazy getter (marquee 8/32/40, isEnabled=1)
