# lyrics-2-p3 notes

Source: /home/user/ghidra-out/batches/small/lyrics-2-p3.c (1439 lines, 8 function blocks, all read).
Class names are inferred from `MusicNowPlayingLyricsViewController::` field names where the Ghidra header gives no class. Anything not directly shown by the code is marked "inferred".

---

## 0x100290db8 MusicNowPlayingLyricsViewController::FUN_100290db8 (class inferred)

- Does: Refreshes the translation/transliteration button in the lyrics view controller. It hides, shows, enables or disables the button, and rebuilds the button's `availableOptions` Set by comparing the lyrics' Translation and Transliteration values. Changed values are pushed to the synced-lyrics view controller. Called by FUN_100281dd0 (header).
- Fields r: `self + MusicNowPlayingLyricsViewController::state` (checked as word0 == 0 and byte 1 of word1 == 0x02), `::translationButton`, `::lyrics`, `::syncedLyricsViewController`, `::didAppearOnce` (byte == 1 check).
- Fields w: `MusicNowPlayingLyricsTranslationButton::availableOptions` (set to the empty Set singleton, or to the rebuilt Set); the button's hidden and enabled state (setHidden:, setEnabled:).
- Calls out:
  - State branch (state matches and button is visible): sets availableOptions to empty; FUN_100739f00(); setTintColor: (see Unsure); setEnabled:NO; FUN_10101a080 and FUN_10101b280 on the button; setNeedsLayout on self's view; return 0.
  - Lyrics nil path (also reached from the unchanged path near the end of the Transliteration block): setHidden:YES on the button; FUN_10101a080 and FUN_10101b280; setNeedsLayout; return 0.
  - Lyrics getters on the lyrics object: vtable +0x128 (Translation-typed optional, inferred) and vtable +0x140 (Transliteration-typed optional, inferred). Each is read twice in different blocks.
  - Value helpers: FUN_100112ac4 (copy optional), FUN_1000f5e60 (destroy), FUN_10029ff20 and FUN_10029ff84 (initializeWithCopy wrappers), FUN_10029fec8 (destroy). Equatable: `__s7LyricsX0A0C11TranslationV23__derived_struct_equals...` and `__s7LyricsX0A0C15TransliterationV23__derived_struct_equals...`.
  - Set building (Swift Set<element> with Hasher): `__ss6HasherV5_seed`, `_combine` (UInt8 and Int), `_finalize`; `_swift_isUniquelyReferenced_nonNull_native`; FUN_10010c538, FUN_1001007dc, FUN_1001101d4 (native Set storage grow or copy, inferred); `__ss50ELEMENT_TYPE_OF_SET_VIOLATES_HASHABLE_REQUIREMENTS` on a hash-equal conflict (trap).
  - Synced-lyrics VC: method at vtable +0x298 is called with the Translation-typed value (first block); method at +0x2b0 is called with the Transliteration-typed value (second block). Dispatch goes through the Swift isa mask. Both are inferred setters.
  - Final step (rebuilt Set path): availableOptions = new Set (bridgeObjectRetain/Release); FUN_100739f00(); setHidden:NO; setEnabled:YES; if didAppearOnce == 1: `_$s7LyricsX0A14OptionsManagerC6sharedACvau` (OptionsManager.shared), then vtable +0xe8 called with 5 (inferred: option/setting call); then FUN_10101a080, FUN_10101b280 on the button; setNeedsLayout on view.
- Values:
  - State tag: word0 == 0 and byte == 0x02.
  - Set element encoding: first group stores 0 or 1 (hash discriminator 0); second group stores 0x80 | bit (hash discriminator 1). Inferred: Set of an enum with two Bool-payload cases.
  - setHidden:/setEnabled: are passed 1/0 (YES/NO).
  - Option index 5 passed to vtable +0xe8.
  - No durations, springs, curves, alphas, radii, insets or fonts in this function.
- Unsure:
  - The tint call `setTintColor:` has receiver `PTR__OBJC_CLASS___UIColor` (the class object) and argument `FUN_10102ed00(UIColor class)`. The receiver is probably the button in the original source; this is likely a decompile artifact. Which color is not determined.
  - Exact meaning of the state case, of FUN_100739f00, FUN_10101a080, FUN_10101b280 and FUN_10102ed00.
  - Which Optional (Translation or Transliteration) each getter returns; the stack-slot aliasing makes the pairing hard to confirm.
  - The meaning of the Set contents (inferred: which translation/transliteration options are offered).

---

## 0x10029577c MusicNowPlayingLyricsViewController::FUN_10029577c (class inferred)

- Does: Takes a 1-byte mode (param_1). If the mode is 8, it computes a new mode (3, 4 or 6) from Translation/Transliteration comparisons on the lyrics object. Then it calls FUN_100629748(mode). If that returns false, it builds a UIAction and a menu on the translation button, attaches a touchUpInside action, and attaches the menu. Called by FUN_100281dd0 (header).
- Fields r: `::lyrics` (nil check, early return), `::translationButton` (non-nil check before building the menu).
- Fields w: none directly. Menu/action attachment changes the button's UI state (inferred).
- Calls out:
  - vtable +0x140 and +0x128 on the lyrics object (getters; same role as in 0x100290db8).
  - Value helpers: FUN_100005760 (metadata for Optional types), FUN_100112ac4, FUN_1000f5e60, FUN_10029ff20, FUN_10029ff84, FUN_10029fec8, Equatable `__s7LyricsX0A0C11TranslationV23__derived_struct_equals` and `__s7LyricsX0A0C15TransliterationV23__derived_struct_equals`.
  - FUN_100629748(mode): bool predicate on the mode byte (name unknown; inferred: is this mode already handled).
  - Menu path (only when FUN_100629748 returns false):
    - `_$sSS10FoundationE19_bridgeToObjectiveCSo8NSStringCyF` on a 27-byte string literal at 0x10107f7d0 (contents not in this file).
    - `_swift_allocObject` for a 1-byte box (value 0) and for closure contexts; FUN_10029fc8c as the UIAction handler; FUN_10029fc98, FUN_10029fca0, FUN_10029fcf0, FUN_10029fcfc as closure entries of a 3-closure menu value.
    - `_$sSo8UIActionC5UIKitE5title8subtitle5image13selectedImage...` (UIAction convenience init) with title/subtitle/image/etc. passed as empty or nil.
    - `objc_stub::addAction:forControlEvents:` with event 0x40.
    - `_swift_unknownObjectWeakInit` (three weak captures of self).
    - `_swift_once` on DAT_10143d770 with FUN_10062cee0 (lazy global init).
    - FUN_10062d584(local_c8) attaches the menu value (name unknown, inferred: sets the button's menu); FUN_100114818 releases it.
  - FUN_100005e48: UIAction class metadata lookup.
- Values:
  - Mode values: entry 8 triggers the computation; computed results 3, 4 or 6; other entry values pass through unchanged.
  - UIControl event 0x40 (UIControlEventTouchUpInside, standard value).
  - Title string length 27 (0xd00000000000001b).
  - Packed flag bytes: 0x101 in local_b0; local_a8 = 3.
  - No durations, springs, curves, alphas, radii, sizes or colors in this function.
- Unsure:
  - Exact menu/UIDeferred type behind local_c0..local_78 and FUN_10062d584.
  - Receiver of addAction:forControlEvents: is the Swift closure context variable `self` in the decompile. Inferred: it should be the translation button; not confirmed.
  - Text of the 27-byte title; meaning of mode 3, 4, 6 and 8.

---

## 0x1002971f8 MusicNowPlayingLyricsViewController::FUN_1002971f8 (class inferred)

- Does: Configures `vocalAttenuationToggleSlider` for the current track. It hides the slider unless the playing item has store lyrics. It sets the slider's isContinuous, isTapToToggleEnabled, longPressMode, isVisuallyDisabled and valueRange from the current item's flags, then starts an async task on MainActor. Called by FUN_100281dd0 (header).
- Fields r: `::vocalAttenuationToggleSlider` (nil check, early return), `::nowPlaying` (nil checks).
- Fields w (VerticalToggleSlider, MusicCoreUI):
  - `isContinuous` (set from FUN_10101fac0 result, or 0 when no item).
  - `isTapToToggleEnabled` (set to inverse of FUN_10101fba0 result, or 0 when no item).
  - `longPressMode` (via setter `__s11MusicCoreUI20VerticalToggleSliderC13longPressMode...vs`).
  - `isVisuallyDisabled` (via setter `...isVisuallyDisabledSbvs`).
  - `valueRange` (ClosedRange<Float>, via `...valueRangeSNySfGvs`).
  - setHidden: on the slider.
- Calls out:
  - `objc_stub::tracklist(nowPlaying)` then FUN_101030220 (item lookup, inferred: current item).
  - `objc_stub::tracklist(0)`, `objc_stub::playingItem`, `objc_stub::FUN_101030220` (shared-tracklist item lookup; receiver 0 in the decompile, see Unsure).
  - `__sSo21MPCPlayerResponseItemC5MusicE14hasStoreLyricsSbvg` (MPCPlayerResponseItem.hasStoreLyrics getter, MusicCore).
  - objc_stub::FUN_10101fac0 (BOOL from item, inferred: isContinuous source); objc_stub::FUN_10101fba0 (BOOL from item, called three times; inferred: tap-to-toggle, long-press and visually-disabled sources).
  - FUN_100294cc4 (unknown; called in both item and no-item paths).
  - `_swift_unknownObjectRetain` and release on the item; objc_stub::FUN_1010218a0 and FUN_101021660 (returns two floats for the valueRange bounds).
  - Assertion: if upper < lower, trap (breakpoint at 0x1002976a0).
  - Async task: `_$sScM6sharedScMvgZ` (MainActor.shared), `_$sScA15unownedExecutorScevgTj` (executor), `__sScP8rawValues5UInt8Vvg` (TaskPriority.rawValue), `_swift_task_create` with an async function pointer at DAT_1010fdbf0 and a 0x20-byte context. Captures MainActor.shared as the executor.
  - `_swift_getObjectType`, `_swift_unknownObjectRetain`, `_swift_allocObject`, `__sScMMa`, `__sScPMa`, `__sScMScAsWP` witnesses.
  - Local stack cleanup via FUN_1000f5e60.
- Values:
  - Hidden flag: setHidden:(!hasStoreLyrics); hidden (1) when no item or no playing item.
  - longPressMode: 2 when no item; when an item is present, 2 if FUN_10101fba0 returns 0, else 0.
  - isTapToToggleEnabled: !FUN_10101fba0(item) when an item is present; false when not.
  - isContinuous: FUN_10101fac0(item) when present, else false. isVisuallyDisabled: false when no item.
  - Task priority: 0x1c00 when TaskPriority is nil, otherwise rawValue | 0x1c00.
  - No durations, springs, alphas, radii or sizes are in this function. valueRange is taken from runtime floats, not constants.
- Unsure:
  - Meaning of the 0x1c00 flag value.
  - Body of the async task (in another function; not in this file).
  - tracklist(0) with a nil receiver: the decompile passes 0 as receiver. Probably a shared/global object in the original (inferred).
  - Which of the three FUN_10101fba0 results feeds isVisuallyDisabled: the decompile does not pass it explicitly.
  - What FUN_101030220, FUN_10101fac0, FUN_10101fba0 and FUN_100294cc4 do.

---

## 0x10029fec8 FUN_10029fec8 (generic helper)

- Does: Destroys a Swift value. Calls the type metadata accessor passed as param_2, then the value-witness destroy (vwt +0x08) on param_1. Returns param_1.
- Fields: none. Calls: param_2 (metadata accessor) and the vwt destroy.
- Values: none.
- Unsure: none.

---

## 0x100ebb254 LyricsX Transliteration::metadataAccessor (`_$s7LyricsX0A0C15TransliterationVMa`)

- Trivial thunk. Calls FUN_1000057d4(param_1, cache DAT_101468490, nominal descriptor). Returns the Transliteration type metadata.

---

## 0x10029ff20 FUN_10029ff20 (generic helper)

- Does: Copies a Swift value. Calls the type metadata accessor passed as param_3, then the value-witness initializeWithCopy (vwt +0x10) from param_1 into param_2. Returns param_2.
- Fields: none. Values: none. Unsure: none.

---

## 0x100c09364 MPCPlayerResponseTracklist::currentPlayEvent getter (`_$sSo26MPCPlayerResponseTracklistC9MusicCoreE16currentPlayEventSo07MPModelgH0CSgvg`)

- Does: Returns an MPModelPlayEvent for the tracklist's current section and item. It builds an IndexPath, looks up the section, gets its metadataObject, then creates an MPModelPlayEvent with a block. Returns nil if the item is missing or the closure's captured flag is set.
- Fields r: the tracklist object (`objc_stub::FUN_101023240` check, inferred: has a current item index).
- Fields w: none.
- Calls out:
  - `_$s10Foundation9IndexPathV36_unconditionallyBridgeFromObjectiveC...` and `_$s10Foundation9IndexPathV5UIKitE7sectionSivg` (IndexPath to section index).
  - `objc_stub::FUN_1010208e0` (section collection), `objc_stub::sectionAtIndex:`, `objc_stub::metadataObject`, `objc_stub::identifiers`.
  - `_objc_allocWithZone` on MPModelPlayEvent; `objc_stub::FUN_10101e4a0(alloc, identifiers, block)` (init with block, name unknown).
  - Block: `__Block_copy` / `__Block_release`; block invoke FUN_1002bea88; block copy helper FUN_1002c0af8; closure context FUN_100c0b070.
  - `_swift_isEscapingClosureAtFileLocation` (escape check; breakpoint on failure).
  - IndexPath destroy via vwt +0x08.
- Values: block flags 0x42000000 (standard ObjC block descriptor flags). Nothing else.
- Unsure:
  - The name of FUN_10101e4a0 (init selector) and of FUN_101023240 / FUN_1010208e0.
  - What the closure's captured flag (local_51) signals (inferred: validity).

---

## 0x100ec1130 LyricsX OptionsManager::shared addressor (`_$s7LyricsX0A14OptionsManagerC6sharedACvau`)

- Trivial. Calls `_swift_once` on DAT_1014686d0 with FUN_100ec12d0 (lazy init), then returns the address of the shared OptionsManager instance. Callers in this batch: FUN_100281dd0, FUN_100284084, FUN_100288520 (header).

---

## Summary

- Classes covered:
  - MusicNowPlayingLyricsViewController (inferred from field names): FUN_100290db8, FUN_10029577c, FUN_1002971f8.
  - MusicNowPlayingLyricsTranslationButton (field `availableOptions`, inferred from names).
  - MusicCoreUI.VerticalToggleSlider (named in symbols): slider setters.
  - MusicCore MPCPlayerResponseTracklist, MPCPlayerResponseItem, MPModelPlayEvent (named in symbols): `currentPlayEvent` getter.
  - LyricsX Translation, Transliteration (Swift value types, Equatable) and OptionsManager.shared (named in mangled symbols).
  - Generic Swift helpers: FUN_10029fec8, FUN_10029ff20 (destroy and copy wrappers), metadata accessors.
- Flows seen:
  - Lyrics update drives the translation button: compare lyrics Translation and Transliteration, rebuild availableOptions Set, push changed values to the synced-lyrics VC (+0x298 and +0x2b0), then show/enable or hide the button.
  - Translation button menu: when FUN_100629748 is false, a UIAction and a 3-closure menu are attached with touchUpInside (0x40).
  - Vocal attenuation slider: hidden unless the playing item has store lyrics; configured from item flags and float range; an async task runs on MainActor.
  - Play event lookup: tracklist section to MPModelPlayEvent via a block-based init.
- Most important addresses:
  1. 0x100290db8 (FUN_100290db8): translation button and options Set refresh.
  2. 0x10029577c (FUN_10029577c): mode 8 resolution (3, 4, 6) and translation menu construction.
  3. 0x1002971f8 (FUN_1002971f8): vocal attenuation slider configuration and MainActor task.
  4. 0x100c09364 (currentPlayEvent getter): tracklist section to MPModelPlayEvent.
  5. 0x100ec1130 (OptionsManager.shared addressor): singleton access used on the didAppearOnce path.
