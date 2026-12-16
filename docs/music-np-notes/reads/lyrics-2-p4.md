# lyrics-2-p4

Source: /home/user/ghidra-out/batches/small/lyrics-2-p4.c (1762 lines, read in full, 13 function blocks).

Scope notes:
- No CarPlay symbols (MCD*, CPUI*, Car*) appear in this batch.
- Class names are taken from the Ghidra field names (`MusicNowPlayingLyricsViewController::<field>`) where the header has no class. Where the class is inferred, the heading says so.
- Many calls go to `FUN_` bodies that are not in this batch. They are listed by FUN_ name with no body reading.
- No spring, duration, delay or curve constants appear in this batch.
- Value Witness Table slot meanings (+0x8 destroy, +0x20 initializeWithTake, +0x28 assignWithTake) are inferred from the Swift runtime layout, not from the binary.

---

## 0x10028a69c MusicNowPlayingLyricsViewController::FUN_10028a69c (class inferred from fields)
- Does: Lyrics refresh for the current song. Reads `song`. If it is set, it converts it to a MusicKit `Song`, checks `ShowLyricsAction` support for that song through `MusicKit.Library.shared`, and reads the supported-status Bool. If supported (and `param_1` is non-zero, it also checks a second converted song), it cancels any running `currentLyricsTask` and starts a new `Task` on the MainActor executor. That task is stored in `currentLyricsTask` with `song` as its second word. If not supported, or if `song` is nil, it clears `lyrics` and `state`, sets the translation and transliteration to nil, sets `staticLyricsTextView` to a nil attributed text, and stops `activityIndicator`.
- Fields r: song, currentLyricsTask (16-byte slot: task ref at +0, song at +8), syncedLyricsViewController, activityIndicator, nowPlaying-independent.
- Fields w: currentLyricsTask (set to 0 on cancel, set to the new task on spawn), lyrics (set to 0), state (2-word enum, first word and flag byte at +8 cleared to 0), song via the second word of currentLyricsTask.
- Calls out:
  - Metadata/allocation helpers: FUN_100005760 (type metadata), `__s8MusicKit0A7LibraryC0aB8InternalE16ShowLyricsActionVMa`, `__s8MusicKit4SongVMa`, `__s8MusicKit0A7LibraryCMa`, `__s7LyricsX0A0C11TranslationVMa`, `__s7LyricsX0A0C15TransliterationVMa`, `__sScPMa`, `__sScMMa`.
  - Conversion: `_$s29_MusicKitInternal_MediaPlayer28LegacyModelObjectConvertible...CTj` (song conversion from the MediaPlayer model object).
  - MusicKit library: `MusicKit.Library.shared`, `Library.ShowLyricsAction.show` getter, `Library.supportedStatus(for:action:)`, `SupportedStatus.isSupported` (Utilities module).
  - Concurrency: `Task.cancel()`, `_swift_task_create`, `_swift_allocObject`, `MainActor.shared`, `MainActor` unownedExecutor getter, `_swift_unknownObjectWeakInit`, `_swift_getObjectType`.
  - FUN_10029efa8 (read task slot), FUN_100284044 (release old task slot), FUN_100284034 (release old `state`), FUN_100283680 (called after state clear, body not in batch), FUN_10029c16c (called with `param_1` on both paths, body not in batch), FUN_100292850 (called on one early-return path, body not in batch), FUN_10029e7d0 (two-song comparison returning Bool, body not in batch), FUN_1000f5e60 (value destroy), FUN_1002892fc (staticLyricsTextView lazy getter), FUN_10102dee0 via `objc_stub` (activityIndicator stop, inferred stopAnimating).
  - ObjC: `setAttributedText:` (called with nil on the static lyrics text view).
  - Trap: `SoftwareBreakpoint` when `syncedLyricsViewController` or `activityIndicator` is nil.
- Values: flags word 0x1c00 OR'ed with the TaskPriority raw byte (or with 0 when priority is nil) passed to `_swift_task_create`. Tag value 1 means nil for optionals (`!= 1` checks). The second arg to the task is a 0x30-byte closure context and a 0x20-byte task context.
- Unsure: meaning of the `param_1` flag (passed to FUN_10029c16c and gates the second song comparison). Meaning of FUN_100283680 and of the ShowLyricsAction supported status. Whether the two-song path is a "same song" check (inferred from the name FUN_10029e7d0 only). Meaning of the 0x1c00 flag bits. Exact closure body of the spawned task (not in this batch).

## 0x10029ff84 MusicNowPlayingLyricsViewController::FUN_10029ff84
- Does: generic thunk. Gets metadata from `param_3`, then calls the value witness at +0x20 (inferred initializeWithTake) to move `param_1` into `param_2`. Returns `param_2`.
- Unsure: that the witness is initializeWithTake (inferred).

## 0x100289448 MusicNowPlayingLyricsViewController::FUN_100289448 (class inferred from fields)
- Does: chooses and applies the lyrics layout spec. Copies a `LyricsX.Specs` value (0x370 bytes = 880) into a local struct from one of four static accessors, scales a value from `containerSize`, and passes the spec to `syncedLyricsViewController`'s vtable +0x1a8 (inferred apply-spec call). Path selection depends on `lyrics`, `nowPlaying`'s tracklist (time-synced support), `userInterfaceIdiom`, the UITraitCollection value at `&DAT_10131a380` (0 / 1 / 2 / other), and `containerSize`. Returns 0 on every path.
- Fields r: lyrics (+0x48 byte as Bool), syncedLyricsViewController, nowPlaying, containerSize (width at +0, height at +8), artworkFrame (4 Doubles), traitCollection (via objc_stub).
- Fields w: none directly. Writes local spec buffers only.
- Calls out:
  - `LyricsX.Specs.static`, `LyricsX.Specs.alternative`, `LyricsX.Specs.iPad`, `LyricsX.Specs.default` (the four `...ACvau` accessors).
  - `_memcpy` (0x370 bytes from the spec; 800 bytes of nested data at +0x50 of the spec).
  - FUN_1002a0880 (spec transform, called with the spec and an output buffer; body not in batch).
  - `objc_stub::traitCollection`, `objc_stub::userInterfaceIdiom`, `UITraitCollection.subscript` getter (`_$sSo17UITraitCollectionC5UIKitEy5ValueQzxmcAC0A10DefinitionRzSYAERQluig`), FUN_100039dfc and FUN_100039e50 (trait definition/value helpers, bodies not in batch).
  - `_$sSo26MPCPlayerResponseTracklistC9MusicCoreE35playingItemSupportsTimeSyncedLyricsSbvg` (Bool getter for time-synced lyric support), `objc_stub::tracklist`.
  - `objc_stub::FUN_10102dee0` is not used here. The only ObjC sends are `traitCollection`, `userInterfaceIdiom`, and `tracklist`.
  - `SoftwareBreakpoint` traps when `syncedLyricsViewController` is nil.
- Values:
  - Spec copy size 0x370 (880 bytes). Nested copy 800 bytes (`puVar44 + 10`).
  - `userInterfaceIdiom` compare: `< 2` gives 21.0, else (`> 1`) gives 11.5 (base font/size scale for the path that uses containerSize).
  - Scale: base * (`containerSize.height` / 100.0). Divisor 100.0.
  - Idiom compare for the alternative-spec branch: `== 3`.
  - Trait byte: `< 2` branch, `== 0` = default spec, `== 1` = default spec with frame logic, `== 2` = iPad spec with constant frame, `>= 3` = iPad spec with artworkFrame.
  - Frame logic (trait byte 1): ratio = width / height. If ratio >= 2.0 and width <= 800.0 and height > 600.0, the constant frame is used. If ratio >= 2.0 otherwise, or ratio < 2.0 with width > 800.0, the artworkFrame is used. Constant frame: first Double 20.0 (0x4034000000000000), others 0.0. Flag byte 0x40. ArtworkFrame: flag byte 0x80.
  - Trait-2 branch: constant frame (20.0, 0, 0, 0) and flag 0x40.
  - Trait-3+ branch: artworkFrame copied and flag 0x80.
  - Trait-0 branch: flag taken from the low byte of the spec's field at `local_3e8`.
  - Numeric literals: 800.0, 600.0, 2.0, 20.0, 21.0, 11.5, 100.0, 0x40, 0x80, UIUserInterfaceIdiom thresholds 1, 2, 3.
- Unsure: which spec ends up in `local_420` on each path (structure of `LyricsX.Specs` not in batch). Meaning of the trait value at `&DAT_10131a380` (inferred UIKit trait definition for a enum-like value). Meaning of UIUserInterfaceIdiom 3 (inferred CarPlay idiom, but no CarPlay symbol is named). Meaning of flag bytes 0x40 and 0x80. Whether 21.0 / 11.5 are font sizes (inferred from name only, no direct evidence).

## 0x1002892fc MusicNowPlayingLyricsViewController::staticLyricsTextView (lazy getter)
- Does: lazy getter for the static lyrics text view. Returns the stored object. If it is nil, creates one with FUN_10028935c and stores it in `___lazy_storage___staticLyricsTextView`.
- Fields r: ___lazy_storage___staticLyricsTextView.
- Fields w: ___lazy_storage___staticLyricsTextView (on first access).
- Calls out: FUN_10028935c (create text view, body not in batch).
- Values: none.

## 0x100296d0c MusicNowPlayingLyricsViewController::FUN_100296d0c (class inferred; creates a MusicCoreUI.VocalsAttenuationSlider)
- Does: creates a `MusicCoreUI.VocalsAttenuationSlider` with `init(visualStyle:)` (passed `VerticalToggle.Visual` case 0), then attaches four `MusicCoreUI.ControlEventHandling.on(_:handler:)` handlers, each with a weak-self box (0x18 bytes). Returns the slider.
- Fields r: none read directly.
- Fields w: none directly (handler boxes hold a weak ref to self).
- Calls out:
  - `MusicCoreUI.VocalsAttenuationSlider` metadata (`...CMa`), `init(visualStyle:)`.
  - `MusicUtilities.ControlEventHandling.on(_:handler:)` (four calls).
  - Handlers: FUN_10029fc24, FUN_10029fc2c, FUN_10029fc34, FUN_10029fc3c (bodies not in batch).
  - `_swift_allocObject`, `_swift_unknownObjectWeakInit`, `_swift_release_x22`, `_swift_release_x23`.
- Values: control-event masks 0x40, 0x10000, 0x1000, 0x40000 (inferred UIKit mapping: TouchUpInside, EditingDidBegin, ValueChanged, EditingDidEnd). Visual case index 0. Weak-box size 0x18.
- Unsure: the mapping of masks to UIKit events (inferred from standard UIControlEvents bit values, not from the binary). Which handler does what (bodies not in batch).

## 0x100cb4b30 _$s9MusicCore23AccessibilityIdentifierV16lyricsStaticViewACvau
- Does: static accessor for `AccessibilityIdentifier.lyricsStaticView`. Runs `swift_once` on first use and returns the static address.

## 0x100eeb7f4 _$s7LyricsX06SyncedA14ViewControllerCMa
- Does: metadata accessor for `LyricsX.SyncedLyricsViewController`. Calls FUN_1000057d4 with the class descriptor.

## 0x1002998b8 MusicCoreUI.SymbolButton builder (class inferred from symbol names; FUN_1002998b8)
- Does: builds and returns a `MusicCoreUI.SymbolButton`. It creates a `SymbolButton.Configuration` holding the SF symbol name `"ant.fill"` (small-string literal, count 8) and a Double 20.0 at +0x20. It sets a corner configuration with `UICornerConfiguration.capsule(maximumRadius: nil)`, a material from a `Material.with` closure, and a 6-word block at +0xe8..+0x110. It then creates the button with `init(configuration:handler:)` (handler nil), attaches a `withProvider` closure (FUN_100299d18), sets a string literal via vtable +0x108, makes a virtual call with (52.0, 52.0) via vtable +0x228, sets the maximum content size category, sets a 22-byte identifier string via FUN_101015e00, and attaches a touch handler (FUN_10029f6e8). It returns the object from the +0x228 call.
- Fields r: none (builds a new object).
- Fields w: configuration fields inside the new Configuration (offsets listed above).
- Calls out:
  - `MusicCoreUI.SymbolButton` metadata and `init(configuration:handler:)`, `SymbolButton.Configuration.init` and metadata, `withProvider(_:)`, `Material.with`, `Configuration` init copy (FUN_10029f640), FUN_10029f68c (release old config block).
  - `UIKit.UICornerConfiguration.capsule(maximumRadius:)` and its metadata; FUN_100194c70 (store into a config field).
  - `MusicUtilities.ControlEventHandling.on(_:handler:)` (touch handler with mask 0x40).
  - ObjC: `objc_allocWithZone`, `setMaximumContentSizeCategory:` (with `UIContentSizeCategoryExtraExtraExtraLarge`), FUN_101015e00 (a `objc_stub` send taking a Swift String).
  - `String._bridgeToObjectiveC` (`__sSS10FoundationE19_bridgeToObjectiveC...`).
  - `_swift_once` for the global at `DAT_10142d708` (FUN_100281cb8 body not in batch). Global `DAT_1014d2700` is written twice into the config (value not decoded).
- Values:
  - Symbol string `"ant.fill"` (8 bytes, small string).
  - Doubles: 20.0 (0x4034000000000000) at config +0x20. 52.0 (0x404a000000000000) for both args to the vtable +0x228 call.
  - Strings: 10-byte small string decoded as `"Lyrics TTR"` (inferred; check decode).
  - Corner: `capsule(maximumRadius: nil)` (Optional nil).
  - Content size category: `UIContentSizeCategory.extraExtraExtraLarge` (xxxLarge).
  - Touch mask: 0x40 (inferred TouchUpInside).
  - 22-byte identifier string literal at 0x10107f600 (not decoded).
- Unsure: meaning of the 52.0 pair and whether the +0x228 call returns the same button (inferred from the return statement). Meaning of the "Lyrics TTR" string and the 22-byte identifier. Meaning of DAT_1014d2700 and the config offsets +0x34 and +0xe8..+0x110. Whether the symbol name is the image name or a different field (inferred).

## 0x1000874b8 _$s9MusicCore18DeviceCapabilitiesO17isInternalInstallSbvau
- Does: static accessor for `DeviceCapabilities.isInternalInstall`. Runs `swift_once`, then returns the static address.

## 0x100cb4cdc _$s9MusicCore23AccessibilityIdentifierV16lyricsSyncedViewACvau
- Does: static accessor for `AccessibilityIdentifier.lyricsSyncedView`. Runs `swift_once`, then returns the static address.

## 0x1000f3d54 FUN_1000f3d54
- Does: thunk. Calls FUN_10000fd54 with a type descriptor (`DAT_101422080`) and `DAT_10130ced8`. Returns nothing.

## 0x100194c70 FUN_100194c70
- Does: thunk. Gets metadata with FUN_100005760, then calls the value witness at +0x28 (inferred assignWithTake) to move `param_1` into `param_2`. Returns `param_2`.
- Unsure: slot meaning (inferred). Used by FUN_1002998b8 and FUN_10029bf00 to store optionals.

## 0x10029bf00 MusicNowPlayingLyricsViewController::FUN_10029bf00 (class inferred from fields)
- Does: ends the current lyrics visibility window. Reads `lyricsVisibilityStart` (an optional `Date`) under `swift_beginAccess`. If it is set, it computes the seconds since now (`Date.timeIntervalSinceNow`) and subtracts that value from `visibleDuration`, which adds the elapsed seconds (inferred from the signed return). Then it clears `lyricsVisibilityStart` to nil. If it is already nil, it only destroys the temporary.
- Fields r: lyricsVisibilityStart (under access), visibleDuration (Double, read before the subtract).
- Fields w: visibleDuration (Double, `- timeIntervalSinceNow`), lyricsVisibilityStart (set to nil, under exclusive access).
- Calls out: `Foundation.Date.timeIntervalSinceNow` getter, `Date` metadata (`__s10Foundation4DateVMa`), FUN_100112ac4 (read optional Date from the property), FUN_100194c70 (store), FUN_1000f5e60 (destroy), `_swift_beginAccess`, `_swift_endAccess`. Called from FUN_100288700 (not in batch).
- Values: access kind 0x21 (modify) on the write path, 0 on the read path. Nil tag 1.
- Unsure: that `visibleDuration` is in seconds (Date units). That `visibleDuration` accumulates elapsed visible time (inferred from the sign and the name only).

---

## Summary

Classes covered:
- `MusicNowPlayingLyricsViewController` (inferred from fields, no direct header): FUN_10028a69c, FUN_100289448, FUN_1002892fc, FUN_100296d0c, FUN_10029bf00.
- `MusicCoreUI.SymbolButton` and `SymbolButton.Configuration` (builder FUN_1002998b8).
- `MusicCoreUI.VocalsAttenuationSlider` (builder FUN_100296d0c).
- `LyricsX.Specs` and `LyricsX.SyncedLyricsViewController` (accessors and metadata only, no bodies).
- `AccessibilityIdentifier` and `DeviceCapabilities` accessors (trivial).
- Thunks: FUN_10029ff84, FUN_100194c70, FUN_1000f3d54.

Flows seen:
- Lyrics refresh on the current song: FUN_10028a69c reads `song`, converts it, asks MusicKit's `ShowLyricsAction` for support, then either spawns a MainActor `Task` (stored in `currentLyricsTask`) or clears lyrics, state, and the text view, and stops the activity indicator.
- Lyrics layout spec selection: FUN_100289448 picks one of four `LyricsX.Specs` values by idiom, trait value, time-synced support, and `containerSize`, then applies it to `syncedLyricsViewController`.
- Visibility-time accounting: FUN_10029bf00 adds elapsed visible seconds to `visibleDuration` when the window closes.
- Control construction: FUN_100296d0c (vocals slider, four control-event handlers) and FUN_1002998b8 (symbol button with "ant.fill", capsule corners, and a touch handler).

Most important addresses:
1. 0x10028a69c FUN_10028a69c (song-driven lyrics refresh and task spawn)
2. 0x100289448 FUN_100289448 (lyrics spec selection and layout constants)
3. 0x1002998b8 FUN_1002998b8 (SymbolButton builder with "ant.fill")
4. 0x10029bf00 FUN_10029bf00 (visibility-window accounting)
5. 0x100296d0c FUN_100296d0c (VocalsAttenuationSlider and control-event masks)
