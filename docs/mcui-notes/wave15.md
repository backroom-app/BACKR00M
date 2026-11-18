# Wave 15 notes (Nov 18 2026): 30 helpers, one function each
Targets: 4 files to zero unreads (open/close, close-end, show, view load), controller, play/pause, mini bar errors.

## A1

Task A1: NowPlayingViewControllerDelegate requirements (0x1ce1bc478, 0x1ce1b983c)

Result: no source edits made. The two stubs stay, because their real Apple names cannot be read.

What the asm shows (closure 0x1ce1bc3c4 and 0x1ce1b9694):
- Both calls are Swift protocol witness calls on the weak delegate (object in x20 as self, witness table at object+8).
- 0x1ce1bc478: witness table entry 0 (WT+8, PAC discriminator 0x1827). Args: &a (true), &b (false), c = true.
- 0x1ce1b983c: witness table entry 1 (WT+0x10, PAC discriminator 0xe693). Args: &a (true), &b (false), c = animated.
- The stub signatures (inout Bool, inout Bool, Bool) and argument order in the Swift call sites match the asm. Requirement order in the protocol (478 first, 983c second) matches the witness slots.

Why the names are not recovered:
- The protocol is pure Swift (not @objc), so there are no ObjC selectors or method-type records for it. The ObjC protocol symbols in the symbol file belong to other frameworks (NA, MRU, CPU).
- Swift protocol requirement descriptors carry no names.
- Symbol file (reverse/dsc-24A446/24A446__iPhone14,5/dyld_shared_cache_arm64e.symbols) has only the type symbol $s11MediaCoreUI32NowPlayingViewControllerDelegateP for this protocol. No witness, thunk or dispatch names for its requirements.
- The only known conformer, DelegateAdapter (MCUINowPlayingController+Installation.swift), has its witness table unread (0x1ee6b0f18). Even if read, its entries would point to unnamed code.
- Earlier notes (wave13, wave14 "NowPlayingViewControllerDelegate requirement names") reached the same conclusion.

Left as stubs: unread_1ce1bc478(_:_:_:) and unread_1ce1b983c(_:_:_:) (protocol requirements plus default bodies in MCUIControllerCollapseEnd.swift). Rename once the requirement names or the DelegateAdapter witness table are read.

Also noted: closure 0x1ce1bc3c4 uses 0x1ce1ba620 (isMiniPlayerInstalled), 0x1ce1b9f0c and the spring code, all owned elsewhere. Not touched.

## A2

A2 notes: j51 function 0x1ce1b9694 (close-animation end, 684-line dump, function body 0x1ce1b9694..0x1ce1b9afc)

What it is: collapseToMiniBar(animated:). Kept one port in MCUIControllerCollapseEnd.swift under that name. Deleted the older copy in MCUINowPlayingViewController+Transitions.swift. Renamed the only caller (MCUINowPlayingViewController.swift, the animation end call at 0x1ce1bc8d8) from collapseEnd to collapseToMiniBar.

Order of steps as read from the asm:
1. backdropView! -> unread_1ce18b42c (A4). Trap if nil (0x1ce1b9b00).
2. collapsedVC! (self field 0x880) -> unread_1ce1b57ec. Trap if nil (0x1ce1b9b04). Asm confirmed 0x880 = collapsedVC (the old Transitions copy used expandedVC; wrong, now deleted).
3. unread_1cdeec340(true).
4. presentation = nowPlayingController.viewModel.presentation; presentation.playerStyle = .mini (byte 0).
5. Weak delegate (0x1ce1b97f8 .. 0x1ce1b983c): if non-nil, call delegate witness with (&a=true, &b=false, animated). Left as is (helper A1).
6. lifecycle = nowPlayingController.viewModel.lifecycle. If transitionPhase == 5 (.collapsed): lifecycle.unread_1ce18f6c8(.collapsed) (A3). Else transitionPhase = .collapsed (5).
7. Task creation: Task(priority: nil) { @MainActor, capturing self }. Body call unread_1ce1b9694_body() is kept (helper A2b owns the body; closure entry 0x1ce217d08 / 0x1ce217d10).

Resolved markers
- UNREAD 0x1ce1b97f8 (weak delegate load): resolved as the delegate block in step 5. Not a separate helper.
- UNREAD 0x1ce1b9a40 (priority rawValue read): Task priority is Optional<TaskPriority>. The asm stores tag 1 (= .none) into the stack buffer right before the Task call (0x1ce1b9974), then reads the tag back (0x1ce1b99d4) and tests == 1. The rawValue branch (0x1ce1b9a3c..) is reached only when the tag is not 1, which the store rules out. So the priority is nil. The default flags word 0x1c00 comes from the nil path (no priority bits). Stub unread_1ce1b9694_priority() removed.
- UNREAD 0x1ce1b9ad8 (cleanup call 0x1cdebd834 on the stack buffer): destroy of an Optional<TaskPriority> that is .none. No Swift-visible effect. Not written.
- UNREAD 0x1ce217d08 (Task closure body): still the call unread_1ce1b9694_body() (A2b).

Still unread
- unread_1ce1b57ec, unread_1cdeec340, unread_1ce18f6c8, unread_1ce18b42c, unread_1ce1b983c, unread_1ce1b9694_body: stubs owned by other helpers.
- The Task body (0x1ce217d08 / 0x1ce217d10): A2b.
- Stack and retain/release plumbing, Observation registrar calls for viewModel/lifecycle/presentation access, metadata accessors, pointer-auth checks: not ported (Swift generates them).
- Task executor: MainActor.shared is passed as the executor option by Swift when the closure is @MainActor; not hand-written.

## A2b

A2b notes: Task body of 0x1ce1b9694 (collapse end).

Record chain (decoded from the cache):
- Record 0x1ce217d10 (passed to swift_task_create as the entry) -> forwarder 0x1cded1a98 -> record 0x1ce208148 -> thunk 0x1cded18e8 (generic: calls the closure record given in x1, with the context).
- Closure context object (0x20 bytes) holds record 0x1ce217d08 -> forwarder 0x1ce1c27a4 -> tail call 0x1ce1b7424.
- Record 0x1ce217d08 has context size 32; 0x1ce217d10 target is 0x1cded1a98 (ctx 32).

Body (what it does):
1. 0x1ce1b7424: stores self in the async context, fetches MainActor.shared, then swift_task_switch to MainActor with continuation 0x1ce1c3314.
2. 0x1ce1c3314 is only a branch to 0x1ce1b8190 (post-hop resume).
3. 0x1ce1b8190: releases the MainActor value, calls 0x1ce1b61b0 with self, then returns to the async caller.
So the body = hop to main actor, then one call on self to 0x1ce1b61b0.

Stub written in Swift:
- unread_1ce1b9694_body() async: hop is implicit (the controller is main-actor isolated); calls unread_1ce1b61b0().
- Declared new stub unread_1ce1b61b0() (nothing else in Views/MCUI declared it; grep first). It is outside the stub text, placed just above the body. Lead should rename it when the 0x1ce1b61b0 method is ported.

Not read (inside 0x1ce1b61b0, not my task): reads a 16-bit phase field on self, returns early if it equals 2, else stores 2 and calls 0x1cdee0d48 (phase 1) or 0x1cdee1050 (other), passing bit 8 as the argument.
Plumbing skipped: retain/release, async context and continuation setup, swift_task_alloc.

## A3

Wave 15 / A3 notes: unread_1ce18f6c8 (Lifecycle.transitionPhase setter) and 0x1ce18f328 (change notification)

What 0x1ce18f6c8 is
- Not a Swift property setter symbol. It is the body of an explicit setter for Lifecycle.transitionPhase (raw field at self+0x10, enum LifecycleTransitionPhase, 1 byte).
- Order as read: observation access on keypath \transitionPhase (registrar at self+registrarOffset); read old value; if old != new: ObservableObject.objectWillChange.send() (Combine symbols named in the dump); store new value at +0x10; then call 0x1ce18f328(old).
- No withMutation / willSet call in this function or in 0x1ce18f328. Only access(keyPath:) calls and objectWillChange.send(). So the port uses @ObservationIgnored on transitionPhase (the file's existing pattern) and calls the macro-generated access(keyPath:) by hand. Without @ObservationIgnored the @Observable macro would add a withMutation that Apple's code does not do.
  DECISION FOR LEAD: SwiftUI views reading lifecycle.transitionPhase will not refresh from writes, same as Apple's binary as read. Confirm this is what you want.

What 0x1ce18f328 is (new function, Apple name unknown, named fn_1ce18f328)
- Arg w0 = old phase, self in x20.
- access(keyPath: \transitionPhase) on self (0x1ce18f434).
- If stored value == old: return (0x1ce18f43c).
- Else: access again (0x1ce18f508) then log through a Logger: "Player transitioned to %{public}s" with the NEW stored value's name. Log type default.
- The name strings in the asm are the six case names in case order (expanding, expandingAfterCancelledDismissal, expanded, dismissingInteractively, collapsing, collapsed). Equal to rawValue, so the port uses rawValue.
- Logger: the static at 0x1e7926000+0x7a0 (lazy via swift_once token 0x1e790d268, initializer 0x1cdee4458). Port uses MCUI.nowPlayingLogger, which is the same Logger with subsystem com.apple.amp.MediaCoreUI / category NowPlaying (verified at 0x1cdee4494 by the controller file). Wave12 notes had this as an assumption; the address offset matches.
- Log is guarded by os_log_type_enabled in Apple; Swift Logger.log does the same check internally, so the explicit guard is not ported (no Swift API for it). Equivalent behaviour.

Stubs
- None new. Remaining UNREAD inside the two functions: none.
- Not checked: the addressor 0x1cdeb13fc, the Logger init 0x1cdee4458 (not needed, the existing logger is used).

Typecheck
- See final report.

Typecheck (final run)
- Plain: only error is in MCUILayoutBuilder.swift (not mine). No errors in MCUINowPlayingViewModel.swift.
- With flags MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM MCUI_APPLE_INTERNAL: 14 errors, all in other files (Transitions, etc.). None in MCUINowPlayingViewModel.swift.
- Fixed a missing self. in the log string (closure capture rule).

## A4

Task A4: 0x1ce18b42c (BackdropView hide step), port of disassembly d-1ce18b42c.s

What it is: a method on BackdropView (self = the backdrop, passed in the register that Swift uses for self).
What it does, in order:
1. Sets alpha to 0 on the view stored at BackdropView ivar slot 0x1e790e9d0, only if that field is not nil (0x1ce18b454).
2. Sets alpha to 0 on the view at slot 0x1e790e9c8 (no nil check) (0x1ce18b468).
3. Sets alpha to 0 on the view at slot 0x1e790e9b0 (no nil check) (0x1ce18b47c).
4. Loads the object at slot 0x1e790e9d8 and writes false to a Bool stored at offset 0xa60 of that object (0x1ce18b48c..0x1ce18b498). Left as stub unread_1ce18b484(backdrop): the object's type and the field name are not known.
5. Calls 0x1cdeeded0 with w0 = 0, written as unread_1cdeeded0(false). The parameter type is a guess (Bool) from the value 0 only.
6. Ends by reading traitCollection.accessibilityContrast and returning it (0x1ce18b4a4..0x1ce18b4c4). Not ported: the Swift stub returns Void and the caller in collapseToMiniBar ignores any result. Return value unknown for Swift type.

Field names: BackdropView members unreadField0x9d0 (UIView?), unreadField0x9c8 (UIView), unreadField0x9b0 (UIView) are named by ivar slot, following the existing unreadField0x888 convention. Types are UIView because setAlpha: is a UIView method; optional only for 0x9d0 because of its nil check. Field list of class 0x1ce24b0b4 from port_helpers does not match these slots, so the names are not proven.

Update after another helper's init landed in the same class (0x1cdeea710 assigns these fields): the three BackdropView fields are now plain stored vars (unreadField0x9d0: UIView?, unreadField0x9c8: UIView, unreadField0x9b0: UIView), not get-only fatalError getters, so their assignments compile. Those fields are not proven as to their real names or types.

Typecheck: no-flag run exit 1, only error is in MCUINowPlayingViewModel.swift:341 (not mine). Flag run exit 1: the 14 remaining errors are all in the other helper's init lines 9-24 (fields 0x9b8, 0x9a8, 0x9d8, 0x9c0, VideoOverlayView, GradientView) and line 32 init(coder:). None in lines 34-66 (mine).

## A5

A5 notes, unread_1ce1b57ec (port of 0x1ce1b57ec, collapse expanded content into mini bar)

Class descriptor 0x1ce24c838 (ContentViewController): vtable header says the vtable starts at word 14 (byte 0x70). Method descriptors:
- +0x70 getter (kind 2), impl 0x1ce1bfa3c = isActive getter
- +0x78 setter (kind 3), impl 0x1ce1bfa4c = isActive setter (takes Bool + self). Proves the Bool flag calls: false on src, true on incoming.
- +0xa0 method (kind 0), impl 0x1ce1bfa5c = contentView didSet body (takes old UIView? + self). Matches the Swift file's contentView didSet.
- +0xc0 setter (kind 3), impl 0x1ce1bdf84 = backdropView setter (new value + self). Called directly (bl), with the value in x0 and self in x20, and no separate ivar store in the caller, which fits a setter that stores and runs its didSet.

Port changes:
- unread_1ce1b57ec_vt78(src, false) -> src.isActive = false
- unread_1ce1bdf84(nil, on: r) -> src.backdropView = nil
- old = r.contentView; r.contentView = nil; unread_1ce1b57ec_vtA0(r, old) -> src.contentView = nil (the setter stores and runs the didSet with the old value; same effect, and the old value is not needed)
- unread_1ce1bdf84(backdropView, on: incoming) -> incoming.backdropView = backdropView
- old = incoming.contentView; incoming.contentView = view; vtA0(incoming, old) -> incoming.contentView = view (same reason)
- _ = unread_1ce1b57ec_vt78(incoming, true) -> incoming.isActive = true
- Deleted stubs unread_1ce1b57ec_vt78, unread_1ce1b57ec_vtA0, unread_1ce1bdf84 (no other callers in Views/MCUI).

Unread: the whole function is now real Swift calls. Not checked: the exact contents of the didSet bodies (0x1ce1bfa5c, 0x1ce1bdf84 setter), and the descriptor's odd impl pointers for indexes 2-5, 7-9 (they point into the descriptor area; not needed here).
Typecheck: plain run exit 1 with one error in MCUINowPlayingViewModel.swift:341 (not my file, not my lines). Flags run: same single error.

## A6

A6 notes (wave 15)

1. Field cell 0x1e790e888 (stub unreadField0x888) reads 8 bytes = 0x20. Offset 0x20 is expandedVC (ExpandedViewController?), matching the init's nil store at 0x1cded4aac and the field layout. DONE: stub removed, its 2 uses now read expandedVC. Note: the existing line "(incoming == b) ? expandedVC : b" now has b == expandedVC, which is what the disassembly says literally; left as is.

2. Field cell 0x1e6368b90 (stub unreadField0xb90) reads 8 bytes = 0x60. CONFLICT, not resolved, nothing changed:
   - Layout by declaration order puts deferredMiniPlayerChange at 0x60 (docs/mcui-notes/controller-fields.md), and the init stores a zero there plus tag 2 at 0x68.
   - The getter 0x1ce1b5df8 (below) stores a retained UIView into self+0x60 and returns it. A UIView at 0x60 cannot also be the deferred struct.
   - Either the docs' field map is off for 0x50-0x68, or the getter is for another slot. Settling it needs the field offset symbol names or the nominal type's field offset vector, which the cache dump here does not give.
   - unreadField0xb90 is also used by MCUIControllerViewLoad.swift, so it stays as a stub.

3. Getter 0x1ce1b5df8 (fallback host view, called from nowPlayingPresentationState as unread_1ce1b5df8()): NOT PORTED, stub kept.
   What it does (from the disassembly):
   - Loads the cell at self+0x60 (see item 2). If non-nil, retain and return it.
   - Else: allocates a weak box (metadata 0x1ee6b9000+0xba0, size 0x18) holding weak self.
   - Calls 0x1ce1bda18 with x0=0; its result is a class x22 (not identified; that function is not owned yet). Reads x22+0x50 and x22+0x58 as two words and stores them in a 0x28-byte closure context (metadata 0x1ee6b9000+0xec0) at +0x10/+0x18, plus the weak box at +0x20.
   - Allocates an ObjC object of class x22, stores a signed closure (fn 0x1ce1c2000+0xb2c, pacia key 0x8438, context = that closure context) into an ivar at offset [0x1e6368000+0xd78], calls super initWithFrame: with a zero rect.
   - Sets userInteractionEnabled = false, backgroundColor = UIColor.clearColor, autoresizingMask = 0x12 (flexible width + height).
   - Stores the new view into the cell at self+0x60 (releasing the old value) and returns it.
   Blockers: the class x22 (from 0x1ce1bda18) and the closure function 0x1ce1c2b2c are not ported, and the cell name is in conflict (item 2). The rules' name would be geometry-tracking view, but the lead's name is not confirmed by the cell.

4. Line 0x1ce1b9d64 (in setSystemGlass): it is `bl os_log_type_enabled(logObject, .default)` followed by a branch that skips the log when disabled. The Swift Logger.log(level: .default, ...) call on the next logging line does this check internally, so no separate Swift line was added. The comment was changed from UNREAD to a bare address. The lead's suggested neighbour 0x1ce1b9b08 is not where this instruction lives. Its dump (d-1ce1b9b08.s) also contains 0x1ce1b9d64 as part of the same linear run, so it is the same code.

## A7

A7 notes: 0x1cdee7824 (hide branch of 0x1cdee76c8, NowPlayingViewController)

What it does, in order:
1. Loads self.collapsedVC (slot 0x1e790e880, field 0x18). Force-unwraps it; nil traps (0x1cdee7900).
2. Loads collapsed.windowProperties (cell 0x1e6368e20, ContentViewController field, offset 0x3f0 on the collapsed object). Mapping from wave13 notes; wave14 said "not proven", so this is the weakest link.
3. Reads two Doubles at WindowProperties +0x50 and +0x58 (width, height). Other notes (MCUIMiniBarParts.swift, MCUINowPlayingView.swift) read the same offsets as miniPlayerContainerSize.width/height, so the port uses miniPlayerContainerSize.
4. Observation registrar access with keypath 0x1ce217bf0 (root WindowProperties, leaf CGSize, per kp.txt) is runtime tracking plumbing. Not ported as code; reading the property does the same job in Swift.
5. Calls setFrame(CGRect(x:0, y:0, width:w, height:h)) on receiver x24. Origin is zero (movi v0/v1 zero, confirmed).
6. Frame is not wrapped in performWithoutAnimation (no call to it in this range).

Stub left:
- unread_1cdee78d8(_ frame: CGRect), new, declared once in MCUIControllerShow.swift. Stands for the setFrame msgSend at 0x1cdee78d8.
- Why: the receiver is x24. This range never sets x24; it is an incoming register from the caller 0x1cdee76c8 (its prologue is not in this range). Notes do not say what x24 holds. Not guessed.

Also in this range (not ported, plumbing): retain/release of x23 and x24, objc_retain stubs, a 0x1cdeb0dfc closure-witness call (its result x21 feeds only the keypath access, so it is part of the tracking plumbing).

Signature: unread_1cdee7824() kept with no parameters; its one caller (unread_1cdee76c8, line 13) unchanged.

Checks:
- scripts/mcui-typecheck.sh: exit 1. The only error is in MCUINowPlayingViewModel.swift:341 (not my file). My file had no errors.
- With MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM MCUI_APPLE_INTERNAL: no output lines for MCUIControllerShow.swift.

Still open:
- Receiver of setFrame (x24) needs the caller 0x1cdee76c8's prologue or its callers' setup.
- windowProperties cell mapping (0x1e6368e20) is from wave13, not re-checked here.

## A8

A8 notes: 0x1ce18b308 (reveal step, "show" half of the backdrop fade)

What it is: a method whose receiver (Swift self, register x20) is the BackdropView passed in as `backdrop`. It has no real arguments. Plain-words behaviour:
1. If the backdrop's host view (field 0x1e790e9d0, optional) exists: set its alpha to 1. Then if that host view's content view (slot 0x1e6367050, optional) exists, set its isPaused and enableSetNeedsDisplay to the host view's Bool at slot 0x1e6367060.
2. Set alpha 1 on field 0x1e790e9c8 (non-optional).
3. Set alpha 1 on field 0x1e790e9b0 (non-optional).
4. Set Bool at slot 0x1e790ea60 of object in field 0x1e790e9d8 to true.
5. Call 0x1cdeeded0 with false (receiver in asm is the field 0x1e790e9d8 object, not the controller).
6. Read traitCollection.accessibilityContrast of the backdrop and tail-call 0x1cdeedb34 with it (receiver in asm is again the field 0x1e790e9d8 object).
Return: none (Void).

Stubs left in Views/MCUI/MCUIControllerShow.swift (BackdropView has no members yet; helper A4 has not added them):
- unread_1e790e9d0(backdrop) -> UIView?   field slot 0x1e790e9d0; type is a guess (UIView, because alpha is set). Wave14 suggested BackdropHostView; not proven.
- unread_1ce18b338(hostView)              block 0x1ce18b338..0x1ce18b38c (content view slot 0x50 and its isPaused / enableSetNeedsDisplay from slot 0x60).
- unread_1e790e9c8(backdrop) -> UIView    field slot 0x1e790e9c8.
- unread_1e790e9b0(backdrop) -> UIView    field slot 0x1e790e9b0.
- unread_1e790e9d8(backdrop) -> AnyObject field slot 0x1e790e9d8; real type unknown.
- unread_1e790ea60(object, value)         Bool slot 0x1e790ea60 on the object above.
- unread_1cdeedb34(contrast)              new stub, tail call target. Declared once here (grep: no other declaration).
Reused existing: unread_1cdeeded0(_ flag: Bool) from MCUINowPlayingViewController+Transitions.swift.

Receiver mismatch to fix later: asm calls 0x1cdeeded0 and 0x1cdeedb34 with receiver = field 0x1e790e9d8 object. The stubs are declared as controller methods, so the calls are written on the controller. Lead to decide the receiver when these are named.

Member names A4 needs on BackdropView if it wants to replace the stubs (names exact, none exist yet):
- var <field 0x9d0>: UIView? (optional host view with alpha, content view slot 0x50, Bool slot 0x60)
- var <field 0x9c8>: UIView (non-optional)
- var <field 0x9b0>: UIView (non-optional)
- var <field 0x9d8>: object (non-optional) with Bool at slot 0xa60
Status when checked: BackdropView in MCUINowPlayingViewController+Transitions.swift is still `final class BackdropView: UIView {}` with no members. Not added. So the calls stay as stubs.

Caller: MCUINowPlayingViewController.swift lines ~692 and ~695 call unread_1ce18b308(o). Not changed.

## A9

A9 notes: 0x1ce1b6060 (vtable slot j34 of NowPlayingViewController, method taking the window)

What it does, in plain words:
- Called from the passthrough view's window-changed closure (MCUINowPlayingViewController.swift loadView, closure 0x1ce1c2d30).
- If the new window is nil, does nothing.
- Gets the host view from unread_1ce1b5df8() (0x1ce1b5df8, lazy host view getter). Reads host.window.
- If host.window exists and is the same window as the new one, does nothing.
- Otherwise takes the overlay view stored in the controller field at global 0x1e6368b90 (unreadField0xb90, not in the field map), removes it from its superview, sets its frame to window.bounds, and adds it to the window.
- Returns nothing. Apple's code balances retains around the view; Swift ARC handles that.

Ported literally: guard on window, host lookup, identity compare, removeFromSuperview, frame = bounds, addSubview.

Stubs left in place (not changed):
- unread_1ce1b5df8 (host view getter), already declared in MCUINowPlayingViewController.swift.
- unreadField0xb90 (overlay view slot), already declared in MCUINowPlayingViewController+Transitions.swift. Name and optionality come from that stub: non-optional UIView, per wave13 notes.

Edited only the stub body in MCUI/MCUIControllerViewLoad.swift and removed its UNREAD line. Left the comment as a bare address comment.

## A10

A10 notes (wave 15)

0x1cdeea6d4 = the factory that makes the controller's backdrop. Ported as the body of unread_1cdeea6d4: BackdropView(viewModel).
- It reads two generic-argument words from the controller (self+0x50, self+0x58), gets the BackdropView<A> class from accessor 0x1cdee8f0c, allocates it with objc_allocWithZone, and calls init 0x1cdeea710 with the viewModel. The placeholder BackdropView is not generic, so the generic-argument reads and the class accessor are dropped.

0x1cdeea710 = BackdropView init. Field offsets were read from the offset globals (values 0x8..0x38) and matched to the field list in reverse/dsc-tools (port_helpers.fields on 0x1ce24b0b4), in declaration order:
- self+0x9a8 viewModel (weak): weak-init then weak-assign of the argument.
- self+0x9b8 subscriptions: empty Set (store(in:) of Combine cancellables happens later, not ported).
- self+0x9d0 materialBackgroundView: nil.
- self+0x9d8 videoOverlayView: new VideoOverlayView<A> (generic class made with 0x1cdeebbf0, alloc+init). Not ported as a named type: the placeholder VideoOverlayView type does not exist yet.
- self+0x9b0 highContrastBackground: new UIView, backgroundColor systemBackgroundColor, alpha 0.
- self+0x9c0 debugOverlay: new UIView, backgroundColor red, hidden = true.
- self+0x9c8 gradientView: new GradientView<A> (generic metadata 0x1cdeebd2c, alloc+init), alpha 0; its layer (0x1cdeec7d4 = view.layer as! CAGradientLayer) gets locations [0.5, 1.0].
- super.init(frame: .zero) (objc_msgSendSuper2 initWithFrame:, zero rect).

NOT ported (per owner: stores only), left as UNREAD comments in the init after super.init:
- 0x1cdeeae84: addSubview of the four views in order highContrastBackground, videoOverlayView, debugOverlay, gradientView.
- 0x1cdeeaef4 and onward to ~0x1cdeebb80: Combine subscriptions to the viewModel's published values (receive(on: main), sink, AnyCancellable.store(in:)). These are the only writers of subscriptions.
- 0x1cdeeb9c8: second group of sinks/scan/compactMap/combineLatest pipelines, stored in subscriptions.
- 0x1cdeebb84: UIView.registerForTraitChanges (closure captures self) for accessibility contrast.
- 0x1cdeedb34: called with self's traitCollection.accessibilityContrast raw value; not read.

Blur renderer: no renderer is built inside this init. Nothing renderer-related to stub here.

Problems for the lead:
- Helper A4 currently declares the BackdropView fields as read-only computed placeholders (unreadField0x9b0, 0x9c8, 0x9d0). The init assigns to them, so the typecheck will error until these are stored vars. Also missing from the file (used by the init): unreadField0x9a8 (weak viewModel), 0x9b8 (subscriptions), 0x9c0 (debugOverlay), 0x9d8 (videoOverlayView).
- Types VideoOverlayView and GradientView do not exist in the repo.
- Real names (from the descriptor) are: subscriptions, materialBackgroundView, videoOverlayView, debugOverlay, highContrastBackground, gradientView, viewModel. The init uses unreadField names to match what A4 wrote; rename later.

## B1

B1 notes: 0x1ce1b4630

What it really is
- Not a function and not a logger getter. It is a block inside 0x1ce1b4094 (the 913-line lifecycle method). Dumped linearly, it runs on past the block into the method's window-found body (0x1ce1b4708 onward), which is why the dump is 521 lines.
- The block is reached only from the two nil guards in 0x1ce1b4094 (0x1ce1b42e0 hosting view nil, 0x1ce1b4318 window nil), through the lazy-global once check at 0x1ce1b4620-0x1ce1b462c. Global token 0x1e790d268, once-init fn 0x1cdee4458 (UNREAD).
- Callers of 0x1ce1b4630: only 0x1ce1b4094 (fall-through) and the once-slow path 0x1ce1b4e64.

Behaviour of the no-window path (0x1ce1b4630-0x1ce1b46e8, then epilogue at 0x1ce1b4e28)
1. Calls 0x1cdeb13fc with the Logger metatype and the global at 0x1e7926000+0x7a0. 0x1cdeb13fc is the static Logger addressor (already named in MCUINowPlayingViewModel.swift as "Logger addressor"). Which Logger property it is stays UNREAD.
2. Copies that Logger into a stack buffer through the Logger value witness (initializeWithCopy slot).
3. Reads Logger.logObject (0x1d013cbe0), checks os_log_type_enabled for the .error type.
4. If enabled: os_log_impl with "Unable set up AX invert colors suppression because no window was found.", then destroys the copy (witness slot +0x8) and returns from the method.
5. If not enabled: destroys the copy and returns.
The existing private logNoWindow(_:) in MCUIControllerLifecycle.swift (0x1ce1b4620-0x1ce1b46cc) already holds this log step. Not changed.

Edits (only the stub and its call, MCUIControllerLifecycle.swift)
- Stub unread_1ce1b4630_logger() -> Logger renamed to unread_1cdeb13fc() -> Logger (the addressor it really calls). Still a fatalError stub.
- Its single caller in unread_1ce1b4094 now calls unread_1cdeb13fc().

Not right yet (for the lead)
- The caller at the top of unread_1ce1b4094 fetches the logger eagerly. In the binary the addressor is only called on the no-window path (0x1ce1b4630). Moving the call into that path needs an edit to the guards, outside this task.
- The 0x1ce1b40f8-0x1ce1b417c prefix uses the Logger metadata accessor (0x1cdeb... $s2os6LoggerVMa at 0x1ce1b40f8 region), not the addressor. The wave13 note calling it a Logger static accessor is wrong.
- The remaining ~480 lines of the dump (0x1ce1b4708-0x1ce1b4e24) are the window-found body of 0x1ce1b4094, not part of this block. Not ported here.
- Not read: Logger addressor 0x1cdeb13fc itself; once-init fn 0x1cdee4458; witness tables and register contents of the caller frame.

## B2

Wave 15, B2: port of 0x1ce1b4340 (window lifecycle part). Source edits only. File: AppleMusicReplica/Views/MCUI/MCUIControllerLifecycle.swift (body of unread_1ce1b4340 plus new stubs in that file).

Ported (read in full):
- 0x1ce1b4340-0x1ce1b4374: lifecycle = nowPlayingController.viewModel.lifecycle (same chain as other files). Assumes the receiver is the controller (K5 notes); not re-proven here.
- 0x1ce1b4374-0x1ce1b4404: Observations whose closure is lifecycle.transitionPhase.rawValue < 4. Closure thunk 0x1ce1c2d40 -> body 0x1ce1c0054 (47 lines, read): reads byte +0x10 (transitionPhase), compares < 4, stores a Bool.
- Trait registration 0x1ce1b48d8-0x1ce1b498c: traits [UITraitUserInterfaceStyle, UITraitAccessibilityContrast] (metatypes from the 0x1ce1ec000+0xd10 constant), registerForTraitChanges on the window. Handler thunk 0x1ce1c2e9c -> 0x1ce1c08f8 (read): reads traitCollection of the captured object, then calls 0x1ce1c0948.
- 0x1ce1c0948 (read, 23 lines): reads accessibilityContrast == high and userInterfaceStyle == dark. It calls 0x1ce1c1004 (a Bool field setter, read: writes +0x10 of the object only if the value changed) and tail-calls 0x1ce1c12b8 (not read). Ported only as a call to unread_1ce1c0948(traitCollection).
- 0x1ce1b49a4: window.traitCollection passed to unread_1ce1c0948.

Stubs (unread, call sites kept, bodies fatalError):
- unread_1ce217e58(Observations<Bool, Never>): task that consumes the phase observation. Task body address 0x1ce217e58 is data (funcdis shows no code), so its body is not decoded.
- unread_1ce074d08(): outlined helper that builds AnyCancellable (0x1ce1b4854-0x1ce1b4890). Not read.
- unread_1ce1c14b4(): called with x0=0, x1=field 0xf0 value, x2=field 0x20 value. Tail-calls 0x1cdeb0b24 (not read). Arguments not written because the register values are not resolved.
- unread_1ce1b49d4(): field 0x70 read, protocol witness calls with keys 0x3906/0x48d8 (0x1ce1b49d4-0x1ce1b4a08). Not resolved.
- unread_1ce1b4a0c(): Combine publisher (0x1cdead640, 0x1cdebcc50 unread), sink with receive closure thunk 0x1ce1c2ea4 -> 0x1ce1c0998 (23 lines, read in part: calls 0x1cded7ea4, 0x1cdfcca24, 0x1ce1c09ec, all unread or setter), then AnyCancellable.store(in: &subscriptions). Not written.
- unread_1ce1b4ab8(): second Observations with weak box of self, closure thunk 0x1ce1c2eac -> 0x1ce1c0ae0 (16 lines, calls 0x1ce1c0f94, 0x1ce1c1248, 0x1ce1c13ac, all unread), and its task creation (0x1ce1b4b20-0x1ce1b4c20).
- unread_1ce1b4d58(): second task creation with body 0x1ce217e80 (data, not decoded) and a Combine sink/store (0x1ce1b4d78-0x1ce1b4e24) with witness calls key 0x4f8 on field 0xd8.

Not ported as closures:
- Thunk 0x1ce1c2e80 -> 0x1ce1c0108 (94 lines): async task prologue; continuation 0x1ce1c0274 not read. Not a fn_ stub because the task entry is not confirmed to be this body.
- Thunk 0x1ce1c2d40 is ported (see above). Thunk 0x1ce1c2e50, 0x1ce1c2e70, 0x1ce1c2e78 (closure contexts): not read.

Checks:
- scripts/mcui-typecheck.sh (no flags): exit 0.
- With MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM MCUI_APPLE_INTERNAL: exit 1, one error at AppleMusicReplica/Views/MCUI/MCUINowPlayingViewModel.swift:341 (not my file or lines). No errors in MCUIControllerLifecycle.swift.

Not verified: the window/self receiver for the trait handler (the handler's first argument is written as UIWindow, unconfirmed). Observations element type is inferred as Bool from the Bool store in 0x1ce1c0054.

## B3

Wave 15, helper B3. Four stubs in MCUI/MCUINowPlayingViewController.swift ported.

0x1cdf40404 (size class, args width, height; returns index 0..6, mapped to DeviceMetricsSizeClass class1..class7 by tag order)
- minSide = min(w,h), maxSide = max(w,h) (asm d2 / d0).
- minSide >= 744 branch: <=744 ->0, <=768 ->1, <=810 ->2, <=820 ->3, <=834 -> (maxSide<=1112 ? 4 : 5), else 6.
- minSide <= 375 -> (maxSide > 667 ? 1 : 0)
- minSide <= 393 -> (maxSide <= 844 ? 2 : 3)
- minSide <= 414 -> 4
- else -> (minSide <= 428 ? 5 : 6)
- Assumption: Apple's w0 is the enum tag (declaration order of the Swift enum). Not checked against the caller's use of x22.

0x1cdfda3dc (region rects; now takes (view, extent); caller call site changed to pass selfView)
- Apple: view.bounds, UIView.LayoutRegion.barOnEdge(edge raw 2 / 4 / 8, extent), view.edgeInsets(for:), then a MediaCoreUI combine (0x1cdeac8ec) of (bounds, insets) -> CGRect. Three rounds; results go to the three CGRects in order.
- Output is (rectA, rectB, rectC) in that order.
- Skipped as runtime plumbing: UIView.LayoutRegion metadata accessor (0x1d01784e0), value-witness destroy of the temporary region.
- Left as stubs (bl targets not owned): 0x1d01784d0 (LayoutRegion.barOnEdge, static), 0x1d01784b0 (view.edgeInsets(for:)), 0x1cdeac8ec (combine of bounds+insets).
- Note: the UIKit calls 0x1d01784d0 / 0x1d01784b0 are real UIKit names (from the mangled symbols). They could be written directly instead of stubs; left as stubs per the wave rule.
- Parameter type for the second arg of 0x1cdeac8ec is UIEdgeInsets, inferred from the 4-double register shape, not confirmed.

0x1cdeacd2c (Apple name: CGSize.aspectRatio getter, from the caller's symbol)
- width / height, with guards: height == 0 -> 0. If |height| bits > max finite (inf/NaN) -> width/height. Else if |height| <= max(|height| * 2^-52, least nonzero) -> 0. Else width/height.

__UIEnhancedLandscapeEnabled
- Address 0x1d0178620 (from the caller's symbol). Declared with dlsym like _UIViewIgnoresTouchEvents, as @convention(c) () -> Bool. Body calls it.

## B4

B4 notes (wave 15)

1. 0x1ce1ba75c (style == 4 branch of isMiniPlayerInstalled)
- The function is one instruction: brk #1 (Apple trap). The following bytes in the dump belong to other functions.
- Port: the existing guard in isMiniPlayerInstalled (layout nil) now calls preconditionFailure("brk #1 at 0x1ce1ba75c"). File: AppleMusicReplica/Views/MCUI/MCUINowPlayingViewController.swift (one line changed).

2. 0x1ce1b4f9c (sink closure body) -> new file AppleMusicReplica/Views/MCUI/MCUIControllerInitSink.swift, gated MCUI_NEEDS_NPVM
- Signature: func fn_1ce1b4f9c(_ value: UInt8) in extension MCUI.NowPlayingViewController (self is the controller).
- Body as read: playerStyle = nowPlayingController.viewModel.presentation.playerStyle (read first, asm order).
  if value > 0xFD return (0xFE/0xFF = no-op).
  if bit7 clear: if playerStyle == .fullScreen return; else unread_1ce1b61e8(bit0 == 1).
  if bit7 set: if playerStyle == .mini return; else unread_1ce1b8270(bit0 == 1).
- Open points:
  a) The asm reads only the first byte of the received value. The Combine Output type of the publisher is not proven here. The parameter is typed UInt8 so the port stays literal. The sink wrapper (helpers B7a/B7b) must pass that byte. Candidate type: MCUI.DeferredMiniPlayerChange<Controller> (fields kind, animated) but its 2-byte layout does not match the single-byte read, so it is NOT used.
  b) Weak self load (swift_unknownObjectWeakLoadStrong on the closure context +0x10) and its guard-let are done by the closure wrapper, not by this function. The wrapper must do: guard let self, then call fn_1ce1b4f9c(byte).
  c) Meaning of bit 7 and bit 0 is not named in Apple's terms. Kind names (installation/uninstallation) were not mapped to bits.
- Stubs (declared once, in MCUIControllerInitSink.swift; grep found no existing member for these addresses):
  unread_1ce1b61e8(_ flag: Bool)  0x1ce1b61e8 (j41 method; takes flag in w0, self in x20)
  unread_1ce1b8270(_ flag: Bool)  0x1ce1b8270 (j49 method; same shape)

Typecheck
- no switches: exit 0.
- MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM MCUI_APPLE_INTERNAL: exit 1, 20 error lines, all in MCUINowPlayingViewController+Transitions.swift (other helpers). None in my lines.
Not checked: whether the sink wrapper and B7a/B7b call sites compile (they do not exist yet in my scope).

## B5a

B5a notes: handler 0x1ce1b51a8 (window scene activation handler).

Ported as: func fn_1ce1b51a8(_ notification: Notification) in extension MCUI.NowPlayingViewController, inside #if MCUI_NEEDS_NPVM, in NEW file AppleMusicReplica/Views/MCUI/MCUIControllerWindowNotifications.swift (import UIKit).

What it does (from asm):
- Reads notification.object, cast to UIWindowScene (asm 0x1ce1b51fc..0x1ce1b5264). The cast target class is INFERRED: the GOT slot (0x1e0169000+0x428) was not resolved with the tools available, so the type is not confirmed from metadata. The pointer compare with windowScene is the only reason for UIWindowScene.
- Reads self.view (implicitly unwrapped; asm traps if nil at 0x1ce1b5400) and view.window, then window.windowScene (nil if no window).
- Returns unless object === windowScene (both nil counts as equal). Asm: 0x1ce1b52b0..0x1ce1b52f0 (checked all four nil/non-nil combinations).
- Reads nowPlayingController.viewModel.windowProperties. Asm 0x1ce1b52f0..0x1ce1b5318: a protocol witness call (+0x28 of the controller witness) returning the view model, then +0xa8 windowProperties.
- Flag at WindowProperties +0x11 = isInteractivelyResizing (Bool), per MCUINowPlayingViewModel.swift WindowProperties class (+0x10 isViewTransitioning, +0x11 isInteractivelyResizing).
- If flag is false: set it to true through the Observation setter (withMutation, asm 0x1ce1b5344..0x1ce1b5340).
- If flag is already true: asm does a raw store of 1 over 1 with no observation. Ported as "skip". Same value, so no behaviour difference.

Stubs / not ported:
- Weak self load (swift_unknownObjectWeakLoadStrong on closure box +0x10, asm 0x1ce1b51e8..0x1ce1b51f0) is NOT in this function. It belongs to the closure wrapper that calls this method. The thunk is 0x1ce1c2bbc (loads captures into x2/x3 and x1 = box at ctx+0x20).
- Dead load of self+0xa90 (asm 0x1ce1b52f8) is unused; the value is overwritten before any use. Skipped.
- Retain/release and the Observation key path plumbing are not ported.

Signature caveat (not resolved):
- The asm does not keep the incoming x0 for the notification: the closure body calls Notification.object getter (0x1d01656c0) with x0 = the weak-loaded self, so the register-level argument layout does not match a plain Notification parameter. The port follows the Swift meaning (notification.object). Lead should check the wrapper if the thunk call shape matters.

Sibling handler 0x1ce1b5404 (thunk 0x1ce1c2bc8): same shape; if flag is true it sets it false (observed); else raw store 0. NOT ported here (not my task).

Checks: see final report.

## B5b

B5b notes: handler 0x1ce1b5404 (notification handler, same shape as 0x1ce1b51a8; thunk 0x1ce1c2bc8)

Signature (exact):
  func fn_1ce1b5404(_ notification: Notification)
  in: extension MCUI.NowPlayingViewController, inside #if MCUI_NEEDS_NPVM, in Views/MCUI/MCUIControllerWindowNotifications.swift
  Caller already exists at MCUINowPlayingViewController.swift (publisher sink, `self?.fn_1ce1b5404(notification)`).
  The file already held B5a's fn_1ce1b51a8; my function is appended after it.

What the function does (whole 237-line asm read):
1. Object cast: notification.object as? UIWindowScene (0x1ce1b5458..0x1ce1b54c4).
2. window = self.view.window; windowScene = window?.windowScene (0x1ce1b54c8..0x1ce1b5504).
3. Guard: returns unless cast object === windowScene (both nil counts as equal). (0x1ce1b550c..0x1ce1b5548)
4. windowProperties = nowPlayingController.viewModel.windowProperties (witness slot +0x28 = viewModel, WP at vm+0xa8).
5. Sets WindowProperties.isInteractivelyResizing = false (byte +0x11). (0x1ce1b5594..0x1ce1b563c)
   When the byte is 1: asm runs an Observation withMutation whose closure (0x1cdeea078) calls setter 0x1cdeede40(obj, 0).
   When it is not 1: asm stores 0 directly with no observation.

Differences / unproven points (not hidden):
- The cast target type is read from a metadata cache at 0x1e790c190 (filled at runtime). Not readable statically. I used UIWindowScene, the same choice B5a made for 0x1ce1b51a8. Matching the sibling is an assumption, not proven by the asm (the pointer compare suggests a class, consistent with UIWindowScene).
- The asm reads notification.object with x0-x2 clobbered by earlier calls; the disassembly doesn't show the notification passed in registers. Not resolved. Port uses the notification parameter as the lead specified.
- Captured values: the thunk loads a captured weak box (ctx+0x20) and a captured nowPlayingController existential (ctx+0x10, witness table x3). The port uses the controller's stored nowPlayingController field instead. That the captured copy equals the field is not proven.
- The weak load / nil check of self in the asm is the caller's closure job (caller uses self?.), so no nil check in the method.
- The asm has a load of a controller field at ivar slot 0x1e790e000+0xa90 whose value is overwritten before use. Treated as dead; not ported.
- The flag set: both paths end with false. Using the macro-generated setter (observed) for both branches; the else branch in asm skips observation. This differs.
- Setter 0x1cdeede40 (called inside the closure 0x1cdeea078) is not dumped or ported; there is no Swift name for it in the repo.
- Observation registrar is not accessible from source, so withMutation is not written out.

Typecheck:
- scripts/mcui-typecheck.sh (no switches): exit 0.
- With MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM MCUI_APPLE_INTERNAL: exit 1 from a line I do not own (MCUINowPlayingViewModel.swift:341, transitionPhase needs explicit self). No errors in MCUIControllerWindowNotifications.swift.
- Logs: scratchpad w15-b5b-tc1.txt and w15-b5b-tc2.txt.

Not done: no commit, no build.

## B6

B6 notes (wave 15). New file: /Users/ab/Projects/AppleMusicReplica/AppleMusicReplica/Views/MCUI/MCUIControllerTraitHandlers.swift (gated #if MCUI_NEEDS_NPVM). Nothing committed.

SIGNATURES
- extension MCUI.NowPlayingViewController:
  - fn_1ce1b5660(_ previousTraitCollection: UITraitCollection)   [0x1ce1b5660, user interface style]
  - fn_1ce1c19c8()                                               [0x1ce1c19c8, accessibility contrast; asm never reads x1]
  - fn_1ce1c1a8c()                                               [0x1ce1c1a8c, content size category; asm never reads x1]
- extension MCUI.NPVM.Artwork (owner of the helpers; viewModel +0x48 = artwork per viewmodel field map):
  - fn_1cded617c(_ newContrast: UIAccessibilityContrast)         [0x1cded617c]
  - unread_1cded61ac(_ newContrast: UIAccessibilityContrast)     stub, preconditionFailure
  - fn_1cdeec1e4(_ isAccessibilityCategory: Bool)                [0x1cdeec1e4]
  - unread_1cdeec214(_ isAccessibilityCategory: Bool)           stub, preconditionFailure

WHAT EACH DOES (from asm)
- 0x1ce1b5660: lifecycle = nowPlayingController.viewModel.lifecycle (viewModel +0x28). Phase = lifecycle.transitionPhase (byte +0x10, observed read). Only if raw phase == 2 (LifecycleTransitionPhase.expanded, the 3rd case) continue. If self.traitCollection.userInterfaceStyle != previousTraitCollection.userInterfaceStyle, call unread_1cdeec340(true) (existing snapshot cleanup, swiftself = controller).
- 0x1ce1c19c8: artwork = nowPlayingController.viewModel.artwork (+0x48). Call fn_1cded617c on artwork with self.traitCollection.accessibilityContrast raw value. Then setSystemGlass() with self = controller.
- 0x1ce1c1a8c: artwork = same. isAccessibilityCategory = traitCollection.preferredContentSizeCategory.isAccessibilityCategory (UIKit getter). Call fn_1cdeec1e4(bool) on artwork.
- Retain/release and Observation keypath plumbing around these are not ported as code (plumbing).

HELPERS (both are stored-property setters on Artwork, same shape)
- 0x1cded617c (79 asm lines): if self.contrast (+0x38, raw Int) == arg, return. Else run block: observation keypath access on self, exclusive access at self+0x10, call 0x1cdece54c, call 0x1cded6c74(newContrast, self.isAccessibilityTextSize), call 0x1cdece54c again, releases 0x1cdebcad8. Then store contrast = arg (0x1cded6294).
- 0x1cdeec1e4 (79 asm lines): if self.isAccessibilityTextSize (+0x40) == arg, return. Else same block with 0x1cded6c74(self.contrast, arg). Then store (0x1cdeec2fc).
- Both blocks are stubbed as unread_1cded61ac / unread_1cdeec214 (preconditionFailure). Callees not read: 0x1cded6b80, 0x1cded6c74, 0x1cdece54c, 0x1cdebcad8, keypath 0x1ce1fc628 (note: the same keypath is used by both helpers).
- HAZARD: while the stubs stand, a real change to accessibility contrast (fn_1ce1c19c8) or to content size category between accessibility/non-accessibility (fn_1ce1c1a8c) hits preconditionFailure and crashes. Only if the trait handlers are registered at runtime. Lead must replace these stubs or keep the handlers unregistered.

OWNER EVIDENCE
- Artwork fields in MCUINowPlayingViewModel.swift lines ~397-398: contrast (+0x38, init -1), isAccessibilityTextSize (+0x40, init 0). Both helpers match those offsets.

DEVIATION TO KNOW
- setSystemGlass (0x1ce1b9b08 per your mapping; the Swift in MCUINowPlayingViewController+Transitions.swift is gated MCUI_NEEDS_MCUI && MCUI_NEEDS_NPVM). fn_1ce1c19c8 calls it, so this file fails an NPVM-only build (flag MCUI_NEEDS_MCUI missing). Required check (MCUI+NPVM+APPLE_INTERNAL) is fine. I did not re-verify 0x1ce1b9b08 = setSystemGlass in asm.

TYPECHECK
- scripts/mcui-typecheck.sh (no flags): exit 1, one error, not mine: MCUINowPlayingViewModel.swift:341:82 "reference to property 'transitionPhase' in closure requires explicit use of 'self'".
- With MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM MCUI_APPLE_INTERNAL: same single error, nothing in MCUIControllerTraitHandlers.swift.
- Output files: /private/tmp/claude-503/-Users-ab/df4e5c52-b11e-475a-bcb5-dcd38488dc47/scratchpad/b6-tc-plain.txt and b6-tc-flags.txt

NOT DONE
- Registering the three handlers in the init (0x1cded54f0, 0x1cded55c0, 0x1cded56c4 region) is not touched. The existing comments in MCUINowPlayingViewController.swift lines ~1196-1203 still say UNREAD.
- 0x1cded6c74, 0x1cdece54c, 0x1cdebcad8, 0x1cded6b80 not read.
- Existing unread_ names kept.

## B7a

B7a notes, range 0x1cded4c18 up to 0x1cded5330 (init of NowPlayingViewController, file MCUINowPlayingViewController.swift)

Ported (code under the marker block just above // 0x1cded5330):
- 0x1cded4c18: viewModel = nowPlayingController.viewModel (witness +0x28 getter; file comment says this is viewModel).
- 0x1cded4c54: UNREAD stub unread_1cded4c54(viewModel, self). Apple reads a reference object at viewModel +0x50, writes self weakly into its +0x18 and stores code address 0x1ee6b9720 at its +0x20. Object type and field names not resolved.
- 0x1cded4c80: UNREAD stub unread_1cdf5b094(self) (called with retained self).
- 0x1cded4cac: UNREAD stub unread_1cded4cac(viewModel) returns the first publisher. Apple takes object at result +0xb8 and builds it through indirect calls. Output typed UInt8 because fn_1ce1b4f9c takes UInt8 (MCUIControllerInitSink.swift). Publisher's Failure set to Never (sink requires it). Both are inferred, not read directly.
- 0x1cded4da0: sink on that publisher, closure 0x1ce1c2b78 (weak self) -> fn_1ce1b4f9c. Result stored in subscriptions (self+0x7d0, the Set<AnyCancellable> field).
- 0x1cded4e18: UNREAD stub unread_1cded4e18(viewModel). Observation access (ObservationRegistrar.access with key path from swift_getKeyPath pattern 0x1ce217000+0xdb0) on the object at result +0x78, reads its +0x50. Not ported.
- 0x1cded4f8c: receive(on: DispatchQueue.main) then sink with closure 0x1ce1c2b90, which only forwards to stored closure 0x1ce1c2b84 (not dumped). Ported as sink -> unread_1ce1c2b84(value). Stored in subscriptions.
  Uncertain: the receive(on:) call in Apple passes an options value built by a witness call (+0x38 slot, 0x1cded4f14). I used the default options (nil) to match the other helper's name-B chain. Not verified.
- 0x1cded5124: NotificationCenter.default.publisher(for: name A, object: nil), where name A is the global at 0x1e0160000+0xdd0. Stub unread_1e0160dd0() returns Notification.Name. Symbol not resolved (no symbol lookup in dsc-tools). receive(on: DispatchQueue.main), then sink on closure 0x1ce1c2bbc (weak self) -> fn_1ce1b51a8(notification). Stored in subscriptions.
  Same options caveat as above (default options used).

Not in my range (other helper): name B at 0x1cded5358, trait registrations at 0x1cded55a4 and 0x1cded562c, and the later markers.

Typecheck (scripts/mcui-typecheck.sh):
- Plain: exit 1. Only error is MCUINowPlayingViewModel.swift:341:82 (self needed in closure). Not my file or line.
- With switches MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM MCUI_APPLE_INTERNAL: exit 1. Same single error. No error in my lines.

Stubs I declared at file scope (after unread_1e0160dd8): unread_1e0160dd0, unread_1cded4c54, unread_1cdf5b094, unread_1cded4cac, unread_1cded4e18, unread_1ce1c2b84.

Still unread: all six stubs above; the 0x1cded4cac publisher chain; the 0x1cded4e18 observation access; the Apple options value at 0x1cded4f14 and 0x1cded5174; name A string; closure body 0x1ce1c2b84.
Old pseudo-code in the file near lines 1282-1292 and 1409 still describes these addresses. Not touched.

## B7b

B7b notes: init(nowPlayingController:) tail, 0x1cded5330 .. 0x1cded58d0 (file AppleMusicReplica/Views/MCUI/MCUINowPlayingViewController.swift)

Ported from asm:
- 0x1cded5330: second NotificationCenter observer. NotificationCenter.default.publisher(for: <name global 0x1e0160000+0xdd8>, object nil) -> receive(on: DispatchQueue.main) -> sink -> store(in: &subscriptions). Sink closure thunk 0x1ce1c2bc8 -> body fn_1ce1b5404 (per wave14 K1).
- 0x1cded54f0: trait change registration for [UITraitUserInterfaceStyle] -> handler thunk 0x1ce1c2c0c -> fn_1ce1b5660. Result discarded (asm releases it).
- 0x1cded55c0: trait registration for [UITraitAccessibilityContrast] -> handler thunk 0x1ce1c2c24 -> fn_1ce1c19c8.
- 0x1cded56c4: trait registration for [UITraitPreferredContentSizeCategory] -> handler thunk 0x1ce1c2c28 -> fn_1ce1c1a8c.
- Trait metatypes read from the metadata accessors at 0x1cded552c, 0x1cded55dc, 0x1cded56cc.

Stubs (each traps if reached, same convention as the file):
- unread_1e0160dd8() -> Notification.Name: the notification name is a GOT-style slot at 0x1e0160000+0xdd8. The dump does not show the symbol name, so the name string is not known. Not invented.
- unread_1cded5644(): initial accessibility-contrast read after the 0x1cded55c0 registration (0x1cded5644..0x1cded56a8): witness getter on x26, field +0x48, view.traitCollection.accessibilityContrast, then helper 0x1cded617c. Body not ported (the witness and the field are unresolved).
- unread_1cded5744(): initial content-size read (0x1cded5734..0x1cded57ec): view.traitCollection.preferredContentSizeCategory, isAccessibilityCategory -> helper 0x1cdeec1e4, then an optional closure call guarded by cbz. Not ported.
- unread_1cded5830(): tail (0x1cded5830..0x1cded58d0): metadata 0x1e7913000+0x3e0 and 0x1cdeb0b54, swift_initStackObject, two swift_getKeyPath keypaths (0x1ce217000+0xdd8, +0xe00), helper 0x1cdeea448, then swift_arrayDestroy and return. Not ported.

Closure arguments: the trait handlers are written as (viewController, previousTraitCollection) and the notification handler as (notification). The fn_ bodies must take these arguments; their signatures are not yet written.

Risk: the stubs trap, so init will trap at the unread_1cded5644 call until those are ported.

## B8

Wave 15, helper B8: NowPlayingViewController.viewDidLoad, Swift body at 0x1cdeec8b4 (thunk 0x1cdeed1f4).
File edited: /Users/ab/Projects/AppleMusicReplica/AppleMusicReplica/Views/MCUI/MCUINowPlayingViewController.swift, override func viewDidLoad() only.

WHAT THE FUNCTION DOES (in asm order)
1. super.viewDidLoad (0x1cdeecb38). Ported.
2. Reads viewModel = nowPlayingController.viewModel (witness slot +0x28 = protocol req 4). Ported.
3. expandedVC = ExpandedViewController(windowProperties: viewModel.windowProperties). The asm allocates the class and calls ContentViewController init(windowProperties:) at 0x1ce1bf870 (inherited by ExpandedViewController). Ported (0x1cdeecb78). windowProperties = vm field +0xa8.
4. tabController = self.hostingViewController as? UITabBarController. This is getter 0x1cdeeddac: weak load of field slot 0x1e790ea88 (= offset 0x58, hostingViewController), then ObjC dynamic cast to UITabBarController. Ported inline (0x1cdeecba8). Not an unread stub.
5. collapsedVC = CollapsedTabAccessoryViewController(windowProperties:, tabController:, presentationViewModel: vm.presentation). The asm inlines that init: it builds MiniPlayerContainer(tabController:, windowProperties:) via 0x1cdee98f4 (existing init), stores windowProperties, isActive=false, contentView/backdrop nil, calls super.init(nibName:bundle:), then weak-assigns presentationViewModel = vm.presentation (vm field +0x20). Ported with the existing Swift init (0x1cdeecbe8). Asm reads viewModel a second time for presentation; merged into one read (getter, no side effect).
   Stored in slot 0x1e790e880 (offset 0x18 collapsedVC).
6. addChild(collapsedVC!) (0x1cdeeccd0). Ported.
7. collapsedVC.view.translatesAutoresizingMaskIntoConstraints = false (0x1cdeeccec). Ported.
8. view.addSubview(collapsedVC.view) (0x1cdeecd2c). Ported.
9. collapsedVC.didMove(toParent: self) (0x1cdeecd44). Ported.
10. Root SwiftUI view: 0x1cdeece5c calls 0x1cdfbfa54 with (nowPlayingController, routeObserver = slot 0x1e790e7d8 (offset 0x30), value of 0x1ce1c1970(self) (a weak box holding self), nil, nil, nil, windowProperties, Controller metadata). Then View.modifier(...) twice (closure modifier, flag byte 0, function 0x1ce099920, then a second modifier). NOT PORTED: 0x1cdfbfa54 is not read (not in Views/MCUI), its arguments are known but its Swift signature is not. Replaced by inline preconditionFailure("UNREAD 0x1cdfbfa54 ...") typed as any View.
11. UIHostingController(rootView:) (0x1cdeecee4). Ported.
12. hc.safeAreaRegions = .container (0x1cdeecef0, SwiftUI setter). Ported.
13. hc.view.backgroundColor = .clear (0x1cdeecefc). Ported.
14. self.uiHostingController = hc (slot 0x1e790e898, offset 0x10). Ported (0x1cdeecf40).
15. unread_1ce1b57ec(collapsedVC!) (0x1cdeecf64, existing member in Transitions.swift). Ported.
16. Self method 0x1ce1b8e0c (vtable j50): not read. Inline preconditionFailure. Everything after it is not ported.
17. Context menu (0x1cdeecf98..0x1cdeecff8): if nowPlayingController.miniPlayerContextInteractionDelegate != nil (witness +0x90 = req 17): interaction = UIContextMenuInteraction(delegate: self) (0x1d0023970), collapsedVC.miniPlayerContainer.addInteraction(interaction), then store interaction into slot 0x1e790e7c0 (0x1cdeecfe0).
    NOT PORTED. Two problems:
    (a) Slot 0x1e790e7c0 has value 0x50 (read from the dyld cache). The field map (docs/mcui-notes/controller-fields.md, K1) says 0x50 = geometryTrackingView (GeometryTrackingView?). The asm stores a UIContextMenuInteraction there. The class's contextMenuInteraction field is at 0x48 (init writes it via cell 0x1e790e788 + 8). Lead must decide which field is right.
    (b) NowPlayingViewController has no Swift conformance to UIContextMenuInteractionDelegate in MCUI files, so UIContextMenuInteraction(delegate: self) does not typecheck.
18. Combine state subscription (0x1cdeed000..0x1cdeed1a8): 0x1cdee4964 (vtable j16 getter, not read, 103 lines) returns an object R. R field at offset 0x18 (cache: 0x1e6368730 = 0x18) is the publisher. Then removeDuplicates (0x1d0147660), sink(receiveValue:) (0x1d0147670) with closure 0x1ce1c2d1c capturing a weak self box (0x1ce1c1970-style box, inline alloc at 0x1cdeed09c) and the hosting controller, then AnyCancellable.store(in: &subscriptions) (subscriptions slot 0x1e790e7d0 = offset 0x28, under swift_beginAccess modify). NOT PORTED: the publisher type and the closure body (0x1ce1c2d1c) are unknown.

PLUMBING, NOT PORTED (metadata or witness setup only, no Swift-visible effect):
0x1cdeb0b54, 0x1cdeedb04, 0x1d0148ba0 (ModifiedContent metadata), 0x1cdee94e4 (NowPlayingView<A> metadata), 0x1cded4738 (controller metadata for super), 0x1cdeede48 / 0x1cdeec13c / 0x1cdeee098 / 0x1cdeee0bc (class metadata accessors), 0x1ce1c2c68 (witness result), 0x1cdebcc50 (witness table accessor), 0x1cded8670 (metadata, result unused), 0x1cdee14c8 (result unused; 158 lines of SwiftUI Environment and keypath setup, read partially only; NOT read in full, so it may have effects not covered here).
Also in asm: value-witness size/alloc and destroy calls for generic temporaries; swift_retain/release; swift_getWitnessTable.

LEAD BRIEF CORRECTIONS
- The brief said viewDidLoad calls the backdrop stub unread_1cdeea6d4, unread_1ce1b6060 and related calls. It does NOT. The disassembly has no bl to 0x1cdeea6d4, 0x1ce1b6060, 0x1cdee76c8 or 0x1ce1b4094. Backdrop is created in loadView (0x1cdeec3b8), not here.
- The existing viewDidLoad in the file (before this edit) had only super.viewDidLoad.

STUB STYLE
- The rules say to declare each new unread_<addr> stub once. That would mean editing outside viewDidLoad, which the task forbids. So the three new unknowns are inline preconditionFailure("UNREAD 0x...") statements inside viewDidLoad. The lead can turn them into named stubs later.
- unread_1ce1b57ec was already declared (Transitions.swift). It is used, not redeclared.

SWIFT COMMENTS
- Only bare address comments are used (// 0x... or // UNREAD 0x...), as the hook requires.

TYPECHECK (run by B8 after the edit)
- scripts/mcui-typecheck.sh (no flags): exit 1. The only error is in MCUILayoutBuilder.swift:5 (result builder buildBlock). Not my lines. Output: /private/tmp/claude-503/-Users-ab/df4e5c52-b11e-475a-bcb5-dcd38488dc47/scratchpad/w15-b8-tc-plain.txt
- scripts/mcui-typecheck.sh MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM MCUI_APPLE_INTERNAL: exit 1. Errors are only in MCUINowPlayingViewController+Transitions.swift (unreadField0x9b8/9a8/9d8/9c0, VideoOverlayView, GradientView, required init). None in MCUINowPlayingViewController.swift, so my lines have no errors. Output: /private/tmp/claude-503/-Users-ab/df4e5c52-b11e-475a-bcb5-dcd38488dc47/scratchpad/w15-b8-tc-flags.txt
  (The scratchpad path is /private/tmp/claude-503/-Users-ab/df4e5c52-b11e-475a-bcb5-dcd38488dc47/scratchpad)

NOT CHECKED
- Runtime behaviour (the function traps at the root-view step by design).
- 0x1cdfbfa54, 0x1cdee4964, 0x1cdee14c8 and 0x1ce1c1970 were dumped (funcdis) but only read briefly. Their Swift signatures were not decided.
- No commit, no stage, no push, no build.

## B9

Wave 15 / B9 notes: NowPlayingRouteObserver init 0x1cded5a74

File edited: /Users/ab/Projects/AppleMusicReplica/AppleMusicReplica/Views/MCUI/MCUINowPlayingController.swift (class NowPlayingRouteObserver only, inside #if MCUI_APPLE_INTERNAL).

What the init does, in order:
1. _route = Published(initialValue: nil)            (0x1cded5c94; field offset 0xd38)
2. routeDidChange = nil                             (0x1cded5cbc; field offset 0xd40)
3. subscriptions = []  (empty Set singleton)        (0x1cded5cd8; field offset 0xd48)
4. Builds a weak-self box, then calls [MPAVRoutingController getActiveRouteWithCompletion:]
   with a block. The block captures the weak box and runs the completion closure 0x1cdeced5c -> 0x1cdeceab8, which creates a Task { @MainActor } (0x1cdecf150 hop). Ported as: fn_1ce10efdc() called from init. The init block and fn_1ce10efdc's block are the same code (both use a weak box of self), so the init calls the shared method instead of repeating it.
5. Publisher A = NotificationCenter.default.publisher(for: name at global 0x1e0f454a8, object: nil)
   value of that name string = "MPAVRoutingControllerActiveSystemRouteDidChangeNotification"
   .receive(on: DispatchQueue.main, options: nil) .sink { weak self, fn_1ce10efdc } .store(in: &subscriptions)
   sink closure 0x1ce10f1ec -> weak-self helper 0x1ce10efdc.
6. Publisher B = NotificationCenter.default.publisher(for: name at global 0x1e0603728, object: nil)
   value = "UIApplicationDidBecomeActiveNotification"
   same receive(on: main) / sink / store chain. sink closure 0x1ce10f224 -> same helper 0x1ce10efdc.
   Both sinks store their AnyCancellable into subscriptions. routeDidChange is never set by init (stays nil).

Closures:
- fn_1ce10efdc (0x1ce10efdc): weak-load self (nil = return), then getActiveRouteWithCompletion with a block capturing a new weak box of self. Block -> Task { @MainActor }.
- fn_1cdecedd8 (MainActor body, reached via 0x1cded22a8 -> 0x1cded18e8 -> 0x1cdecf150 hop -> 0x1cdecedd8): weak-load self; if route nil: target = system route; if route is an endpoint route whose endpoint connectionType == 7: target = system route; else target = route. Then reads old self.route, sets self.route = target, then calls 0x1cdece5fc(old).

Stubs (declared once, in the class):
- unread_msgSend_getActiveRouteWithCompletion (ObjC msgSend 0x1d00e4f80; receiver is the class MPAVRoutingController, class object from 0x1cded5ce4 / 0x1ce10f028). Named by selector because the msgSend stub is shared. Lead should rename.
- unread_msgSend_systemRoute (msgSend 0x1d00e5460, receiver MPAVRoutingController class; selector systemRoute).
- unread_cast_MPAVEndpointRoute (swift_dynamicCastObjCClass to MPAVEndpointRoute, call site 0x1cdecee54). Class is not declared in AMRPrivateUIKit.h, so it is a stub.
- unread_msgSend_endpointConnectionType (endpointObject msgSend 0x1d00e4f20 then connectionType msgSend 0x1d0075210; force unwrap of endpointObject traps in Apple code at 0x1cdecefbc). Stub returns 0 for now; the cmp with 7 is a literal port.
- unread_1cdece5fc (helper called after the route set, 0x1cdece5fc, 303 lines, UNREAD). It takes the old route and self, reads the current route via keypath getter, and compares. Not ported in this wave.

Not ported / skipped as plumbing:
- Metadata accessors and witness table accessors (0x1cdeb0b54, 0x1cdebd834, 0x1cded7d4c, 0x1cded7d94, 0x1cded7dec, 0x1cdead640), stack alloca, retain/release, pointer-auth checks, Block_copy/Block_release, swift_task_alloc contexts, keypath creation, Published enclosing-instance getter and setter (these are what `self.route` does).
- Block invoke thunks 0x1cdececf8 and task-context thunks 0x1cded1a98, 0x1cded18e8, 0x1cded22a8 (only the final body is ported).
- options: nil for receive(on:) is literal in the Swift call.

Gate issues:
- The NowPlaying class uses MPAVRoute only; MPAVRoutingController and MPAVEndpointRoute are not declared in AMRPrivateUIKit.h, hence the stubs above. Adding real declarations to the header would let the stubs be replaced (not done: edit only this class).
- Notification names: the Swift literal strings were read from the CFString values behind the global name slots. Not from a symbol name.
- Two disassembly labels were wrong (cls: MLCReshapeLayer and cls: UISceneAccessoryRegistration on the name globals). The real values are the two notification strings above.

Typecheck:
- plain run (no flags): exit 1, error only in MCUILayoutBuilder.swift:5 (result builder buildBlock), not in my class.
- flags MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM MCUI_APPLE_INTERNAL: exit 1, errors only in MCUINowPlayingViewController+Transitions.swift (unreadField0x9b8 etc., VideoOverlayView, GradientView, init(coder:)). None in MCUINowPlayingController.swift.

## B10

B10 notes (wave 15)

0x1cdeb92a8 = mini bar uninstall (CollapsedTabAccessoryViewController). Now ported in MCUIControllerFieldTypes.swift.
Logic read from d-1cdeb92a8.s:
1. Ask self (helper 0x1cdeea098, Bool, no arguments). If false: log "Not uninstalling mini player as it is not currently installed" and return. Log not ported (needs Logger from 0x1cdeb13fc, which is private in another file); left as bare comment 0x1cdeb9414. Stub declared: unread_1cdeea098() -> Bool (no existing port found).
2. Load weak presentationViewModel (self+0xd90). If it exists and its isMiniPlayerInstalled is true, set it to false (observed setter). If it is false, the original does a raw store of false (no-op); not written in Swift.
3. Always then call miniPlayerContainer.unread_1ce1bdccc(animated) (already ported: removes the bottom accessory, cancels resetIsInstallingTask, sets isInstalling=false).

Install 0x1cdebd9dc: already ported as unread_1cdebd9dc in MCUINowPlayingViewController.swift (line ~177, inside CollapsedTabAccessoryViewController). The call in MCUIControllerFieldTypes.swift already points at it, so no change was needed there. Name still unread_ (lead renames).

Typecheck: plain run and flag run both exit 1 with one error in MCUINowPlayingViewModel.swift:341 (transitionPhase needs explicit self). No errors in MCUIControllerFieldTypes.swift.
Not verified: the helper 0x1cdeea098 is assumed to be a self getter for install state; its real name is unknown.

## B13

Wave 15 / B13 notes: ExpandedViewController.viewDidLoad tail (0x1ce1be84c..0x1ce1bebf0)

WHAT IS NOW CODE (MCUINowPlayingViewController.swift, ExpandedViewController.viewDidLoad, inside #if MCUI_NEEDS_NPVM for the 4 lines that use windowProperties)
- let windowProperties = self.windowProperties   (ivar at offset 0xe20, read 0x1ce1be84c..0x1ce1be850)
- let padding = Observations { windowProperties.grabberTopPadding }
    emit closure 0x1ce1c1718: passes its captured context (MainActor, type, windowProperties object) to 0x1ce1bebf4.
    0x1ce1bebf4: swift_getKeyPath + ObservationRegistrar.access(keyPath) on the object, then loads a Double at object+0x58 and returns it.
    The Double is grabberTopPadding (field name carried from the existing file notes, not separately proven here).
    Element is Double/CGFloat. Generic args of Observations.init (x2 0x1e0169000+0x560, x3 0x1e0168000+0xaf0, x4 0x1e0168000+0xb20) NOT decoded; Element=CGFloat and Failure=Never are inferred from the emit body, not verified.
- let task = Task { @MainActor [weak self] in for await value in padding { self?.unread_1ce1beea0(value) } }
    Task entry: AsyncFunctionPointer 0x1ce217be0 -> 0x1cded19e0 -> async body 0x1cded18e8 -> closure 0x1cdf5f434 -> AFP 0x1ce217bd0 -> 0x1ce1b3b6c -> AFP 0x1ce217bc0 -> 0x1ce1beca0.
    0x1ce1beca0: stores its two incoming args in the task frame, gets MainActor.shared, switches to MainActor (continuation 0x1ce1beda4).
    0x1ce1beda4: Observations.makeAsyncIterator (0x1ce1bedf0 call, sret into the frame buffer), then Iterator.next(isolation: MainActor) (0x1ce1bee9c tail call) with continuation 0x1ce1beea0.
    0x1ce1beea0: deallocates the next() result buffer, then if the value is nil it hops to MainActor (continuation 0x1ce1bef9c) and finishes; if non-nil it returns (retab) with no visible loop-body call.
      => This is `for await ... in observations` on MainActor. The loop BODY was not located (0x1ce1bef9c is the nil/exit path, not the body). Stub: unread_1ce1beea0(value).
    Executor: MainActor.shared unownedExecutor (0x1ce1bea48..0x1ce1beaa8). Priority: default (flags base 0x1c00); path reads an Optional<TaskPriority>-like buffer and destroys it via 0x1cdebd834, but the exact enum check was NOT fully decoded. Left as default priority.
- AnyCancellable { task.cancel() }
    cancel closure 0x1cdf5f538 -> 0x1ce15f16c -> Task.cancel() ($sScT6cancelyyF). Verified.
- .store(in: &subscriptions)   (subscriptions = self+0xdf0, exclusive access 0x1ce1be97c..0x1ce1bebb8)
    helper 0x1ce074d08 = Set<AnyCancellable> insert specialization (Combine store(in:)). First 130 of 247 lines read: member lookup (CocoaSet member / native hash probe), uniqueness check, insert path 0x1ce076928. Lines 131..247 NOT read (insert-new / rehash details). Ported as .store(in:), which is the same operation.

STUBS
- unread_1ce1beea0(_ value: CGFloat): loop body of the for-await. fatalError as per file convention. NOTE: Observations emits its first value immediately, so the first run would hit the fatalError. Do not enable this block until the body is ported.

FOUND WRONG ADDRESS
- The task said closure 0x1ce1c1be0 (dump d-1ce1c1be0.s). That dump starts mid-function (same instructions as 0x1ce1beb68 AnyCancellable allocation), and its tail is unrelated init code (fatal "init(coder:) has not been implemented"). It is NOT a closure of this viewDidLoad. The real task-related closures are AFP 0x1ce217bc8, 0x1ce217bd8, 0x1ce217be0 (these addresses are data: AsyncFunctionPointer records, not code; funcdis prints nothing for them).

UNREAD / NOT CHECKED
- Loop body (see stub).
- 0x1ce074d08 lines 131..247.
- Observations generic arg decode (x2, x3, x4).
- Task priority enum check (path A vs B).
- 0x1ce1b3b6c: read in full (thunk), but the meaning of its x3/x4 args was not traced beyond "forward to AFP".

TYPECHECK
- plain (scripts/mcui-typecheck.sh): exit 1, 1 error, in MCUILayoutBuilder.swift (not mine). Zero errors in MCUINowPlayingViewController.swift.
- flags (MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM MCUI_APPLE_INTERNAL): exit 1, 7 errors, all in MCUINowPlayingViewController+Transitions.swift (not mine). Zero errors in MCUINowPlayingViewController.swift.
- Reason the 4 lines are gated: windowProperties is declared in ContentViewController under #if MCUI_NEEDS_NPVM (same as viewDidLayoutSubviews).

NOT DONE
- No commit, no push, no build. Only MCUINowPlayingViewController.swift was edited (ExpandedViewController.viewDidLoad body and new stub).

## P1

P1 notes (wave 15): play/pause animated package view

Package file name and type (read from the binary):
- File name: the packageName String plus the extension "ca" (literal 0x6163 with 2-char small-string tag), i.e. <packageName>.ca.
- Bundle: the lookup takes its receiver as self. Apple's body passes the bundle in x20 from the caller 0x1cdee2570, whose source is not read yet (UNREAD 0x1cdee2570). The existing body uses MCUI.bundle_0x1e7926bc8, whose address matches Bundle.mediaCoreUI (MCUIBundle.swift, 0x1e7926bc8). Not verified that the caller passes that global.
- Type constant: global slot 0x1e0102f18 holds a pointer to a variable which holds the NSString object (obj 0x1e9028da0). Decoded NSString: flags 0x7c8, length 30, text "com.apple.coreanimation-bundle". The Swift uses kCAPackageTypeCAMLBundle; the symbol name comes from the earlier notes (wave10/11), not re-verified from the export table.

Lookup 0x1ce0eb650 (Bundle.loadNamedCAPackage): rewritten as a plain Swift function with the same behaviour: url(forResource: name, withExtension: "ca"), nil if missing; then CAPackage.packageWithContentsOfURL(url, type: kCAPackageTypeCAMLBundle, options: nil) with try? (error -> nil). Signature changed from two UInt words to a String. No callers exist.

AnimatedCAPackageView body (0x1ce0ec1b8 thunk -> 0x1ce0ebd50, the real body):
- Builds _CAPackageView(selectedState:, state: ObservedObject(wrappedValue: state.wrappedValue)). Calls: StateObject.wrappedValue getter 0x1d0148170, ObservedObject init 0x1d0148850.
- Wraps it in ModifiedContent with _AppearanceActionModifier(appear: closure 0x1ce0ede1c, disappear: nil). Closure captures a copy of self.
- Calls .onChange(of: isAnimating, initial: false) with closure 0x1ce0edd0c. Bool is the watched value (isAnimating).
- Closure bodies are left as UNREAD, not read.

Open conflict (not resolved, needs a decision):
- The struct stores state as AnimatedViewState (StateObject<AnimatedViewState>, class at 0x1ce245bc4), and the body's StateObject metadata is AnimatedViewState (class ref 0x1e8a93bf0).
- But the ObservedObject it creates for _CAPackageView uses metadata from accessor 0x1cdeef374, which is ViewState (class ref 0x1e790d2f8). _CAPackageView's field is ObservedObject<ViewState>.
- Both cannot hold at once. The typecheck will likely show this mismatch, and AnimatedViewState has no declaration in the Swift file (only the type descriptor in types.tsv).

Unread helpers in the body: 0x1cdee75c4 (Optional<String> copy), 0x1ce0edd28 (copy of self via initWithCopy), 0x1ce0edd60 (metadata used as onChange value type), 0x1cdee249c (not part of the body; it is the ViewState package setter, which logs "ViewState loaded package"), 0x1cdebd834 (cleanup).
Metadata helpers: 0x1cdee47f8 = _CAPackageView metadata (swift_getSingletonMetadata of descriptor 0x1ce245d0c). 0x1ce0ec8c0 = objc_opt_self of class ref 0x1e8a93bf0 = AnimatedViewState metadata (the StateObject generic T).

Not done: the closure bodies (appear 0x1ce0ede1c, onChange 0x1ce0edd0c), the StateObject autoclosure path, and the AnimatedViewState class itself.

## P2

Wave 15, helper P2. Body of _CAPackageView (witness 0x1cdecc560 -> 0x1cdec7cd8).

What the body does (read from the assembly, 0x1cdec7cd8, 304 lines):
- Reads the selectedState field (self offset 0) via getter 0x1cdecc504 (copies Optional<String>).
- Reads the scenePhase environment via getter 0x1cdec825c (ScenePhase buffer).
- Builds in order: _CALayerView(type: CAPackageViewLayer, onUpdate) -> ModifiedContent with _AppearanceActionModifier(appear, disappear nil) -> onChange(of: selectedState, initial: false) -> onChange(of: scenePhase, initial: false) zero-arg. Returns the last one.
- Each closure captures its own copy of selectedState (boxes). Struct field order and types confirmed by the bodytype comment.
- Port written as Swift calls with the same order and the same closure shapes.

Closures (thin thunks, read fully):
- 0x1cdec0838 (onUpdate): takes layer (x0) and the captured selectedState; tail-calls 0x1cdedbf4c(layer, &selectedState). Ported as unread_1cdedbf4c(layer, selectedState).
- 0x1ce0eda00 (appear): calls the thunk 0x1cdecdfa8 with fn 0x1ce0ec8e4; that thunk passes the captured selectedState payload. Ported as unread_1ce0ec8e4(selectedState).
- 0x1ce0eda18 (onChange selectedState, old/new): tail-calls 0x1ce0ecd80(old, new, &captured selectedState). Ported as unread_1ce0ecd80(oldValue, newValue, selectedState).
- 0x1cded9120 (onChange scenePhase, zero-arg): thunk 0x1cdecdfa8 with fn 0x1cdeb6e6c, passes captured selectedState. Ported as unread_1cdeb6e6c(selectedState).

Stubs declared (not read, bodies are fatalError): unread_1cdedbf4c, unread_1ce0ec8e4, unread_1ce0ecd80, unread_1cdeb6e6c. Declared as fileprivate static members of extension MCUI, right after _CAPackageView.

Stale copies of the four markers removed from the #if MCUI_UNREAD block.

Key path (_foregroundColor, \.mcui_0x1cded8a58):
- Getter 0x1cded8a58 read (18 lines): returns self[K.self] where K comes from 0x1cdee4c2c (cached metadata) and the EnvironmentKey witness at 0x1ee6b2000+0x8b0. Matches the existing Swift.
- Key path pattern accessor 0x1ce20a048 is 2 instructions (ldr w0 literal 0x1ce2375ac). The literal resolves to a pattern at 0x1ce2374fc, but my decode of that pattern was garbled (not reliable). Left as UNREAD 0x1ce20a048.
- Body asm does NOT read foregroundColor or colorScheme. Those are read inside the layer update path (0x1cdedbf4c, comment range 0x1cdedc458..0x1cdedc4cc), which is an unread stub.

Not checked: stub bodies 0x1cdedbf4c, 0x1ce0ec8e4, 0x1ce0ecd80, 0x1cdeb6e6c (not read; out of scope).

## P3

P3 notes, wave 15, MCUICAPackageView.swift

Dumps: d-1cded8884, d-1cdee75c4, d-1cdeef374, d-1cdee4be4, d-1cdee25b4, d-1cdee2570, d-1cdee249c, d-1cded7ea4, d-1cdef1934, d-1ce0ebd50, d-1ce0ec1b8 (all in this scratchpad).

1. body 0x1cded8884 (CAPackageView.body)
 - Builds _CAPackageView(selectedState, state: ObservedObject(state)) with env key paths, then calls ViewState method 0x1cdee249c(packageName, bundle) with self = state.
 - 0x1cdee249c (not a port target here) is: if self.package == nil { package = bundle.loadNamedCAPackage(packageName) (0x1ce0eb650); packageName = packageName; logger block }.
 - The inline `if state.package == nil` in the body is the same logic inlined. Kept.
 - Helpers 0x1cdee75c4 (initializeWithCopy of String? via VWT slot +0x10), 0x1cdeef374 (returns ViewState metatype via objc_opt_self), 0x1cdee4be4 (lazy ObservableObject witness table for ViewState): all compiler-emitted runtime plumbing. Swift emits them from `state`, `ViewState.self`, and the ObservableObject conformance. No source written; bare address comments only.

2. logger 0x1cdee25b4..0x1cdee2780 (tail of 0x1cdee249c)
 - Runs only when package was nil and got loaded, and loggingContext is non-nil (cbz on its second word).
 - Format string: "%{public}s: %{public}s ViewState loaded package " (trailing space). Arg 1 = loggingContext, arg 2 = packageName. Level = OSLogType.default.
 - Ported as: if let loggingContext = state.loggingContext { <logger>.log("\(loggingContext, privacy: .public): \(packageName, privacy: .public) ViewState loaded package ") }
 - The Logger comes from accessor 0x1cdeb13fc (once-token 0x1e790d220, module global at 0x1e7926788). Not identified as a named Swift global, so it is stub MCUI.unread_0x1cdeb13fc() -> Logger, which fatalErrors (house convention). RISK: in MCUI_APPLE_INTERNAL builds, this crashes whenever a package loads with a loggingContext set. Fix by naming the Logger once its category and subsystem are read from 0x1cdeb13fc's once-body.
 - Added `import os` at the top of the file for the Logger type.
 - Not reused: MCUI.nowPlayingLogger (category "NowPlaying") is a different accessor, and I did not confirm it matches.

3. bridging helper 0x1cded7ea4 (Any unboxing)
 - Reads VWT flags of the type (bit 17 = boxed). If boxed, returns box + ((alignmask + 0x10) & ~alignmask); otherwise returns the input pointer.
 - Runtime plumbing for super.init(layer: Any). No Swift source needed. Bare comment only.

4. _valuesEqual 0x1cdef1934 (EnvironmentKey witness wrapper)
 - Calls the type's metadata accessor 0x1cdf25704 (Color), then tail-jumps to SwiftUI EnvironmentKey._valuesEqual default (0x1d01486a0). The existing `lhs == rhs` (0x1cdef1994) is that default. Bare comment only.
 - The raw-words variant at the bottom of the file sits inside the inactive `#if MCUI_UNREAD` block. Left as is.

5. 0x1ce0ebd50 (line ~275 in the file, inside the inactive `#if MCUI_UNREAD` block) NOT PORTED, marker left
 - Confirmed by 0x1ce0ec1b8: this is AnimatedCAPackageView.body's real builder. 0x1ce0ec1b8 copies the struct and calls 0x1ce0ebd50.
 - 0x1ce0ebd50 builds _CAPackageView(selectedState, ObservedObject(state)), calls 0x1cdee249c(packageName, bundle) on state, then ModifiedContent with _AppearanceActionModifier(appear: 0x1ce0ed e1c closure, disappear: nil), then .onChange(of: isAnimating, initial: false) with closure 0x1ce0ed0d0c.
 - The file's innerBody (inactive) refers to names that do not exist (selfCopyForInnerBody, innerBodyOfPackage) and uses the wrong struct. Porting needs that draft replaced. Decision for lead.
 - Closure bodies 0x1ce0ed e1c / 0x1ce0ed0d0c are not in this task; they are still unread.

Checks:
 - mcui-typecheck.sh (no flags): exit 1, but no errors in MCUICAPackageView.swift (errors are in other files).
 - mcui-typecheck.sh with MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM MCUI_APPLE_INTERNAL: exit 1, 14 error lines, none in MCUICAPackageView.swift.
 - Not checked: runtime behavior, any build or simulator run.

## D2

D2 notes: NowPlayingLayoutBuilder (MCUI/MCUILayoutBuilder.swift, new file)

Declared (from type records, field records and use sites):
- @resultBuilder struct NowPlayingLayoutBuilder, 0x1ce23b5d4 (no fields).
- Component<A>, 0x1ce23b604: field values: [Component.Value<A>] (field record: Sa<NowPlayingLayoutBuilder.Component.Value<A>>).
- Component.Value<A>, 0x1ce23b694 (enum): case single(A), case group([A]) (field records: single:A, group:Sa<A>). Use site MiniPlayerContent:~699-715 (MiniPlayerAccessoryView body) switches on exactly these two cases.
- Group<A>, 0x1ce23b634: field component: Component<A>.

Not declared:
- No build methods (buildBlock, buildExpression, buildOptional, buildEither, buildFinalResult). Reason: the use sites in the repo (MiniPlayerContent:694-760, MiniBarParts:140-175) only READ a Component (.values) and switch on Value. They never call a builder or build a Component. The layout closures that construct Components are read from controller.miniPlayerAccessoryLayout, whose bodies are not in the repo. The two dumps named in the task (d-1ce13a7b8.s, d-1cdec3734.s) are ForEach/HStack content, not builder code. The only symbol-level evidence is the earlier B5 note: no build symbols in the dumps or the dyld symbols. So no build method is proven.
- Not declared: Identifiable conformance of Component.Value (allconf.txt line 289). It is real, but the id type is not proven. Its getter 0x1cdfc00d4 tail-jumps to 0x1cdfbff64, which is an array-copy loop, not a clear id getter. Not read further.
- NowPlayingDeprecatedLayoutBuilder, 0x1ce23b664: not in this task; not declared.

Typecheck:
- scripts/mcui-typecheck.sh (no flags): exit 1. One error, in MCUINowPlayingViewModel.swift:341 (transitionPhase needs explicit self). Not my file.
- Same script with MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM MCUI_APPLE_INTERNAL: exit 1, same single error. Not my file.
- No errors in MCUILayoutBuilder.swift or the "cannot find type NowPlayingLayoutBuilder" lines (699-715) anymore.
- Note: @resultBuilder with no build methods is accepted (no error), since nothing applies it with a builder attribute yet.
- Lead: removed @resultBuilder from NowPlayingLayoutBuilder: Swift rejects a result builder with no build methods, and Apple's build methods are unread (inlined into callers). Re-add with the methods once read.

## D3

Helper D3 notes (wave 15) - MiniPlayerContent switch-on errors

Method: whole-module typecheck of a private copy in scratchpad (d3-snap) because the script stops after the first failing file. Flags: MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM MCUI_APPLE_INTERNAL.

Edits (MCUINowPlayingView+MiniPlayerContent.swift):
1. LeadingView call (line ~93): label `_controller:` -> `controller:`. Value RootController<A>() kept. Apple 0x1cdff3838 builds the RootController wrapper via init 0x1cdebdf88 and passes it as the controller field, so the value is right; only the label was wrong (property-wrapper memberwise labels drop the underscore).
2. CenterView generic (line ~220): `A: NowPlayingController` -> `A: MCUI.NowPlayingController`. This extension is `extension MCUI.MiniPlayerContentView`, so MCUI members are not in scope unqualified. This also cleared the "A does not conform" error at ~235.
3. RegisterExcludedGeometryModifier call (line ~95): added `__frame: LazyState(wrappedValue: nil)`. Apple init 0x1cdec6058 stores a zero Optional<CGRect> (nil, tag 1) and calls LazyState init(wrappedValue:) through the witness table (x22/x24 calls). So __frame starts nil.
4. Geometry group (line ~237): `._geometryGroup()` -> `.modifier(_GeometryGroupEffect())`. Apple 0x1cdff5734 calls 0x1cdf7210c, which is a tail call to View.modifier with a _GeometryGroupEffect value (metadata from GOT 0xb30). SDK SwiftUICore exposes _GeometryGroupEffect as a public ViewModifier. The nil/center errors at ~238/239 were cascades from this member error and cleared once it was fixed.

Edits (MCUIMiniBarModifiers.swift, declaration used by line ~95):
5. RegisterExcludedGeometryModifier now declares `: ViewModifier` (Apple bodytype shows ModifiedContent<_ViewModifier_Content<RegisterExcludedGeometryModifier>...>, so it is a ViewModifier). Its body is UNREAD: body(content:) calls new stub unread_0x1cdec119c (declared once, file-level, under the same MCUI_APPLE_INTERNAL gate). Body address 0x1cdec119c is from the notes in this file (builds geometry transform 0x1cdee28dc and action 0x1ce186374; onChange(of: __frame.wrappedValue) at 0x1cdec1284). Not read by me.

Left alone (not in my list, same kind of issue):
- Line ~103 TrailingView(_controller: RootController<A>()) has the same wrong label (`_controller:` should be `controller:`). Not edited.
- Line ~105 RegisterExcludedGeometryModifier call is still missing __frame (same as line 95). Not edited.
- Line ~97 CenterView(viewModel: controller.viewModel.UNREAD_miniPlayerMetadata_at_0x58): "generic parameter A could not be inferred" and "NPVM.NowPlayingViewModel has no member UNREAD_miniPlayerMetadata..." Not edited.
- Line ~345 NowPlayingRouteObserver wrappedValue error, ~364 'trailing', ~417/449 'right': other helpers' lines.
- Line ~580-584: LazyState2 unknown attribute, TransportButton not View.
- MCUIMiniBarModifiers.swift line ~121: LazyState2 not found (not mine).
- Transitions/Layout builder errors in other files, not mine.

Kept: EnvironmentValues.UNREAD_0x1ce1f9d18 key path used by TrackingHoverState (MCUITapAndWidth.swift line ~29). The TrackingHoverState error at old line ~95 disappeared when the modifier chain was fixed; no edit to TrackingHoverState itself.

Checks: script flagged run = errors only in other files (none listed for MiniPlayerContent). Plain run = exit 1, errors in MCUILayoutBuilder.swift and others, none in my lines.

## D1

D1 notes (wave 15)

1. LazyState2 added to Stubs/SwiftUIPrivate.stub.swift, same shape as LazyState: init(wrappedValue: @autoclosure), get-only wrappedValue (getter from 0x1ce18583c). No setter, no projectedValue. Fixes "unknown attribute 'LazyState2'" at MiniPlayerContent (TransportButton) and MiniBarModifiers.

2. TransportButton pressManager default (MiniPlayerContent ~584): the TransportButton init at 0x1cdedd3dc stores configuration, isPressed, action, then calls 0x1cdece5d8 and 0x1cdedd358 with function pointer 0x1ce0379e4 (LongPressManager init). So the field default is LongPressManager(). Written as "@LazyState2 var pressManager: LongPressManager = LongPressManager()". This removes the "missing argument for parameter 'pressManager'" error at the call site (~683), which uses the three-argument init.

3. "TransportButton does not conform to View" (~580): no separate fix made; it went away with the LazyState2 declaration and the default (flagged typecheck shows no errors in owned lines).

Checks:
- scripts/mcui-typecheck.sh (no flags): exit 0.
- With MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM MCUI_APPLE_INTERNAL: one error, in MCUINowPlayingViewModel.swift:341 (self capture in closure, not owned). No errors in owned lines.

Not checked: LazyState2 init mangled symbol name (not needed for typecheck). Not read: the 0x1cdece5d8 and 0x1cdee1ae4 helper calls in the init (they are wrapper plumbing, not ported).

## Lead (end of wave)
- Blur view (BackdropView 0x1ce24b0b4) parts named from its field record: subscriptions, materialBackgroundView: BackdropHostView?, videoOverlayView: VideoOverlayView, debugOverlay, highContrastBackground, gradientView: GradientView, weak viewModel. BackdropHostView 0x1ce24774c, GradientView 0x1ce24b1a0, VideoOverlayView 0x1ce24b21c declared as UIView subclasses with bodies UNREAD (Apple sets alpha / layer on them).
- NowPlayingLayoutBuilder lost @resultBuilder until its build methods are read.
- Trait-change closures typed (UIViewController, UITraitCollection); viewDidLoad root view placeholder typed EmptyView (0x1cdfbfa54 UNREAD).
- Stubs regenerated with Stubs/gen.sh (LazyState2).
- Unread markers in Views/MCUI: 874 at chat start (7426871), 942 after wave 15: ported functions add markers for their own callees.
