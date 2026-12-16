# other-2

Source: /home/user/ghidra-out/batches/other-2.c (5137 lines, read in full). 82 functions. No CarPlay (MCD*, CPUI*, Car*) functions appear in this batch.

## 0x1000129d8 FUN_1000129d8
- Does: Builds a Swift value from a string-like pair (param_2) via FUN_10000dbf8, then either retains and appends it into the array at *param_3 or copies a 0x20-byte element into it; releases its temp via FUN_100008748.
- Fields: none.
- Calls out: FUN_10000dbf8, FUN_10000e7cc, FUN_100008748, _swift_bridgeObjectRetain, _swift_getObjectType.
- Values: none.
- Unsure: Exact element type. Caller is the TrackMetadata init (explicitBadgeConfigurator path), so it likely builds attributed-string pieces (inferred).

## 0x100a642d8 FUN_100a642d8
- Thunk: calls FUN_10000fd54 with a foreign type metadata accessor. No UI content.

## 0x100b65ea8 MPModelSong::nowPlayingAttributedTitle(from:explicitBadgeConfigurator:)
- Does: Builds the Now Playing title as an AttributedString. It starts with the song title from nowPlayingTitle(from:), then, if FUN_10101fd60 returns nonzero (an explicit-content check, inferred), appends String.nonBreakingSpace plus the explicit badge text from ExplicitRestrictionsController.shared.symbol, each with its own AttributeContainer. Finally it calls the caller-supplied configurator closure (param_3) with the built string if it is non-nil.
- Fields: none read directly; reads ExplicitRestrictionsController.shared (static) and its symbol property.
- Calls out: nowPlayingTitle(from:) (0x100b65c20), _$s10Foundation16AttributedStringV6append, AttributeContainer init, _$sSS6append, FUN_100b693e0, FUN_10101fd60 (objc stub, check), _swift_once.
- Values: The explicit badge is a separate attributed run after String.nonBreakingSpace (0x20 space joiner; the string itself is not decoded here). The configurator closure receives the attributed string (styling is applied by the closure; no numeric styling here).
- Unsure: What FUN_10101fd60 tests. Whether the badge symbol is a text glyph or an image: the code uses AttributedString only.

## 0x1000607a4 FUN_1000607a4
- Thunk: returns the param after a value-witness copy of TrackMetadata.StringKind. One line only.

## 0x100008748 FUN_100008748
- Release helper for a Swift value (conditional release or destroy via witness). One line only.

## 0x100b65c20 MPModelSong::nowPlayingTitle(from:)
- Does: Returns the song's title. Order: the model's objc `title` if non-empty, then `name` of the item passed in (param_1, if non-zero), then the localized fallback "Unknown Title".
- Fields: none.
- Calls out: objc_stub::title, objc_stub::name, Foundation String.localized(table:bundle:locale:comment:), Locale.current, LocalizationValue(stringLiteral:).
- Values: Fallback string literal decodes to "Unknown Title" (bytes 0x206e776f6e6b6e55 + 0xed0000656c746954).
- Unsure: none major.

## 0x100c46e7c Player.NowPlayingObserver::init(player:)
- Does: Sets up the NowPlayingObserver for a Player. It clears `_playbackState` to 0 (flag 1, i.e. none), sets `_nowPlayingItem` to nil, `nowPlaying` to nil, `subscriptions` to an empty set, and creates the Observation registrar. It then subscribes via Combine to the player's `_nowPlaying` publisher: receive(on: DispatchQueue.main), dropFirst(1), sink (FUN_100c48eb0, weak self), and stores the AnyCancellable into `subscriptions`. It also calls FUN_100c42b94 with the initial value.
- Fields: w: _playbackState, _nowPlayingItem, nowPlaying, subscriptions, __observationRegistrar. r: Player._nowPlaying (projected publisher).
- Calls out: Combine Published.projectedValue, Publishers.ReceiveOn (DispatchQueue.main), Publishers.Drop, AnyCancellable.store(in:), FUN_100c42b94, FUN_100c48eb0 (sink closure, not in batch), _swift_weakInit.
- Values: receive(on:) main queue; dropFirst(1) (skip the initial emission).
- Unsure: Exact wiring of the two publisher chains (one reads player._nowPlaying, the other a keypath-based Published). Read the closure FUN_100c48eb0 in another batch.

## 0x1000263f8 FUN_1000263f8
- Does: Walks a bitset (64-bit words, bit-reversed scan) over 16-byte entries of (Int, Int) pairs at param+0x30 and returns the largest first Int among set bits, tracking the largest second Int in a parallel variable it does not return.
- Fields: none (reads a struct: byte at +0x20 gives log2 size, word array at +0x40, entries at +0x30).
- Calls out: none (inline bit tricks; soft breakpoint trap on bad state).
- Values: Bit-index threshold 6 (64-bit words).
- Unsure: Its role. Caller is NowPlayingConfiguration.tracklistRange getter (inferred: computes the max tracklist index range over the BadCountedSet entries).

## 0x100c30e08 NowPlayingConfiguration.insert(MPCPlayerRequestTracklistRange)
- Does: Adds one count of a range key to the BadCountedSet (the backing hashed dictionary). If the key exists, increments its count; otherwise inserts the key with count 1. Copy-on-write via isUniquelyReferenced.
- Fields: r/w: BadCountedSet storage (dictionary).
- Calls out: FUN_100a81e1c (hash/lookup), FUN_100a86a04 (insert), _swift_isUniquelyReferenced_nonNull_native.
- Values: Count 1 on first insert; increment by 1.
- Unsure: none.

## 0x100c31050 NowPlayingConfiguration.remove(MPCPlayerRequestTracklistRange)
- Does: Decrements the count of a range key in BadCountedSet. When the count drops below 1 it removes the key (FUN_100c45618) after making storage unique.
- Fields: r/w: BadCountedSet storage.
- Calls out: FUN_100a81e1c, FUN_100a86a04, FUN_100a88104 (copy storage), FUN_100c45618 (remove), _swift_isUniquelyReferenced_nonNull_native.
- Values: Remove when count hits 0 (the `lVar5 < 1` test).
- Unsure: none.

## 0x100c45ccc NowPlayingConfiguration.BadCountedSet.makeIterator (hash-table iterator init)
- Does: Initialises a native-dictionary iterator over the BadCountedSet storage (bitmap at +0x40, entries at +0x30, count at +0x10).
- Fields: r: BadCountedSet storage.
- Calls out: none.
- Values: none.

## 0x100c4860c FUN_100c4860c
- Lazy witness-table cache for Observation.Registrar generic conformance (caches `_swift_getWitnessTable` once). One line only.

## 0x100c48654 Player.NowPlayingObserver.nowPlayingItem setter (helper)
- Does: Writes a GenericMusicItem? value into a storage slot via a value-witness assign (FUN_100005760 gives the metadata). One line only.

## 0x100c46ba8 FUN_100c46ba8
- Does: Compares two optional MusicKitInternal GenericMusicItem values and returns the `!=` result (1 when they differ, 0 when equal or both nil). Wraps each side with FUN_100112ac4 (copy) and uses Equatable `==` through the witness table.
- Fields: none.
- Calls out: FUN_100112ac4, FUN_100c4860c, __sSQ2eeoiySbx_xtFZTj (Optional ==), FUN_1000f5e60 (destroy).
- Values: none.
- Unsure: Return sense: the code returns 0 for both-nil and 1 for one-nil; treated as `!=` (inferred).

## 0x100006678 FUN_100006678
- Calls _swift_getGenericMetadata with the given parameters. One line only.

## 0x100f00aa4 FUN_100f00aa4
- Thunk: calls FUN_100f00ab8 (dictionary builder from a (String, value) array). One line only.

## 0x100f45ecc FUN_100f45ecc
- Value-witness copy helper for a MusicJSCore type. One line only.

## 0x100fdaaf8 MusicJSCore.JSComponentController::init (FUN_100fdaaf8)
- Does: Initialises a JS component controller. Defaults: `_viewModelKind` = 0xf000000000000007 (nil-like tag), `_pageIdentifier` = "", `_pageType` = "", `_pageURL` = nil, `_pageDetails` = nil, `delegate` = nil (weak), `isVisible` = false, `wasLoaded` = false, `applicationWillResignActiveObserverForImpressions` = nil, `___lazy_storage___signpost` = nil, `environment` = nil. If the flag at param_1[5] is set it builds a JSHeaderItem with type code 3 (a Signpost/type case) and FUN_100f4e0b4 copies; otherwise it builds a JSHeaderItem from the param tuple (FUN_100f4e190). It then creates a dictionary with key "_headerItem" and a "viewModel" key (via JSBridge/NotificationObserver), and a MusicUtilities.NotificationObserver (name, dispatchOnMainThread true, handler thunk FUN_100fdf9ec) stored in applicationWillResignActiveObserverForImpressions.
- Fields: w: _viewModelKind, _pageIdentifier, _pageType, _pageURL, _pageDetails, delegate, isVisible, wasLoaded, applicationWillResignActiveObserverForImpressions, ___lazy_storage___signpost, _headerItem, environment. r: headerItemDelegate (through the header item).
- Calls out: __s11MusicJSCore12JSHeaderItemC4typeAcA8JSObjectC4TypeO_tcfc, FUN_100fe1e58, FUN_100fe00e4, FUN_100f4e0b4/FUN_100f4e0ec (enum copy/destroy), NotificationObserver init, _swift_unknownObjectWeakInit/Assign, Combine Published.init(initialValue:), FUN_100f79fec (component-kind tag), FUN_100411f38 (dict set).
- Values: Type code 3 for the header item in the first branch. Initial `_viewModelKind` tag 0xf000000000000007. Dictionary key strings "_headerItem" and "viewModel".
- Unsure: The real name of the applicationWillResignActive notification (the NSNotification.Name argument is passed as 0 here). Which JS component types map to which tag bits in FUN_100f79fec.

## 0x100f4dc80 MusicJSCore.JSObject::init(type:)
- Does: Designated init for JSObject from a JSObject.Type enum (param_1: a tagged payload). It sets `nativeBridgeIdentifier` to a fresh NSUUID string and `isNativeOnly`. Tag 0 and 1 create a bridge object and schedule it on the main queue if needed; tag 2 creates another variant and dispatches with asyncOnMainIfNeeded; tags >= 3 set isNativeOnly = 1 and skip the bridge.
- Fields: w: nativeBridgeIdentifier, isNativeOnly.
- Calls out: NSUUID init, JSBridge.shared (lazy, _swift_once), OS_dispatch_queue.asyncOnMainIfNeeded, FUN_100f4e190/FUN_100f4e1ac (enum payload helpers), _objc_msgSendSuper2 (init).
- Values: Tag thresholds 0, 1, 2 and >=3 select the init path. Swift class instance size 0x41 (tag 0) / 0x31 (tag 2).
- Unsure: Meaning of each tag (inferred: 0 = full bridge, 1 = plain, 2 = dispatched bridge, >=3 = native-only).

## 0x100f8487c MusicJSCore.JSNowPlayingViewModel.currentMetricsDictionary setter (FUN_100f8487c)
- Does: Compares the incoming [String: MetricsValue] dictionary to `currentMetricsDictionary` (FUN_100f8542c). If they differ, it converts the new dictionary to [AnyHashable: Any] (FUN_100f84ab4) and dispatches a JSBridge call on the main queue (asyncOnMainIfNeeded with thunk FUN_100f00d78).
- Fields: r/w: currentMetricsDictionary.
- Calls out: FUN_100f8542c, FUN_100f84ab4, FUN_100005e48 (ObjC class ref), OS_dispatch_queue.asyncOnMainIfNeeded, JSBridge.shared.
- Values: Literal 0xd000000000000011 (17-char string, not decoded). Enum tag 4 in the bridge object.
- Unsure: The event name in the literal. Thunk FUN_100f00d78 not in batch.

## 0x100f4b850 MusicJSCore.JSImpressionsBatch::init(impressions:location:pageDetailsProvider:)
- Does: Builds an impressions batch. Sets `pageDetailsProvider` to nil (weak). Builds a dictionary with keys "impressions" (value param_1), "location" (value param_2 or NSNull if nil), a 19-char key (0xd000000000000013, not decoded) with the provider object or NSNull, and an extra key. Stores `impressions`, `location`, the weak provider, and dispatches the batch through JSObject.init(type:) with tag 1.
- Fields: w: pageDetailsProvider (weak), impressions, location.
- Calls out: FUN_1000f0060 (dict from array), _swift_unknownObjectWeakAssign, __s11MusicJSCore8JSObjectC4typeA2C4TypeO_tcfc, _swift_setDeallocating, _swift_arrayDestroy.
- Values: Keys "impressions" and "location" (decoded from literals). JSObject tag 1.
- Unsure: The 19-char key. Which metrics payload the batch carries.

## 0x100021ea0 FUN_100021ea0
- Copies a 0x20-byte existential (value + witness) from one slot to another. One line only.

## 0x100f4bce8 MusicJSCore.JSImpressionsBatch metadata accessor
- Returns the type metadata pointer constant. One line only.

## 0x100f31238 MusicJSCore.Metrics.Event.Action value-witness helper (FUN_100f31238)
- Copies an Action enum payload via witness. One line only.

## 0x100038ebc MusicUtilities.OS_dispatch_queue.asyncOnMainIfNeeded(_:)
- Does: Runs the closure immediately if already on the main thread; otherwise submits it to DispatchQueue.main.async (QoS unspecified, flags none) via a stack block.
- Fields: none.
- Calls out: NSThread.isMainThread, DispatchQueue.main, DispatchQoS.unspecified, DispatchWorkItemFlags, __Block_copy / __Block_release, DispatchQueue.async(group:qos:flags:execute:).
- Values: Block flags 0x42000000 (stack block). QoS unspecified. Work item flags none.
- Unsure: none.

## 0x100f3119c MusicJSCore.Metrics.Event metadata accessor
- Returns the Event type metadata via FUN_1000057d4. One line only.

## 0x100f30090 MusicJSCore.Metrics.Event.metricsDictionary getter
- Does: Builds [AnyHashable: Any] metrics for an event. It adds keys from the model object's metricsDictionary (FUN_100a... / MPModelObject.metricsDictionary) when the event has a model (target id), a "target" key, a "targetId" key (the best store identifier), and an "actionUrl" key (URL.absoluteString) when the action has a URL. For action cases 0 it writes source "Search"; for cases 0x11 to 0x14 it writes "close"; for case 5 it uses MPIdentifierSet.bestStoreIdentifier; for case 6 it stringifies an Int via CustomStringConvertible.
- Fields: r: Event payload (model object, action enum payload, URL).
- Calls out: MPModelObject.metricsDictionary (0x100b22c24), MPIdentifierSet.bestStoreIdentifier (0x100b59f28), URL.absoluteString, Action enum witness getters, Dictionary subscript set (FUN_100411f38), FUN_1000f03b8 (dict init).
- Values: Strings "target" (0x746567726174), "targetId" (0x6449746567726174), "actionUrl" (0x72556e6f69746361 + 0xe90000000000006c), source "Search" (0x686372616553), "close" (0x65736f6c63). Int key 0xd000000000000014 (20-char key, not decoded).
- Unsure: Exact key for the 20-char literal.

## 0x100f85710 MusicJSCore.Metrics.Event.Action -> Int code (FUN_100f85710)
- Does: Switch over the Action enum payload tag (jump table) and returns a numeric code; out-of-range tags route to FUN_100f31294 and return 30.
- Fields: none.
- Calls out: FUN_100f31294, Action enum witness destroy.
- Values: Default code 30 (0x1e). Table base 0x100f8575c, offsets from UINT_1000b6ac4; codes are per-case and not decoded here.
- Unsure: The mapping per case.

## 0x100f31218 MusicJSCore.Metrics.Event.Action metadata accessor
- Returns Action type metadata via FUN_1000057d4. One line only.

## 0x100026098 Player.NowPlayingDataSource lazy getter (FUN_100026098)
- Does: Creates the NowPlaying data source the first time it is read and stores it in `___lazy_storage___nowPlayingDataSource`. It picks the route (objc_stub::route) or falls back to MPAVRoutingController.systemRoute, builds an MPCPlayerRequest (playingItemProperties from DAT_1014587d0, tracklistRange (0,0), playerPath), an MPRequestResponseController with delegate, and sets two closures: onResponseChanged (FUN_100c48d34) and onError (FUN_100c48d3c), each capturing a weak self. Sets the request label to a 18-char literal followed by "NowPlaying".
- Fields: w: ___lazy_storage___nowPlayingDataSource. In the data source: request, automaticallyReloads (false), controller, path, onResponseChanged, onError.
- Calls out: objc_stub::route, MPAVRoutingController.systemRoute, FUN_100c46840 (path), MPCPlayerRequest.init, MPRequestResponseController.init, objc_stub::setDelegate:, setPlayingItemProperties:, setTracklistRange:, setPlayerPath:, setLabel:, setRequest:, FUN_1000263d4 (class lookup), _swift_once.
- Values: tracklistRange (0,0); automaticallyReloads = false; label suffix "NowPlaying"; 18-char prefix literal (0xd000000000000012, not decoded).
- Unsure: The 18-char label prefix. FUN_100c48d34 / FUN_100c48d3c bodies (not in batch).

## 0x10002649c Player.PlaybackDataSource lazy getter (FUN_10002649c)
- Does: The same pattern as FUN_100026098 for the playback data source (___lazy_storage___playbackDataSource). It sets onResponseChanged (FUN_100c48c28) and onError (FUN_100c48c30), tracklistRange (0,0), automaticallyReloads false, and the label is the same 18-char literal followed by "PlaybackCommand". It uses no route lookup.
- Fields: w: ___lazy_storage___playbackDataSource; in the data source: request, automaticallyReloads, controller, path, onResponseChanged, onError.
- Calls out: FUN_1000263d4, MPCPlayerRequest.init, MPRequestResponseController.init, setDelegate:, setPlayingItemProperties:, setTracklistRange:, setPlayerPath:, setLabel:, setRequest:, _swift_once.
- Values: tracklistRange (0,0); automaticallyReloads = false; label "PlaybackCommand".
- Unsure: Whether the 18-char prefix matches FUN_100026098's.

## 0x10027baf8 FUN_10027baf8 (transition-style symbol image)
- Does: Returns a UIImage system symbol for a transition style. Case 0 gives the symbol "crossfade", case 1 gives "automix". Any other value logs an error ("Unknown MPTransitionStylePreference=%s") and returns nil. The symbol is optionally configured (FUN_101019200 / FUN_10101d3a0, UIImageSymbolConfiguration) and the flag in param_2 controls whether configuration is applied, based on userInterfaceIdiom != 6.
- Fields: none.
- Calls out: UIImage(systemName:) (FUN_10101d440), UIImageSymbolConfiguration (FUN_101019200, FUN_10101d3a0), userInterfaceIdiom, os.Logger, _os_log_type_enabled, __os_log_impl.
- Values: Symbol names "crossfade" (0x64616673736f7263 + 0xe900000000000065) and "automix" (0x78696d6f747561 + 0xe700000000000000). Log type error.
- Unsure: Meaning of the idiom check (6). Whether the configuration sets point size or weight.

## 0x10023d4e8 MusicNowPlayingTransitionsButton.setAccessibility (FUN_10023d4e8)
- Does: Sets the accessibility label and identifier for the transitions button. If transitionStyle == 0 it uses the label "Crossfade" and identifier nowPlayingCrossfadeButton; otherwise "AutoMix" and nowPlayingAutoMixButton. Then calls musicAccessibilityIdentifier setter.
- Fields: r: NowPlayingTransitionsButton.transitionStyle.
- Calls out: UIAccessibilityIdentification.setAccessibilityLabel:, AccessibilityIdentifier.nowPlayingCrossfadeButton / nowPlayingAutoMixButton (static), musicAccessibilityIdentifier setter, Locale.current, LocalizationValue(stringLiteral:), localized(table:bundle:locale:comment:).
- Values: Labels "Crossfade" (0x64616673736f7243 + 0xe900000000000065) and "AutoMix" (0x78694d6f747541 + 0xe700000000000000).
- Unsure: none.

## 0x10023d2b0 MusicNowPlayingTransitionsButton.updateAppearance (FUN_10023d2b0)
- Does: Refreshes the button state. Sets selected = (buttonState == 1). It reads a trait value (UITraitCollection subscript, trait DAT_10131a360). When that trait bit is clear, it sets tintColor to `selectedColor` if selected, else `defaultColor`, then sets backgroundColor to clear when not selected. When the trait bit is set it uses selectedColor (or a shared color from FUN_1005c45b8 when not selected) for tint, and sets backgroundColor to clear when not selected. When buttonState == 1 and the trait bit is set, it applies the kCAFilterDestOut compositing filter to the imageView's layer; otherwise it sets the filter to nil.
- Fields: r: buttonState, selectedColor, defaultColor. Imported through the UIButton imageView.
- Calls out: objc_stub::setSelected:, imageView, layer, setCompositingFilter:, setTintColor:, setBackgroundColor:, UIColor.clearColor, traitCollection, kCAFilterDestOut (PTR_101398c08).
- Values: Selected when buttonState == 1. Compositing filter kCAFilterDestOut. Background is clear when not selected. Colors: defaultColor, selectedColor, clear, one shared color (FUN_1005c45b8 once-init, not decoded).
- Unsure: The trait at DAT_10131a360 (an iOS trait definition; likely accessibility/contrast; not named here). The shared color from FUN_1005c45b8.

## 0x100b7c470 MPPlaybackUserDefaults.transitionStyleForCatalogPlayback getter (MPTransitionStylePreference)
- Does: Reads ApplicationCapabilities.Controller.shared (published value via a keypath), copies it through FUN_10002af18, and passes bit 0 of the result to the ObjC stub FUN_10102f4c0 on self. The getter name says it returns the catalog-playback transition style; the body shows only a Bool-like bit being pushed through an ObjC call.
- Fields: r: ApplicationCapabilities.Controller.shared (published).
- Calls out: FUN_10002af18, Published.projectedValue keypath, objc_stub::FUN_10102f4c0.
- Values: Bit 0 (Bool) of the capability value.
- Unsure: What FUN_10102f4c0 does (probably a setter on self). Whether the capability bit is the transition style. The result is not returned in this function.

## 0x10023d760 FUN_10023d760
- Returns a constant class-pair pointer (0x1013f59d8). One line only.

## 0x10000e7cc FUN_10000e7cc
- Copies an existential (value + witness) from one slot to another. One line only.

## 0x100316e60 MusicApplicationMainMenu.actionContext lookup (FUN_100316e60)
- Does: Looks for an action-context value on the topmost presented view controller. It gets the presented VC from PresentationSource.topmostPresentedViewController on interfaceContext, casts it to UIViewController, and scans its actionContext array for the first element whose payload is not 2. If found it returns that byte (0 or 1). If the VC has none it logs "No actionContext of type=... found on view controller ..." and returns 2. If no VC is found it logs "Cannot find an actionContextProvider ..." and returns 2.
- Fields: r: ApplicationMainMenu.interfaceContext.
- Calls out: PresentationSource.topmostPresentedViewController(from:options:), dynamicCast to UIViewController, array iteration, os.Logger, __os_log_impl, _swift_dynamicCast.
- Values: Sentinel 2 means not found. Payload values 0 and 1 are the usable contexts. Log type default and error.
- Unsure: What the enum/byte means in the app (not named in this batch).

## 0x10092d950 FUN_10092d950
- Thunk: calls FUN_10092d990 with constant metadata. One line only.

## 0x1000f2274 FUN_1000f2274
- Thunk: calls FUN_1000f57b0 with constant metadata. One line only.

## 0x10092d970 FUN_10092d970
- Thunk: calls FUN_10092d990 with constant metadata. One line only.

## 0x10000dbf8 FUN_10000dbf8
- Does: Swift String construction helper. It takes a raw string (small or large form) and copies it into the output, handling small-string inline storage, a fixed buffer and retains.
- Fields: none.
- Calls out: FUN_10000e0e0, __ss13_StringObjectV10sharedUTF8 accessor, memcpy, _swift_unknownObjectRetain.
- Values: none.
- Unsure: none major.

## 0x10000fd54 FUN_10000fd54
- Lazy foreign type metadata (swift_getForeignTypeMetadata) into a cache slot. One line only.

## 0x100b693e0 FUN_100b693e0
- Lazy witness table getter for AttributedString.Protocol. One line only.

## 0x100e0c880 MusicUtilities.String.nonBreakingSpace accessor
- Returns the address of the static nonBreakingSpace string. One line only.

## 0x100c42b94 Player.NowPlayingObserver.update(response:) (FUN_100c42b94)
- Does: Updates the observer from an MPCPlayerResponse (param_1), or resets it when param_1 is nil. For a non-nil response it reads isSharedListeningSession, then the tracklist's playingGenericItem (the nowPlayingItem), then the response's state into `_playbackState`, with the flag set to 0 (set). For nil it sets nowPlayingItem to nil and the state flag to 1. Each change is wrapped in Observation registrar withMutation and keypath access.
- Fields: r: isSharedListeningSession, tracklist, state, _playbackState (flag byte at +0x10). w: nowPlayingItem (via setter FUN_100c46... ), _playbackState, isSharedListeningSession flag.
- Calls out: objc_stub::isSharedListeningSession, objc_stub::tracklist, MPCPlayerResponseTracklist.playingGenericItem getter, objc_stub::state, Observation Registrar access/withMutation, _swift_getKeyPath, _swift_beginAccess.
- Values: `_playbackState` flag byte: 0 = set, 1 = none.
- Unsure: The exact state enum (MPCPlayerResponse state); which keypath strings are used.

## 0x10002d7b8 FUN_10002d7b8
- Lazy witness table for the OS_dispatch_queue Combine Scheduler. One line only.

## 0x100a86a04 FUN_100a86a04
- Generic native-dictionary insert/update helper (hash table grow, store key/value at bucket). Used by BadCountedSet insert. Utility only.

## 0x100a81e1c FUN_100a81e1c
- Hashes a pair of Ints (Hasher seed, combine, finalize) and returns the bucket index and found flag. Utility only.

## 0x100c45618 FUN_100c45618
- Generic native-dictionary remove with backward-shift compaction. Used by BadCountedSet remove. Utility only.

## 0x100a88104 FUN_100a88104
- Makes a dictionary storage unique by copying it (_DictionaryStorage.copy). Utility only.

## 0x100f00ab8 FUN_100f00ab8
- Builds a dictionary storage from an array of (String, value) pairs (stride 0x18), hashing each key. Used by the JSNowPlayingComponentController init (FUN_100f00aa4). Utility only.

## 0x100f14ec0 FUN_100f14ec0
- Lazy witness table for NSObject Hashable. One line only.

## 0x100f4e190 FUN_100f4e190
- Retains an enum payload unless its tag is 1 (then calls FUN_100f152c4). One line only.

## 0x100f49794 FUN_100f49794
- Masks an enum tag (returns the value or the value with low bits cleared). One line only.

## 0x100fe00e4 MusicJSCore.JSComponentController.viewModelKind didSet (FUN_100fe00e4)
- Does: Called when viewModelKind changes. It reads the Published value, and when it is not the nil tag it logs via MusicUtilities.Signpost: "set viewModelKind: %@" (end) when the old value is nil, otherwise "update viewModelKind: %@" (emit). It also calls FUN_1000311d0 and FUN_100fdf378 to build the log payload.
- Fields: r: _viewModelKind (via Published keypath).
- Calls out: MusicUtilities.Signpost.emit / end, FUN_1000311d0, FUN_100fdf378, _swift_allocObject.
- Values: Format strings "set viewModelKind: %@" (length 0x15) and "update viewModelKind: %@" (length 0x18).
- Unsure: none.

## 0x100006338 MusicUtilities.Signpost metadata accessor
- Singleton metadata accessor. One line only.

## 0x100031554 FUN_100031554
- Destroys an AnyHashable value via witness. One line only.

## 0x100fe1e58 FUN_100fe1e58
- Array splice (replaceSubrange) helper on a 0x20-byte element array: destroys a range, moves the tail, and inserts new elements. Generic utility.

## 0x100f66318 MusicJSCore.JSHeaderItem::init(type:)
- Does: Initialises a JSHeaderItem with defaults, then calls super.init(type:). Defaults: `_subtitle`, `_supertitle`, `_title` = "" (empty strings); `_titleHeaderStyle` = TitleHeaderStyle case 0; `_videoDetailArtwork`, `_promotionalBackgroundArtwork`, `_promotionalBackgroundArtworkForRegularWidth`, `_promotionalThumbnailArtwork` = nil; `_promotionalLayoutStyle` = PromotionalLayoutStyle case 0; `_storeItemMetadata`, `_upsellBanner`, `_trailingBarButtonItem`, `_contextualPlaybackProvidingURL` = nil; `_isContentFavorited` = false; `_inlineBubbleTipPlacement` = (0,0); `___lazy_storage___unmappedMusicItem` = nil; `_mappedMusicItem` = nil; `isUpdatingFromJS` = false; `mediaAPIIdentifier` = (0,0); `autoupdatingMappingResponse` and `mappingResponseSubscription` = nil. `headerItemDelegate` = nil (weak).
- Fields: w: headerItemDelegate, _subtitle, _supertitle, _title, _titleHeaderStyle, _videoDetailArtwork, _promotionalBackgroundArtwork, _promotionalBackgroundArtworkForRegularWidth, _promotionalThumbnailArtwork, _promotionalLayoutStyle, _storeItemMetadata, _upsellBanner, _trailingBarButtonItem, _contextualPlaybackProvidingURL, _isContentFavorited, _inlineBubbleTipPlacement, ___lazy_storage___unmappedMusicItem, _mappedMusicItem, isUpdatingFromJS, mediaAPIIdentifier, autoupdatingMappingResponse, mappingResponseSubscription.
- Calls out: Combine Published.init(initialValue:), FUN_100112ac4 (copy URL), FUN_1000f5e60 (destroy), JSObject.init(type:).
- Values: TitleHeaderStyle 0, PromotionalLayoutStyle 0, isContentFavorited false, inlineBubbleTipPlacement (0,0).
- Unsure: The meaning of the enum cases 0.

## 0x100f497b0 FUN_100f497b0
- Returns the value when its tag is the nil/none tag, else 0 (optional-tag helper). One line only.

## 0x100f4e0b4 FUN_100f4e0b4
- Value-witness copy (initWithCopy) for the JSObject.Type enum. One line only.

## 0x100f79fec FUN_100f79fec (JS component kind tag)
- Does: Maps a JS component object to a numeric kind tag by a long chain of dynamicCast checks against MusicJSCore component classes (JSContainerDetail, JSShelf, JSBrick, JSFlowcase, JSGrid, JSLiveRadioCase, JSVerticalStack, JSMenu, JSSettingsViewModel, JSMessageViewModel, JSOnboardingViewModel, JSStaticImageViewModel, JSParagraphViewModel, JSMultiChoiceViewModel, JSToggleSelector, JSItemizedTextList, JSGroupedTextList, JSBadgingViewModel, JSMusicVideoViewModel, JSTVShowEpisodeDetail, JSTVShowPlayBar, JSInlinePopup, JSAlertView, JSOrderedPlaylistSelector, JSPrivacyLink, JSSocialOnboarding..., JSSplitWidget, JSSongDetail, JSSearchLanding, JSUserNotificationAuthorization, JSWhatsNewFeaturedItem, JSWhatsNewViewModel and more). Each match ORs a tag into a 64-bit value.
- Fields: none.
- Calls out: _swift_dynamicCast and many metadata accessors (FUN_100005760-style).
- Values: Tag bits in the top nibble (e.g. 0x1000000000000000, 0x2000000000000000 ... 0xb000000000000000), low-bit payload 2 or 6 per kind; 0xf000000000000007 for the default.
- Unsure: The exact tag-to-kind table. Not Now Playing specific (inferred).

## 0x100f4e0ec FUN_100f4e0ec
- Destroys the JSObject.Type enum via value witness. One line only.

## 0x100411f38 FUN_100411f38
- Generic native-dictionary subscript setter for [AnyHashable: Any] (insert or update value at the key's bucket). Utility.

## 0x1000f03b8 FUN_1000f03b8
- Builds a [AnyHashable: Any] dictionary storage from an array of 0x48-byte entries. Utility.

## 0x100fdf9f4 FUN_100fdf9f4
- Cleanup for the viewModelKind case tag: releases the payload for cases 1 and 2, or for case 0 calls FUN_100f4e1ac. Utility.

## 0x100858cc4 FUN_100858cc4
- Array storage grow / copy-on-write (allocates a new storage and copies or moves elements). Utility.

## 0x100021dc4 FUN_100021dc4
- Hashes an AnyHashable value (seed from the dictionary storage, then FUN_1000313d4). Utility.

## 0x100f6888c MusicJSCore.JSHeaderItem metadata accessor
- Singleton metadata accessor. One line only.

## 0x100fe1fb0 FUN_100fe1fb0
- Copy-on-write wrapper: calls FUN_100858cc4 with the array count. One line only.

## 0x100f4e1ac FUN_100f4e1ac
- Enum-payload release helper (same pattern as FUN_100f4e190). One line only.

## 0x100f4e080 MusicJSCore.JSObject metadata accessor
- Returns the class metadata pointer. One line only.

## 0x100f8542c FUN_100f8542c
- Equality check for two [String: MetricsValue] dictionaries (count, then per-key compare by enum tag: Bool, Int, Float, String). Returns 1 when equal. Used by currentMetricsDictionary setter.
- Fields: r: both dictionaries' storage.
- Calls out: FUN_10000c67c (key lookup), FUN_100f85ee4 / FUN_100f85efc (retain/release MetricsValue), _stringCompareWithSmolCheck.
- Values: Tags 0 (Bool), 1 (Int), 2 (Float), 3 (String) as observed in the compare.
- Unsure: Tag names (inferred from payload types).

## 0x100f84ab4 FUN_100f84ab4
- Converts a [String: MetricsValue] dictionary into [AnyHashable: Any]: for each entry it unwraps the enum tag (0 = Bool, 1 = Int, 2 = Float, 3 = String, other = String/payload) and stores the bridged value. Used before the bridge dispatch in currentMetricsDictionary setter.
- Calls out: FUN_100021dc4, FUN_100021e4c, FUN_100414dc8, FUN_10098e948, FUN_10040b568, FUN_100f85ee4, FUN_100f85efc, AnyHashable init.
- Values: Tag payload mapping as above.

## 0x1000f0060 FUN_1000f0060
- Builds a [String: Any] dictionary storage from an array of 0x30-byte entries (String key and an Any value). Utility.

## 0x1000391d4 FUN_1000391d4
- Lazy ObjC class metadata for OS_dispatch_queue. One line only.

## 0x100032a5c FUN_100032a5c
- Lazy witness table for Array<Element> (Dispatch). One line only.

## 0x1000328d8 FUN_1000328d8
- Lazy witness table for DispatchWorkItemFlags SetAlgebra. One line only.

## 0x100b22c24 MPModelObject.metricsDictionary getter (FUN_100b22c24 / __sSo13MPModelObjectC9MusicCoreE17metricsDictionary...)
- Does: Returns [AnyHashable: Any] metrics for a model object. It first tries the ModelObjectBackedStoreItemMetadata path (returns the model metadata dictionary if available). Otherwise it reads the inner object of a generic or browse content item and its identifiers, then best identifier (purpose 2). If there is no identifier, for an MPModelPlaylist with playlistType 9 it writes a "storeID" entry and a nested item with key "FavoriteSongs" and kind MPStoreItemMetadataItemKindPlaylist. Otherwise for an MPModelRadioStation it writes storeID and kind MPStoreItemMetadataItemKindRadioStation.
- Fields: r: identifiers, type (playlistType), inner object.
- Calls out: ModelObjectBackedStoreItemMetadata init, objc_stub::FUN_10101b900, FUN_101017700, innerObject, identifiers, MPIdentifierSet.bestIdentifier(for:purpose:identifiers:), hasLoadedValueForKey (playlistType), type, FUN_100a8ae0c, FUN_100a85fac (dict set), _swift_dynamicCastObjCClass.
- Values: Purpose 2 for bestIdentifier. Playlist type 9. Key strings: "storeID" (from MPStoreItemMetadataStorePlatformDictionaryKeyStoreID), "kind" (from ...KeyKind), "FavoriteSongs" (0x657469726f766146 + 0xed000073676e6f53). Kind values MPStoreItemMetadataItemKindPlaylist and ...KindRadioStation.
- Unsure: Exact role of "FavoriteSongs" (inferred: a name for the playlist kind). What FUN_10101b900 returns.

## 0x100b59f28 MPIdentifierSet.bestStoreIdentifier getter
- Does: Returns the store ID string from the universal store: subscriptionAdamID, then purchasedAdamID, then adamID (first non-zero), normalised by MPStoreItemMetadataStringNormalizeStoreIDValue. Returns nil when none.
- Fields: none.
- Calls out: objc_stub::universalStore, subscriptionAdamID, purchasedAdamID, adamID, Int64 -> NSNumber bridge, _MPStoreItemMetadataStringNormalizeStoreIDValue.
- Values: Priority order subscription > purchased > adam.
- Unsure: none.

## 0x100f31294 FUN_100f31294
- Destroys an Action enum payload via witness. One line only.

## Summary

Classes covered (82 functions):
- MPModelSong, MPModelObject, MPIdentifierSet: Now Playing title, attributed title with explicit badge, metrics dictionary, best store ID.
- Player.NowPlayingObserver, Player.NowPlayingConfiguration (BadCountedSet), Player.NowPlayingDataSource and PlaybackDataSource.
- Music.NowPlayingTransitionsButton, Music.ApplicationMainMenu, MPPlaybackUserDefaults (transition style).
- MusicJSCore: JSComponentController, JSHeaderItem, JSObject, JSNowPlayingViewModel, JSImpressionsBatch, Metrics.Event and Action.
- MusicUtilities helpers: asyncOnMainIfNeeded, nonBreakingSpace, Signpost.
- Generic Swift collection, hashing and Combine helpers (roughly half the batch; no UI content).

Roles for Now Playing:
- Title and explicit badge text: MPModelSong.nowPlayingAttributedTitle and nowPlayingTitle ("Unknown Title" fallback).
- Observer state (playbackState, nowPlayingItem, isSharedListeningSession) fed from Player publishers on the main queue.
- Transition button (Crossfade / AutoMix): symbols "crossfade" and "automix", labels, selected state, tint and background colours, kCAFilterDestOut filter when selected.
- Data sources for NowPlaying and playback commands (MPCPlayerRequest with tracklist range (0,0)).
- Metrics: Metrics.Event dictionaries ("target", "targetId", "actionUrl", "close", "Search").

Top functions:
1. 0x100b65ea8 MPModelSong.nowPlayingAttributedTitle(from:explicitBadgeConfigurator:) - title with explicit badge run and configurator closure.
2. 0x100b65c20 MPModelSong.nowPlayingTitle(from:) - title fallback chain ending in "Unknown Title".
3. 0x100c46e7c Player.NowPlayingObserver.init(player:) - observer state init and Combine wiring.
4. 0x100c42b94 Player.NowPlayingObserver update from response (nil resets state).
5. 0x10023d2b0 NowPlayingTransitionsButton.updateAppearance - selected, tint, background, compositing filter.
6. 0x10023d4e8 NowPlayingTransitionsButton accessibility label and identifier.
7. 0x10027baf8 Transition-style symbol image ("crossfade" / "automix").
8. 0x100b7c470 MPPlaybackUserDefaults.transitionStyleForCatalogPlayback getter (capability bit; partly unsure).
9. 0x100026098 Player.NowPlayingDataSource lazy getter (route, label, closures FUN_100c48d34/FUN_100c48d3c).
10. 0x10002649c Player.PlaybackDataSource lazy getter (label "PlaybackCommand").
11. 0x100316e60 ApplicationMainMenu actionContext lookup (returns 0/1, or 2 for not found).
12. 0x100038ebc OS_dispatch_queue.asyncOnMainIfNeeded (main-thread dispatch helper used throughout).
