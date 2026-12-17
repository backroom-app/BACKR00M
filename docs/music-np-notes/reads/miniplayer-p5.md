# miniplayer-p5 (Ghidra decompile, Music.app iOS 27.0.1)

Source: /home/user/ghidra-out/batches/small/miniplayer-p5.c (1984 lines, read in full).
Notes are limited to what the decompiled C shows. Class names come from the file headers or from `_TtC5Music<Class>::field` symbols; where a class is only implied by field names it is marked inferred.

## 0x10005ae8c BottomPlayerViewController::(unnamed, FUN_10005ae8c) (class inferred from field symbols)

- Does: Refreshes the route/AirPlay UI in the bottom player. It hides `routeLabel` when there is no now-playing route, and otherwise pushes the route into `routeButton` (behind a feature flag) and `routeLabel`, then decides whether `routeLabel` is shown based on device-route state, text, accessibility text size and SharePlay participant count.
- Fields r: `nowPlayingPath`, `routeLabel`, `routeButton`, `sharePlayTogetherSession`, `sharedListeningParticipantsCount`.
- Fields w: none directly. Writes UI state through `routeLabel` / `routeButton`.
- Calls out:
  - `objc_stub::route` (on `nowPlayingPath`), `objc_stub::setHidden:`, `objc_stub::setRoute:`, `objc_stub::text`, `objc_stub::isDeviceRoute`, `objc_stub::isAirPlayingToDevice`, `objc_stub::traitCollection`, `objc_stub::preferredContentSizeCategory`.
  - `__s12FeatureFlags0aB3KeyP14MusicUtilitiesE9isEnabledSbvg` with `MusicUtilities.Feature.MediaRemoteON`. Gates the `routeButton.setRoute:` call.
  - `__sSo21UIContentSizeCategorya5UIKitE015isAccessibilityC0Sbvg` (UIContentSizeCategory.isAccessibilityCategory).
  - `__sSS10FoundationE36_unconditionallyBridgeFromObjectiveC...` (NSString to String bridge of `text`).
  - Vtable slot +0x268 on the `sharePlayTogetherSession` object, called with arg 0. Returns a Bool, and is treated as "session active" (inferred).
  - FUN_1000394d8, FUN_10005a884, FUN_10005866c (unnamed; called before/after the body, not examined).
- Values:
  - `setHidden:` argument is `1` (hidden) on the no-route path and on the device-route-without-AirPlay path.
  - Shown-vs-hidden result: `0 < sharedListeningParticipantsCount` (hidden = 0 when SharePlay participant count is 0 or less) when SharePlay is active and text is non-empty and not accessibility category. Otherwise hidden = 1.
  - Feature flag: `MusicUtilities.Feature.MediaRemoteON`.
- Unsure:
  - Exact meaning of the `FUN_10005a884` and `FUN_10005866c` calls (likely layout or update hooks, not read).
  - Whether `IVar4` passed to `setRoute:` on the label is the route object from `nowPlayingPath` (inferred).
  - Stated class is inferred from field symbols; no header names it.

## 0x10007b65c MotionArtworkManager::window (didSet/setter) (class inferred from field symbols)

- Does: Setter for the `window` weak reference. If the window changes, it re-runs two helpers (FUN_1002cb5cc, FUN_1002ce700), clears the old `windowSceneDidUpdateEffectiveGeometryObserver`, and (if the new window has a `windowScene`) installs a new NotificationObserver on that scene.
- Fields r: `window` (weak), `windowSceneDidUpdateEffectiveGeometryObserver`.
- Fields w: `window` (weak assign), `windowSceneDidUpdateEffectiveGeometryObserver` (set to nil, then to new observer).
- Calls out:
  - `_swift_unknownObjectWeakLoadStrong`, `_swift_unknownObjectWeakAssign`, `_swift_weakInit`, `_swift_allocObject`, `_swift_once`, `_swift_release_x8`, `_swift_release_x1`.
  - `objc_stub::windowScene`.
  - `__s14MusicUtilities20NotificationObserverC4name6object20dispatchOnMainThread09usesLocalC6Center7handler...` (NotificationObserver init with name, object, dispatchOnMainThread, usesLocalCenter, handler).
  - FUN_1002cb5cc, FUN_1002ce700 (unnamed; called on every window change).
  - FUN_1002d3328 (handler passed to the observer; unnamed). FUN_100042830 (once-initializer for DAT_101446210).
- Values:
  - NotificationObserver `dispatchOnMainThread` = 1 (true); `usesLocalCenter` = 1 (true).
  - Early return 0 when the new window equals the currently stored weak window, or when both are nil.
- Unsure:
  - The NotificationName passed to the observer is not visible in the decompile (argument is an unnamed `NSNotificationName`), so the notification is not identified.
  - The first-run `windowScene`-per-window observer semantics (inferred: "didUpdateEffectiveGeometry" style).

## 0x10007093c _$s9MusicCore16PlayActivityDataV12defaultValueACvau (static accessor)

- Does: Lazy accessor for the static `PlayActivityData.defaultValue`. Runs a once-initializer on first call and returns the static storage address.
- Calls out: `_swift_once` with FUN_100b396b8 as initializer.
- Values: none.
- Unsure: none.

## 0x1002cc2a8 MotionArtworkManager::init (unnamed, FUN_1002cc2a8) (class inferred)

- Does: Constructs the MotionArtworkManager instance state and wires Combine pipelines and observers. Initializes `@Published` properties with defaults, creates a metadata service, sets up combineLatest/removeDuplicates/map/sink chains over the published values, installs two NotificationObservers (didActivate and didEnterBackground handlers), and logs the initial `activeNowPlayingInfoCenterFlavors` at default log level.
- Fields r: `metadataService` (for `_queueMetadata` access), `_motionDataClients`.
- Fields w:
  - `_currentNowPlayingMotionData` (initial value from a default `nil`/empty), `_availableNowPlayingMotionData` (initial value from FUN_1000efc3c).
  - `allowNowPlayingTallMotionArtwork` = 0 (false).
  - `metadataService` = result of FUN_100618788(2, 0xc).
  - `_supportedNowPlayingArtworkFlavors` (initial = empty array storage).
  - `_motionDataClients` (initial = empty set singleton).
  - `_activeNowPlayingInfoCenterFlavors` (initial from FUN_1002d255c).
  - `_isInForeground` (initial = false).
  - `___lazy_storage___nowPlayingInfoCenterPublisher` = 0 (nil).
  - `cachedMotionData` (initial = FUN_1000f0e28 of empty array).
  - `window` weak = nil (`_swift_unknownObjectWeakInit`).
  - `cancellables` (initial = empty set).
  - `didActivateObserver` = nil, `didEnterBackgroundObserver` = nil, `windowSceneDidUpdateEffectiveGeometryObserver` = nil, `nowPlayingInfoCenterMotionDataObservationTask` = nil.
  - Observers: `didActivateObserver` and `didEnterBackgroundObserver` are each replaced with a new NotificationObserver (handlers FUN_1002d3410 and FUN_1002d3430; dispatchOnMainThread = 1, usesLocalCenter = 1).
- Calls out:
  - Combine: `Published` init (`initialValue`, `projectedValue`, `_enclosingInstance` key paths), `Publishers.Map`, `Publishers.RemoveDuplicates`, `Publishers.CombineLatest3` and `CombineLatest4`, `AnyCancellable.store(in:)`, `Publisher.sink(receiveValue:)`.
  - Handlers and helpers (unnamed): FUN_1002cda9c, FUN_1002ce264 (map closures), FUN_1000600e0 and FUN_1002d33d8 (sink closures), FUN_100060818 and FUN_1002d33d0 (weak-context closures), FUN_1002cb5cc (called twice), FUN_1000608a8 and FUN_100618788 (metadata service construction), FUN_1002d1684 (once-init for logger).
  - Logging: `os.Logger` via FUN_100005f84 (category `MusicCore.NowPlaying.motion`), `os_log_type_enabled`, `__os_log_impl` with format `"Initial activeNowPlayingInfoCenterFlavors: %s"`.
  - `swift_getKeyPath`, `swift_beginAccess` / `swift_endAccess` around `projectedValue` reads of `_queueMetadata` on `MotionArtworkMetadataService`.
- Values:
  - `allowNowPlayingTallMotionArtwork` = false.
  - Logger type word `0x8200102` (os_log header bytes, inferred).
  - Metadata service constructor args `(2, 0xc)`.
  - Allocation sizes: 0x18, 0x20, 0x40, 0x48-range (metadata/observer boxes; inferred).
  - Access kind `0x21` for `swift_beginAccess` (inferred: modify access).
- Unsure:
  - Exact mapping of each Combine pipeline to the published properties (listed in calls order, not fully traced).
  - Which two NotificationNames the didActivate/didEnterBackground observers watch (not in decompile).
  - The `0xd000000000000023` string literal (35 bytes, addr 0x800000010107b980) passed to `appending` (Swift `String.append`) is not decoded in this file; it appears only on the logging branch.

## 0x10004f5f0 (unnamed, FUN_10004f5f0)

- Does: Conditional release helper. If the high nibble of the second argument is less than 0xf (heap bridge-object case), it releases via FUN_1000554e8; otherwise no-op.
- Calls out: FUN_1000554e8.
- Values: 0xf (small-object discriminator check).
- Unsure: none.

## 0x10004d9c4 (unnamed, FUN_10004d9c4)

- Does: Same as FUN_10004f5f0 but calls FUN_100057d58 for the conditional release.
- Calls out: FUN_100057d58.
- Values: 0xf (same discriminator check).
- Unsure: none.

## 0x1002d178c (unnamed, FUN_1002d178c)

- Does: Lazy metadata init. If `DAT_10142e968` is zero, calls `_swift_getSingletonMetadata` with a class descriptor.
- Calls out: `_swift_getSingletonMetadata`, class descriptor at `TargetClassDescriptor_1011868a0`.
- Values: none.
- Unsure: none.

## 0x100070b38 _$s9MusicCore16PlayActivityDataV9appending_014recommendation...

- Does: `PlayActivityData.appending(_:recommendation:)`. Appends a (feature name, recommendation data) pair to an array, growing it when needed. When the feature name is nil, it returns the existing array unchanged.
- Fields: operates on the array arguments (no class fields visible).
- Calls out: `_swift_bridgeObjectRetain`, `_swift_bridgeObjectRelease`, `_swift_isUniquelyReferenced_nonNull_native`, FUN_100070c84 (array grow / reserve), FUN_10004f5f0, FUN_10004d9c4.
- Values: element stride 16 bytes (two words per element).
- Unsure: The meaning of the two `FUN_10004f5f0`/`FUN_10004d9c4` releases on the recommendation Data (inferred bridgeObject release).

## 0x100070d90 _$s5UIKit15UIMutableTraitsP9MusicCoreE16playActivityDataAD04PlaygH0Vvs (UIMutableTraits setter)

- Does: Setter for `UIMutableTraits.playActivityData`. Stores the value through the UITraitCollection-style key-value subscript setter.
- Calls out: FUN_100070e44 (trait key/definition getter), `_$s5UIKit15UIMutableTraitsPy5ValueQyd__qd__mcAA17UITraitDefinitionRd__luisTj` (UITraitDefinition subscript setter).
- Values: none.
- Unsure: FUN_100070e44 not examined.

## 0x100068cb4 (unnamed, FUN_100068cb4)

- Does: Copies a 40-byte value (five words) from the first pointer to the second. Used as a value-witness copy for the PlaybackContext-sized struct.
- Calls out: none.
- Values: none.
- Unsure: Which struct it copies is inferred from call sites (FUN_1002a5574, FUN_1001c7fdc, FUN_100a8ff14 use it on 40-byte existential-like values).

## 0x10000803c (unnamed, FUN_10000803c)

- Does: Copies an existential-style box: writes the type metadata from `param_1+0x18` into `param_2+0x18`, copies the word at `+0x20`, then calls the type's `initializeWithCopy` value witness.
- Calls out: value witness via `*(metadata - 8)` (initializeWithCopy), the stored metadata pointer.
- Values: none.
- Unsure: Exact existential shape (inferred from `+0x18` metadata and `+0x20` witness slots).

## 0x1002a5574 (unnamed, FUN_1002a5574)

- Does: Looks up the now-playing song's album and section metadata through the view hierarchy (view, window, windowScene, nowPlaying, tracklist, playingItem, metadataObject, innermostModelObject) and builds a 40-byte result from them. Returns that result through `param_1`, or zeroes `param_1` when the lookup fails.
- Fields r: `BottomPlayerViewController::nowPlaying` (via `unaff_x20` self).
- Fields w: none.
- Calls out:
  - `objc_stub::view`, `objc_stub::window`, `objc_stub::windowScene`, `objc_stub::tracklist`, `objc_stub::playingItem`, `objc_stub::metadataObject`, `objc_stub::innermostModelObject`, `objc_stub::album`, `objc_stub::sectionAtIndex:`, `objc_stub::FUN_1010208e0`, `objc_stub::FUN_101023240`.
  - `_swift_dynamicCastObjCClass` to `OBJC_CLASS___MPModelSong`.
  - `Foundation.IndexPath` bridge from `NSIndexPath`, `IndexPath.section` getter.
  - FUN_1004ba320 (builds result from album, section, and metadata), FUN_100068cb4, FUN_1000f5e60 (release), `__s10Foundation9IndexPathVMa` (metadata).
- Values: none.
- Unsure:
  - Semantics of FUN_1004ba320 and objc_stub::FUN_1010208e0 / FUN_101023240 (not examined).
  - Whether `sectionAtIndex:` is on a collection view (inferred from name).

## 0x10069a36c (unnamed, FUN_10069a36c)

- Does: Thunk. Calls FUN_10069b290 with FUN_100859000.
- Calls out: FUN_10069b290, FUN_100859000.
- Values: none.
- Unsure: none.

## 0x10007ec2c _$s9MusicCore12MetricsEventV4PageVMa (metadata accessor)

- Does: Metadata accessor for `MetricsEvent.Page`. Calls the generic metadata helper with the type descriptor.
- Calls out: FUN_1000057d4, `DAT_101454dd8`, `__s9MusicCore12MetricsEventV4PageVMn`.
- Values: none.
- Unsure: none.

## 0x1001c7fdc (unnamed, FUN_1001c7fdc) (no class header; inferred playback-action builder)

- Does: Builds the playback action for the Now Playing / miniplayer play path. It reads the current generic item from the tracklist (`MPCPlayerResponseTracklist.playingGenericItem`), gathers group-activity state, builds a `MetricsReportingContext` and `PlaybackContext` (controller, intent, playActivityData, issuer), builds a `PresentationSource` for a view controller, and assembles a `UIMenu`-style action with a UUID id via `ActionMenuBuilder.init(id:debugDescription:action:)`. Returns the result via `param_1` (two words plus tag, zeroed on the empty path).
- Fields r: `GroupActivitiesManager.shared` state (`hasJoined`, `participantsCount`, `maxParticipantsCount`), `UIApplication.shared`, `traitCollection` of `self`.
- Fields w: none on self; writes into local output structs.
- Calls out:
  - Foundation: `UUID()`, `UUID.uuidString`.
  - MusicKit/MediaPlaybackCore: `MPCPlayerResponseTracklist.playingGenericItem`, `GenericItem` inner utilities.
  - `GroupActivitiesManager.hasJoined` and `participantsCount`; `_swift_beginAccess` on `maxParticipantsCount`.
  - `MetricsReportingController.shared`, `objc_stub::sharedApplication`, FUN_100304bec (current scene/view controller, conformed to `ActionsObserver` protocol via `_swift_conformsToProtocol2`).
  - `Actions.PlaybackContext.init(controller:intent:playActivityData:issuer:)` (FUN_1001c7fdc calls `__s9MusicCore7ActionsO15PlaybackContextV10controller6intent...`).
  - `PresentationSource.init(viewController:position:)`.
  - `ActionMenuBuilder.init(id:debugDescription:action:)` with callback FUN_1001145c0.
  - Combine-ish: `Player.CommandIssuer.Identity.combining(...)` via `__s9MusicCore6PlayerC13CommandIssuerPAaC0dE8IdentityVRszrlE9combiningy...`.
  - `String.reflecting`, `String.describing`, `String.append`, `Array` appends (`FUN_100063000`, `FUN_100858788`).
  - Object wrappers: `_swift_allocBox`, `_swift_allocObject`, `_swift_unknownObjectWeakInit`, `_swift_dynamicCast`.
  - Helpers (unnamed): FUN_100112964, FUN_100112a20, FUN_100112a70, FUN_100112ac4, FUN_100112b48, FUN_100112ba0, FUN_100114864, FUN_1001cfb90, FUN_1001cfc00, FUN_1001ceaf4, FUN_1001d101c, FUN_1001c9570, FUN_100930f74, FUN_1004c80d8, FUN_1001145c0, FUN_1001ce6a0.
- Values:
  - `MetricsEvent.Page` fields: `puVar32[1] = 6` and `puVar32[0] = 0` (inferred page/event tag).
  - Box size `0x48`, initialized with words `(1, 2)` (refcount/tag, inferred).
  - `PresentationSource` position: `local_a0[5] = 0xff` (inferred as nil Optional tag).
  - Literal `"ContextMenu"` (bytes `0x4d747865746e6f43`, `0xeb00000000756e65`; 11 characters, small string), used as the Identity label passed to `combining`.
  - Closure allocation `0x70` bytes, with fields `(4, 2)` (inferred).
  - Boolean `hasJoined` stored as `bVar7 & 1`.
- Unsure:
  - Full data flow of the large numbered local variables and the `FUN_1001c9570` / `FUN_1001ceaf4` results (not traced).
  - The 35-byte string literal `0xd000000000000023` (addr `0x800000010107b980`) appended on the `local_290` path; contents not decodable here.
  - Whether FUN_1001145c0 is the `ActionMenuBuilder` action handler (inferred from call position).

## 0x100a90194 _$s9MusicCore7ActionsO15PlaybackContextVMa (metadata accessor)

- Does: Singleton metadata accessor for `Actions.PlaybackContext`.
- Calls out: `_swift_getSingletonMetadata`, `__s9MusicCore7ActionsO15PlaybackContextVMn`.
- Values: none.
- Unsure: none.

## 0x100c28c48 _$s9MusicCore24PlaybackIntentDescriptorV0D4TypeOMa (metadata accessor)

- Does: Metadata accessor for `PlaybackIntentDescriptor.Type` (enum).
- Calls out: FUN_1000057d4, `DAT_101458588`, `__s9MusicCore24PlaybackIntentDescriptorV0D4TypeOMn`.
- Values: none.
- Unsure: none.

## 0x100b39dc0 _$sSo18UITraitEnvironmentP9MusicCoreE16playActivityDataAC04PlayfG0Vvg (UITraitEnvironment getter)

- Does: Returns `playActivityData` for a UITraitEnvironment by reading `traitCollection` of `self` and subscripting it with the `PlayActivityData` key.
- Calls out: `objc_stub::traitCollection`, FUN_100070e44, `_$sSo17UITraitCollectionC5UIKitEy5ValueQzxmcAC0A10DefinitionRzluig` (UITraitCollection subscript getter).
- Values: none.
- Unsure: none.

## 0x10002b6f8 (unnamed, FUN_10002b6f8)

- Does: Destroy-and-return thunk for a String value. Calls the String type's value witness destroy, then returns its argument.
- Calls out: String metadata `PTR___sSSN_10139a9e0` value witness (destroy).
- Values: none.
- Unsure: none.

## 0x100a7be14 _$s9MusicCore17ActionMenuBuilderV02uiD09excluding18includeUnsupported...

- Does: `ActionMenuBuilder.uiMenu(excluding:includeUnsupported:)`. Builds the `ActionMenu`'s elements, converts each to UIKit elements, drops nil entries, and wraps the non-empty list in a `UIMenu`. Returns nil when no elements remain.
- Calls out:
  - `ActionMenuBuilder.menu(excluding:includeUnsupported:)`, `ActionMenu.elements(excluding:includeUnsupported:)`, `MenuType.title` (getter), `MenuType.image` (getter, UIImage).
  - `UIMenu.init(title:subtitle:image:preferredImageVisibility:identifier:options:preferredElementSize:children:)` via `OBJC_CLASS___UIMenu`.
  - Array helpers: `_makeUniqueAndReserveCapacityIfNotUnique`, `_createNewBuffer`, `_appendElementAssumeUniqueAndCapacity`, `_reserveCapacityAssumingUniqueBuffer`, `_endMutation`, `_CocoaArrayWrapper.endIndex`.
  - FUN_100a7c124 (per-element conversion).
- Values:
  - Loop skips elements whose stored pointer is 0.
  - `preferredElementSize`: `1` when the element count is at least 2 AND the first element's `MenuType` raw value equals 1; otherwise `2` (inferred mapping to `UIMenu.ElementSize`).
  - `options` flag: true when the first element's `MenuType` raw value is neither 9 (`\t`) nor 0x0b nor 0x0c (decoded from `cVar3 != '\t' && (byte)(cVar3 - 0xd) < 0xfe`).
  - Returns `0` (nil) when the non-nil element count is 0.
- Unsure:
  - Mapping of the `MenuType` raw values to meaning (only the numbers 1, 9, 11, 12 appear).
  - Which UIMenu argument slot each literal `0` maps to (subtitle vs preferredImageVisibility vs identifier; inferred from the argument order).

## 0x100a8ff14 _$s9MusicCore7ActionsO15PlaybackContextV10controller6intent16playActivityData6issuer... (PlaybackContext.init)

- Does: `Actions.PlaybackContext.init(controller:intent:playActivityData:issuer:)`. Stores the controller, the intent enum, the playActivityData and the issuer. Then, for a non-nil intent, pushes the feature name and recommendation data onto the underlying MPC playback intent object.
- Fields w (self): `controller` (word 0), intent enum (at field offset `iVar4`), `playActivityData` (two-word struct at `+0x18`, stored from the `param_4..6` triple), issuer existential (at `+0x1c`), and the per-field tag bytes.
- Calls out:
  - FUN_1001d101c (copy of intent enum), FUN_10021bb6c, FUN_1003556f0 (retain/release helpers for the PlayActivityData fields), `__s9MusicCore24PlaybackIntentDescriptorV0D4TypeOMa`, `__s9MusicCore7ActionsO15PlaybackContextVMa`.
  - `_swift_getEnumCaseMultiPayload`.
  - `__s35_MusicKitInternal_MediaPlaybackCore0aE16IntentDescriptorV08playbackG0So011MPCPlaybackG0Cvg` (intent descriptor's `playback` getter, returns MPCPlaybackIntent-type object).
  - `__s9MusicCore16PlayActivityDataV11featureNameSSvg` (getter for `featureName`).
  - `__sSS10FoundationE19_bridgeToObjectiveCSo8NSStringCyF` (String to NSString).
  - `__s10Foundation4DataV19_bridgeToObjectiveCSo6NSDataCyF` (Data to NSData).
  - `objc_stub::setPlayActivityFeatureName:` and `objc_stub::setPlayActivityRecommendationData:` on the playback intent object.
- Values:
  - Enum tag `1` checked for both the intent descriptor (`iVar4 == 1`) and the multi-payload case (`== 1`, selects `playback` getter).
  - Recommendation data is passed as nil when its discriminator nibble is 0xf or higher (`param_6 >> 0x3c < 0xf` check) and as NSData otherwise.
- Unsure:
  - Which MPC object type the `playback` getter returns (inferred: MPCPlaybackIntent).
  - Exact meaning of the `FUN_1003556f0` / `FUN_10021bb6c` helpers on the playActivityData fields.

## Summary

Classes covered:
- BottomPlayerViewController (inferred from field symbols): route/AirPlay label and button update, one function (0x10005ae8c), plus a related tracklist/album lookup (0x1002a5574).
- MotionArtworkManager (inferred): window observer setter (0x10007b65c) and init with Combine wiring (0x1002cc2a8).
- PlayActivityData, UIMutableTraits, UITraitEnvironment: static accessor, append, trait getter and setter.
- Actions.PlaybackContext, PlaybackIntentDescriptor, ActionMenuBuilder: play action construction (0x1001c7fdc), PlaybackContext.init (0x100a8ff14), uiMenu builder (0x100a7be14).
- Many unnamed FUN_ helpers and metadata accessors, mostly thunks.

Flows seen:
1. Bottom-player route UI: `nowPlayingPath` -> `route` -> `routeButton` (flag-gated) and `routeLabel` setRoute, then hidden decision from device-route/AirPlay state, text, accessibility category and SharePlay participant count (0x10005ae8c).
2. MotionArtworkManager setup: window weak-ref setter installs a NotificationObserver on `windowScene` (0x10007b65c). The init (0x1002cc2a8) sets default `@Published` values, creates the metadata service, wires Combine pipelines, installs didActivate/didEnterBackground observers, and logs initial `activeNowPlayingInfoCenterFlavors`.
3. Play action: current generic item from tracklist, GroupActivities state, MetricsReportingContext and PlaybackContext build, PresentationSource, ActionMenuBuilder action with UUID id (0x1001c7fdc). PlaybackContext.init forwards featureName and recommendation Data to the MPC intent (0x100a8ff14). ActionMenuBuilder.uiMenu wraps elements in a UIMenu (0x100a7be14).

Most important addresses:
- 0x10005ae8c: route/AirPlay label and button state (BottomPlayerViewController).
- 0x10007b65c: MotionArtworkManager window setter and windowScene observer.
- 0x1002cc2a8: MotionArtworkManager init, Combine wiring, initial flavor log.
- 0x1001c7fdc: playback action construction (largest function; uses GroupActivities and MetricsReportingContext).
- 0x100a8ff14: PlaybackContext.init and featureName / recommendation-data forwarding.
- 0x100a7be14: ActionMenuBuilder.uiMenu (UIMenu construction and option flags).
