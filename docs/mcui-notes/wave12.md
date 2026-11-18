# Wave 12 notes (Nov 18 2026)

Controller (c1, c2), accessories (a1, a2), scrolling title (m), art corners (r).
Key: 0x1cdee8944 is a SwiftUI ForEach.create thunk, not Apple accessory logic; the real content is the closure it dispatches to. Field map weak slots (0x38/0x40/0x58) conflict with init notes: recheck docs/mcui-notes/controller-fields.md.

## c1

# w12 c1 notes: MCUINowPlayingViewController.swift

## Checks
- No-flag typecheck: exit 0 (unchanged).
- Flags MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM: 9 errors before. After: 5 errors, all in MCUINowPlayingViewController.swift. Raw output: /private/tmp/claude-503/-Users-ab/df4e5c52-b11e-475a-bcb5-dcd38488dc47/scratchpad/tc-before.txt and tc-after.txt
- One error was hidden until the closure type was fixed (UIView private selector, see below), so the count is 9 -> 5, not 9 -> 0.

## Done
- Added `@objc protocol NowPlayingViewControllerDelegate: AnyObject {}` at file scope (ungated). No requirements declared: the only call site (a comment near the animation code, witness +8, PAC 0x1827, args Bool, Bool, Int) has an unread name, and DelegateAdapter in MCUINowPlayingController+Installation.swift has its witness table UNREAD (0x1ee6b0f18). Add requirements once those are read.
- addNoninteractiveAnimations closure: now `{ [weak self] in ... }`. The bridge header (AMRPrivateUIKit.h) declares it as `void (^)(void)`, so it cannot take `ctx`. The context is the `transitionContext` parameter of prepare(using:), captured by the closure. All `ctx` uses inside now read `transitionContext`.
- Call `nowPlayingVC.unread_1ce1b9694(true)` replaced by `// UNREAD 0x1ce1b9694`.
- Call `host.unread_1ce1b57ec(npvc)` replaced by `// UNREAD 0x1ce1b57ec`.

## Still errors (5, all in this file)
1. Line ~95 ContentViewController "no initializers". windowProperties and isActive have no initial value in any read notes; the designated init is not read. Not gated: ExpandedViewController (line ~281) uses windowProperties under MCUI_NEEDS_NPVM, so gating the field would add errors.
2. Line ~490 AnimationController "no initializers". nowPlayingVC needs the designated Swift init (not read, notes say "stores nowPlayingVC"). super init on _UISheetAnimationController is not identified.
3. Line ~413 NowPlayingViewController "no initializers". The init 0x1cded4854 is partly readable (see below) but cannot be completed.
4. Line ~449 `unread_1ce1ba3cc` undefined. This is the style getter inside isMiniPlayerInstalled. Needs the read of 0x1ce1ba3cc, which depends on 0x1cdf3f7f4 and 0x1ce1b5df8 (both UNREAD). Not replaced: the getter's body needs the value.
5. Line ~520 `_setViewDelegateContentOverlayInsetsAreClean(false)` on UIView: the selector is not declared in AMRPrivateUIKit.h (another file, not edited). The name comes from the notes (UIView._setViewDelegateContentOverlayInsetsAreClean:). Needs a header declaration.

## Field map problems (controller-fields.md self-check fails)
- The map says weak slots are at 0x38 (delegate) and 0x48 (hostingViewController).
- Wave10 range 1 weak-inits slot e788 (= 0x40, map: contextMenuInteraction, strong) and slot ea88 (= 0x58, map: deferredMiniPlayerChange, strong).
- Slot e790 (= 0x38, map: weak delegate) is written with a plain nil store, not a weak init.
- Need a decode of those slots before declaring weak/strong for 0x38, 0x40, 0x58.

## NowPlayingViewController init 0x1cded4854 (not written as a Swift init)
- Range 1 stores (wave10 A), with names from the field map:
  collapsedVC nil (e898), expandedVC nil (e880), subscriptions set to nil (e888; the empty Set value is unclear: nil in notes, Set type in map), routeObserver = global 0x1e0169458 pointer (e7d0; object type not decoded), lazy videoPlayerDelegate storage nil (e7d8 holds the result of helper alloc + init 0x1cded5a74, UNREAD), e790 nil, e788 weak nil, e7c0 (geometry storage) nil, ea88 weak nil, 0x1e6368b90 nil, 0x1e6368b98 UInt16 2, e7b0 nil, e7b8 nil, e8a0 nil, e7c8 nil, eaa0 nil, e7a8 nil, e7a0 40 bytes zero (miniPlayerAccessoryControlsGeometry, existential), ea90 = nowPlayingController argument.
- Blockers: routeObserver's value (not decoded), helper object init (0x1cded5a74), subscriptions empty value, and the 0x1e6368b90/b98 slots (page not in the field map).
- Missing declarations in the class: routeObserver, lazy videoPlayerDelegate, videoFullscreenObserver, backdropView, miniPlayerAccessoryControlsGeometry. Types are not decided in the notes (NowPlayingRouteObserver exists in MCUINowPlayingController.swift line 58).
- Range 2 (0x1cded4c74 to 0x1cded5098) and later: subscriptions, observation, notification publishers, trait registrations are all UNREAD; super.init is at 0x1cded4c14 per notes.

## Not checked
- No build, no git, no disassembler run in this pass (no new functions read).
- Other helper's Transitions file not touched.

## c2

# w12-c2 notes: Transitions helper (MCUINowPlayingViewController+Transitions.swift)

## Output
- File: /Users/ab/Projects/AppleMusicReplica/AppleMusicReplica/Views/MCUI/MCUINowPlayingViewController+Transitions.swift
- Methods (Apple order in the file): collapseToMiniBar(animated:) [0x1ce1b9694], setSystemGlass() [0x1ce1b9b08, dark-style function], nowPlayingPresentationState() [0x1ce1ba3cc].
- Wrapped in #if MCUI_NEEDS_MCUI && MCUI_NEEDS_NPVM. Main file not edited.

## Checks run
- No-flag typecheck: exit 0.
- Flagged typecheck (MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM): errors in my file only; output in scratchpad/tc-w12-c2.txt.
  - Missing stored property (other helper): backdropView.
  - Access: expandedVC and collapsedVC are fileprivate in MCUINowPlayingViewController.swift, so the extension in another file cannot read them. Needs internal access in the main file.
  - Undeclared names by design: unread_1ce18b42c is NOT used; unread_1ce1b57ec, unread_1ce1b5df8, unread_1cdf3f7f4, lifecycle.unread_1ce18f6c8, unreadField0xa8, unreadField0xb90, unreadSnapshot260, unreadTagWord, NowPlayingPresentationSnapshot (type not declared anywhere in the repo; the main file uses the same undeclared name).
  - Cascade errors from the two fileprivate fields: .collapsed / .dark inference.

## Corrections to the notes (found in the disassembly)
1. Dark-style function starts at 0x1ce1b9b08 (pacibsp), not 0x1ce1b9bec. The F notes called 0x1ce1b9b08 a separate second function; it is the head of the same function. Ends at 0x1ce1b9f08. 0x1ce1b9f0c starts the next function.
2. In the dark-style function the traitCollection is read from collapsedVC (x0 at 0x1ce1b9cd4 with trap 0x1ce1b9f00), not from self. Written that way.
3. Lifecycle reads order: lifecycle, transitionPhase, collapsedVC! (trap), traitCollection, accessibilityContrast.
4. 0x1cdf35360 takes a pointer to the value and is called with the presentation object as receiver. Written as presentation.playerStyle = .mini (zero byte = case 0 = mini).

## Open points / conflicts
- F weak block cell 0x1e790e788: field map gives 0x40 (contextMenuInteraction, a strong field). Delegate is 0x38 (weak). The code uses swift_unknownObjectWeakLoadStrong on 0x788. Conflict is unresolved, so block 0x1ce1b97e8..0x1ce1b9844 is UNREAD (one line at 0x1ce1b97f8).
- Accessibility contrast: notes call value 1 "high". iOS UIAccessibilityContrast usually maps 1 = normal, 2 = high. Written as contrast.rawValue != 1 and contrast == 1 (as the disassembly compares). Verify the name.
- Lifecycle phases: expanded = 2, collapsing = 4, collapsed = 5 (from the notes). Written as .expanded and .collapsed; relies on the enum's case order.
- Logger: os_log_type_enabled guard (0x1ce1b9d64) cannot be written (Logger.logObject is internal). Left as UNREAD line; the log call is now unguarded. MCUI.nowPlayingLogger assumed to be the Logger at 0x1e7926000+0x7a0 (name not verified).
- Logger value-witness calls (0x1ce1b9e10, 0x1ce1b9e2c, witness key 0x4f8) are buffer copy/destroy for the Logger value: not written as plumbing.
- Task (F tail): priority/executor from buffer (0x1ce1b9a40 UNREAD). Task closure body (0x1ce217d08) UNREAD. Final cleanup call 0x1cdebd834 UNREAD.
- Existing main-file call sites to rename later: isMiniPlayerInstalled calls unread_1ce1ba3cc() (should be nowPlayingPresentationState()); nowPlayingVC.unread_1ce1b9694(true) (should be collapseToMiniBar(animated: true)).
- Main file already has a free function named nowPlayingPresentationState<Controller>(_:) near line 1345 (in the machine port); avoid confusion when the main file is cleaned up.

## Plumbing not written (kept out of the Swift, not UNREAD)
- Pointer-auth checks, retain/release, metadata accessors (0x1d0146d10, 0x1d013cc00, 0x1d0146d90), lazy global and stack buffer sizing (0x1cdeb0b54, 0x1e7913000+0x7e0), swift_task_create internals, dead loads of cell 0xa90 (uiHostingController, value never used in F or J), key-path objects, Observation registrar calls (0x1d0143920, 0x1d0143930) that Swift generates from the @Observable macro.
- E: the witness reads of viewModel and the unused ivar at 0x1ce1ba410.

## Not checked
- Field name behind E's +0xa8 model field, the snapshot at +0x260, tag byte at +0x10, the fallback host helper (0x1ce1b5df8), cell 0xb90 object, and the final fill function 0x1cdf3f7f4. All UNREAD names.
- Meaning of closure 0x1ce217d08 (Task body) and 0x1ce1b57ec (expanded VC swap).
- No build or run (only typecheck, as permitted).

## a1

w12-a1 progress record: MiniPlayerAccessoryView ForEach content (0x1ce13a7b8)

Result: no Swift change made to AppleMusicReplica/Views/MCUI/MCUINowPlayingView+MiniPlayerContent.swift.

Findings
1. Full disassembly of 0x1ce13a7b8 read (586 lines, d-1ce13a7b8.s). It has no ID branches, no float constants, no per-ID switch. Only PAC checks branch.
2. The closure builds type metadata only: _ConditionalContent (several), Optional, Group, ModifiedContent (several), PlainButtonStyle, AutomaticHoverEffect, opaque types, witness tables, and a keypath.
3. The closure's only real action is one call to 0x1cdee8944 (args: result buffer, keypath, metadata, witness tables, x5=x19, x6=x20). Its return value is the closure's result. The modifiers (PlainButtonStyle, AutomaticHoverEffect) are passed into that callee, not applied in this function.
4. So the ForEach content is "return 0x1cdee8944(...)". Writing it in Swift needs that lookup's signature and body. Neither is read, so any Swift here would be a guess or an empty stand-in. Neither was written.
5. Body-level shell (HStack(alignment: itemAlignment, spacing: spacing), .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: frameAlignment), .layoutPriority(-1)) comes from the existing notes at 0x1cdec3734, 0x1cdec4000 and 0x1cdec40b4. This session did not re-read those addresses, so they are not verified here. Not written, because the ForEach content it wraps is still unknown.
6. ForEach id type/hashing (the id: argument) is UNREAD. Not written.
7. The existing wave 7 notes block (lines ~1076-1141) is kept, since its content is not yet code.
8. Existing `let values` flatten in body is unchanged. The body still has no return (not compiled: the struct sits under MCUI_NEEDS_MCUI and the no-flag build skips it).

Typecheck
- No-flag `scripts/mcui-typecheck.sh`: exit 0 (before and after; no edits).
- `scripts/mcui-typecheck.sh MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM | grep MiniPlayerContent`: empty (before and after). Other errors exist in MCUINowPlayingViewController.swift; they are not in my file.

Gaps to close (blockers)
- 0x1cdee8944: needed for the ForEach content. Owned by the helper creating MCUIMiniPlayerAccessoryID.swift.
- 0x1ce13a7b8 callers and the id-type (ForEach id) are UNREAD.
- Body shell addresses 0x1cdec3734 / 0x1cdec4000 / 0x1cdec40b4 should be re-read before writing.

## a2

# w12-a2 progress notes

## Done
- New file: AppleMusicReplica/Views/MCUI/MCUIMiniPlayerAccessoryID.swift
  - MCUI.NowPlayingMiniPlayerAccessoryID (struct, Hashable, let value: Value) 0x1ce24cbd4
  - .Value (enum, Hashable: standard(String), lookup(NowPlayingLookupID)) 0x1ce24cc98
  - .SizingBehavior (struct, Hashable, let value: Value) 0x1ce24cbf0
  - .SizingBehavior.Value (enum, Hashable: square, idealWidth) 0x1ce24cc7c
- Field flags read from descriptors: all 0x0, so `let`. Enum cases non-indirect.
- NowPlayingMiniPlayerAccessoryLayout.Standard 0x1ce24cc28 already declared in MCUINowPlayingView+MiniPlayerContent.swift (line ~695, under MCUI_NEEDS_MCUI). Not redeclared.
- NowPlayingMiniPlayerAccessoryLayoutWidthConstraint already exists there. Not touched.

## Gaps
- Function 0x1cdee8944 is NOT ported. Only a `// UNREAD 0x1cdee8944` line is in the file.
  - Disassembly is 32 lines, no log strings.
  - Calls SwiftUI ForEach.create(_:id:content:) (symbol _$s7SwiftUI7ForEachVAAE6create_2id7contentACyxq_q0_Gx_s7KeyPathCy7ElementQzq_Gq0_AKctFZ), releases two args, then tail-calls a protocol witness on arg x4 (braa).
  - Its first call's result looks discarded (x0 reloaded from saved x0 before the tail call). Could not confirm the Swift source, so no name and no body.
  - Name not set; `accessorySizing` not used because the body is unknown.
- NowPlayingLookupID payload: the field record for lookup renders as "NowPlayingLookupID <_> NowPlayingMiniPlayerAccessoryID.SizingBehavior.Value" with garbled trailing text. Used plain `NowPlayingLookupID` (matches the existing non-generic struct at MiniPlayerContent line ~306). Unconfirmed.
- No view-model types were needed, so no MCUI_NEEDS_MCUI / MCUI_NEEDS_NPVM gate was added to the new file.

## Checks
- `scripts/mcui-typecheck.sh` (no flags): FAILED with "input file 'AppleMusicReplica/Views/MCUI/MCUIMiniBarParts.swift' was modified during the build" (twice). Another helper is editing that file. Stop rule hit; not rerun.
- `scripts/mcui-typecheck.sh MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM`: same "modified during the build" error. grep AccessoryID: 0 lines. Not a real result for the new file.
- Baseline before my file was added: no-flag typecheck exit 0.

## Follow-up: port 0x1cdee8944
- .s file is 32 lines (under 300), read in full.
- Body is a thunk: saves x0,x1,x3,x4; calls ForEach.create(_:id:content:) with args unchanged and discards its result; releases two retained args; then tail-calls a function pointer loaded from the object in x4 (signed, braa) with x0 (original x0) and x1 (x4).
- Cannot name it from log strings (none). Cannot derive the Swift source from the machine code without guessing what x4 and the ForEach call are. Not ported; file keeps `// UNREAD 0x1cdee8944`.
- Callers (for later work): reverse/dsc-tools/mcui27-annotated.s lines near 170569, 189245, 292201, 376029, 385536, 504522, 639526, 639938, 640101, 670321 (bl sites). Reading a caller's Swift source would show what x4 is.
- Typecheck re-run: see result line below.
- Typecheck run twice: no-flag fails only with 'MCUINowPlayingViewController.swift was modified during the build' (other helper). Flags run: 0 AccessoryID lines.

## m

# w12 m notes: MCUIMiniBarParts.swift (Marquee, badges)

## Done (real code, ungated, compile-checked)
- MarqueeConfiguration: now `Equatable` with `static func ==`, one line per field in Apple order. Address per line: 0x1ce14d11c (spacing), 0x1ce14d12c (rate), 0x1ce14d13c (delay), 0x1ce14d14c (isAnimating), 0x1ce14d164 (preferredFrameRateRange tag check), 0x1ce14d1c8 (CAFrameRateRange ==, called via Optional !=), 0x1ce14d1e8 (loggingContext, String ==).
- Removed the old pseudo copy of this function (`marqueeConfigurationEqual_1ce14d11c`) from the MCUI_UNREAD block; it duplicated the real code.

## Decoded facts (not all used in Swift yet)
- MarqueeConfiguration layout: spacing @0x0 (CGFloat), rate @0x8 (CGFloat), delay @0x10 (Double), isAnimating @0x18 (Bool, bit 0), preferredFrameRateRange @0x1c (3 Float: min, max, preferred, 12 bytes), Optional tag byte @0x28 (1 = nil), loggingContext @0x30 (String, 16 bytes).
- Equality order: spacing, rate, delay, isAnimating, then both-nil / both-non-nil range compare, then loggingContext. NaN compares unequal (fcmp + b.ne).
- Open detail: String compare call `_stringCompareWithSmolCheck(..., expecting: w4=0)`. The raw 0 is mapped to a ComparisonResult case that is not confirmed. Swift `String ==` is used as the equivalent; not verified against the raw enum value.

## Marquee.body (0x1ce141d4c, 223 lines, read in full)
- Shape: `ViewThatFits(in: Axis.Set.horizontal) { ... }` (axis getter 0x1d014a730 called at 0x1ce141d84).
- Content: TupleContent of 2 elements. Element 0 is ModifiedContent<ModifiedContent<T1, P>, Q>. Element 1 is Optional<X>, where X comes from 0x1ce1ddd48 applied to a pack of two ModifiedContent values.
- Missing types that the body needs: T1 (the ContentWithBadge-like value via 0x1ce14e768), the 0x1ce14e780 helper, 0x1ce1ddd48, the closure 0x1ce14e750 (not decoded), and the view types ContentWithBadge, MarqueeingContent, ShownWhenAppeared, plus the modifier types P, Q, R1, R2, R3. None exist in the repo.
- Result: body is NOT ported. Still pseudo in the MCUI_UNREAD block.

## Marquee contents (0x1ce1420c0, 662 lines; only first 300 read)
- Builds padding(.trailing, length) with length = Optional<CGFloat>: 0.0, -8.0, or a table value (from earlier notes; table contents not read). With count == 0 the length uses 8.0.
- Contains onAppear(perform:) with closure 0x1ce150ed0, which logs `[Context: %{public}s] Marquee did appear as RegularContent` (string at 0x1ce277000+0x430). Log callee 0x1ce14305c is UNREAD.
- Lines 301-662 NOT read (over the 300-line limit). The first 300 are mostly generic metadata accessors, witness tables, and stack-allocation (alloca) patterns around the " ©S" symbol (0x1e8d38a30 global, target unknown).
- Result: contents NOT ported.

## Badges
- BadgeConfiguration (0x1ce249388, struct) not decoded. ContentWithBadge (`_badge` environment) not read. No functions for badges were dumped (4-function cap was spent on the body, contents, == and the appear closure).
- Result: badges NOT ported. All badge types remain UNREAD.

## Other gaps
- Marquee env keypaths (_boundsRestrictedEdges, _badge, _canExtendContentPastFrame, _feathering) and init call site 0x1cdf7837c: UNREAD.
- Marquee struct still lacks the View conformance and body. Its generic constraints are UNREAD.
- Log callee 0x1ce14305c: UNREAD.

## Checks
- `scripts/mcui-typecheck.sh` (no flags): exit 0.
- `scripts/mcui-typecheck.sh MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM MCUI_APPLE_INTERNAL | grep MiniBarParts`: no lines. Flagged run has 9 errors, all in MCUINowPlayingViewController.swift (saved to /private/tmp/claude-503/-Users-ab/df4e5c52-b11e-475a-bcb5-dcd38488dc47/scratchpad/flag-w12m.txt).
- Not compiled with xcodebuild (not allowed in this task).

## r

# w12-r: initial corner style for @LazyState cornerStyle

- 0x1ce0a93e4 (setup): calls LazyState init; default value comes from closure 0x1ce0a9794.
- 0x1ce0a9794 (default closure):
  - zeroes the first 8 bytes of the result: radius = 0.0 (str xzr).
  - reads global 0x1e01083c0 -> pointer p. Raw bytes 844d380900001000 = 0x0010000009384d84.
    Low 36 bits 0x9384d84 + base 0x180000000 = 0x189384d84 (mapped).
  - w20 = int32 at p = 0x00000000 -> case tag 0.
  - stores tag into style field (offset from metadata, ldrsw of field offset) via the enum VWT.
  - result: ArtworkCornerStyle(radius: 0, style: tag 0).
- Memory at 0x189384d84: 00000000 01000000 ... (reads as int32 table [0, 1]; case 0 is the first case).
- Cross-check: 0x1ce0a9144 (static init for the ArtworkCornerStyle(radius: 0, style: .circular) static at 0x1e6378598)
  reads the same global p and stores the same tag. So tag 0 is the case used for .circular in the file's static.
  The name `.circular` for that static comes from earlier notes in the file, not re-read here.
- The file comment that said radius 10 is at global 0x1e01083c0 does not match: that global holds the pointer above, not a double. Not changed (outside the initial value).
- Edit: replaced the UNREAD line + declaration with
  `@LazyState var cornerStyle = ArtworkCornerStyle(radius: 0, style: .circular)     // 0x1ce0a9794`
- scripts/mcui-typecheck.sh: exit 0.
- Not checked: the enum case declaration order in SwiftUI.RoundedCornerStyle (tag 0 == circular relies on the static cross-check and the earlier .circular label).
