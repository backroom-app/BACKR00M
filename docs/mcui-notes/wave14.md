# Wave 14 notes (Nov 18 2026): controller deep dive (K1-K8) + mini bar content errors (B1-B8)
Switch-on errors after the wave: controller 0, mini bar content 28 (was ~100).

## K1

(K1 wrote no notes file; its report, saved by the lead.) Init tail NOT ported; address markers placed at group starts 0x1cded4c18, 4da0, 4e18, 4eb4, 50e8, 5140, 5330, 54f0, 55c0, 56c4, 5744, 5830 (..0x1cded58d0).
Closures decoded (not ported):
- Sink closure 0x1ce1c2b78 -> 0x1ce1b4f9c (82 lines; weak self, witness call, calls 0x1ce1b61e8 / 0x1ce1b8270).
- Notification handlers: 0x1ce1c2bbc -> 0x1ce1b51a8 (window/windowScene compare, sets flag at windowProperties+0x11 via withMutation); 0x1ce1c2bc8 -> 0x1ce1b5404 (same shape, clears it).
- Trait handlers: 0x1ce1c2c0c -> 0x1ce1b5660 (user interface style, calls 0x1cdeec340 snapshot cleanup); 0x1ce1c2c24 -> 0x1ce1c19c8 (accessibility contrast, calls 0x1cded617c, 0x1ce1b9b08); 0x1ce1c2c28 -> 0x1ce1c1a8c (content size category, calls 0x1cdeec1e4).
- 0x1ce1c2b90 forwards to a stored closure at ctx+0x10. Not dumped: 0x1ce1c2b84 (used at 0x1cded501c). 0x1ee6b9720 is data stored at closure ctx+0x20 (0x1cded4c68), meaning unknown.
Callees unread: 0x1cdf5b094, 0x1cdeb0b54, 0x1cdebcc50, 0x1cdebd834, 0x1cdeb0dfc, 0x1cded7d94, 0x1cdead640, 0x1cded617c, 0x1cdeec1e4, 0x1cdff9710, 0x1cdeea448, 0x1cdeec340, 0x1ce1b9b08, 0x1ce1b61e8, 0x1ce1b8270.
Field question settled from stores: 0x50 = geometryTrackingView (plain nil store; slot 0x1e790e7c0 = 0x50), 0x58 = hostingViewController (weak init; slot 0x1e790ea88 = 0x58). The field record order lists hosting first; stores win. controller-fields.md updated.
Stale pseudo-code to clean: second init ~line 1253 and wave10_controllerInitPart2_0x1cded4c74 ~line 1281.

## K2

# w14 K2 notes (source edits only, no build, no typecheck run)

## Changed in AppleMusicReplica/Views/MCUI/MCUINowPlayingViewController.swift
- j61 getter 0x1ce1ba3cc: placeholder `unread_1ce1ba3cc() -> UInt8` replaced by `nowPlayingPresentationState() -> NPVM.DeviceMetrics`.
  Logic from the asm: read vm (+0xa8 windowProperties).deviceMetrics. If it is non-nil (byte +0x11 != 5), return it.
  Otherwise call j31 (0x1ce1b5df8) to get view H. If H.window is nil and self.view.window is non-nil, host = that window; else host = H.
  Then port1cdf3f7f4(host, windowProperties).
- isMiniPlayerInstalled (j64 0x1ce1ba620): now uses nowPlayingPresentationState(). Layout nil (byte 4) -> trap 0x1ce1ba75c. Layout compact/compactLandscape (0/1) -> presentation.isMiniPlayerInstalled. Regular/regularExtended (2/3) -> false. Verified against the asm.
- port1cdf3f7f4 (0x1cdf3f7f4): old partial port (with Result1cdf3f7f4 and a guessed f00 line) deleted. New full port of the 219-line function, returns NPVM.DeviceMetrics.
  Stores: f00 = width, f08 = height, f10 = 0 (Optional some), f11 = layout raw, f18 = top margin, f20 = leading (d15), f28 = bottom margin, f30 = trailing (d13), f38 = size class raw.
  Mode (w25): enhanced-landscape branch uses aspect >= 1.25 (-> 1 or 3 by height >= 669), else 2 if width > 600 && width < height && height >= 1000, else 0. Non-enhanced: 2 (+1 if width >= 1024 && height < width) when pad and regular size class, else 0.
  Top = max(max(minY A, minY B) - safe top, grabber + 4 + 13). Bottom = d14 + (max(height - maxY C, 8) - safe bottom).
  grabber = windowProperties.grabberTopPadding (asm reads +0x18 after the observation access).
- Unread helpers added next to the port (each traps if reached): unread_1cdf40404, unread_1cdfda3dc, unread_1cdeacd2c, unread_UIEnhancedLandscapeEnabled.
- The new port and helpers sit inside `#if MCUI_NEEDS_NPVM` (same block as j61) so the call resolves when that flag is on.

## Struct
- The 0x39-byte value is MCUI.NPVM.DeviceMetrics (already declared at MCUINowPlayingViewModel.swift:341). No new file needed.
- Evidence: keypath 0x1ce217c20 read by j61 is root WindowProperties, leaf DeviceMetrics? (reverse/dsc-tools/kp.txt line for 1ce1ba470).
- Field layout from the descriptor 0x1ce238b84: size Optional<CGSize> at +0x00 (tag byte +0x10), layout Optional<Layout> at +0x11, layoutMargins EdgeInsets at +0x18..+0x37, sizeClass Optional<SizeClass> at +0x38. Total 0x39. Matches the copy in j61.
- Nil is the byte at +0x11 equal to 5 (first extra inhabitant after the 4 layout cases; Optional<Layout>.nil = 4).
- Not proven from the binary: EdgeInsets field order top, leading, bottom, trailing (taken from SwiftUI's declaration order). The margin mapping relies on it.

## Still UNREAD
- j31 0x1ce1b5df8 (host view getter): stored at self field offset from global 0x1e6368b90 (static value 0x60). Lazy create: class from 0x1ce1bda18(0) via objc_allocWithZone + initWithFrame: (msgSendSuper2). Sets closure (fn 0x1ce1c2b2c, context = weak self box + two words from self metadata +0x50/+0x58) in field at global 0x1e6368000+0xd78. Then setUserInteractionEnabled(false), backgroundColor clear, autoresizingMask 0x12. UNREAD: 0x1ce1bda18, 0x1ce1c2b2c, the class identity, the field name.
- 0x1cdf40404: (px, py) -> size class raw byte. Body not read.
- 0x1cdfda3dc: d0 = 48 -> three CGRects in sret at x8 = sp+0x10. Caller reads A at +0x00, C at +0x20 (sp+0x30), B at +0x40 (sp+0x50). This function also calls UIView.LayoutRegion barOnEdge/edgeInsets, 0x1cdeac8ec (rect builder). Body not read.
- 0x1cdeacd2c: CGSize.aspectRatio (MediaCoreUI extension). Body not read.
- __UIEnhancedLandscapeEnabled: private UIKit C function. Not declared in the project.
- 0x1ce1ba75c: trap on nil layout. Ported as preconditionFailure.

## Other things seen (not touched)
- MCUINowPlayingViewModel.swift:1358 has a second `final class WindowProperties` (word10 only). Name clash with the @Observable one at :686.
- wave10 helper name `wave10_nowPlayingPresentationState_0x1ce1ba3cc` (controller file, near line 1425) also covers this getter's name. Not merged.
- typecheck not run (no-build mode).

## K3

# Wave 14 K3 notes: show step 0x1ce1ba13c and callees

## What is now real Swift
- 0x1ce1ba13c `unread_1ce1ba13c(show)` (controller, MCUINowPlayingViewController.swift): READ IN FULL (control flow).
  - guard backdropView (cell 0x1e790e8a0 = field `backdropView`, see cell below), else return.
  - if isMiniPlayerInstalled: call 0x1cdee76c8(show); then show -> 0x1ce18b308(backdrop), hide -> 0x1ce18b42c(backdrop).
  - else if show: UIView.performWithoutAnimation { 0x1ce18b308(backdrop) } (closure 0x1ce1c275c: loads the captured backdrop, calls 0x1ce18b308; read in full).
  - Not ported: the compiler-inserted `swift_isEscapingClosureAtFileLocation` check after the closure (not source code).
  - Ends with a release of the retained backdrop (compiler plumbing).
- 0x1cdee76c8 `unread_1cdee76c8(show)` (controller, new file MCUIControllerShow.swift): PARTLY READ.
  - guard backdropView, else return.
  - show: UIView.performWithoutAnimation { backdrop.frame = expandedVC!.view.bounds }. Closure 0x1ce1c2754 is read in full (loads captured backdrop and self, tail-calls 0x1ce1ba30c).
  - 0x1ce1ba30c is read in full: it is `backdrop.frame = expandedVC!.view.bounds` (expandedVC force-unwrapped; view force-unwrapped). Inlined in the closure, no separate function.
  - hide (show == false): UNREAD 0x1cdee7824, stub `unread_1cdee7824()`. Read so far: force-unwraps collapsedVC (slot 0x1e790e880), reads field at slot 0x1e6368e20 (not mapped, see below), reads a Double pair at fixed offset +0x50 of that object, Observation registrar access with keypath 0x1ce217bf0, unread call 0x1cdeb0dfc, then setFrame(CGRect(0,0,w,h)) on a view it got back. Too much unmapped to port.

## Still UNREAD
- 0x1ce18b308 (BackdropView reveal, self = backdrop): stub `unread_1ce18b308(_ backdrop:)` in MCUIControllerShow.swift. Its body is read (see below) but field types and slot names are not proven.
- 0x1ce18b42c (BackdropView hide): existing stub in MCUINowPlayingViewController+Transitions.swift (not touched, not mine). Read parts below.
- 0x1cdeeded0 and 0x1cdeedb34 (called by both 0x1ce18b308 and 0x1ce18b42c): not dumped, not ported.
- 0x1cdeb0dfc (called in the hide path of 0x1cdee76c8): not dumped.

## Cell 0x1e790e8a0 (show step guard, path of 0x1cdee76c8 hide)
- Slot 0x1e790e8a0 holds the field offset 0x80. Field: `backdropView`, type BackdropView?.
- Proof: the init 0x1cded4854 stores nil into it at 0x1cded4b68..0x1cded4b6c (the `str xzr` after the load of slot 0x8a0). docs/mcui-notes/controller-fields.md row 0x80 is backdropView. wave10.md line 34 and wave13.md line 135 agree.
- Not edited: docs/mcui-notes/controller-fields.md (not in my edit list). Owner should add: "slot 0x1e790e8a0 = backdropView (0x80)".

## Slot conflicts found (to fix in controller-fields.md)
- The init stores nil at these slots (dumped d-1cded4854.s, lines 144-152):
  - slot 0x1e790e898 at 0x1cded4a94 -> offset 0x10 = uiHostingController
  - slot 0x1e790e880 at 0x1cded4aa0 -> offset 0x18 = collapsedVC
  - slot 0x1e790e888 at 0x1cded4aac -> offset 0x20 = expandedVC
- wave13.md (line 137-138) says collapsedVC = slot 0x898 and expandedVC = slot 0x880. This conflicts with the init stores. This port uses the init: 0x880 = collapsedVC (hide path), 0x888 = expandedVC (0x1ce1ba30c).
- wave13.md line 146 says slot 0x888 is an unknown ContentViewController field. Per the init it is expandedVC.

## Field slots read but not mapped (for the next pass)
- 0x1e790e9b0, 0x1e790e9c8, 0x1e790e9d0, 0x1e790e9d8 on BackdropView (offsets from BackdropView's own fields; BackdropView has no members in the Swift yet). Field list of 0x1ce24b0b4 from port_helpers.fields: subscriptions, materialBackgroundView (Optional<BackdropHostView>), videoOverlayView, debugOverlay, highContrastBackground, gradientView, viewModel. No offsets printed by the helper, so the mapping is not proven.
- 0x1e6368e20 on CollapsedTab (ContentViewController base): probably windowProperties (field 0 of ContentViewController, by order). Not proven.
- 0x1e7911 0x7b0 and 0x1e6367 0x50/0x60 slots (used in the hide path and in 0x1ce18b308): not mapped.

## 0x1ce18b308 read (reveal), for the next pass
- backdrop.<9b0>.alpha = 1 (non-optional, no nil check)
- backdrop.<9c8>.alpha = 1 (non-optional)
- if let v = backdrop.<9d0> (optional): v.alpha = 1; if let m = v.<slot 0x50> (optional): m.isPaused = v.<slot 0x60 Bool>; m.enableSetNeedsDisplay = v.<slot 0x60 Bool>. Field 0x9d0 type matches BackdropHostView (MCUIBackdropView.swift: contentView at slot 0x50, isPaused at slot 0x60; same pair written in its update(image:...)). Mapping is NOT proven.
- backdrop.<9d8>.<slot 0xa60 Bool> = true (non-optional object)
- call 0x1cdeeded0 with w0 = 0 (unread)
- traitCollection.accessibilityContrast -> tail call 0x1cdeedb34(contrast) (unread)

## 0x1ce18b42c read (hide), for the next pass (existing stub, not mine)
- backdrop.<9d0> optional: alpha = 0 if present
- backdrop.<9c8>.alpha = 0 (non-optional)
- backdrop.<9b0>.alpha = 0 (non-optional)
- backdrop.<9d8>.<slot 0xa60 Bool> = false
- call 0x1cdeeded0 with w0 = 0 (unread)
- traitCollection.accessibilityContrast -> tail call 0x1cdeedb34(contrast) (unread)
- Note: the stub in Transitions is a controller method taking a backdrop. 0x1ce18b308 is ported as a controller method taking a backdrop, to match it. If the owner moves 0x1ce18b42c to BackdropView, move both.

## Other notes
- Compiler plumbing ignored: retains/releases, the block copies and the escaping-closure checks, and the thunk at 0x1ce1c3310 (block to closure).
- 0x1ce1ba620 (isMiniPlayerInstalled) was already in the file. Not changed.
- Dumps used: d-1ce1ba13c.s (also contains 0x1ce1ba30c..0x1ce1ba3cc), d-1cdee76c8.s, d-1ce18b308.s, d-1ce18b42c.s, d-1ce1c275c.s, d-1ce1c2754.s, d-1cded4854.s.
- Nothing committed or staged. No build run (only the typecheck script).

## K4

# Wave 14, helper K4: collapse end (0x1ce1b9694), closure 0x1ce1bc3c4, 0x1ce1bc350

## What was done
- New file AppleMusicReplica/Views/MCUI/MCUIControllerCollapseEnd.swift (gated MCUI_NEEDS_NPVM): extension of MCUI.NowPlayingViewController with
  - unread_1ce1bc350(): literal port. Sets miniPlayerContainer.hidesBackground to isMiniPlayerInstalled.
  - unread_1ce1bc3c4(reversed:ctx:): literal port of closure 0x1ce1bc3c4 (reversed branch: delegate call, phase = collapsing, spring animation to mini style; else branch: unread_1ce1b9f0c when not interactive).
  - collapseEnd(animated:): literal port of j51 0x1ce1b9694 (the old placeholder was "UNREAD 0x1ce1b9694"). Called from AnimationController.animationEnded at 0x1ce1bc8d8 (animationEnded calls it with w0 = 1 when the phase is 4 = collapsing).
  - unread_1ce1b9694_priority() and unread_1ce1b9694_body(): placeholders for the Task pieces that are not read.
  - extension NowPlayingViewControllerDelegate: default bodies (preconditionFailure) for the two requirements, so DelegateAdapter still conforms.
- Controller file MCUINowPlayingViewController.swift:
  - Protocol NowPlayingViewControllerDelegate: @objc removed (inout Bool args cannot be @objc). Two requirements added, gated MCUI_NEEDS_NPVM.
  - Deleted: placeholder unread_1ce1bc350 in the class body; unread_1ce1bc3c4 with its sketch (moved); the j51 "MARK" sketch comment; the "closure bodies" sketch comment; the "// UNREAD 0x1ce1b9694" marker in animationEnded (replaced by the call) and the stray marker in wave10_collapseDarkGlassStyle; the whole wave10_collapseToMiniBar_0x1ce1b9694 machine sketch (inside #if MCUI_UNREAD).
  - Kept: the 0x1ce1b57ec comment (still unread).

## Field cells (checked by reading the cache slot values)
- 0x1e790e880 = 0x18 = collapsedVC
- 0x1e790e888 = 0x20 = expandedVC
- 0x1e790e898 = 0x10 = uiHostingController
- 0x1e790e8a0 = 0x80 = backdropView
- 0x1e790e788 = 0x40 = delegate (weak)
- 0x1e790ea90 = 0x08 = nowPlayingController
- 0x1e6368d88 = 0x410 = miniPlayerContainer, offset inside the CollapsedTabAccessoryViewController object
- 0x1e6368e20 = 0x3f0 = windowProperties (ContentViewController)
- Spring constant: d @0x1ce1eb5c8 = 0.8 (read from cache).

## Function reading
- 0x1ce1bc350: guard collapsedVC else trap; container = collapsed.miniPlayerContainer (cell 0x1e6368d88); container setter 0x1ce1baa98 with getter 0x1ce1ba620 (isMiniPlayerInstalled). The setter is hidesBackground (name taken from the NativeNowPlaying.swift note, 0x1ce1baa98 / 0x1ce1ba970; not re-checked here).
- 0x1ce1bc3c4 (closure): reversed (bit 0 of w0): weak delegate load at self+0x40; if non-nil, call witness at WT+8 with (&true, &false, true); then lifecycle = vm.lifecycle; transitionPhase = 4 (collapsing) (the setter 0x1ce18f6c8 when the old value is already 4, else withMutation keypath 0x1ce217c80 as for any setter); if isMiniPlayerInstalled: spring(response: sheetMetrics.transitionSpringParametersHighSpeed(false)._response * 0.8, damping: ._dampingRatio, blend 0), withAnimation { presentation.playerStyle = .mini }. Not reversed: if !ctx.isInteractive -> unread_1ce1b9f0c().
- 0x1ce1b9694 (j51), 0x1ce1b9694..0x1ce1b9afc (0x468 bytes). Traps (brk #1) at 0x1ce1b9b00 / 0x1ce1b9b04 are the two guard-lets (backdropView, collapsedVC). Order:
  1. backdropView! -> unread_1ce18b42c(backdrop) (0x1ce1b975c)
  2. collapsedVC! -> unread_1ce1b57ec(collapsed) (0x1ce1b9780). NOTE: the old Transitions.swift collapseToMiniBar passes expandedVC here; the asm loads cell 0x880 (= collapsedVC). Asm wins.
  3. unread_1cdeec340(true) (0x1ce1b978c)
  4. presentation.playerStyle = .mini (setter 0x1cdf35360, byte 0)
  5. weak delegate: if non-nil, witness at WT+0x10 with (&true, &false, animated) (0x1ce1b983c)
  6. lifecycle.transitionPhase = .collapsed (5) (setter 0x1ce18f6c8 when already 5, else withMutation keypath 0x1ce217c80)
  7. Task: Task(priority: TaskPriority?) { @MainActor, captures self (strong) and MainActor.shared } (swift_task_create at 0x1ce1b9abc). Nothing is logged here.
  Logger copies (alloca and copy of global 0x1e7913000+0x7e0 via 0x1cdeb0b54 / 0x1cdebd834) have no Swift-visible effect except as the Task priority source (below).

## Still UNREAD
- Task priority: the global at 0x1e7913000+0x7e0 is Optional<TaskPriority> (proven: the asm calls Swift.TaskPriority.rawValue getter at 0x1ce1b9a40 and the VWT tests for nil). Its Swift name is not decoded. Code: unread_1ce1b9694_priority().
- Task body: swift_task_create gets AsyncFunctionPointer 0x1ce217d10 (-> forwarder 0x1cded1a98 -> async body 0x1cded18e8, NOT READ), and the closure context holds AsyncFunctionPointer 0x1ce217d08 (-> forwarder 0x1ce1c27a4 -> 0x1ce1b7424, which calls swift_task_switch to MainActor with continuation 0x1ce1c3314, NOT READ). Code: unread_1ce1b9694_body().
- Delegate requirements (see below).
- 0x1ce1ba620 (isMiniPlayerInstalled) is already in the file and is used as is.

## NowPlayingViewControllerDelegate requirement names
- Not found. The two call sites are:
  - WT+8, call instruction 0x1ce1bc478 (in closure 0x1ce1bc3c4): args (indirect Bool true, indirect Bool false, direct 1).
  - WT+0x10, call instruction 0x1ce1b983c (in j51 0x1ce1b9694): args (indirect Bool true, indirect Bool false, animated).
- The two indirect Bool args are inferred to be inout (a non-generic Bool passed by address). Not proven.
- Requirements are named by call address: unread_1ce1bc478 and unread_1ce1b983c. Rename them once the real names are read (DelegateAdapter in MCUINowPlayingController+Installation.swift is UNREAD, so it needs the same names).
- Symbol scan (reverse/dsc-24A446/.../dyld_shared_cache_arm64e.symbols, scratchpad w14-k4-scan.py): done, 16 strings. Only the MediaCoreUI type symbol (_symbolic $s11MediaCoreUI32NowPlayingViewControllerDelegateP) and ObjC protocol symbols of other frameworks (MRU, NA, CPU). No Swift requirement or dispatch-thunk names for MediaCoreUI, so the names are NOT recoverable from the symbol table.

## Notes for the owner
- Transitions.swift collapseToMiniBar(animated:) (MCUINowPlayingViewController+Transitions.swift) is an older port of the same j51 function. It is not in my file and I did not touch it. It should be deleted once collapseEnd(animated:) is in. Its differences: expandedVC for 0x1ce1b57ec, and an empty Task.
- Spring code (sheet metrics -> Animation.spring) now appears in unread_1ce1b9f0c and in unread_1ce1bc3c4. One shared helper would fit the one-way-to-do-it rule; not done here.
- The #if MCUI_UNREAD wave10 sketches are not compiled. Only the j51 sketch was removed; the others are untouched.
- Typecheck: no-flag run prints nothing, exit 0. With MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM MCUI_APPLE_INTERNAL: 56 errors, all in MCUINowPlayingView+MiniPlayerContent.swift, MCUIMetadataCustomView.swift, MCUIMiniBarModifiers.swift, MCUIMetadataParts.swift. 0 in MCUIControllerCollapseEnd.swift, MCUINowPlayingViewController.swift, MCUINowPlayingController+Installation.swift.

## K5

# K5 notes: 0x1ce1b4094 (NowPlayingViewController lifecycle method)

Identity: no vtable slot, no ObjC selector, no caller found. Header of MCUINowPlayingViewController.swift calls it "lifecycle".
Written as unread_1ce1b4094 in an extension of MCUI.NowPlayingViewController. Not an override.
Dump: $S/d-1ce1b4094.s (913 lines, read fully). Ends at 0x1ce1b4ec4; 0x1ce1b4e6c-0x1ce1b4ec4 is a separate function (not part of this).

Ported (read and written):
- 0x1ce1b40f8-0x1ce1b417c: Logger static accessor (global 0x1e7926000+0x7a0). Written as stub unread_1ce1b4630_logger(); the Logger instance name is unread.
- 0x1ce1b42d0-0x1ce1b42e0: weak load of field 0x58 (hostingViewController, slot 0x1e790ea88). The controller field map says 0x58 = weak hostingViewController. The old partial said "weak delegate". The map is the better source, but the slot-to-field link is not checked against the cache here.
- 0x1ce1b42e8-0x1ce1b42fc: hostingController.view, force unwrapped (brk trap if nil).
- 0x1ce1b4300-0x1ce1b4318: view.window; nil goes to the error path.
- 0x1ce1b4620-0x1ce1b46e8 (error path): logger.error("Unable set up AX invert colors suppression because no window was found."). The string is read from 0x1ce278000+0x9c0.

Not ported (unread, present only as stub call):
- 0x1ce1b431c-0x1ce1b4374: field 0x08 nowPlayingController -> viewModel witness (+0x28) -> lifecycle (+0x28 of NPVM). Read, but the code using it is unread. Stub unread_1ce1b4340(window) holds the rest.
- 0x1ce1b4374-0x1ce1b4538: Observations context (MainActor.shared + lifecycle), Observations.init, closure 0x1ce1c2d40 (unread). Element type unknown, so not written.
- 0x1ce1b4540-0x1ce1b4620: witness/tail calls (key 0x4f8, 0x60f0, 0xa0d1) on types not identified.
- 0x1ce1b4718-0x1ce1b4840: task spawn (swift_task_create) and AnyCancellable(...) with 0x1ce074d08 (unread helper), store into field 0x78 path (videoFullscreenObserver?) not resolved.
- 0x1ce1b48d0-0x1ce1b48d8: calls 0x1ce1c14b4 and 0x1ce1c08ac (unread); result x28 is used as the trait handler context.
- 0x1ce1b4910-0x1ce1b4990: registerForTraitChanges on the window with [UITraitUserInterfaceStyle, UITraitAccessibilityContrast], handler 0x1ce1c1000+0xe9c (unread body). Not written: depends on x28 (unread).
- 0x1ce1b49a8-0x1ce1b49d0: window.traitCollection -> 0x1ce1c0948 (unread).
- 0x1ce1b49d4-0x1ce1b4a08: field 0x70 read (dismissalCancellationAnimator?), protocol call with key 0x3906/0x48d8; not resolved.
- 0x1ce1b4a0c-0x1ce1b4aa8: Publisher.sink (0x1cdead640 unread, closure 0x1ce1c1000+0xea4 unread) -> AnyCancellable.store(in: &subscriptions) (field 0x28, read via 0x1ce1b4a94 swift_beginAccess on x25+0x... unresolved).
- 0x1ce1b4ab8-0x1ce1b4c20: second Observations with weak self box (weakinit of self, 0x1ce1b4400 block), closure 0x1ce1c1000+0xeac (unread).
- 0x1ce1b4c20-0x1ce1b4d58: AnimationController-like context and a second swift_task_create (0x1ce1b4d58), handler 0x1ce1c1000+0xe80 (unread).
- 0x1ce1b4d78-0x1ce1b4e24: AnyCancellable store and final witness calls (key 0x4f8) on field offset 0xd8 (unread).
- 0x1ce1b4e48-0x1ce1b4e64: swift_once path for the logger global (0x1e790d000+0x268).

Other notes:
- Generic parameter: Controller in the stubs is not needed; the stubs take only UIWindow.
- Two helper names exist in the controller file: logNoWindow in a separate MCUI_UNREAD-gated extension of UNREAD_ENCLOSING_TYPE (line ~1007) and the placeholder UNREAD_0x1ce1b4094 (line ~909) in the same gated block. My port defines its own private logNoWindow in a different type, so there is no clash, but the placeholder is a duplicate and should be deleted by the owner. Not touched (edit-nothing-else rule).
- Typecheck was not run (system rule: never compile). Not verified.
- Removed controller comment lines "UNREAD 0x1ce1b4094 ..." (the 3-line block at the top of the "Next unread" list). The next-unread addresses list is kept.

## K6

# Wave 14 K6 notes: child screen inits (source edits only, no build)

File: /Users/ab/Projects/AppleMusicReplica/AppleMusicReplica/Views/MCUI/MCUINowPlayingViewController.swift (only the three classes below)

## Where the real inits are (found by bl targets)
- The allocations are NOT in the main init 0x1cded4854. They are in 0x1cdeec8b4 (the NowPlayingViewController function that calls super viewDidLoad at 0x1cdeecb38, then builds the children). Dumped to d-1cdeec8b4.s.
- Class identity, proven: class objects are at 0x1e79053d0 CollapsedTabAccessoryViewController, 0x1e79054d0 MiniPlayerContainer, 0x1e7905588 ExpandedViewController, 0x1e79056a0 ContentViewController (checked with a class-list reader, scratchpad w14-k6-cls.py).
- 0x1cdeec13c returns the class object 0x1e7905588 = ExpandedViewController (no args). So 0x1cdeecb7c..0x1cdeecb90 = ExpandedViewController alloc, then call 0x1ce1bf870 (its init) with windowProperties.
- 0x1cdeede48 returns the Collapsed class; 0x1cdeee098 returns MiniPlayerContainer. 0x1cdeee0bc returns ContentViewController (super class for the Collapsed super call).

## CollapsedTabAccessoryViewController (no standalone init function exists)
- Its designated init is INLINED at 0x1cdeecbec..0x1cdeecc9c inside 0x1cdeec8b4. Order read from the asm:
  1. objc_allocWithZone(Collapsed), obj in x27.
  2. presentationViewModel (weak, +0xd90) = nil (swift_weakInit).
  3. objc_allocWithZone(MiniPlayerContainer), then call 0x1cdee98f4(x0 = tabController, x1 = windowProperties); result stored in miniPlayerContainer (+0xd88).
  4. presentationViewModel (weak) = x28 (weakAssign).
  5. ContentViewController stores: windowProperties (+0xe20) = windowProperties, isActive (+0xe28) = false, contentView (+0xe30) = nil, backdropView (+0xe38) = nil.
  6. objc_msgSendSuper2 "initWithNibName:bundle:" with super class ContentViewController (nil, nil).
- Inputs: tabController = x22 = result of 0x1cdeeddac (NOT read: meaning of that getter unknown). windowProperties = x24 = [viewmodel getter result + 0xa8]. presentation = x28 = [same getter result + 0x20] (unknown name, type taken from the Swift field).
- Written as: init(windowProperties:, tabController: UITabBarController?, presentationViewModel: NPVM.Presentation?). The parameter labels are NOT in the binary; they are chosen by me (field names). The old guessed init (windowProperties:miniPlayerContainer:) is removed.
- Caveat: the field types are from the field map; the tab controller type is inferred (weak unknown-object ref).
- The caller in 0x1cdeec8b4 is NOT edited (not my classes). Any Swift caller of the old init must be changed by the owner of that region.

## MiniPlayerContainer init (0x1cdee98f4, read in full, d-1cdee98f4.s)
- Args: x0 = tabController (weak, unknown-object ref, stored at +0xdb8), x1 = windowProperties (weak native ref, stored at +0xd98).
- Stores: hidesBackground (+0xda0) = false; a 40-byte zero value at +0xda8 (stashedBackground optional existential, nil); isActive (+0xdb0) = false; subscriptions (+0xdc0) = empty Set global; isInstalling (+0xdc8) = false; resetIsInstallingTask (+0xdd0) = nil; contentView (+0xdd8) = nil. Those match the declared defaults in Swift.
- Then objc_msgSendSuper2 "initWithFrame:" with a zero CGRect: super.init(frame: .zero).
- Then registerForTraitChanges([UITraitHorizontalSizeClass]) with handler 0x1ce1be028 (closure NOT read). NOT ported (left out). So this init does NOT register the trait handler yet.
- Written as init(tabController: UITabBarController?, windowProperties: NPVM.WindowProperties?) inside the MCUI_NEEDS_MCUI gate. Labels are my choice (not in binary). The unused parts of the Apple init are the defaults above, covered by the existing property defaults.

## ExpandedViewController (init 0x1ce1bf870, read in full, d-1ce1bf870.s)
- Stores: lastSeenBounds (+0xde8) = .zero (32 zero bytes; the existing `= .zero` was right); subscriptions (+0xdf0) = empty Set global; onCollapseBegan (+0xdf8) = nil; onCollapseEnded (+0xe00) = nil; sheetGlass lazy storage (+0xe08) = nil; companionGlassView lazy storage (+0xe10) = nil; ContentViewController fields as above (windowProperties = arg, isActive false, contentView nil, backdropView nil); super init nibName/bundle nil.
- So Expanded has no body of its own beyond defaults. Swift inherits ContentViewController's init(windowProperties:) (no explicit init needed because every new stored property has a default).
- Added `var subscriptions: Set<AnyCancellable> = []` (it was missing).
- NOT added: sheetGlass (`_UIViewGlass?`) and companionGlassView (`UIView?`) lazy storage. Their types (the private glass class) and their getters are not read/ported.

## viewDidLoad Observations (0x1ce1be84c..0x1ce1bebd0), NOT PORTED
Read (d-1ce1be690.s, function body 0x1ce1be690):
- self.windowProperties keypath read (cell +0xe20 = the windowProperties field), then `Observations` init 0x1d01777d0 with closure 0x1ce1c1718 (11 lines, not read in detail; it is a thin closure).
- A Task is created with swift_task_create (0x1d0140180) and task body 0x1ce1c1be0 (138 lines, dumped, not read). The task is on MainActor (MainActor.shared is read at 0x1ce1be864 and 0x1ce1be914).
- AnyCancellable created with closure 0x1cdf5f538 (5 lines, not read) capturing the task; then the store into subscriptions (cell +0xdf0, beginAccess modify) via helper 0x1ce074d08 (247 lines, NOT read; assumed to be AnyCancellable.store(in:), NOT proven).
- End: a witness call on x21 with saved x28/x23 (unknown, not read).
- Result: nothing from this section is in Swift yet. viewDidLoad still has its UNREAD comment. Time budget ran out before reading closures 0x1ce1c1718, 0x1ce1c1be0, 0x1cdf5f538 and helper 0x1ce074d08.

## Typecheck
- No flags: scripts/mcui-typecheck.sh exit 0, no output (run after edits).
- All flags (MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM MCUI_APPLE_INTERNAL): 3 distinct errors (6 lines), all OUTSIDE my classes: line 633 and 686 "ambiguous use of unread_1cdee76c8", line 654 "ambiguous use of nowPlayingPresentationState()". No errors in lines 100-330 (my classes). One earlier run reported "modified during the build" from another helper's edit; rerun was clean.

## Still unread / not done
- Collapsed: tabController source getter 0x1cdeeddac (what it returns); view model getter (0x1cdeecbb4 path) for presentation and windowProperties; the caller 0x1cdeec8b4 itself (not edited).
- MiniPlayerContainer: trait closure 0x1ce1be028; the real parameter labels.
- Expanded: sheetGlass / companionGlassView types and getters; viewDidLoad Observations (see above).
- Symbol names for the inits are not in the local symbol file (grep of the symbols file found nothing usable).

## K7

# K7 notes: NowPlayingViewController loadView / viewDidLoad / viewDidLayoutSubviews

## Where the code went
- AppleMusicReplica/Views/MCUI/MCUINowPlayingViewController.swift: three overrides inside the generic class `NowPlayingViewController<Controller>`, just above `required init?(coder:)`.
- AppleMusicReplica/Views/MCUI/MCUIControllerViewLoad.swift (new): `#if MCUI_NEEDS_NPVM` extension with three UNREAD stubs: unread_1ce1b6060(UIWindow?), unread_1cdeea6d4(NPVM.NowPlayingViewModel) -> BackdropView, unread_1cdee76c8(Bool).
- Not touched: the wave13 notes file, other helpers' regions.

## Thunks (ObjC imp -> Swift body)
- loadView imp 0x1cdeec3b8 -> body 0x1cdeec400 (130 instr, fully read).
- viewDidLoad imp 0x1cdeed1f4 -> body 0x1cdeec8b4 (615 instr, NOT ported beyond `super.viewDidLoad()`; see below).
- viewDidLayoutSubviews imp 0x1cdec7368 -> body 0x1cdee72d0 (101 instr, fully read and ported).

## loadView 0x1cdeec400, what it does
1. Creates a PassthroughView (metadata accessor 0x1cdeec5fc, same as the CollapsedTab loadView).
2. Sets view.onWindowReceived to a closure with a weak self. Closure thunk 0x1ce1c2d24 -> body 0x1ce1b4040: weak-load self, if it exists call 0x1ce1b4094 (already written by K5 as unread_1ce1b4094 in MCUIControllerLifecycle.swift).
3. Sets view.onWindowChanged (field slot 0xd68) to a closure with a weak self. Thunk 0x1ce1c2d30 -> body 0x1ce1b4e6c: weak-load self, if it exists call method 0x1ce1b6060 with the window. 0x1ce1b6060 is a vtable method (j34), name unknown, stub unread_1ce1b6060.
   - No setter here: onWindowChanged has no didSet, so the compiler stores it directly. The old-value release helper 0x1cdeb0388 is just "release if non-nil", which Swift does on assignment.
4. self.view = view (msgSend setView:).
5. backdropView (slot 0x1e790e8a0, offset 0x80) = result of 0x1cdeea6d4(viewModel). 0x1cdeea6d4 allocates the BackdropView<Controller> class (metadata from 0x1cdee8f0c) with objc_allocWithZone and calls init 0x1cdeea710 with the viewModel. The init 0x1cdeea710 was NOT read, so the stub is unread_1cdeea6d4 and returns the existing placeholder class BackdropView (the stub in MCUINowPlayingViewController+Transitions.swift). Real Apple type is generic `BackdropView<A>`: the placeholder is not generic, so this is a known mismatch.
   - The viewModel comes from nowPlayingController witness +0x28 (viewModel getter).
   - Oddity: the body returns the old backdrop value in x0 and the ObjC thunk ignores it. Presumably the old value is nil at load time. Not verified.
6. The local view is released at the end (objc_release_x21). Swift does this on its own.

## viewDidLayoutSubviews 0x1cdee72d0, what it does (all read)
1. super.viewDidLayoutSubviews() (objc_msgSendSuper2).
2. If backdropView (slot 0x1e790e8a0) is non-nil and backdropView.frame == CGRect.zero (CGRectEqualToRect with zero):
3. lifecycle = nowPlayingController.viewModel.lifecycle (witness +0x28, then vm +0x28).
4. The code then does an Observation access on lifecycle with keypath 0x1ce217c80 (this is how the @Observable read is recorded; the Swift line `lifecycle.transitionPhase` does the same thing).
5. If lifecycle.transitionPhase (byte +0x10) == 5 (.collapsed, the LifecycleTransitionPhase ordinal), call method 0x1cdee76c8 with `false` on self. Stub unread_1cdee76c8(show: Bool). Another helper names the same method show(_:) at 0x1ce1ba13c.
- Note: the frame check is `frame == .zero`, not bounds. Read directly from the CGRectEqualToRect call, not guessed.

## viewDidLoad 0x1cdeec8b4: NOT PORTED (only the super call)
Structure read (the whole 615-instruction body was dumped and read once), but the helpers below are not read, so the body was left out. The override only calls super.viewDidLoad() and carries the marker `UNREAD 0x1cdeec8b4`. Steps in order, by address:
- 0x1cdeec8dc..0x1cdeecb38: sets up generic metadata and super; calls objc_msgSendSuper2 "viewDidLoad" first (0x1cdeecb38). That part is the super call and is ported.
- 0x1cdeecb3c..0x1cdeecb74: x24 = nowPlayingController.viewModel.<+0xa8> (the WindowProperties, read as field of vm at +0xa8; name not checked against the type list).
- 0x1cdeecb7c..0x1cdeecba4: 0x1cdeec13c (unread), objc alloc, then `ContentViewController(windowProperties)` = 0x1ce1bf870, stored in slot 0x1e790e888 (field 0x20 per map; the wave13 notes call it unreadField0x888).
- 0x1cdeecba8..0x1cdeecbec: 0x1cdeeddac (getter on self, vtable j63, unread), 0x1cdeedb... presentation via vm +0x20 (not checked), 0x1cdeede48 metadata, objc alloc.
- 0x1cdeecbf8..0x1cdeecc78: CollapsedTabAccessoryViewController: weak presentationViewModel slot 0xd90 = nil, miniPlayerContainer slot 0xd88 = MiniPlayerContainer init 0x1cdee98f4 (unread) with arg 0x1cdee98f4(x22, x24), flags isActive/hidesBackground zeroed at 0xe28, contentView 0xe30 nil, backdrop 0xe38 nil, windowProperties 0xe20. Unread init 0x1cdeee098 / 0x1cdeee0bc.
- 0x1cdeecc7c..0x1cdeecca0: objc_msgSendSuper2 "initWithNibName:bundle:" on the collapsed VC (super init).
- 0x1cdeecca8..0x1cdeecce4: store collapsedVC (slot 0x880, field 0x18). Then addChildViewController, view addSubview, didMoveToParentViewController (objc messages). Child VC for slot 0x880.
- 0x1cdeecd44..0x1cdeecdd4: SwiftUI UIHostingController<rootView> generic metadata 0x1cdeecde0 (0x1d0149ac0) and witness tables. Not read.
- 0x1cdeecdf8..0x1cdeece18: 0x1cdee14c8 and 0x1cded8670 (unread). 0x1ce1c1970 (unread).
- 0x1cdeece5c: 0x1cdfbfa54 (SwiftUI modifier chain, unread).
- 0x1cdeecee4: UIHostingController(rootView:) (0x1d0149a70), safeAreaRegions setter (0x1d0149a50), frame/view stuff on the hosting view (msgSend view), view background set to clearColor, stored in slot 0x898 (hostingViewController? -> the controller field map says the weak one at 0x58, this is slot 0x898 = field 0x10 uiHostingController).
- 0x1cdeecf60..0x1cdeecfe4: if collapsedVC (slot 0x880) non-nil: call 0x1ce1b57ec (unread, already a stub in +Transitions as unread_1ce1b57ec_vt78 family), 0x1ce1b8e0c (unread), 0x1cdee4964 (vtable getter j16, unread).
- 0x1cdeecfb4..0x1cdeecff4: UIContextMenuInteraction(delegate: self) (objc alloc + initWithDelegate:), addInteraction on the view at slot 0x8d0-ish (weak slot 0xd88 read as the view), stores contextMenuInteraction in slot 0x7c0 (field 0x48).
- 0x1cdeed000..0x1cdeed0fc: Combine chain: lifecycle/publisher from 0x1cdee4964 result at +0x730, `removeDuplicates` (Combine), a weak self box closure (0x1ce1c2d1c closure, sink), `sink(receiveValue:)`, `AnyCancellable.store(in: &subscriptions)` at slot 0x7d0 (field 0x38? verify: slot 0x7d0 = routeObserver/subscriptions per map, not checked).
- 0x1cdeed0f8..0x1cdeed12c: closures 0x1cdebcc50 (unread), 0x1ce1c2d1c as sink receive closure (not read).
Things needed before this can be ported: 0x1cdeec13c, 0x1cdeeddac, 0x1cdeede48, 0x1cdee98f4, 0x1cdeee098, 0x1cdeee0bc, 0x1cdee94e4, 0x1cdedb04, 0x1cdee14c8, 0x1cded8670, 0x1ce1c1970, 0x1cdfbfa54, 0x1cdeb0b54, 0x1cdebcc50, 0x1ce1c2d1c, 0x1ce1c2c68, 0x1cdee4964, 0x1ce1b8e0c, 0x1ce1b57ec, and the SwiftUI generic calls.

## Typecheck
- No-flag run: exit 0, no output (first attempt failed only because another helper edited a file mid-build: "modified during the build"; the rerun passed).
- Flagged run (MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM MCUI_APPLE_INTERNAL): 8 error lines in total, 3 real ones, all in other helpers' regions of MCUINowPlayingViewController.swift (lines 654, 687, 690: ambiguous nowPlayingPresentationState(), missing unread_1ce18b308). None at my lines (about 480-530) and none in MCUIControllerViewLoad.swift. The other 5 are "modified during the build" lines.
- Output: $S/w14-K7-flagged.txt

## Unread after this pass
- viewDidLoad body 0x1cdeec8b4 (see above). Biggest gap.
- 0x1cdeea710 (BackdropView init), 0x1ce1b6060 (vtable method j34), 0x1cdee76c8 (vtable method j56, show(_:)).
- Closure bodies: 0x1ce1b4040 and 0x1ce1b4e6c are read (see above), only their callees are unread.
- Type mismatch: real BackdropView<A> is generic, project placeholder is not.

## K8

(K8 wrote no notes file; this is its final report, saved by the lead.)
- New MCUIControllerFieldTypes.swift (NPVM gate): install_1cdee1050 and uninstall_1cdee0d48 port the deferred mini-bar change: install/uninstall right away when the transition is expanded or collapsed, otherwise store a deferred change with the animated flag; uninstall first checks isMiniPlayerInstalled.
- Precondition stub unread_1cdeb92a8 on CollapsedTabAccessoryViewController (crashes if the uninstall path runs).
- routeObserver and videoFullscreenObserver were already declared; skipped. No field lines edited. Typecheck not run.
- Unread: NowPlayingVideoPlayerDelegate (ObservableState, VideoEnablementContext; first field name unclear); PointContainable (no descriptor found); routeObserver init 0x1cded5a74 (~300 of 433 lines read); log lines in install/uninstall; the reader that replays the deferred change (accessor 0x1ce1b611c reads its 2-byte tag; caller not found).
- Possible field-map error (unverified): lazy view slot 0x1e6368b90 (read by 0x1ce1b5df8, which builds a GeometryTrackingView) suggests geometry at 0x60 and deferred change at 0x68, not as in controller-fields.md.

## B1

# Wave 14 B1 notes: environment keys for mini player content

## What is now code
- New file AppleMusicReplica/Views/MCUI/MCUIEnvironmentKeys.swift.
- layout (0x1ce1f9a40): computed EnvironmentValues property that returns mcuiDeviceMetrics.layout (DeviceMetricsKey, already in MCUIArtwork.swift). Default nil.
  - Apple reads the layout through DeviceMetricsKey. Its default (0x1cdeef2b0 -> once-init 0x1cdf3fe88) has layout byte 0x11 = 4, which is nil. Size and sizeClass are also nil.
  - Keypath getter chain 0x1cdebf4c4 -> 0x1cded860c is a generic keypath getter. Its first component (0x1cded8aa4) is the subscript getter for the key; that key's metadata accessor 0x1cdee37b8 uses the same lazy cache slot as the DeviceMetrics default, so the key is DeviceMetricsKey. Confidence: medium-high.
- nowPlayingMiniPlayerWidthConstraint (key 0x1ce2497f4, default getter 0x1cdeef348): stored key with default WidthConstraint(value: .unconstrained). The default writes byte 2, and Value is small(0), medium(1), unconstrained(2). Confidence: high.
  - The Swift struct NowPlayingMiniPlayerAccessoryLayoutWidthConstraint already existed in MCUINowPlayingView+MiniPlayerContent.swift.
- Key path fixes in MCUINowPlayingView+MiniPlayerContent.swift:
  - \.UNREAD_width_key -> \.nowPlayingMiniPlayerWidthConstraint on the width line in the MiniPlayer accessory section (line 383 after edits).
  - \.playerStyle -> \.nowPlayingPlacement on the placement line (line 508). The key already exists as __Key_nowPlayingPlacement (0x1ce2385a8, default .fullScreen) in MCUIMiniBarModifiers.swift. Reused, no duplicate declared.

## Not done / found
- The width line that had \.UNREAD_width_key at the old line 224 (MiniPlayerAccessory section) no longer exists in the file. Another helper changed that region concurrently. Not restored by me.
- Line 510 (now 508) keeps its comment unchanged.
- The width struct's Value for WidthConstraint is a flattened Swift name (NowPlayingMiniPlayerAccessoryLayoutWidthConstraint). Apple name is NowPlayingMiniPlayerAccessoryLayout.WidthConstraint (0x1ce2497b4). The flattening is an existing choice, not changed.

## Typecheck
- Plain run (no flags): 2 errors, both "input file MCUINowPlayingViewController.swift was modified during the build" (another helper's file). None in my files.
- Flags run (MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM MCUI_APPLE_INTERNAL): 1 error in MCUINowPlayingViewController.swift:654 "ambiguous use of nowPlayingPresentationState()". Not in my region. Zero errors in MCUINowPlayingView+MiniPlayerContent.swift, MCUIMiniBarParts.swift, MCUIEnvironmentKeys.swift.

## B2

# Wave 14 B2 notes: mini player content switch-on errors

## Done in code
- New file AppleMusicReplica/Views/MCUI/MCUITapAndWidth.swift.
  - TapExcludedGeometries (0x1ce24aad4): @Observable class, fields leadingAccessories: CGRect?, trailingAccessories: CGRect? (type record order). No init read; Optional vars default to nil by Swift rules.
  - ApplyingWidthConstraints (0x1ce249810): ViewModifier with a body stub that traps (UNREAD 0x1cdecf388). Fields NOT ported: _layout (Environment<DeviceMetrics.Layout?>; typecheck fails on the layout key because DeviceMetrics.Layout is not a class, owned elsewhere), _windowProperties (Environment<WindowProperties>; init and default not read), __regularConstraint (LazyState<WidthConstraint>; init closure 0x1cdeef348 not read).
  - EnvironmentValues.UNREAD_0x1ce1f9d18: Bool stub (trap). Keypath 0x1ce1f9d18 is a WritableKeyPath<EnvironmentValues, Bool>, getter 0x1cdf027f0 -> thunk 0x1cdebf4c4 chain. That same generic thunk is the one behind the layout keypath 0x1ce1f9a40, so the env key cannot be read from the getter. The key identity is in the keypath pattern (leaf type Bool, pattern at 0x1ce1f9d18) and not decoded. Not named.
  - unread_0x1cdebf304() -> Bool stub (trap): the isPlaying read in the contentView automation. Byte +0xc1 of the object from 0x1cded78c8 and witness +0x28. NowPlayingViewModel has no isPlaying member in our files (its field _isPlaying at +0xC1 is listed in MCUINowPlayingViewModel.swift:246 but has no property). Not added to NPVM (other file).
- MCUINowPlayingView+MiniPlayerContent.swift lines 93-120:
  - LeadingView(_controller: RootController<A>()), TrailingView(_controller: RootController<A>()): RootController has init() only (0x1cdebdf88), so the memberwise label is _controller.
  - keypaths \TapExcludedGeometries.leadingAccessories (0x1ce1f9d58) and .trailingAccessories (0x1ce1f9d78). Field names come from the type record; keypath to field mapping comes from wave-13 notes.
  - ExpandsNowPlayingModifier<A>() (init 0x1cdedce74 takes only metadata and witness, per the modifier notes).
  - AutomationModifier(identifier: "contentView", attributes: [...]) (labels as used elsewhere in the file).
  - .environment(\.nowPlayingPlacement, .mini): the existing EnvironmentValues.nowPlayingPlacement in MCUIMiniBarModifiers.swift:71 is the same key (its note says keypath 0x1ce1f9cf0 uses the same getter 0x1cdedb378).
- MCUIMiniBarModifiers.swift lines 140-150 (RegisterExcludedGeometryModifier): no edit needed; the errors there came only from the missing TapExcludedGeometries type.

## Still unread
- 0x1ce1f9d18: environment key name (see above).
- 0x1cded78c8: the generic Environment.wrappedValue getter (per MCUINowPlayingController.swift:42). The object it returns, and witness +0x28 on it, are not read. The isPlaying read depends on that.
- ApplyingWidthConstraints: init, fields, body (0x1cdecf388 -> 0x1cdebf4ec, the body is in the MCUI_UNREAD block of MCUIMiniBarModifiers.swift).
- TapExcludedGeometries: init and initial values (not read).
- LeadingView/TrailingView memberwise init: the Environment(\.layout) parameter may need an explicit argument; check typecheck output.

## B3

(B3 wrote no notes file; this is its final report, saved by the lead.)
- Edited lines 218-256 of MCUINowPlayingView+MiniPlayerContent.swift only.
- NPVM.MiniPlayerMetadata and TimeControl now qualified as MCUI.NPVM.* (both in extension MCUI.NPVM, MCUINowPlayingViewModel.swift).
- MiniPlayerMetadataView, CenterAccessories, AutomationModifier qualified as MCUI.*. AutomationModifier call uses its real labels (identifier:, attributes:).
- CenterView made generic over A (it used A without declaring it).
- Removed the width field and its one unused use (its key is UNREAD 0x1ce2497b4).
- Artwork<A> (Apple type 0x1ce23e5c8, NOT our ArtworkView) left out, marked UNREAD 0x1cdff5220; body unread, so the mini player shows no album art until read.
- CenterAccessories call changed to MCUI.CenterAccessories<A>(). 0x1cdebdf88 is RootController's no-argument init (read). Inferred from the wrapper's init(), not compiled.
- Not checked: whether _geometryGroup() exists. Typecheck not run.
- Still broken outside its range: CenterView(...) call near line 97 (needs <A> and an UNREAD viewModel name); LeadingView(controller:) and AutomationModifier("contentView"...) near lines 93-116.

## B4

(B4 wrote no notes file; its report, saved by the lead.)
- LongPressManager fields get Apple's init defaults (init 0x1ce0379e4): subject = PassthroughSubject(), isAnimating/isTouchingDown/isLongPressing = false, longPressTask = nil.
- New MCUIPressAndProxy.swift: NowPlayingViewControllerProxy<A: NowPlayingController>: ObservableObject, one field viewController: NowPlayingViewController<A>? (type record 0x1ce24c67c); objectWillChange = Combine default (witness 0x1ce1bdc4c). Not done: UIWindowSceneProviding conformance (protocol undeclared, requirements unread) and its init (not located).
- LazyState2 is real SwiftUI (SwiftUI.LazyState2): init(wrappedValue: @autoclosure), get-only wrappedValue, metadata; no setter/projectedValue. Missing from Stubs/SwiftUIPrivate.stub.swift; add it there so @LazyState2 at MiniPlayerContent:584 and MiniBarModifiers:121 resolve.
- Open: TransportButton's pressManager default (MiniPlayerContent:683), Apple default not found.

## B5

(B5 wrote no notes file; its report, saved by the lead.) Nothing ported.
- NowPlayingLayoutBuilder type record 0x1ce23b5d4 (struct, no fields). Nested: Component 0x1ce23b604, Group 0x1ce23b634, Component.Value (enum) 0x1ce23b694, NowPlayingDeprecatedLayoutBuilder 0x1ce23b664.
- No buildBlock/buildExpression/buildOptional/buildEither/buildFinalResult symbols for it in notes, dumps or the dyld .symbols file (likely inlined into callers).
- Only code referencing the descriptor page: thunk 0x1cdfa2218 (adrp+add #0x5d4, tail jump to 0x1cdeb0b24), metadata-style; callers not identified.
- Next: read the accessory layout call sites to recover the builder's methods.

## B6

# w14 B6 notes: title/subtitle switch-on errors (MCUINowPlayingView+MiniPlayerContent.swift, lines 340-420)

No build or typecheck was run (task said source edits only). Typecheck result: NOT RUN.

## Changes in MiniPlayerContent (MiniPlayerMetadataViewTitle body, lines ~340-420)
- routeObserver: `routeObserver.route` -> `routeObserver.wrappedValue.route` (both the `if let` at ~347 and the subtitle condition at ~358). Old form hit "subscript(dynamicMember:) requires wrapper" error.
- `.mcui.coordinatedMarquees()` and `.mcui.marqueeFeathering(.trailing, ...)` now resolve to the new MCUINamespace methods in MCUIMetadataParts.swift.
- Keypath `\.UNREAD_boundsRestrictedEdges_0x1ce1f0550` replaced by `\.marqueeBoundsRestrictedEdges` inside `#if MCUI_UNREAD` (that EnvironmentValues key lives in MCUIMarqueeParts.swift under MCUI_UNREAD and has an unread default). With the gate off, the bounds-restriction modifier is left out. Apple keypath 0x1ce1f0550 is not confirmed to be this same key.
- Marquee call: was `Marquee(isActive:configuration:) { content }`. Now `Marquee(content: <Text chain>, isActive: true, configuration: MarqueeConfiguration(...), legacyFeathering: nil)`, using the memberwise init order (content first). Trailing closure removed. The `.font`, `.accessibilityLabel`, `.accessibilityRespondsToUserInteraction`, `.mcui.marqueeAnimationDirection`, `.layoutPriority` now sit on the Marquee value, as in Apple's bodytype (line 386-388 of the file).
  - Apple init 0x1ce140ff0 (read in wave13 notes): takes flattened config + isActive (w5 = 1). +0x40 legacyFeathering = nil (flag 1). That matches `legacyFeathering: nil`.
  - Content order: Apple bodytype puts MetadataInteractionModifier and _ContentShapeModifier inside Marquee content. Kept that.
- MetadataInteractionModifier conformance: added in new file (ViewModifier).
- `text.isNaturallyRTL` and `.right/.left`: helper and enum in new file.

## New file: Views/MCUI/MCUIMetadataParts.swift
- `MCUI.MCUINamespace<A: View>` with one field `namespaced: A`. Apple descriptor 0x1ce23db5c: one field `namespaced:A`.
- `View.mcui` getter. Apple 0x1cdead5d8 is a jump to 0x1cdead4fc, which jumps to 0x1cdead424. 0x1cdead424 was dumped but NOT read to its end (it is a generic copy path). The Swift construction `MCUINamespace(namespaced: self)` follows from the single field. Flagged as partly read.
- `MCUI.MarqueeAnimationDirection` enum: cases left, right, automatic (types.tsv 0x1ce248d78 field list: left, right, automatic). Byte 0/1 = left/right: in 0x1cdf78574 the Bool result of isNaturallyRTL is stored as the enum byte, so `isNaturallyRTL ? .right : .left` matches (true = 1 = right).
- `MCUINamespace.marqueeAnimationDirection(_:)`: read from 0x1ce141264 (30 lines, read in full): `environment(keypath 0x1ce210238, value)`. Env key: `MCUI.__Key_marqueeAnimationDirection` + `EnvironmentValues.marqueeAnimationDirection`. Key's real name and default value are UNREAD (default is `unread_1ce210238()`).
- `String.isNaturallyRTL`: Apple 0x1cdf78560 calls `-[NSString isNaturallyRTL]` via objc_msgSend on the bridged string (0x1cdf78564..0x1cdf78568). Swift implementation uses KVC `value(forKey: "isNaturallyRTL")`. Caveat: KVC on a private NSString method is an approximation of a direct objc_msgSend. Not verified at runtime.
- `MCUINamespace.coordinatedMarquees()`: Apple 0x1ce1412d4 (the call at 0x1cdee82d4 jumps there). 0x1ce1412d4 NOT read. Body is `unread_1ce1412d4(namespaced)`. Its modifier type CoordinatedMarquees 0x1ce2493d0 has one field `__maxDuration: LazyState<Double>` (SwiftUIPrivate); the LazyState init is not known, so the struct is not written.
- `MCUINamespace.marqueeFeathering(_:_:)`: Apple 0x1cdee71c4 (signature from its mangled name: HorizontalEdge, CGFloat?). Body NOT read. `unread_1cdee71c4(namespaced, edge, width)`. The modifier type MarqueeFeatheringModifier 0x1ce2493f8 cannot be dumped (dsc-tools fields() fails on it), so no struct is written for it.
- `Marquee: View where Content: View` (gated MCUI_NEEDS_MCUI): Apple body 0x1ce141d4c not fully read into Swift. Body is `unread_1ce141d4c(content)`. The wave-3 partial body in MCUIMiniBarParts.swift (under MCUI_UNREAD) is a different conformance. If MCUI_UNREAD is ever enabled, the two conformances collide: delete one (this stub, or the wave-3 block).
- `MetadataInteractionModifier: ViewModifier where A: NowPlayingController` (gated MCUI_NEEDS_MCUI): body from 0x1cdf5563c. `.none` returns content (read: 0x1cdf553bc..0x1cdf55408). `.button` returns `unread_1cdf554e4(content)`: ButtonModifier<A> initializer 0x1cdf554e4 is UNREAD (its owner is the mini-bar buttons builder).

## Unread stubs added (fatalError at runtime if reached)
unread_1ce210238, unread_1ce1412d4, unread_1cdee71c4, unread_1ce141d4c, unread_1cdf554e4.

## Left alone (not in task list, still in lines 340-420 of the file)
- `@Environment(\.layout) var layout: DeviceMetricsLayout?` (Title struct, ~line 384): earlier typecheck errors (`init(_:)` requires class type) point at `EnvironmentValues.layout` missing. Not in B6's list. Still open.
- Line ~385 `@Environment(\.nowPlayingMiniPlayerWidthConstraint)`: changed on disk by another helper. Not mine.

## Other assumptions to check at typecheck
- `HorizontalEdge` is assumed to be the SwiftUI type (used by MCUIMarqueeParts.swift already).
- `routeObserver.wrappedValue.route`: EnvironmentObject wrappedValue is the class instance; `route` is @Published MPAVRoute?. MPAVRoute comes from AMRPrivateUIKit.h.
- Route row: Published keypaths 0x1ce1f0ab0 (MPAVRoute?) / 0x1ce1f0ad8; -[MPAVRoute isDeviceRoute] 0x1cdf76f14, tbz: shown only if NOT a device route. (moved from a code comment by the lead)

## B7

# w14 B7 notes: subtitle switch (MCUINowPlayingView+MiniPlayerContent.swift, MiniPlayerMetadataViewSubtitle body)

## What changed
- `.text` case: Marquee call now uses the memberwise labels `content:isActive:configuration:legacyFeathering:` (as the lead named). Text chain moved into the `content:` argument.
- `.customView` case: call renamed `UNREAD_customView_0x1cdf79e04` -> `unread_1cdf79e04(id)`, declared in the new file MCUIMetadataCustomView.swift as a fatalError stub returning `some View`.
- New file MCUIMetadataCustomView.swift (whole file under `#if MCUI_NEEDS_MCUI`):
  - `MCUI.MarqueeAnimationDirection` (types.tsv 0x1ce248d78; cases left, right, automatic per descriptor fields).
  - `MCUI.MCUINamespace<Base: View>` with field `namespaced` (descriptor 0x1ce23db5c). Accessor `View.mcui` returns fatalError: its address is not located.
  - `MCUINamespace.marqueeAnimationDirection(_:)` fatalError stub, Apple 0x1ce141264 (UNREAD).
  - `String.isNaturallyRTL` fatalError stub; the asm is `msgSend _isNaturallyRTL` (0x1d005a1b0 stub) on the NSString bridge of the text. Not in the public SDK headers (Foundation/UIKit grep empty), so it is a private ObjC method. Not implemented.
  - `MetadataInteractionModifier: ViewModifier`: body `.none` returns content (read: 0x1cdf553bc..0x1cdf55408). `.button` branch is fatalError (UNREAD 0x1cdf554e4, the external ButtonModifier builder).

## Findings
- 0x1cdf79e04 is not a function start. It is a branch target inside the Group content closure, real start 0x1cdf796f8 (the `tbnz w8,#0x1f` at 0x1cdf79c5c jumps there when subtitle is `.customView`). Dump: $S/d-1cdf796f8.s (533 lines), customView branch dump: $S/d-1cdf79e04.s.
- The customView branch (0x1cdf79e04..0x1cdf79f40) is NOT ported. Calls it makes that are unread: 0x1cdf7ebe8 (args: sub x29-0x70, sub x29-0xd0), 0x1cded78c8 (object from controller, field +0x18 of self, flag byte +0x20; this helper is also unresolved in other places), witness method at +0x30 and +0x20 of the returned object (blraa with keys 0x48d8 / 0x4f8), 0x1cded7c40 (bridge object release tail per MCUIMiniBarParts notes), 0x1cdecc424 (last call, args: result, id, flag), 0x1cdeebf70 (not in this branch). Porting would be a guess, so it stays as a stub.
- Marquee init: the real call is `bl 0x1ce140ff0` (dump $S/d-1ce140ff0.s). Asm shows: d0/d1/d2 = spacing/rate/delay, x0 = isAnimating byte, x1/x2 = preferredFrameRateRange (nil), x3/x4 = logging string (length 0x13), w5 = isActive=1, x6/x7 = a signed function pointer and context for the content closure. So the asm passes content as a CLOSURE, not as a value. The lead named the memberwise labels, so the code uses `content:` as a value. The closure-vs-value question is open and must be settled in MCUIMiniBarParts.swift (Marquee struct, owned by another helper).
- legacyFeathering: no value found in this call site. `nil` is used. Unverified.
- Marquee direction: `text.isNaturallyRTL ? .right : .left` is converted to a byte (0 = left, 1 = right per notes) and passed to 0x1ce141264 (`MCUINamespace.marqueeAnimationDirection`), with self = the Marquee value.

## Still open (not fixed here)
- Marquee does not conform to View yet (its body is UNREAD in MCUIMiniBarParts.swift), so `.mcui` on it and the `Group { switch }` still fail typecheck.
- `MetadataInteractionModifier` conformance is in MCUIMetadataCustomView.swift. If B6 adds one in MCUIMetadataParts.swift, remove one copy.
- `View.mcui`, `isNaturallyRTL`: both fatalError, so reaching the subtitle marquee path at runtime would crash (only when the gate is on).

## B8

# w14 B8 notes

## Bundle global 0x1e7926bc8 (MediaCoreUI bundle)

- Initializer (swift_once body) at 0x1cdeb16c0..0x1cdeb1748 in mcui27-annotated.s.
- Lazy-init token: 0x1e7914188 (swift_once guard at 0x1cdeb1634..0x1cdeb16b8).
- Steps, in Apple's order:
  1. Builds the Swift string "com.apple.MediaCoreUI" (21 chars) and bridges it to NSString.
  2. Calls +[NSBundle bundleWithIdentifier:] with that string (Swift `Bundle(identifier:)`).
  3. If the result is nil, uses +[NSBundle mainBundle] (Swift `Bundle.main`).
  4. Stores the result into global 0x1e7926bc8.
- Bundle(for:) is NOT used here. Nothing in this initializer needs MediaCoreUI's resources to be present to run.
- Consequence in our app: MediaCoreUI is not installed, so bundleWithIdentifier returns nil and the bundle is Bundle.main. Localized strings (e.g. "Mini Player", "Play", "Pause", "Stop") are looked up in the app's own bundle and will not be found in MediaCoreUI's string table, so they fall back to the key text. The app does not ship MediaCoreUI resources.

## Ported in this task

- New file AppleMusicReplica/Views/MCUI/MCUIBundle.swift: `extension Bundle { static let mediaCoreUI }`, same identifier and fallback as Apple's initializer. Address comments only.
- AppleMusicReplica/Vitrine/AMRPrivateUIKit.h: added `@interface MPAVRoute : NSObject` with `BOOL isDeviceRoute` and `NSString *routeName` (readonly). These are the only two members the Swift code uses (MiniPlayerContent.swift:347-358).
  - Assumption: routeName is declared non-null (NS_ASSUME_NONNULL region) because the Swift call `Text(route.routeName)` needs a String. Apple's nullability is not read.
  - Member types are from the notes: -[MPAVRoute isDeviceRoute] at 0x1cdf76f14 (BOOL), -[MPAVRoute routeName] at 0x1cdf76f3c (bridged to String).
  - Init and the rest of MPAVRoute are not declared (not used).

## Still open

- Duplicate of the same bundle: AppleMusicReplica/Views/MCUI/MCUICAPackageView.swift:15 has `MCUI.bundle_0x1e7926bc8 = Bundle(identifier: "com.apple.MediaCoreUI") ?? Bundle.main`. Same code as the new extension. Not changed (file not in this task). Should switch to `Bundle.mediaCoreUI` and delete the fileprivate copy.
- Strings from MediaCoreUI are not available in the app (see above).
