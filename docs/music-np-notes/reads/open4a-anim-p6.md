# open4a anim-p6: read of /home/user/ghidra-out/batches/open4a/anim-p6.c

Source: Ghidra decompile of Apple's iOS 27 Music.app, 15 functions in file order.
Conventions from the file: `unaff_x20` is Swift self; `_TtC...::name` is a field name; `objc_stub::sel` is an ObjC message send.

Scope note: this file contains no Queue or Lyrics open/close animator, no spring (mass, stiffness, damping), no duration, no curve and no option flags. The header said it did; it does not. The functions below are setup, accessor, metrics and layout-free helpers. Anything about animation is marked inferred.

---

## 0x100780ca0 — FUN_100780ca0 (level 1)

- **Does:** Initializes a Swift object at self (fields at offsets 0x10 to 0x68), stores two arguments at +0x20 and +0x28, allocates a 0x18-byte heap box and sets up a weak reference in it, retains five objects, and hands a closure (FUN_100780dfc) and the box to FUN_10077e398. It then does the same with a second box and closure FUN_100780e20. Likely the setup for two observers or callbacks (inferred).
- **Fields:** self+0x10 = 0; +0x18 = empty array storage (`PTR___swiftEmptyArrayStorage`); +0x20 = param_1; +0x28 = param_2; +0x30 = byte 0; +0x38, +0x40, +0x50 = `0xf000000000000007` (an empty/nil enum payload pattern, inferred); +0x48 = 0; +0x58 = 0; +0x60 = 0; +0x68 = 0. Field names are not shown.
- **Calls:** `_swift_allocObject`, `_swift_weakInit` (twice), `FUN_10077e398` (twice), `_swift_release_n`, `_swift_release_x19`, `_swift_retain_x19`, `_swift_retain_x20`, `_swift_retain_x21`, `_swift_retain_x22`, `_swift_retain_x23`. Closures: `FUN_100780dfc`, `FUN_100780e20` (not in this file).
- **Values:** `0xf000000000000007` (three stores); allocation size `0x18`; alignment mask `7`; weak slot at box+`0x10`; `_swift_release_n(box, 2)` twice. No timing or animation numbers.
- **Unsure:** What FUN_10077e398 does (inferred: registers a closure or observer). Whether the two closures drive any animation. Which of the five retained objects is the Queue or Lyrics view. Called by FUN_1006b85bc, not in this file.

## 0x10085891c — FUN_10085891c (level 0)

- **Does:** Calls FUN_10007d790 and returns. A thin wrapper.
- **Fields:** none.
- **Calls:** `FUN_10007d790`.
- **Values:** none.
- **Unsure:** What FUN_10007d790 does. Called by FUN_10069fd10 and FUN_1006b85bc.

## 0x100930f74 — FUN_100930f74 (level 1)

- **Does:** Returns a Swift `String` (two 64-bit words). If the presented view controller is an instance of a certain class (checked with `_swift_dynamicCastClass` against `FUN_1006c0270(0)`), it returns the literal "Now Playing". Otherwise it reads the selected tab (`objc_stub::selectedTab`), maps the tab index (from `FUN_100061fec`) to a string discriminator, passes that through `Foundation.capitalized` (`__sSy10FoundationE11capitalizedSSvg`), releases the discriminator and returns the result. Probably a label for the current screen (inferred), e.g. for an accessibility or metrics name.
- **Fields:** self+0x28 holds the view controller/host object that is read.
- **Calls:** `objc_stub::presentedViewController`, `objc_stub::selectedTab`, `FUN_1006c0270(0)` (class metadata), `_swift_dynamicCastClass`, `FUN_100061fec` (tab index, byte), `FUN_100008ed8(0)` (String metadata), `__sSy10FoundationE11capitalizedSSvg`, `_swift_bridgeObjectRelease`, `_objc_retainAutoreleasedReturnValue`, `_objc_release_x20`.
- **Values:**
  - "Now Playing" (11 bytes): `0x79616c5020776f4e` + `0xeb00000000676e69`.
  - Small-string discriminators by tab index (only the length is recovered; the decompile sets only the discriminator, so the text is not):
    - index 0: `0xe7...` (length 7)
    - index 1: `0xe4...` (length 4, also the default when no tab)
    - index 2: `0xe3...` (length 3)
    - index 3: `0xe5...` (length 5)
    - index 4 and 5: `0xe6...` (length 6)
    - index 6: `0xe9000000000000` + `73` (length 9, inferred)
    - any other index: `0xe4...` (length 4)
  - `bVar1 < 4`, `< 2`, `== 0`, `== 2`, `< 6`, `== 6`: index bands.
- **Unsure:** The real tab names (the text cannot be recovered from the discriminators). Which class `FUN_1006c0270(0)` is (inferred: the Now Playing view controller). Whether the result feeds the Queue or Lyrics open/close animation (inferred: no animation here).

## 0x100a72c18 — `MetricsEvent.Click.ActionDetails` init from `[Key]` (level 1)

- **Does:** Calls `FUN_100a756bc` to build the value, releases the bridged array argument, and returns the result.
- **Fields:** none.
- **Calls:** `FUN_100a756bc`, `_swift_bridgeObjectRelease`.
- **Values:** none.
- **Unsure:** Contents of `FUN_100a756bc`. Metrics, not animation.

## 0x100a72c74 — `MusicKit.Item.metricsContentType` getter (level 1)

- **Does:** Tries a dynamic cast of the item to a known type. On success it takes the value and returns it. On failure it describes the dynamic type name, lowercases it, and appends a suffix from `FUN_100a75b84`, returning a String. Metrics, not animation.
- **Fields:** none.
- **Calls:** `___chkstk_darwin`, `FUN_100005760`, `FUN_100008748`, `FUN_10000ab18`, `FUN_100068cb4`, `FUN_1005cfec8`, `FUN_100a75ad0`, `FUN_100a75b84`, `_$sSS10describingSSx_tclufC`, `_$sSS6append10contentsOfy...`, `_$sSs10lowercasedSSyF`, `_swift_dynamicCast`, `_swift_getDynamicType`, `_swift_getMetatypeMetadata`, `_swift_bridgeObjectRelease`.
- **Values:** `0x40` (metadata offset into the type's value witness table), `0xf` and `0xfffffffffffffff0` (16-byte alignment mask), `6` (cast flags), `1` (argument to FUN_1005cfec8 and FUN_100a75ad0).
- **Unsure:** The cast target type (`DAT_101452ea8`). What the appended text is.

## 0x100b2343c — `MetricsEvent.Click.init(targetIdentifier:targetType:actionType:actionURL:locations:location:context:details:page:snapshotImpressions:)` (level 1)

- **Does:** Fills a `MetricsEvent.Click` struct: stores the identifier and type bytes, the action URL, the locations and context fields, the details (two 2-byte/word groups), the optional `Page`, and the snapshot impressions. Metrics, not animation.
- **Fields (offsets inside the Click struct, from its metadata, unnamed here):** +0x4c byte cleared; +0x50 pair zeroed; +0x0 and +0x8 get params 2 and 3; +0x10 byte = param 4; +0x11 byte = param 5; +0x1c gets param 6 (`FUN_100042938`); +0x20 gets param 7; +0x24 pair = params 8, 9; +0x28 pair = params 10, 11; +0x28+0x10 = param 12; +0x28+0x18 (2 bytes) = param 13; +0x2c = param 15; +0x30 pair from Page field 0; +0x34 pair from Page field 2; +0x38 URL optional (copied, or nil); +0x3c from Page field 0x1c; +0x40 byte from Page field 0x24; +0x44 byte from Page field 0x2c (nil gives 2); +0x48 pair from Page field 0x20.
- **Calls:** `__s9MusicCore12MetricsEventV5ClickVMa`, `__s9MusicCore12MetricsEventV4PageVMa`, `__s10Foundation3URLVMa`, `FUN_100042938`, `FUN_1000f5e60`, `FUN_100112ac4`, `FUN_100b30584`, `_swift_bridgeObjectRetain`, value-witness calls on the Page type.
- **Values:** Struct offsets `0x4c`, `0x50`, `0x1c`, `0x20`, `0x24`, `0x28`, `0x30`, `0x34`, `0x38`, `0x3c`, `0x40`, `0x44`, `0x48`, `0x2c`; `2` (nil byte in the page-type enum); `1` (the "is nil" tag for Optional checks).
- **Unsure:** The metrics field names (only the mangled name gives them). Not animation.

## 0x100b23774 — `MetricsEvent.Click` metadata accessor (level 1)

- **Does:** Calls `FUN_1000057d4` with the Click type's metadata descriptor to return its metadata. Plain accessor.
- **Fields:** none.
- **Calls:** `FUN_1000057d4`.
- **Values:** `0x101454ea0` (metadata cache slot, address only), `0x0` (the request argument).
- **Unsure:** None beyond the call.

## 0x100b57614 — `MPModelPlaylist.defaultKind` class getter (level 1)

- **Does:** Returns the default playlist kind by sending a class message to `MPModelPlaylist`, using a key built by `FUN_100b57b00`. Media-library, not animation.
- **Fields:** none.
- **Calls:** `FUN_100b57b00`, `_objc_opt_self`, `objc_stub::FUN_101020a80`, `_objc_retainAutoreleasedReturnValue`, `_objc_release_x20`.
- **Values:** `0` (the optional argument to the message send).
- **Unsure:** The selector behind `FUN_101020a80`.

## 0x100b592d8 — `MPMediaLibrary.device` class getter (level 1)

- **Does:** Gets `MPMediaLibrary` as an ObjC class, calls `objc_stub::deviceMediaLibrary` and returns it. If the result is nil, it hits a software breakpoint (`SoftwareBreakpoint(1, 0x100b59308)`) that does not return, i.e. a trap for a missing device library. Not animation.
- **Fields:** none.
- **Calls:** `_swift_getObjCClassFromMetadata`, `objc_stub::deviceMediaLibrary`, `_objc_retainAutoreleasedReturnValue`, `SoftwareBreakpoint`.
- **Values:** `1` (breakpoint kind), address `0x100b59308` (trap site).
- **Unsure:** Whether a nil device library is reachable.

## 0x100c08708 — `MPCPlayerRequestTracklistRange.upNextPlayingItems` accessor (level 1)

- **Does:** Returns the address of a static value (`...upNextPlayingItemsZ`). Plain accessor for the Up Next playing-items range (the name is the queue part of Now Playing, inferred).
- **Fields:** none.
- **Calls:** none.
- **Values:** none.
- **Unsure:** The static's value.

## 0x100c30de4 — `Player.NowPlayingConfiguration.insert(_: MPCPlayerRequestTracklistRange)` (level 1)

- **Does:** Forwards to `FUN_100c30e08`. Thin wrapper. Inferred: inserts a queue range into the Now Playing configuration. This is the queue-related path, not an animation.
- **Fields:** none.
- **Calls:** `FUN_100c30e08`.
- **Values:** none.
- **Unsure:** What `FUN_100c30e08` does.

## 0x100c8e06c — `GroupActivitiesManager.participantsCount` getter (level 1)

- **Does:** Builds two key paths and reads a Combine `@Published` property through the enclosing-instance accessor, then releases two objects and returns the Int. Not animation.
- **Fields:** the `@Published` wrapper on the manager (the field name is not shown; the key-path data is `DAT_10113ea70` and `DAT_10113ea98`).
- **Calls:** `_swift_getKeyPath` (twice), `_$s7Combine9PublishedV18_enclosingInstance...`, `_swift_release_x19`, `_swift_release_x21`.
- **Values:** none.
- **Unsure:** Which property the key paths point to.

## 0x100c900a8 — `GroupActivitiesManager.hasJoined` getter (level 1)

- **Does:** If `session` is nil (`_TtC9MusicCore22GroupActivitiesManager::session` == 0), it sets the state to "not joined" and returns false. Otherwise it reads `session.state` and compares it to `.joined` through `==` on Optional. Its arrays and optionals are cleaned up on each path. Returns a Bool. Not animation.
- **Fields:** `GroupActivitiesManager::session` (the one named field in this file).
- **Calls:** `___chkstk_darwin`, `FUN_100005760`, `FUN_100027454`, `FUN_1000f5e60`, `FUN_100112ac4`, `_$s15GroupActivities0A7SessionC5stateAC5StateOyx_Gvg`, `_$sSQ2eeoiySbx_xtFZTj` (Optional `==`), `_swift_release_x20`, `_swift_retain_x20`.
- **Values:** `0`/`1` for the nil/present tags; `0x10` (metadata `+0x30` offset used for the second value); `0x40` (size from value-witness table); `0xf` and `0xfffffffffffffff0` (alignment mask).
- **Unsure:** The `GroupActivities.Session.State.joined` case id (`...joinedyAEyx_GAGmAA0A8ActivityRzlFWC_...`, read here only as an address).

## 0x100d04d04 — `UIView.SafeAreaBarRegions.none` static accessor (level 1)

- **Does:** Runs `swift_once` for the static on first use, then returns the static `none`. Layout-related name only: `SafeAreaBarRegions` is a UIKit option set (inferred: it picks which bar regions are safe areas). No timing or spring values.
- **Fields:** none.
- **Calls:** `_swift_once`, `FUN_100d04cf0` (the once-initializer).
- **Values:** `-1` (the swift_once sentinel for `DAT_10145d598`).
- **Unsure:** The value of `none` (the once-initializer is not in this file).

## 0x100e12140 — `GenericMusicItem.inner` getter (level 1)

- **Does:** Switches on the enum case of a generic music item and returns the inner value: `album`, `artist`, `composer`, `editorialItem`, `genre`, `musicMovie`, `musicVideo`, `playlist`, `radioShow`, `recordLabel`, `socialProfile`, `song`, `station`, `tvEpisode`, `tvSeason`, `tvShow`, `uploadedAudio`, `uploadedVideo`, `curator`, `creditArtist` (these match the `enum` case ids). For `other`, it returns nil. For each case it stores the boxed value and the existential type/witness table, then calls `FUN_100e13b10` (existential boxing) or `FUN_10002aba4` and `_swift_bridgeObjectRelease` for the other case. Not animation.
- **Fields:** the enum payload (case discriminator and boxed payload).
- **Calls:** `___chkstk_darwin`, `FUN_10002aba4`, `FUN_100e13b10`, metadata accessors for each music type (`_$s8MusicKit5AlbumVMa`, `_$s16MusicKitInternal8ComposerVMa`, and others), `_swift_bridgeObjectRelease`.
- **Values:** stack buffer `0x400` bytes (`auStack_440 [128]` = 1024 bytes, offset `-0x400`); `0x408` (payload offset inside that buffer for the `other` case); `0x0` (nil fill for `other`); `0xf` and `0xfffffffffffffff0` (16-byte alignment).
- **Unsure:** The meaning of each case's tag ints (they come from `...FWC_` symbols, not decoded here). Nothing about animation.

---

## Summary

**Animations found in this file: none.** The file has no open or close animator for Now Playing's Queue or Lyrics: no `CASpringAnimation`, `UIViewPropertyAnimator`, `UIView.animate`, `CADisplayLink`, spring mass/stiffness/damping, duration, curve or option flags. Every number in it is a struct offset, a tag, a Swift metadata or alignment constant, or a string discriminator.

What the file does contain, in order:
- Object setup with two callbacks (0x100780ca0), which may register observers for a view that does animate (inferred). No motion values here.
- A label function (0x100930f74) that returns "Now Playing" when a presented Now Playing controller is up, otherwise a length-coded tab label. Inferred: used for naming or accessibility, not for motion.
- Queue-related wrapper (0x100c30de4 `NowPlayingConfiguration.insert`) and an Up Next accessor (0x100c08708). Inferred: queue data, not animation.
- Metrics (0x100a72c18, 0x100a72c74, 0x100b2343c, 0x100b23774): click event construction.
- Playlist, media-library, group-activities and item accessors (0x100b57614, 0x100b592d8, 0x100c8e06c, 0x100c900a8, 0x100d04d04, 0x100e12140).

Where to go next for the actual animators: the callers and closures named in this file (FUN_1006b85bc, FUN_100780dfc, FUN_100780e20, FUN_10077e398, FUN_100c30e08), which are in other batch files and not here.

**Most important addresses:**
- `0x100780ca0`: object setup with two callbacks (`FUN_100780dfc` at the first, `FUN_100780e20` at the second). The likeliest place in this file for an animation hookup (inferred).
- `0x100930f74`: "Now Playing" label and tab-length mapping.
- `0x100c900a8`: `GroupActivitiesManager.hasJoined` (reads `session.state`).
- `0x100e12140`: `GenericMusicItem.inner` (the largest switch in the file).
- `0x100b2343c`: `MetricsEvent.Click.init` (field layout of the Click struct).
