# Wave 11 notes (Nov 18 2026): notes turned into code

## Controller helper (no code changed; report)
No code changed in MCUINowPlayingViewController.swift: inits and collapse/presentation need field names, callee bodies or struct layouts the notes mark UNREAD. Flagged typecheck: 15 errors in the file: 6 from missing NPVM types, 3 "no initializers" (ContentViewController, AnimationController, NowPlayingViewController), 2 undefined unread_ helpers, 1 missing NowPlayingViewControllerDelegate, 3 UIKit stub/closure mismatches (addNoninteractiveAnimations takes () -> Void in the stub; ctx/.to inference). Stays UNREAD: inits of ContentViewController (windowProperties, isActive), CollapsedTab (miniPlayerContainer), AnimationController (nowPlayingVC), NowPlayingViewController (field-to-slot names, 0x1cded4854 body); presentation getter 0x1ce1ba3cc (needs 0x1cdf3f7f4, 0x1ce1b5df8); collapse 0x1ce1b9694 (field names); dark-glass witness calls 0x1ce1b9e10/0x1ce1b9e2c. MiniPlayerContainer.init(coder:) already uses fatalError.

## vm

# w11 notes: NowPlayingViewModel (NPVM) in MCUINowPlayingViewModel.swift

## Done
- `class NowPlayingViewModel` added at the end of `enum NPVM` (file lines ~137-209). Not `@Observable`, no `final` (notes say no registrar; `final` not stated).
- 25 stored properties in the task's order (offsets 0x10..0xC8 match the layout list in the file header).
- `init()` assigns in Apple's creation order from wave9 notes A then B.
- Declared empty shells: `BackgroundArtwork`, `TrackSections`, `AppIntents` (`@Observable final`, no fields).
- Typecheck, no flags: exit 0, 0 errors.
- Typecheck with `MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM`: 18 errors, 0 in MCUINowPlayingViewModel.swift. All 18 are in MCUINowPlayingViewController.swift (`ContentViewController has no initializers`, `NowPlayingViewControllerDelegate` not found, `unread_1ce1ba3cc` not in scope, `unread_1ce1b9694` no member, closure/type inference errors).

## Properties present in the shipping build (18)
primaryMetadata, metrics, presentation, lifecycle, geometry, currentItem, backdrop, artwork, miniPlayerMetadata, contextMenu, transportControls, banner, miniPlayerNotice, debug, windowProperties, activeScrubPositionSubject, pendingTransition, volumeControl.

## Gated (not in the no-flag build)
- timeControl: gated `MCUI_APPLE_INTERNAL` (TimeControl class is only in that gate). Init `TimeControl()` at 0x1cdec873c.
- hostedContent: gated `MCUI_UNREAD`. Init `HostedContent(transportControls:windowProperties:)` at 0x1cdec8a04, class is still the rough port with an empty init body.
- backgroundArtwork: gated `MCUI_UNREAD`. Init UNREAD 0x1cdec8a40 (0x1cdf5ed04 skipped per owner rule).
- trackSections: gated `MCUI_UNREAD`. Init UNREAD 0x1cdec8830. Class is an empty shell.
- appIntents: gated `MCUI_UNREAD`. Init UNREAD 0x1cdec88a4. Class is an empty shell.
- isLive, isPlaying: gated `MCUI_UNREAD`. Initial values not in the notes, and no store address is named. No init line written.

## Flagged build gap
- Under `MCUI_UNREAD` the init does not assign backgroundArtwork, trackSections, appIntents, isLive, isPlaying, so that flagged build will fail on this file. Not checked.

## Gaps in the shell classes (fields not declared)
- BackgroundArtwork (0x1ce2398a8): snapshotImage: UIImage?; snapshotter: (any BackgroundArtwork.Snapshotter)? (weak); snapshotInputs: SnapshotInputs?; snapshotTask: Task<Void, Never>?; cancellables: Set<AnyCancellable>; registrar. The `Snapshotter` protocol is not in the file. Defaults not in the notes.
- TrackSections (0x1ce23f958): sections: [Cell] (Cell 0x1ce23f9a0 is not in the file); annotation: Text?; playheadPosition: RelativePlayheadPosition?; isExpanded: Bool; platterFrame: CGRect; registrar. Defaults not in the notes. Uses `NowPlayingTrackSection`, not in the file.
- AppIntents (0x1ce24b70c): appEntityIdentifier: EntityIdentifier? (type not resolved); registrar. Default not in the notes.

## Address notes
- `activeScrubPositionSubject` and `pendingTransition` both use 0x1cdec8910. The notes name only one PassthroughSubject init (0x1cdec8910), so the second address is a guess.
- `windowProperties` uses 0x1cdec89d8 (call 0x1cdff2790). The class identity is marked "unconfirmed" in wave9 notes G.
- `metrics` uses 0x1cdec84ec (inline fields, no init call in notes).
- `lifecycle` uses 0x1cdec8574 (byte store of transitionPhase).
- `currentItem` uses the alloc at 0x1cdec85f4 (Published init is 0x1cdec8650).
- `artwork` uses 0x1cdec89b8 (call 0x1cdedffa4).
- Declarations carry no address comments, only init lines do.

## Other repo files
- No edits outside MCUINowPlayingViewModel.swift. Nothing else was changed.
- Pre-existing, not touched: the MCUI_UNREAD block has `extension NowPlayingViewModel.BackgroundArtwork` (line ~1172), which refers to a top-level `NowPlayingViewModel` that does not exist. The `MCUI_UNREAD` block also declares a second top-level `HostedContent` and `WindowProperties`, which may clash with the NPVM ones under that flag.
- Each flagged-build error the notes mention in other files should be rechecked after NPVM now exists.

## Not checked
- Init address mapping was taken from wave9 notes only, not from re-reading the disassembly.
- `final` on the class and `let` vs `var` on properties were chosen without evidence in the notes.
- The MCUI_UNREAD and MCUI_APPLE_INTERNAL builds were not typechecked.

## icon

# w11 icon notes: MCUICAPackageView.swift

Checks: no-flag typecheck exit 0. MCUI_APPLE_INTERNAL typecheck has no errors in MCUICAPackageView.swift. The internal run still fails in MCUIMiniBarModifiers.swift (TapExcludedGeometries), which is another helper's file.

## Now real code
- CAPackageView._CAPackageView.body (was fatalError 0x1cdec7cd8): _CALayerView(type: CAPackageViewLayer.self), then ModifiedContent with _AppearanceActionModifier(appear:, disappear: nil), then onChange(of: selectedState, initial: false), then onChange(of: scenePhase, initial: false). Order follows the G notes.
- CAPackageViewForegroundColorKey._valuesEqual (was fatalError 0x1cdef1934): `lhs == rhs`. Inferred from the H notes: they say it hands off to SwiftUI's default equality for ==-comparable values. The helper 0x1cdf25704 and the default-equality call are not identified, so this is the closest Swift form, not a literal port.

## Still UNREAD (empty closures marked in the file)
- 0x1cdec0838 layer onUpdate closure body
- 0x1ce0eda00 appear closure body
- 0x1ce0eda18 first onChange action body
- 0x1cded9120 second onChange action body

## Still fatalError (blocked)
- AnimatedCAPackageView.body (0x1ce0ec1b8). Its real chain is in 0x1ce0ebd50, which is unread. Building a return value would need the state type (AnimatedViewState) and the modifier arguments, and neither is in the notes. Left as fatalError on purpose, not invented.

## Unverified choices
- onChange watch values: selectedState first, scenePhase second. Taken from the bodytype comment in the file (Optional<String>, then ScenePhase). The G notes say the mapping is not confirmed.
- Layer type CAPackageViewLayer.self: from the bodytype `_CALayerView<CAPackageViewLayer>` comment. The G notes say the metadata name is unresolved.
- Package type constant kCAPackageTypeCAMLBundle (the existing lookup code and comment near the file's end): H says the actual string is not in its two functions. Not verified.

## Not ported
- `#if MCUI_UNREAD` block at the end: left unchanged. It is inactive. H's package lookup (Bundle.loadNamedCAPackage) uses placeholder calls (stack probes, class lookup, value-witness calls, load bridge), so it cannot be literal Swift yet.
- ViewState.package lookup (line ~208 comment): caller and bundle still unknown per H.

## content

# w11 content notes: MiniPlayerContent

## Done (real code)
- LongPressManager (only in MCUI_NEEDS_NPVM && MCUI_APPLE_INTERNAL): touchDown() and touchUp(), following the read order
  (flag set, new task stored, previous task cancelled; release: task cleared and cancelled, send branch, isAnimating reset).
- Field mapping by declared order: actionSubject +0x10, isAnimating +0x18, isTouchingDown +0x19, isLongPressing +0x1a, longPressTask +0x20.
- Removed the wave-7 "press began / press ended" pseudo block (its readable content is now the code above).

## Typecheck
- No-flag scripts/mcui-typecheck.sh: exit 0.
- MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM: errors exist in other files only; none in MiniPlayerContent.
- + MCUI_APPLE_INTERNAL: none in MiniPlayerContent.

## Still UNREAD in this file
- Long press: touch-down helper 0x1ce03930c, its task body 0x1ce1ff9b0 (holds the delay), task priority 0x1ce0380a4,
  logger calls (0x1ce037f58, 0x1ce038b5c), witness calls, the value sent on the subject (enum value 2, case name not known;
  NPVM.TransportButtonAction has no case at that index in our code), and the observation write branch 0x1ce03c5c4.
- Who sets isLongPressing and isTouchingDown to false: not found in the read notes (touch-down sets +0x19 true; release does not clear it).
- LongPressManager has no initializer yet (0x1ce240448 init not read), so it still does not compile under MCUI_APPLE_INTERNAL.
- Wave 4-6 pseudo blocks (tail-call stubs, ViewProvider build, firstIndex lookup) and the wave-7 ForEach/Artwork builder: unchanged, still UNREAD.
- `UNREAD_` identifiers in the NEEDS blocks (Artwork, CenterAccessories, width key, nowPlayingPlacement, boundsRestrictedEdges, customView, metadata/timeControl keypaths): not resolved.

## Not in this file (from the handoff list)
- Tap opens Now Playing unless on a button (0x1ce1852a4) and upward drag past 50 pt (0x1ce185930): belong in the expand modifier file, not here.
- Width breakpoints <594 / <640 (0x1cdeef3ec, state write 0x1ce1522b8): belong in the width constraint file.
- Accessibility priority 1.0 for "Center" (0x1cdff6670): not in the address ranges of this file; the accessory/trailing code likely owns it.
- Handoff note: the wave-6 select port polarity (0x1cdeeeb38) and the select tail 0x1cdff9874 are in the hosted-content file.

## parts

# w11 parts notes

## Now real code
- Width breakpoints (0x1cdeef3ec): `MCUI.widthConstraintRaw(width:)` in MCUIMiniBarModifiers.swift, ungated. Pseudo port removed.
  Asm gives: width < 0 or NaN -> 2 (not 0 as the handoff summary says); 0..<594 -> 0; 594..<640 -> 1; >=640 -> 2.
- Tap expand rule (0x1ce1852a4 / 0x1ce185418): `MCUI.miniPlayerTapExpands(point:first:second:)`, ungated. Expands unless point is in either rect; nil rect = empty.
- Swipe up (0x1ce185930 + gesture setup 0x1cdec7000..0x1cdec7110): `MCUI.MiniPlayerSwipeModifier` in MCUIMiniBarModifiers.swift, gated MCUI_NEEDS_MCUI. DragGesture(minimumDistance 50, local), onEnded: height < 0 -> transition(.fullScreen, animated true). Byte 1 = .fullScreen (matches defaultValue 0x1cdeef33c and MCUINowPlayingViewModel case order).
- Accessibility sort priority (0x1cdff6670): `static func priority(_:)` on TrailingView.ApplyAccessibilitySortPriority in MCUIMiniBarParts.swift, inside the MCUI_NEEDS_MCUI gate that already wraps TrailingView. Entries with flag < 0 skipped; name "Center" -> 1.0 else 0.0.

## Still UNREAD (pseudo code left in place)
- Marquee.body (0x1ce141d4c) and contents closure (0x1ce14e750 -> 0x1ce1420c0): UNREAD helpers 0x1ce14e768, 0x1ce14e780, 0x1ce1ddd48, 0x1cdeb0ba8 and the view types they build.
- MarqueeConfiguration == (0x1ce14d11c): success block 0x1ce14d164 not decoded. The return-true is inferred, so not written.
- Marquee env keypaths, BadgeConfiguration (0x1ce249388), init call site (0x1cdf7837c): UNREAD.
- Marquee "did appear" log (0x1ce150ed0): callee 0x1ce14305c UNREAD.
- ApplyAccessibilitySortPriority.body (0x1cdff6930 -> 0x1cdff6670): item source 0x1ce11a738 / 0x1cdee07b4 UNREAD. Pseudo body still has the old loop and a placeholder items value. Replace it with a call to `priority(...)` once items are read.
- Tap action (0x1ce1865a8 / miniPlayerTapBody): state owner of the two rects (LazyState wrappedValue 0x1d016c1a0) and transition style source 0x1cded78c8 UNREAD. Pseudo block still holds the old copy of the excluded-rect logic.
- Swipe: pseudo `onEndedBody` (0x1ce185930) still holds the old copy of the swipe logic. Remove it once the receiver (0x1cdee01b4 / 0x1cded78c8 path) is read. The modifier is not wired into any view yet.
- Gesture chain (0x1cdec6c98): coordinateSpace(name:) value, tap/appear/disappear witness calls, and onAppear/onDisappear bodies (0x1ce18578c, 0x1ce18586c) UNREAD. simultaneousGesture argument order is marked "recheck" in source; the drag is assumed as first arg.
- ApplyingWidthConstraints body (0x1cdebf4ec) and LazyState store 0x1ce1522b8: UNREAD (layout/window reads, witness calls). port_1ce1530d4 unchanged.
- TapExcludedGeometries debugDescription (0x1ce185d04): left in the pseudo block.
- Accessory views (MiniPlayerAccessoryView) are not in these two files.

## Needed elsewhere
- The caller of MiniPlayerSwipeModifier must pass `transition: { style, animated in controller.transition(to: style, animated: animated) }`. Receiver resolution is UNREAD.
- The mini bar builder must use MCUI.widthConstraintRaw and the tap rule once it reads the state.

## Checks
- `scripts/mcui-typecheck.sh` (no flags): exit 0.
- `scripts/mcui-typecheck.sh MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM | grep -E 'MiniBarParts|MiniBarModifiers'`: no lines.

## art

# w11 artwork notes (MCUIArtwork.swift, section I of wave10 notes)

## Done
- Initial-value line for `cornerStyle` in ArtworkCornerModifier: marker moved to its own line `// UNREAD 0x1ce0a93e4`, trailing comment cut to `// 0x1ce0a93e4`. No code change.

## Not turned into Swift (and why)
- The `#if MCUI_UNREAD` function `wave10_artworkCornerStyleInitial_0x1ce0a93e4` is still pseudo-code. It calls helpers that are not defined anywhere (typeMetadata, witnessAt, lazyStateInit, stackScratch, instanceSize, trapBreakpoint, etc.). Making it compile would mean inventing those helpers, so it stays as is.
- Default corner style value: the case index comes from global 0x1e0108000 + 0x3c0, whose bytes are not in the .s file. Case name and radius unknown. Not invented.
- Type conflict: the default closure 0x1ce0a9794 writes a SwiftUI `RoundedCornerStyle`, while `@LazyState var cornerStyle` is `ArtworkCornerStyle` (radius + style). Not resolved from section I.
- Value type of the LazyState in path A comes from accessor 0x1ce0a94ec (UNREAD).

## Still UNREAD (from section I)
- 0x1ce0a94ec, 0x1ce0a9618, 0x1ce0a9674, 0x1ce0a971c, 0x1ce0a9750, 0x1ce0a97b4 (6 lines).
- Global bytes at 0x1e0108000 + 0x3c0 (initial case) and 0x1e010b000 + 0x5f8 (dyld flag).
- Bodies of called functions: 0x1cdece110, 0x1cdf257ac, 0x1cdece3d4, 0x1cdee9838, 0x1d014c870, 0x1d014c0f0, and witnesses.

## Checks
- `scripts/mcui-typecheck.sh` (no flags): exit 0.
- `scripts/mcui-typecheck.sh MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM MCUI_APPLE_INTERNAL | grep MCUIArtwork.swift`: no lines printed. Caveat: the command filters output to this file only, so other files' errors were not seen.
- Not compiled with xcodebuild (not allowed in this task).
