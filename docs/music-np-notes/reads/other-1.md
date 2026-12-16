# other-1

Source: /home/user/ghidra-out/batches/other-1.c (6059 lines, 180 functions, read in full).
No CarPlay (MCD*, CPUI*, Car*) functions appear in this batch, so none were skipped.
Notation: `r` = read, `w` = written. Offsets are byte offsets inside the Swift object or struct as Ghidra shows them.

## 0x10002a2d4 MusicCore.Player.with(NowPlayingConfiguration closure)
- Does: Takes the Player's `nowPlayingConfiguration` under a Swift access, passes a copy to the closure, writes the result back, then calls FUN_10002c9ac to push the change to the playback side.
- Fields: r/w `Player::nowPlayingConfiguration` (3-word struct: 2 words + bridged object).
- Calls out: `_swift_beginAccess`, `_swift_bridgeObjectRetain/Release`, FUN_10002c9ac.
- Values: none.
- Unsure: none.

## 0x10003d61c TrackMetadata metadata accessor (Ma)
- Does: Type metadata accessor for `NowPlaying.TrackMetadata`; forwards to FUN_1000057d4.
- Values: none.

## 0x100049cdc Logger(NowPlaying).category static
- Does: Builds the os.Logger for the NowPlaying category (subsystem literal is a 19-byte string at 0x800000010108f460).
- Fields: none.
- Values: category string decodes as "NowPlaying." (11 bytes, trailing dot as decoded).
- Unsure: the subsystem literal text (not decoded).

## 0x10005a7f8 TrackMetadata static sentinel (unsafe mutableAddressor, `notD0AEvau`)
- Does: Lazy-address accessor for a static `TrackMetadata` sentinel value (the one `isEmpty` compares against).
- Calls out: FUN_100055fe8.
- Values: none.
- Unsure: exact sentinel name (mangled name is opaque; inferred "empty").

## 0x10005e420 TrackMetadata == (`eeoiySbAE_AEtFZ`)
- Does: Value equality. Fast path if the two `title` StringKind values are identical; otherwise compares titles, then optional subtitle, then artwork.
- Fields: r title (struct +0x18), subtitle (+0x1c), artwork (+0x20).
- Calls out: FUN_10005d144 (StringKind compare), FUN_10005a81c, FUN_100c02430, FUN_1000f5e60, FUN_1000607a4, `_$ss27_stringCompareWithSmolCheck`, objc `isArtworkVisuallyIdenticalToCatalog:`, NSObject `==`.
- Values: none numeric.
- Unsure: the exact order of the Optional-subtitle branches.

## 0x100060060 TrackMetadata.StringKind metadata accessor (Ma)
- Does: Type metadata accessor for `TrackMetadata.StringKind`.
- Values: none.

## 0x10023d264 NowPlayingTransitionsButton.initWithFrame:
- Does: Forwards the frame to FUN_10023cf74 (the real init).
- Values: none.

## 0x10023d288 NowPlayingTransitionsButton.initWithCoder:
- Does: Forwards to FUN_10023d7a8, which is a `fatalError` path (see below), so storyboard/coder init is unsupported.
- Values: none.

## 0x10023d704 NowPlayingTransitionsButton.cxx_destruct
- Does: Ivar teardown (releases only).
- Values: none.

## 0x10023cf74 NowPlayingTransitionsButton.init(frame:) [FUN_10023cf74]
- Does: Sets `buttonState = 0`, loads `transitionStyle` from `MPPlaybackUserDefaults.transitionStyleForCatalogPlayback`, zeroes the three color fields, calls `super.initWithFrame:`, then builds the button images for normal and selected states, sets the layer's corner curve and radius, and registers a trait-change handler.
- Fields: w `buttonState`, `transitionStyle`, `defaultColor`, `selectedColor`, `selectedBackgroundColor`.
- Calls out: `standardUserDefaults`, `MPPlaybackUserDefaults...transitionStyleForCatalogPlayback`, FUN_10027baf8 (image lookup by transition style, selected flag, traitCollection), `setImage:forState:`, `layer`, `setCornerCurve:` with `kCACornerCurveContinuous`, `setCornerRadius:`, `UIView registerForTraitChanges:handler:` (handler FUN_10023d784), FUN_10101d560/FUN_10101d5a0 (image tint), `blackColor`.
- Values:
  - `setImage:forState:` states: 0 (UIControlStateNormal) and 4 (UIControlStateSelected).
  - Corner radius: 0x401c000000000000 = 7.0.
  - Corner curve: continuous.
  - Image rendering mode arg 2 (inferred alwaysTemplate); selected image tinted black.
- Unsure: FUN_10023d760/4e8/2b0 and FUN_101025f00(0,1) are unnamed; the tint call target names are not confirmed.

## 0x10023d7a8 NowPlayingTransitionsButton.init(coder:) body [FUN_10023d7a8]
- Does: Sets `buttonState = 0`, reads `transitionStyle` from the user defaults, zeroes the colors, then hits `_assertionFailure` with "Fatal error" at `Music/NowPlayingTransitionsButton.swift` line 39.
- Values: line 39 (0x27).
- Unsure: none.

## 0x1002a7c24 TrackMetadata.underlyingItem getter
- Does: Returns the `MPCPlayerResponseItem?` stored at struct +0x10.
- Values: none.

## 0x1002cb4e8 Logger(NowPlaying).motion static addressor
- Does: Lazy static accessor for the `motion` category logger.
- Values: none.

## 0x1002d16e4 Logger(NowPlaying).motion static getter
- Does: Returns the `motion` logger (swift_once + FUN_100005f84).
- Values: none.

## 0x1003187c0 ApplicationMainMenu.showNowPlayingAction:
- Does: Forwards to FUN_10031927c.
- Values: none.

## 0x10031927c ApplicationMainMenu.showNowPlaying [FUN_10031927c]
- Does: Returns early if `interfaceContext` is nil. Otherwise reads a state via FUN_100316e60; if that state is 2 it calls FUN_10092d970 with arg 5, else FUN_10092d950 with arg 0. Both take a string array built by FUN_1000f2274.
- Fields: r `ApplicationMainMenu::interfaceContext`.
- Calls out: FUN_100316e60, FUN_1000f2274, FUN_10092d970, FUN_10092d950.
- Values: branch on state 2; destination arguments 5 and 0.
- Unsure: meaning of the two destination arguments (inferred: now-playing vs. other destination index).

## 0x100a62430 TrackMetadata.subtitle static default
- Does: Default-value initializer for the `subtitle` StringKind? property via FUN_100a629cc.
- Values: none.

## 0x100a62578 Player.NowPlayingConfiguration.itemProperties default
- Does: Returns a shared singleton (after swift_once) used as default MPPropertySet.
- Values: none.

## 0x100a625d8 Player.NowPlayingConfiguration.tracklistRanges default
- Does: Returns the empty-dictionary singleton as default for the tracklist-range counted set.
- Values: none.

## 0x100a625e4 Player.NowPlayingConfiguration.BadCountedSet.dictionary default
- Does: Initializes an empty `Dictionary<_, Int>`.
- Values: none.

## 0x100a6270c NowPlayingObserver.nowPlayingItem default (`nowPlayingItem...vpfi`)
- Does: Default-value initializer for the observer's `nowPlayingItem` (FUN_100a629cc with the MusicKitInternal generic item metadata).
- Values: none.

## 0x100a65994 NowPlayingObserver.nowPlayingItem default (second form)
- Does: Same default as above via the second mangled name.
- Values: none.

## 0x100b58524 MPNowPlayingInfoAudioFormat.inputDetails getter (MusicCore extension)
- Does: Reads three Objective-C properties from the audio format and passes them to FUN_100b581b0 to produce a `String?`.
- Calls out: objc stubs FUN_101018180, FUN_101025360, FUN_101018e20 (property getters, names not shown); FUN_100b581b0.
- Values: none.
- Unsure: which three properties (inferred: sample rate, channels, bit depth; not confirmed by this file).

## 0x100b5d9c0 MPNowPlayingAudioFormatBadging.debugDescription
- Does: Maps the badging enum (0 to 5 plus a default) to a label, wrapped by a 31-byte prefix literal at 0x800000010109372 and a closing ")".
- Values (decoded labels):
  - 0: "lossyStereo"
  - 1: "dolbyAtmos"
  - 2: "dolbyAudio"
  - 3: "lossless"
  - 4: unknown 22-char literal at 0x8000000101093740
  - 5: "spatialAudio"
  - default: prints the raw integer via CustomStringConvertible, then appends a "<...unknown...>" wrapper.
- Unsure: case 4 text.

## 0x100bf4f58 ModelObjectBackedStoreItemMetadata.hasTimeSyncedLyrics
- Does: Forwards to the Swift `hasTimeSyncedLyrics` getter and returns its Bool.
- Values: none.

## 0x100bfef48 NowPlaying.Ma (accessor)
- Does: Returns the NowPlaying namespace metadata.
- Values: none.

## 0x100bfef58 TrackMetadata.init(id:underlyingItem:title:subtitle:artwork:) [StringKind subtitle variant]
- Does: Designated init that stores `id` (2 words), `underlyingItem`, a StringKind `title`, an Optional StringKind `subtitle`, and the artwork catalog, then sets the flag byte at +0x24 to 1.
- Fields: w id (+0x0), underlyingItem (+0x10), title (+0x18), subtitle (+0x1c), artwork (+0x20), flag byte (+0x24).
- Calls out: FUN_100c02430 (StringKind copy), FUN_100bff054 (Optional copy), `_swift_storeEnumTagMultiPayload`.
- Values: flag byte = 1 (name of flag unknown).
- Unsure: flag meaning.

## 0x100bff0bc TrackMetadata.init(id:underlyingItem:title:artwork:)
- Does: Same layout as above, but with title as a plain String wrapped into StringKind (case 0), subtitle set to nil (tag 1), and artwork stored.
- Fields: w id, underlyingItem, title, artwork, flag byte at +0x24 = 1.
- Calls out: `_swift_storeEnumTagMultiPayload`, FUN_100c02430, FUN_100bff054.
- Values: StringKind case 0 = plain string; flag byte = 1.
- Unsure: none.

## 0x100bff294 TrackMetadata.init(id:underlyingItem:title:subtitle:artwork:) [AttributedString subtitle]
- Does: Like the above, but takes an AttributedString subtitle; if non-nil it is stored as StringKind case 1 (attributed), else case 1 with a nil-ish tag, and artwork is stored.
- Fields: w id, underlyingItem, title, subtitle, artwork, flag byte at +0x24.
- Calls out: `AttributedString` value witness, FUN_1000f5e60, FUN_100c02430, FUN_100bff054.
- Values: StringKind case 0 = plain, case 1 = attributed; flag byte = 1.
- Unsure: exact subtitle nil handling.

## 0x100bff570 TrackMetadata.StringKind?.init(attributedSubtitle:)
- Does: Builds an optional StringKind from an optional AttributedString: nil stays nil (tag 1), non-nil becomes `.attributed` (case 1).
- Values: case 1 = attributed.

## 0x100bff768 TrackMetadata.init(id:underlyingItem:title:subtitle:artwork:) [AttributedString? subtitle + String? title]
- Does: Builds title from a non-nil String or uses the stored value; subtitle from AttributedString; stores artwork.
- Calls out: FUN_100c02430, FUN_100bff054, FUN_1000f5e60.
- Values: StringKind case 0 for plain, case 1 for attributed.
- Unsure: exact null-title path.

## 0x100bff9d4 TrackMetadata.StringKind?.init(plainString:)
- Does: Builds an optional StringKind from an optional String: non-nil gives `.plain` (case 0), nil gives nil (tag 1).
- Values: case 0 = plain.

## 0x100bffb30 TrackMetadata.title getter
- Does: Copies the StringKind at struct +0x18 out via the value witness.
- Calls out: FUN_100060080.
- Values: none.

## 0x100bffb7c TrackMetadata.title setter
- Does: Writes the StringKind at +0x18 via FUN_100bffe80.
- Values: none.

## 0x100bffbc0 TrackMetadata.title modify accessor
- Does: Returns the address of the title field (+0x18) for in-place modification.
- Values: none.

## 0x100bffc08 TrackMetadata.subtitle getter
- Does: Returns the Optional StringKind at +0x1c.
- Calls out: FUN_10005a81c.
- Values: none.

## 0x100bffc4c TrackMetadata.subtitle setter
- Does: Writes the Optional StringKind at +0x1c via FUN_100bff054.
- Values: none.

## 0x100bffc90 TrackMetadata.subtitle modify accessor
- Does: Address of +0x1c.
- Values: none.

## 0x100bffcd8 TrackMetadata.artwork getter
- Does: Returns the `MPArtworkCatalog?` stored at +0x20.
- Values: none.

## 0x100bffd10 TrackMetadata.artwork setter
- Does: Stores the artwork catalog at +0x20 and returns 0.
- Values: none.

## 0x100bffd4c TrackMetadata.artwork modify accessor
- Does: Address of +0x20.
- Values: none.

## 0x100bffd94 TrackMetadata.isSystem… getter (mangled `08isSystemA0Sbvg`)
- Does: Returns the Bool flag byte at +0x24.
- Values: none.
- Unsure: the name of this flag. It is set to 1 by the `id:` inits and to a runtime Bool by the `playerPath` init.

## 0x100bffdbc TrackMetadata.StringKind.init(plain: String)
- Does: Stores the String (2 words) and tags the enum as case 0 (plain).
- Values: case 0 = plain.

## 0x100bffe04 TrackMetadata.StringKind.init(attributed: AttributedString)
- Does: Stores the AttributedString and tags the enum as case 1 (attributed).
- Values: case 1 = attributed.

## 0x100bffedc TrackMetadata.StringKind.description
- Does: For plain, returns the String. For attributed, returns the AttributedString's description through the AttributedStringProtocol witness.
- Calls out: FUN_100bfff5c, `_$s10Foundation24AttributedStringProtocol...description`, `_swift_getEnumCaseMultiPayload`.
- Values: none.

## 0x100bfffb4 TrackMetadata.StringKind == (`__derived_enum_equals`)
- Does: Derived equality. Plain-to-plain compares Strings (fast path on identical words, else `_stringCompareWithSmolCheck`). Attributed-to-attributed uses AttributedString `==`. Mixed cases are false.
- Calls out: FUN_100060080, FUN_1000607a4, FUN_1000f5e60, `AttributedString ==`, `_stringCompareWithSmolCheck`.
- Values: none.

## 0x100c00030 TrackMetadata.isArtworkVisuallyEqual(to:)
- Does: Two nil artworks are equal; one nil is not; two non-nil artworks compare via objc `isArtworkVisuallyIdenticalToCatalog:`, falling back to NSObject `==`.
- Calls out: objc `isArtworkVisuallyIdenticalToCatalog:`, NSObject `==`.
- Values: none.

## 0x100c00128 TrackMetadata.isEmpty getter
- Does: True when the title equals the static sentinel (compared against the value at `0x101457768` through FUN_100005f84, lazily initialized via swift_once with FUN_10006d600).
- Calls out: `_stringCompareWithSmolCheck`, `_swift_once`.
- Values: none.

## 0x100c001c8 TrackMetadata.notEmpty static getter (`03notD0AEvgZ`)
- Does: Static getter for the sentinel; forwards to FUN_100c005ec.
- Values: none.

## 0x100c005a4 TrackMetadata.loading static addressor (`7loadingAEvau`)
- Does: Lazy addressor for the static `loading` TrackMetadata sentinel (initializer FUN_100c001ec, not in this file).
- Values: none.

## 0x100c005c8 TrackMetadata.loading static getter (`7loadingAEvgZ`)
- Does: Returns the `loading` sentinel via FUN_100c005ec.
- Values: none.

## 0x100c00654 TrackMetadata.init(playerPath:item:subtitled:)
- Does: Builds a TrackMetadata from an `MPCPlayerResponseItem`: builds a title from localized strings, chooses the route/title via objc `route`/FUN_101024b60/FUN_101024b80/FUN_101018500, sets the title as an AttributedString (with an AttributeContainer), stores artwork, and records the Bool result of FUN_1010205c0 in the flag byte at +0x24.
- Fields: w id/title/subtitle/artwork fields (flag at +0x24).
- Calls out: `Foundation.LocalizedStringResource.init(stringLiteral:)`, `String.localized(table:bundle:locale:comment:)`, `Locale.current`, `AttributeContainer.init()`, `AttributedString(_:attributes:)`, `_swift_storeEnumTagMultiPayload`, objc `route`, `FUN_101025220`, FUN_101023d80.
- Values: localized keys "Playing" (0x676e6979616c50, 7 chars) and a 17-char key at 0x8000000101095b90; fallback default `0x8000000101095bb0` with a 19-char key on the other branch. Attributes container is default (no font/color set here).
- Unsure: which key is shown in which state; whether the title is the "Playing" text.

## 0x100c00d0c TrackMetadata.init(_:in:explicitBadgeConfigurator:)  [item-type dispatch]
- Does: Central initializer for a player response item. If `metadataObject` is nil it calls FUN_10002d600 and returns. Otherwise it casts the inner model object to MPModelSong, MPModelTVEpisode, or MPModelMovie and calls the matching init (song path inline, TV episode and movie through their own inits). Unknown types log a fault: "Unexpected metadataObject type %s" to the NowPlaying logger.
- Calls out: objc `metadataObject`, `innermostModelObject`, `firstSection`, `artworkCatalog`, `title`, `type`, `FUN_101017700`; `_swift_dynamicCastObjCClass` for MPModelSong, MPModelTVEpisode, MPModelMovie, MPModelRadioStation; `MPModelSong.nowPlayingTitle(from:)`, `nowPlayingAttributedTitle(from:explicitBadgeConfigurator:)`, `preferredBylineAttribution(with:from:)`; `os_log_type_enabled`, `__os_log_impl`, `_swift_slowAlloc`.
- Values: os_log type word 0x8200102 (fault-level log, format "%s").
- Unsure: the byline component array contents (static array at 0x10135b578 / 0x10135b5a0, not shown).

## 0x100c0162c TrackMetadata.init(song:from:item:explicitBadgeConfigurator:)
- Does: Song path. Builds the title as plain or attributed (depending on whether the explicit badge configurator is non-nil), builds a byline attribution, reads artwork from the item, and stores all fields plus the flag at +0x24 (=1).
- Calls out: `MPModelSong.nowPlayingTitle(from:)`, `nowPlayingAttributedTitle(...)`, `preferredBylineAttribution(...)`, objc `artworkCatalog`, objc `FUN_101023d80` (title), `_unconditionallyBridgeFromObjectiveC`.
- Values: none numeric.
- Unsure: which flag value is used.

## 0x100c01a3c TrackMetadata.init(tvEpisode:item:)
- Does: Builds from an MPModelTVEpisode: title is the episode title or the localized fallback "Unknown Title" (key 13 chars: 0x206e776f6e6b6e55 + 0xed0000656c746954), artwork from the item.
- Calls out: `Foundation.Locale.current`, `LocalizedStringResource`, `String.localized(...)`, objc `title`, `artworkCatalog`.
- Values: fallback text "Unknown Title"; localized bundle and table args 0 (default).
- Unsure: none.

## 0x100c01fc0 TrackMetadata.init(movie:item:)
- Does: Same pattern as tvEpisode, for MPModelMovie: title or localized "Unknown Title" fallback, artwork from the item.
- Values: fallback "Unknown Title".

## 0x100c02490 NowPlaying.Logger.NowPlaying Ma (accessor)
- Does: Returns the metadata for the Logger type in this namespace.
- Values: none.

## 0x100c27a10 PresentationKind.NowPlayingDestination Ma (accessor)
- Does: Returns the metadata for the NowPlaying destination enum.
- Values: none.

## 0x100c2ecf0 Player.NowPlayingObserver.init(player:) (convenience)
- Does: Allocates the observer object, calls FUN_100c46e7c (designated init, body not in this file), and releases.
- Values: none.

## 0x100c42778 Player.NowPlayingObserver.init(player:) (designated, `cfc`)
- Does: Calls FUN_100c46e7c and releases.
- Values: none.

## 0x100c305a4 Player.getNowPlaying() async
- Does: Async entry point. Saves the continuation and task pointers, obtains the main actor's shared executor, and switches tasks into FUN_100c3063c.
- Calls out: `_swift_task_switch`, `MainActor.shared`, unownedExecutor.
- Values: none.
- Unsure: continuation body (FUN_100c3063c, not in this file).

## 0x100c30be8 Player.NowPlayingConfiguration.tracklistRange getter
- Does: Forwards to FUN_1000263f8 (returns the MPCPlayerRequestTracklistRange, two words).
- Values: none.

## 0x100c30de4 Player.NowPlayingConfiguration.insert(tracklistRange:)
- Does: Forwards to FUN_100c30e08 (BadCountedSet insert).
- Values: none.

## 0x100c30ecc Player.NowPlayingConfiguration.BadCountedSet.insert(_:)
- Does: Counts a key: if the key was absent, its count becomes 1; if present, the count is incremented (overflow trap on wrap).
- Calls out: `Dictionary` subscript get/set, `_$sSDMa`.
- Values: new entries count = 1.
- Unsure: none.

## 0x100c3102c Player.NowPlayingConfiguration.remove(tracklistRange:)
- Does: Forwards to FUN_100c31050 (BadCountedSet remove).
- Values: none.

## 0x100c3113c Player.NowPlayingConfiguration.BadCountedSet.remove(_:)
- Does: Decrements a key's count (trap on underflow); when the count reaches 0 the key is removed.
- Values: decrement by 1; removal at count 0.
- Unsure: exact removal branch.

## 0x100c31290 Player.NowPlayingConfiguration.BadCountedSet.makeIterator()
- Does: Creates a Dictionary keys iterator over the counted set (FUN_100c45ccc).
- Values: none.

## 0x100c42ef4 NowPlayingObserver.isSharedListeningSession getter
- Does: Calls Observation registrar `access(keyPath:)`, then returns the Bool at object +0x10.
- Fields: r `NowPlayingObserver::isSharedListeningSession` (+0x10).
- Calls out: `_$s11Observation...Registrar.access(keyPath:)`, `_swift_getKeyPath`, `_swift_beginAccess`.
- Values: none.

## 0x100c427a8 NowPlayingObserver.isSharedListeningSession setter
- Does: Writes the Bool at +0x10 under a modify access. If the value changes it runs `withMutation(of:keyPath:)` so observers are notified; if it is the same it stores without notifying.
- Fields: w isSharedListeningSession (+0x10).
- Calls out: Observation `withMutation`, `_swift_getKeyPath`, `_swift_beginAccess`, `_swift_release`.
- Values: none.

## 0x100c4305c NowPlayingObserver.isSharedListeningSession modify coroutine
- Does: Starts a coroutine frame, calls `access(keyPath:)` and `willSet(keyPath:)`, then yields the address of +0x10.
- Values: none.

## 0x100c4317c NowPlayingObserver.isSharedListeningSession modify finish (FUN_100c4317c, unnamed)
- Does: Ends the coroutine (not in this file).
- Values: none.

## 0x100c4289c NowPlayingObserver.nowPlayingItem setter
- Does: Reads the stored item and compares it with the new value via FUN_100c46ba8. The branch then either stores the new value directly under modify access (FUN_100c48654) or runs `withMutation` with a keypath and FUN_100c486bc.
- Fields: w `_nowPlayingItem` (Ivar offset `_TtCC9MusicCore6Player18NowPlayingObserver::_nowPlayingItem`).
- Calls out: FUN_100112ac4 (read item), FUN_100c46ba8 (compare), FUN_100c48654 (store), Observation `withMutation`, `_swift_endAccess`.
- Values: none.
- Unsure: the observed branch sense. As read, the store-only path runs when the compare returns false and the notify path runs when it returns true, which looks inverted; I could not confirm from this file.

## 0x100c43188 NowPlayingObserver.nowPlayingItem getter
- Does: Registrar `access(keyPath:)` then copies the `nowPlayingItem` out (FUN_100112ac4).
- Values: none.

## 0x100c43450 NowPlayingObserver.nowPlayingItem modify coroutine
- Does: Begins modify access on `_nowPlayingItem` and returns the address. Coroutine frame allocation and access/willSet calls.
- Values: none.

## 0x100c4357c NowPlayingObserver.nowPlayingItem modify finish (FUN_100c4357c, unnamed)
- Does: Ends the modify coroutine (not in this file).
- Values: none.

## 0x100c42a64 NowPlayingObserver.playbackState setter
- Does: Writes the Optional MPCPlayerPlaybackState at `_playbackState` (value word at +0, nil-flag byte at +8). If both old and new are non-nil and equal, it stores without notifying; otherwise it runs `withMutation` (FUN_100c486d8) with the keypath.
- Fields: w `_playbackState` (value, nil flag).
- Calls out: Observation `withMutation`, `_swift_getKeyPath`, `_swift_beginAccess`.
- Values: nil flag = 1 means nil.
- Unsure: none.

## 0x100c43588 NowPlayingObserver.playbackState getter
- Does: Registrar `access(keyPath:)` then returns the Optional playback state (value and nil flag).
- Values: none.

## 0x100c43714 NowPlayingObserver.playbackState modify coroutine
- Does: Coroutine that yields the address of `_playbackState`.
- Values: none.

## 0x100c43840 NowPlayingObserver.playbackState modify finish (FUN_100c43840, unnamed)
- Does: Ends the modify coroutine (not in this file).
- Values: none.

## 0x100c44308 NowPlayingObserver.deinit (deallocating-less `Cfd`)
- Does: Releases `_nowPlayingItem`, the subscriptions array, and the observation registrar.
- Values: none.

## 0x100c443a4 NowPlayingObserver.deinit (`CfD`)
- Does: Same releases as above, then `_swift_deallocClassInstance`.
- Values: none.

## 0x100c47c70 NowPlayingObserver metadata accessor (Ma)
- Does: Returns the class metadata.
- Values: none.

## 0x100c4876c Player.NowPlayingConfiguration Ma (accessor)
- Does: Returns the metadata for the configuration struct.
- Values: none.

## 0x100c487b8 Player.NowPlayingConfiguration.BadCountedSet Ma (accessor)
- Does: Returns the metadata for the counted-set struct (FUN_100006678).
- Values: none.

## 0x100c49e48 Player.ChangeCommand.shouldPerformOnNowPlayingResponse getter
- Does: Returns true when the command's raw value is greater than 5.
- Values: threshold 5.

## 0x100c4a97c Player.InsertCommand.shouldPerformOnNowPlayingResponse getter
- Does: Returns true when the command's raw value is greater than 3.
- Values: threshold 3.

## 0x100ce613c Gliss.Transition…Output.offset default
- Does: Default value of the transition output's `offset` (copies UIOffsetZero).
- Values: UIOffset zero (0, 0).

## 0x100ce614c Gliss.Transition…Output.transform3D default
- Does: Copies `CATransform3DIdentity` (16 doubles, 128 bytes) into the output struct.
- Values: identity transform.

## 0x100d06cc8 TrackMetadata.underlyingItem getter (`CSgvg`, second entry)
- Does: Forwards to the earlier underlyingItem getter (0x1002a7c24).
- Values: none.

## 0x100dad5e8 Gliss.Transition.Output(in:…origin:destination:) [title gliss layout]
- Does: Computes one frame's output for a track-title "gliss" transition between two TrackMetadata values. A progress value `p` (Double, from the object's vtable slot 0xe8) and a direction/mode byte drive the outgoing and incoming layers: horizontal offset, alpha and scale. Outputs about 38 doubles (offsets, alphas, 16-double transforms for both layers), using the bounds width from `CGRectGetWidth`.
- Fields: r transition object vtable slot 0xe8 (progress and mode), the two TrackMetadata values; uses `TrackMetadata ==` (0x10005e420) to decide whether a scale pass applies.
- Calls out: `CATransform3DMakeScale`, `CGRectGetWidth`, FUN_100db4270, FUN_100db53dc, FUN_100db543c, FUN_100112ac4, FUN_1000f5e60, `TrackMetadata ==`.
- Values (as read):
  - Mode/direction byte 1: incoming offset x = `p * width`; alpha/second value 1.0 and y 0.
  - Mode byte 2: fade: second value `1 - p`, offset (0, 0).
  - Other modes: offset x = `-(p * width)`; second value 1.0.
  - Scale in the first pass: `s = p * 0.1 + 1.0` (grows to 1.1), z = 1.0.
  - Second pass (when a flag bit in `local_b0` is set and mode != 2): `s = (p - 1.0) * 0.1 + 1.0` (ranges 0.9 to 1.0).
  - Outgoing offsets for mode 1: `p * width - width`; mode 2: (0, 0) with `p`; other: `width - p * width`.
- Unsure: the exact mapping of the Ghidra-shown vtable slot to `progress` and `mode` (the same slot appears called once as Double and once as a byte); whether the scale pass is tied to "same title" or "different title" (inferred).

## 0x100db31ac Gliss.Transition…Output.transform3D getter
- Does: Copies 16 doubles (128 bytes) out of the output struct (offsets +0x18..+0x90) into the caller's buffer.
- Values: none.

## 0x100db31e0 Gliss.Transition…Output.transform3D setter
- Does: Copies 16 doubles back into the output struct.
- Values: none.

## 0x100db58c0 Gliss.Transition…Output Ma (accessor)
- Does: Metadata accessor (FUN_100006678).
- Values: none.

## 0x100f45c7c JSNowPlayingComponentController.init() (convenience)
- Does: Allocates the object and calls the designated init.
- Values: none.

## 0x100f45ca8 JSNowPlayingComponentController.init() (designated)
- Does: Creates a `JSNowPlayingViewModel` with `mode = 3` and `lyricsMode = 5`, an empty metrics dictionary, empty activity fields, then builds a `JSObject` with a key "viewModel" (9 chars) pointing at the view model and registers it through FUN_100fdaaf8 under a 20-char name at 0x800000010109d960.
- Fields: w `viewModel` (`JSNowPlayingComponentController::viewModel`); w view-model `mode`, `lyricsMode`, `currentMetricsDictionary`, `playActivityFeatureName`, `playActivityRecommendationData`, `editorialID`.
- Calls out: `JSNowPlayingViewModel` metadata, `JSObject.init(type:)` (FUN_100f00aa4 and `_$s11MusicJSCore8JSObjectC4type...`), `_swift_initStackObject`, `_swift_setDeallocating`, `_swift_allocObject`, FUN_100f45ecc, FUN_100fdaaf8.
- Values: `mode` raw 3 (see Mode below; 3 is nil here, inferred), `lyricsMode` raw 5.
- Unsure: the 20-char registration name.

## 0x100f45e9c JSNowPlayingComponentController.viewModel getter
- Does: Returns the `viewModel` reference.
- Values: none.

## 0x100f45ebc JSNowPlayingComponentController.cxx_destruct
- Does: Empty destructor (no teardown).
- Values: none.

## 0x100f45f34 JSNowPlayingComponentController Ma (singleton metadata)
- Does: Lazy singleton metadata accessor.
- Values: none.

## 0x100f831fc JSNowPlayingViewModel.init(type:) (`fc` variant)
- Does: Allocates the view model, sets `mode = 3`, `lyricsMode = 5`, empty metrics dictionary, empty activity fields, then calls the JSObject base init with the type.
- Fields: w mode, lyricsMode, currentMetricsDictionary, playActivityFeatureName, playActivityRecommendationData, editorialID.
- Values: mode raw 3, lyricsMode raw 5.

## 0x100f832a8 JSNowPlayingViewModel.Action init?(rawValue: String)
- Does: Switch on the raw string (with a cached switch table), returning the case index. Any unknown string maps to index 30 (0x1e).
- Values: 31 cases; unknown = 30.

## 0x100f832ac JSNowPlayingViewModel.Action.rawValue getter
- Does: Maps the case index to its raw string (switch over about 40 cases, some of which fall through).
- Values (decoded where the literal is short):
  - 0: unknown 22-char literal at 0x800000010109cd80
  - 1 and 0x1e: a string built from "y","l","i","s" fallthrough (not decoded with confidence)
  - 2: "autoPlay"
  - 3: "autoPlayOff"
  - 4: "by…" fallthrough (not decoded)
  - 5: "createStation"
  - 6: unknown 18-char literal at 0x800000010109ce20
  - 7: "download"
  - 8: "favorite"
  - 9: "sh…" fallthrough (not decoded)
  - 10: "hate"
  - 0xb, 0xc, 0x24, 0x28: "hide" (0x65646968)
  - 0xd: "playLater"
  - 0xf: "reportConcern"
  - 0x11: "share"
  - 0x12: "sharePlay"
  - 0x13: "shareLyrics" family
  - 0x14: unknown 17-char literal at 0x800000010109cdc0
  - 0x15: "story"
  - 0x16: "showHistory"
  - 0x1a: "viewAlbum"
  - 0x1c: unknown 23-char literal at 0x800000010109cd60
  - 0x1d: unknown 22-char literal at 0x800000010109cd80 (shared with 0)
- Unsure: the fallthrough groups; the unknown long literals; the 0x1e default.

## 0x100f83780 JSNowPlayingViewModel.Mode init?(rawValue: String)
- Does: Maps the raw string to the Mode index via a string switch. Unknown strings map to 3, which is the nil case (inferred).
- Values: 0, 1, 2 valid; 3 = nil.

## 0x100f83784 JSNowPlayingViewModel.Mode.rawValue getter
- Does: Maps the Mode index to its raw string.
- Values: 0 = "controls"; 1 = "lyrics"; other (2) = "upNextQueue".

## 0x100f83bdc JSNowPlayingViewModel.TimeSyncingPrecision init?(rawValue:)
- Does: Maps the string to a precision via a string switch. Result 2 for the first case, 1 for the second, 0 (nil) if not found.
- Values: first raw string "lineByLine" (match gives 2); second 18-char literal (match gives 1).

## 0x100f83c30 JSNowPlayingViewModel.TimeSyncingPrecision.rawValue getter
- Does: Returns the raw string.
- Values: index 0 = "lineByLine"; index 1 = 18-char literal at 0x800000010109ec10.

## 0x100f84180 JSNowPlayingViewModel.mode getter
- Does: Reads the Mode? byte at offset `mode` under access.
- Values: none.

## 0x100f841c8 JSNowPlayingViewModel.mode setter
- Does: Writes the Mode? byte via FUN_100f841e8 (with FUN_100f83ea8 as the didSet/notify path).
- Values: none.

## 0x100f84248 JSNowPlayingViewModel.mode modify coroutine
- Does: Coroutine that yields the address of `mode`.
- Values: none.

## 0x100f842cc JSNowPlayingViewModel.mode modify finish (FUN_100f842cc, unnamed)
- Does: Ends the modify coroutine (not in this file).
- Values: none.

## 0x100f84de8 JSNowPlayingViewModel.currentMetricsDictionary getter
- Does: Returns the metrics dictionary under access (retain).
- Values: none.

## 0x100f84e34 JSNowPlayingViewModel.currentMetricsDictionary setter
- Does: Stores the new dictionary and releases the old one (FUN_100f8487c).
- Values: none.

## 0x100f84e9c JSNowPlayingViewModel.currentMetricsDictionary modify coroutine
- Does: Yields the address of `currentMetricsDictionary`.
- Values: none.

## 0x100f84fac JSNowPlayingViewModel.MetricsValue == (`__derived_enum_equals`)
- Does: Derived equality for the metrics value enum. Cases 0 and 1 compare Float bit patterns (with a tag check), case 2 compares Floats with `==`, case 3 compares Strings.
- Calls out: `_stringCompareWithSmolCheck`.
- Values: none numeric.
- Unsure: the exact tag meanings (Ghidra shows floats and a tag byte; inferred as Float/Bool and String cases).

## 0x100f84fcc JSNowPlayingViewModel.handleMetricsEvent(event:impressions:pageDetailsProvider:)
- Does: Converts a metrics event into a dictionary: maps the event's action to its raw string (via Action.rawValue), maps the event's kind byte at offset 0x14 to a mode string, attaches the metrics dictionary and an impressions batch (JSImpressionsBatch), then posts to the main queue through `OS_dispatch_queue.asyncOnMainIfNeeded`. Action 0x1e (unknown) is dropped.
- Calls out: FUN_100f31238, FUN_100f85710, `JSBridge.shared`, `Metrics.Event.metricsDictionary`, `JSImpressionsBatch` init (FUN_100f4b850), `asyncOnMainIfNeeded`, `_objc_allocWithZone`, `NSNull`, `_swift_allocObject`.
- Values (event kind byte):
  - 0: "button"
  - 1: unknown 16-char literal at 0x8000000101091600
  - 2: "track"
  - 3: "trackButton"
  - default: unknown 21-char literal at 0x80000001010915e0
- Unsure: literal for kind 1 and the default.

## 0x100f8538c JSNowPlayingViewModel.init(type:) (`fc` variant)
- Does: Same defaults as the other init (mode 3, lyricsMode 5, empty dictionary and activity fields), then JSObject init.
- Values: mode 3, lyricsMode 5.

## 0x100f85418 JSNowPlayingViewModel.cxx_destruct
- Does: Releases `currentMetricsDictionary`.
- Values: none.

## 0x100f85428 JSNowPlayingViewModel.handleMetricsEvent (thunk)
- Does: Thunk to 0x100f84fcc.
- Values: none.

## 0x100f85c88 JSNowPlayingViewModel Ma (accessor)
- Does: Returns class metadata.
- Values: none.

## 0x100f85dec JSNowPlayingViewModel.Action Ma (accessor)
- Does: Returns the Action enum metadata.
- Values: none.

## 0x100f85dfc JSNowPlayingViewModel.Mode Ma (accessor)
- Does: Returns the Mode enum metadata.
- Values: none.

## 0x100f85eb8 JSNowPlayingViewModel.TimeSyncingPrecision Ma (accessor)
- Does: Returns the enum metadata.
- Values: none.

## 0x100f85ed4 JSNowPlayingViewModel.MetricsValue Ma (accessor)
- Does: Returns the enum metadata.
- Values: none.

## 0x101002e2c JSNowPlayingComponentController.init(type:headerConfigurationHandler:) (`C` variant)
- Does: Reports an unimplemented initializer (stdlib fatal).
- Values: none.

## 0x101002e5c JSNowPlayingComponentController.init(type:headerConfigurationHandler:) (`c` variant)
- Does: Calls the unimplemented-initializer report, whose message names "MusicJSCore.JSBackgroundFetchManager" (the string does not match the class; copy-paste in source is likely, inferred).
- Values: none.
- Unsure: the class named in the message.

## 0x10100493c AudioSessionSource.Configuration.participatesInNowPlayingAppPolicy init
- Does: Thunk that jumps to a jump-table entry.
- Values: none.

## 0x101004e6c MediaCoreUI.NowPlayingArtworkBackground.AspectRatio.square getter
- Does: Thunk (jump-table) to the square aspect-ratio value.
- Values: not visible in this file (1:1 inferred from the name).

## 0x101004e7c MediaCoreUI.NowPlayingArtworkBackground.AspectRatio.tall3x4 getter
- Does: Thunk to the 3:4 aspect-ratio value.
- Values: 3:4 inferred from name; actual value not visible.

## 0x101004e8c NowPlayingArtworkBackground.init(videoURL:showsPlainMotion:maximumMotionSize:artworkAspectRatio:staticArt:)
- Does: Thunk to the real initializer.
- Values: none.

## 0x101004e9c NowPlayingArtworkBackground.init(videoURL:namespace:treatment:staticArt:)
- Does: Thunk to the real initializer.
- Values: none.

## 0x101004eac NowPlayingCustomArtworkBackground.AspectRatio.tall3x4 getter
- Does: Thunk.
- Values: none visible.

## 0x101004ebc NowPlayingCustomArtworkBackground.init(videoURL:maximumMotionSize:artworkAspectRatio:layoutRegion:effectConfiguration:staticArt:)
- Does: Thunk.
- Values: none visible.

## 0x101004ecc NowPlayingArtworkBackgroundTreatment.init(contentMode:)
- Does: Thunk.
- Values: none visible.

## 0x101004edc NowPlayingArtworkBackgroundTreatment Ma (accessor)
- Does: Thunk to metadata accessor.
- Values: none.

## 0x101004eec NowPlayingArtworkRestrictionsMonitor.$isMotionDisabled publisher getter
- Does: Thunk.
- Values: none.

## 0x101004efc NowPlayingArtworkRestrictionsMonitor.shared getter
- Does: Thunk.
- Values: none.

## 0x101004f0c NowPlayingArtworkRestrictionsMonitor Ma (accessor)
- Does: Thunk.
- Values: none.

## 0x101004f1c NowPlayingCustomArtworkBackgroundView.set(staticArt:videoURL:maximumMotionSize:)
- Does: Thunk.
- Values: none visible.

## 0x101004f2c NowPlayingCustomArtworkBackgroundView.update(effectConfiguration:layoutRegion:animation:)
- Does: Thunk. Takes an optional Animation and a CGRect layout region.
- Values: none visible.

## 0x101004f3c NowPlayingCustomArtworkBackgroundView.Animation.linear(duration:)
- Does: Thunk.
- Values: duration parameter; the value is not visible here.

## 0x101004f4c NowPlayingCustomArtworkBackgroundView.Animation.spring(stiffness:damping:)
- Does: Thunk. The parameter names confirm a spring animation with stiffness and damping inputs.
- Values: not visible in this file.

## 0x101004f5c NowPlayingCustomArtworkBackgroundView.Animation Ma (accessor)
- Does: Thunk.
- Values: none.

## 0x101004f6c NowPlayingCustomArtworkBackgroundView Ma (accessor)
- Does: Thunk.
- Values: none.

## 0x101004f7c NowPlayingCustomArtworkBackgroundEffectConfiguration.Length.length(_:) static
- Does: Thunk.
- Values: none visible.

## 0x101004f8c NowPlayingCustomArtworkBackgroundEffectConfiguration.Length.toEdge static
- Does: Thunk.
- Values: none visible.

## 0x101004f9c NowPlayingCustomArtworkBackgroundEffectConfiguration.Length Ma (accessor)
- Does: Thunk.
- Values: none.

## 0x101004fac NowPlayingCustomArtworkBackgroundEffectConfiguration.Blur.defaultMaxRadius static
- Does: Thunk.
- Values: not visible.

## 0x101004fbc Blur.Edge.init(startInset:length:intensityCurve:maxIntensity:)
- Does: Thunk. Blur edge parameters are start inset, length, intensity curve and max intensity.
- Values: not visible.

## 0x101004fcc Blur.Edge.none static
- Does: Thunk.
- Values: none.

## 0x101004fdc Blur.Edge Ma (accessor)
- Does: Thunk.
- Values: none.

## 0x101004fec Blur.right setter
- Does: Thunk.
- Values: none.

## 0x101004ffc Blur.bottom setter
- Does: Thunk.
- Values: none.

## 0x10100500c Blur.init(maxRadius:top:left:bottom:right:)
- Does: Thunk.
- Values: not visible.

## 0x10100501c Blur Ma (accessor)
- Does: Thunk.
- Values: none.

## 0x10100502c EffectConfiguration.init(blur:scrim:replica:)
- Does: Thunk.
- Values: none.

## 0x10100503c EffectConfiguration.blur modify
- Does: Thunk.
- Values: none.

## 0x10100504c Scrim.Edge.init(startInset:length:isHidden:)
- Does: Thunk.
- Values: none visible.

## 0x10100505c Scrim.Edge.none static
- Does: Thunk.
- Values: none.

## 0x10100506c Scrim.Edge Ma (accessor)
- Does: Thunk.
- Values: none.

## 0x10100507c Scrim.left setter
- Does: Thunk.
- Values: none.

## 0x10100508c Scrim.init(color:intensityCurve:top:left:bottom:right:)
- Does: Thunk.
- Values: none visible.

## 0x10100509c Scrim.right setter
- Does: Thunk.
- Values: none.

## 0x1010050ac Scrim.bottom setter
- Does: Thunk.
- Values: none.

## 0x1010050bc Scrim Ma (accessor)
- Does: Thunk.
- Values: none.

## 0x1010050cc EffectConfiguration.scrim modify
- Does: Thunk.
- Values: none.

## 0x1010050dc Replica.Axis.default static
- Does: Thunk.
- Values: none visible.

## 0x1010050ec Replica.init(minScale:) (on Axis)
- Does: Thunk.
- Values: min scale (not visible).

## 0x1010050fc Replica.Axis Ma (accessor)
- Does: Thunk.
- Values: none.

## 0x10100510c Replica.init(horizontal:vertical:)
- Does: Thunk.
- Values: none visible.

## 0x10100511c Replica Ma (accessor)
- Does: Thunk.
- Values: none.

## 0x10100512c EffectConfiguration Ma (accessor)
- Does: Thunk.
- Values: none.

## 0x101008fac Music.AppPlayer.requiresNowPlayingTransition getter (protocol extension)
- Does: Thunk to the protocol-extension default.
- Values: none.

## 0x101015480 objc_stub::_initiatePlaybackForItem:shouldPushNowPlaying:
- Does: Objective-C message send stub for `_initiatePlaybackForItem:shouldPushNowPlaying:`.
- Values: none.

## 0x101021be0 objc_stub::musicNowPlayingViewController
- Does: Objective-C message send stub.
- Values: none.

## 0x10102d380 objc_stub::shouldPushNowPlayingOnNextPlaybackManagerCall
- Does: Objective-C message send stub (Bool property).
- Values: none.

## 0x10002c9ac FUN_10002c9ac (Player: push now-playing configuration)
- Does: Reads the Player's nowPlayingConfiguration, the current playback host's `playingItemProperties`, `queueSectionProperties` and `tracklistRange`. If the item or queue properties or the tracklist range differ, it writes them to the playback host and to its request/data-source. It then reloads the now-playing data-source if the engine is in state 2: a full reload when only the range changed, otherwise a "significant request change" reload.
- Fields: r/w `Player::nowPlayingConfiguration` (3-word struct), `Player::engineState` (byte, state 2 = active), `Player::___lazy_storage___nowPlayingDataSource`, data-source `controller`.
- Calls out: FUN_100026098 (host lookup), FUN_1000263f8 (tracklistRange of config), FUN_10002649c (request lookup), objc `playingItemProperties`, `queueSectionProperties`, `tracklistRange`, `setPlayingItemProperties:`, `setQueueItemProperties:`, `setQueueSectionProperties:`, `setTracklistRange:`, `containsPropertySet:`, `setNeedsReload`, `setNeedsReloadForSignificantRequestChange`.
- Values: engine state 2; flag 1 means "properties changed".
- Unsure: which host object FUN_100026098 returns.

## 0x100055fe8 FUN_100055fe8 (TrackMetadata static helper)
- Does: Swift-once guarded helper that reads a static TrackMetadata sentinel into the output buffer.
- Calls out: `_swift_once`, FUN_100005f84.
- Values: none.

## 0x10023cf74 FUN_10023cf74 (NowPlayingTransitionsButton.init(frame:) body)
- Already described above at its named address 0x10023cf74 entry.

## 0x10023d7a8 FUN_10023d7a8 (NowPlayingTransitionsButton.init(coder:) body)
- Already described above at its named address.

## 0x10031927c FUN_10031927c (ApplicationMainMenu.showNowPlaying body)
- Already described above at its named address.

## 0x100a629cc FUN_100a629cc (static default-value helper)
- Does: Calls a generic metadata getter and stores its default value into the result (one-line helper).
- Values: none.

## 0x100bff054 FUN_100bff054 (Optional StringKind store)
- Does: Copies an Optional StringKind into the destination via the value witness.
- Values: none.

## 0x100c02430 FUN_100c02430 (StringKind initializeWithCopy helper)
- Does: Copies a value via the witness for the given generic metadata.
- Values: none.

## 0x100060080 FUN_100060080 (StringKind copy helper)
- Does: Copies a StringKind via the value witness (initializeWithCopy).
- Values: none.

## 0x100bffe80 FUN_100bffe80 (StringKind assign helper)
- Does: Assigns a StringKind via the value witness (assignWithCopy).
- Values: none.

## 0x10005a81c FUN_10005a81c (String? copy helper)
- Does: Copies an Optional String-like value via witness.
- Values: none.

## 0x100bfff5c FUN_100bfff5c (AttributedString protocol witness table)
- Does: Lazily creates the witness table for the AttributedString protocol conformance (cached in a global).
- Values: none.

## 0x100c005ec FUN_100c005ec (static TrackMetadata sentinel helper)
- Does: Swift-once guarded helper that copies a static TrackMetadata sentinel out through FUN_100060080.
- Values: none.

## Summary

Classes covered (all from the Music / MusicCore / MusicJSCore / MediaCoreUI / SwiftMedia / MusicUI modules, plus objc stubs):
- MusicCore.Player (and its nested NowPlayingConfiguration, BadCountedSet, ChangeCommand, InsertCommand, NowPlayingObserver).
- MusicCore.NowPlaying.TrackMetadata (and its StringKind enum, and the static sentinels `empty`/`loading`, inferred).
- Music.NowPlayingTransitionsButton, Music.ApplicationMainMenu (showNowPlaying).
- MusicCore Gliss.Transition.Output (title "gliss" transition).
- MusicJSCore.JSNowPlayingComponentController and JSNowPlayingViewModel (Mode, TimeSyncingPrecision, Action, MetricsValue, Event handling).
- MediaCoreUI NowPlayingArtworkBackground, NowPlayingCustomArtworkBackground (View, Animation, EffectConfiguration with Blur/Scrim/Replica) — almost all thunks; the real numbers live elsewhere.
- SwiftMedia AudioSessionSource.Configuration, MPNowPlayingInfoAudioFormat / MPNowPlayingAudioFormatBadging (format labels), ModelObjectBackedStoreItemMetadata, Logger extensions.
- No CarPlay functions in this batch (nothing was skipped for CarPlay).

Roles for Now Playing (as read; inferences marked):
- Player/NowPlayingObserver hold the now-playing configuration, the current item, playback state and a "shared listening" flag, and push configuration changes to the playback host (FUN_10002c9ac).
- TrackMetadata is the value type the Now Playing UI renders: id, title, subtitle (plain or attributed), artwork catalog, and a flag. Built per item type (song, movie, TV episode, radio station). Fallback title is "Unknown Title"; a "Playing" string is used in the player-path init.
- The title "gliss" transition (Gliss.Transition.Output) drives slide, fade, and a 1.1 to 1.0 scale on track change.
- JS side (MusicJSCore) carries the Now Playing view model: mode (controls, lyrics, upNextQueue), lyricsMode/TimeSyncingPrecision (lineByLine), actions such as autoPlay, favorite, hate, playLater, reportConcern, share, sharePlay, and metrics event kinds (button, track, trackButton).
- NowPlayingTransitionsButton is a UIButton with a transition-style image (template-rendered, selected state tinted black), corner radius 7.0 with continuous curve.
- MediaCoreUI custom artwork background exposes blur/scrim/replica effect settings and spring/linear animations, but the numeric values are not in this file.

Top functions to look at next (by address):
1. 0x100dad5e8 Gliss.Transition.Output(in:...) : the per-frame math for the title transition (slide, fade, scale 1.1, 0.9 to 1.0).
2. 0x100c00d0c TrackMetadata.init(_:in:explicitBadgeConfigurator:) : item-type dispatch and fault log.
3. 0x10002c9ac FUN_10002c9ac : the Player push of configuration, with the reload policy.
4. 0x100c00654 TrackMetadata.init(playerPath:item:subtitled:) : "Playing" title and the subtitle/byline setup.
5. 0x10005e420 TrackMetadata == : which fields define identity for the UI.
6. 0x100f45ca8 JSNowPlayingComponentController.init() : mode 3, lyricsMode 5 defaults.
7. 0x100f84fcc JSNowPlayingViewModel.handleMetricsEvent : event-kind strings and the main-queue dispatch.
8. 0x100f832ac Action.rawValue : the full action string table.
9. 0x10023cf74 NowPlayingTransitionsButton.init(frame:) : corner radius 7.0, state images, trait handler.
10. 0x100b5d9c0 MPNowPlayingAudioFormatBadging.debugDescription : Dolby Atmos, Dolby Audio, lossless, lossy stereo, spatial audio labels.
