# Wave 13 notes (Nov 18 2026): controller, accessory row, scrolling title

## C1

# w13 C1: NowPlayingViewController designated init 0x1cded4854

## Done
- Class fields and init written in AppleMusicReplica/Views/MCUI/MCUINowPlayingViewController.swift, from the class line to the old "designated Swift init UNREAD" comment. Other regions untouched.
- init(nowPlayingController: Controller): stores in Apple's order, then super.init(nibName: nil, bundle: nil). The caller already uses this label (MCUINowPlayingController+Installation.swift:120).
- required init?(coder:) uses fatalError. Apple's init(coder:) is assertionFailure (0x1ce1c1b78). fatalError was chosen per lead; release behaviour differs.
- Declared: routeObserver (NowPlayingRouteObserver, default init()), videoFullscreenObserver (AnyCancellable?).
- Not declared: lazy videoPlayerDelegate (type NowPlayingVideoPlayerDelegate, not in project), backdropView (C3), miniPlayerAccessoryControlsGeometry ((any PointContainable)?, PointContainable not in project). Their stores are bare address comments.

## Field map (docs/mcui-notes/controller-fields.md, rewritten)
- Slot values match the cache: e898=0x10, e880=0x18, e888=0x20, e7d0=0x28, e7d8=0x30, e790=0x38, e788=0x40, e7c0=0x50, ea88=0x58, e7b0=0x70, e7b8=0x78, e8a0=0x80, e7c8=0x88, eaa0=0x90, e7a8=0x98, e7a0=0xa0, ea90=0x8, 0x1e6368b90=0x60, 0x1e6368b98=0x68.
- The old map was 8 bytes off: the controller is stored at 0x08 (slot ea90), not 0x00. Every row moved.
- Checks requested by lead:
  - 0x38: plain nil store, not a weak init. Old map said weak delegate. It is the lazy videoPlayerDelegate storage. Old map WRONG.
  - 0x40: unknown-object weak init to nil; 0x48 zeroed next to it. delegate is weak, so 0x40 = delegate. Old map said contextMenuInteraction (strong). Old map WRONG.
  - 0x48: plain zero = contextMenuInteraction nil. Old map said weak hostingViewController. Old map WRONG.
  - 0x58: unknown-object weak init to nil. Old map said deferredMiniPlayerChange (struct, not weak). The weak field here is hostingViewController. Old map WRONG.
  - 0x50: plain nil = geometryTrackingView (lazy, strong).
  - 0x60/0x68: deferredMiniPlayerChange nil (zero at 0x60, tag 2 at 0x68), so the struct is 16 bytes, not 0x18. The old map had no 0x60/0x68 rows.
- Open conflict: the record lists hostingViewController (field 9) before geometryTrackingView (field 10), but the stores put the weak one at 0x58 and geometry at 0x50. Swift declarations keep record order. Next pass must settle it (for example from the metadata field offsets).
- Controller at 0x08: the store to slot ea90 writes x24, which is the single init argument (x0 at entry). Nothing writes 0x00.

## Init, in order (asm addresses)
- 0x1cded4a94 uiHostingController = nil
- 0x1cded4aa0 collapsedVC = nil
- 0x1cded4aac expandedVC = nil
- 0x1cded4ac0 subscriptions = empty Set. The value is a pointer loaded from GOT 0x1e0169458; the symbol is not name-verified. Support: the later store(in:) uses the same field at 0x1cded4db8.
- 0x1cded4ae8 routeObserver = result of init 0x1cded5a74 on a new object from metadata accessor 0x1cded7d00. The class behind 0x1cded7d00 is not named; the type comes from the record. Init body 0x1cded5a74 (442 lines) was NOT read. The Swift line NowPlayingRouteObserver() is an assumption.
- 0x1cded4af4 lazy videoPlayerDelegate = nil (type UNREAD)
- 0x1cded4b04 contextMenuInteraction = nil
- 0x1cded4b0c delegate = nil (weak)
- 0x1cded4b18 geometryTrackingView = nil
- 0x1cded4b2c hostingViewController = nil (weak)
- 0x1cded4b38 deferredMiniPlayerChange = nil (tag at 0x1cded4b48)
- 0x1cded4b54 dismissalCancellationAnimator = nil
- 0x1cded4b60 videoFullscreenObserver = nil
- 0x1cded4b6c backdropView = nil (C3's field)
- 0x1cded4b78 tabBarSnapshot = nil
- 0x1cded4b84 miniPlayerSnapshotView = nil
- 0x1cded4b90 tabBarBackground = nil
- 0x1cded4ba8 miniPlayerAccessoryControlsGeometry = nil (40 bytes)
- 0x1cded4bb4 nowPlayingController = argument
- 0x1cded4c14 super.init(nibName: nil, bundle: nil) via objc_msgSendSuper2

## Unread: after super (0x1cded4c18 to 0x1cded58d0)
- Observation access and a protocol-witness call on the controller (viewModel, witness +0x28), key-path reads. Helpers 0x1cdf5b094, 0x1cdeec1e4, 0x1cded617c, 0x1cded7d94, 0x1cdeea448, 0x1cdff9710 not read.
- Combine sinks with store(in: &subscriptions) (about 6 pairs). NotificationCenter publishers (default center, receive on main) with closures not read.
- registerForTraitChanges x3 (UITraitUserInterfaceStyle, UITraitAccessibilityContrast, UITraitPreferredContentSizeCategory) with handlers not read.
- Trailing cleanup: a 2-element key-path array and swift_arrayDestroy. Not ported.
- Post-super code is left as "// UNREAD 0x1cded4c20" in the init. Nothing undefined is called.

## Not touched, noticed
- MCUINowPlayingViewController.swift near line 1184 has an #if MCUI_UNREAD extension with an older draft of this init (different signature, NowPlayingControllerRef). Not compiled in normal flags. Its owner should delete it.

## Typecheck
- Plain run (no flags): exit 1, but only "input file ... was modified during the build" from concurrent edits to MCUINowPlayingViewController.swift and +Transitions.swift. No code errors printed.
- Flags run (MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM MCUI_APPLE_INTERNAL): 2 code errors, both outside my region: line 149 CollapsedTabAccessoryViewController "no initializers" (another helper), line 585 unread_1ce1bc350 undefined (another helper). Also earlier: 'backdropView' not in scope in +Transitions.swift lines 69 and 105 (C3 / other owner). None in lines 413-470 (my region).
- No clean build was possible: other helpers edit the same files during the run.

## Not checked
- No clean typecheck pass. No git, no xcodebuild, no commit.
- Layout offsets not confirmed with the metadata field-offset function; the +8 layout rests on slot values and the store pattern.

## C2

# Wave 13 - helper C2 notes

Files touched: AppleMusicReplica/Views/MCUI/MCUINowPlayingViewController.swift (my regions only), AppleMusicReplica/Vitrine/AMRPrivateUIKit.h.
Typecheck: scripts/mcui-typecheck.sh with no flags prints nothing (exit 0). With MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM MCUI_APPLE_INTERNAL: no errors in MCUINowPlayingViewController.swift (other files still have errors; not mine).

## What is now code

1. ContentViewController designated init `init(windowProperties:)` (gated MCUI_NEEDS_NPVM).
   - Source: the ContentViewController part of the function at 0x1ce1bf870 (stores windowProperties from x0 into cell 0x1e6368e20, stores isActive = false into cell 0x1e6368e28, nil into contentView/backdropView cells e30/e38, then super init(nibName: nil, bundle: nil) via objc_msgSendSuper2 with the UIViewController superclass, 0x1ce1bf914-0x1ce1bf930).
   - Also added `required init?(coder:)` = fatalError, matching ObjC initWithCoder: 0x1ce1bfae8 (assertion text).
   - Caveat: 0x1ce1bf870 ALSO stores the ExpandedViewController fields (lastSeenBounds, subscriptions, onCollapseBegan/Ended, lazy sheetGlass/companionGlassView) before the ContentViewController part. That looks like ExpandedViewController's init with the ContentViewController init inlined (the super call goes to UIViewController, which matches inlining). Its caller is at 0x1cdeecb90 (objc_allocWithZone on a class from 0x1cdeec13c, passes [vm+0xa8] as windowProperties). The class identity of that allocation is NOT proven.

2. CollapsedTabAccessoryViewController init `init(windowProperties:miniPlayerContainer:)` (gated MCUI_NEEDS_NPVM, inside the MCUI field block) + required init(coder:) = fatalError.
   - ADDRESS UNKNOWN. The ObjC list has only loadView 0x1ce1bde84 and .cxx_destruct. The designated init was not found in the disassembly. The parameter list is an inference from the fields (miniPlayerContainer stored from the argument at cell 0x1e6368d88; presentationViewModel weak = nil, left to default).
   - Depends on MiniPlayerContainer's initializer, which is UNREAD (0x1ce1be570 is only reportUnimplemented initWithFrame:).
   - ExpandedViewController has no own init in the Swift source; its address is 0x1ce1bf870 (see 1), not separately written here.

3. AnimationController designated init `init(nowPlayingVC:)` (ungated, inside the NPVM block).
   - Source: 0x1ce1ba7f4. Stores nowPlayingVC (cell 0x1e6368cc8) from the argument, completionBlocks = [] (cell 0x1e6368cd0, empty array singleton 0x1e0169448), isPrepared = false (cell 0x1e6368cd8), then super.init() via selector "init" on _UISheetAnimationController.
   - Caller: 0x1ce1ba788 (an NPVC method, Swift name UNKNOWN) does the metadata accessor 0x1ce1bca54 for NowPlayingViewController<Controller>.AnimationController and passes self as the argument.

4. AMRPrivateUIKit.h: added `- (void)_setViewDelegateContentOverlayInsetsAreClean:(BOOL)clean;` to the UIView (AMRPrivateBackground) category.

## Still unread (members declared as stubs, see below)

Stub members were added in NowPlayingViewController (inside MCUI_NEEDS_NPVM, next to isMiniPlayerInstalled). Each one calls preconditionFailure("UNREAD ...") if reached. They exist only so the code typechecks. isMiniPlayerInstalled therefore TRAPS if it runs. The NPVC file is not in the build target yet, so nothing ships.

- `unread_1ce1ba3cc() -> UInt8` : the j61 getter (asm $S/d-1ce1ba3cc.s, 242 lines) was NOT ported. Blockers: the 0x39-byte snapshot struct (Transitions file already refers to a missing type NowPlayingPresentationSnapshot), the Observation keypath reads, the window/view branch, and the call into 0x1cdf3f7f4. The byte it returns is read at +0x11 and compared with 0, 1, 4 (4 = trap 0x1ce1ba75c). The UInt8 return type is a placeholder for that byte only.
- `unread_1ce1b5df8() -> UIView` : the j31 getter (asm $S/d-1ce1b5df8.s). Read: it is a lazy getter. It checks an ivar cell 0x1e6368b90, and if empty it creates a GeometryTrackingView (objc_allocWithZone, closure stored in its cell +0xd78 from 0x1ce1c2b2c), then setUserInteractionEnabled(false), backgroundColor = clear, autoresizingMask = 0x12 (flexible width + height), stores it in the cell and returns it. Probably the field `geometryTrackingView` (field 10 in controller-fields), NOT PROVEN. Blocker: GeometryTrackingView's init(onGeometryChanged:) is UNREAD and its closure 0x1ce1c2b2c is unread. Transitions file calls this as `unread_1ce1b5df8().window`.
- `unread_1ce1ba13c(_ show: Bool)` : j55 show(_:), body partly read (commented in file). Callees 0x1cdee76c8, 0x1ce18b308, 0x1ce18b42c UNREAD.
- `unread_1ce1bc350()` : the closure body of prepare() animation block (0x1ce1bc350). Partly read (see comment in file). Helper 0x1ce1baa98 UNREAD.
- 0x1cdf3f7f4 : not made a member. A partial literal port already exists as a free function `port1cdf3f7f4(...)` in the file, with injected closures (UNREAD 0x1cdf40404, 0x1cdfda3dc, 0x1cdeacd2c). Not complete.

## Other unread names still referenced (not in my region, not touched)
unread_1ce1b57ec, unread_1ce18f6c8, unread_1ce1b9694 (used by animationEnded comment only), unreadField0xa8/0xb90, NowPlayingPresentationSnapshot (Transitions file).

## Address map for other helpers
- Main init 0x1cded4854 calls: 0x1cded5a74 (route observer init: MPAVRoutingController, Combine publishers, NOT a controller), 0x1cded7d00 (metadata accessor), 0x1cded617c (helper, takes accessibilityContrast), 0x1cdeec1e4 (helper, takes isAccessibilityCategory), 0x1cdff9710 (helper, takes stack address). None of these is a ContentViewController or AnimationController init.
- ObjC class names (for classmethods lookups): ContentViewController, CollapsedTabAccessoryViewController, ExpandedViewController, MiniPlayerContainer listed via a patched lister copy at scratchpad/w13-listcls.py (the original classmethods.py needs the image name as argv[1], and its class filter is exact match).

## C3

# Wave 13, helper C3: open/close steps file

## Typecheck (source edits only, no build)
- No switches: `scripts/mcui-typecheck.sh` prints nothing, exit 0.
- All switches (`MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM MCUI_APPLE_INTERNAL`): 3 errors, all in `MCUINowPlayingViewController.swift` (other helpers' region):
  - line ~112: `init(coder:)` required on the ContentViewController subclass
  - line ~144: CollapsedTabAccessoryViewController has no initializers
  - line ~573: `unread_1ce1ba13c` not a member of NowPlayingViewController
- Zero errors in `MCUINowPlayingViewController+Transitions.swift` and `MCUINowPlayingViewModel.swift`.
- `unread_1ce1b5df8` no longer errors (C2 has added it).

## What changed
1. `MCUINowPlayingViewController+Transitions.swift` (rewritten):
   - `BackdropView` nested class: `final class BackdropView: UIView {}`. Superclass read from class record 0x1ce24b0b4 (`So6UIViewC`). No members.
   - `collapseToMiniBar`: `backdropView!.unread_1ce18b42c()` is now `unread_1ce18b42c(backdropView!)` (BackdropView has no members, so the stub is a method on the controller taking the backdrop).
   - `unread_1ce1b57ec(_ incoming: ContentViewController)`: new port of 0x1ce1b57ec..0x1ce1b5a84 (end of its `retab`). Control flow is literal; see below for unresolved parts.
   - `nowPlayingPresentationState()`: reads `windowProperties` instead of `unreadField0xa8`; returns `NowPlayingPresentationSnapshot`.
   - `NowPlayingPresentationSnapshot`: 0x39-byte struct returned by 0x1ce1ba3cc (see findings).
   - Stubs (fatalError, named unread_<addr>): `unread_1cdf3f7f4`, `unread_1ce18b42c`, `unread_1ce1bdf84`, `unread_1ce1b57ec_vt78`, `unread_1ce1b57ec_vtA0`, `unreadField0x888`, `unreadField0xb90`, `WindowProperties.unreadSnapshot260`.
2. `MCUINowPlayingViewModel.swift`: added `Lifecycle.unread_1ce18f6c8(_ newValue:)` (only change in that file).
3. `MCUINowPlayingViewController.swift`: field 14 placeholder replaced by `var backdropView: BackdropView?` (init store 0x1cded4b6c). Nothing else touched.

## Findings
- Field 14 (backdropView, rel 0x80, slot 0x1e790e8a0 = 0x80): type BackdropView?. Class 0x1ce24b0b4, superclass UIView. Its own field list (subscriptions, materialBackgroundView, videoOverlayView, debugOverlay, highContrastBackground, gradientView, viewModel) is not ported.
- 0x1ce1b57ec (host self, incoming arg). Steps, in order:
  1. collapsed = collapsedVC (slot 0x1e790e898, force unwrap). If it has a parent: willMove(toParent: nil), removeFromParent().
  2. B = slot 0x1e790e888. If B non-nil: src = (incoming == B) ? expandedVC (slot 0x1e790e880) : B. If src non-nil: r = src.<vtable +0x78>(false); helper 0x1ce1bdf84(nil) on r; old = r.contentView (ContentViewController field, slot 0x1e6368e30), r.contentView = nil; r.<vtable +0xa0>(old).
  3. helper 0x1ce1bdf84(self.backdropView) on incoming.
  4. incoming.contentView = collapsed.view (old saved); incoming.<vtable +0xa0>(old).
  5. If slot 0x888 === incoming: incoming.addChild(collapsed); collapsed.didMove(toParent: incoming).
  6. incoming.<vtable +0x78>(true).
- UNRESOLVED in 0x1ce1b57ec:
  - Vtable slots +0x78 and +0xa0 of the controller classes: bodies not read, so they are stubs.
  - Helper 0x1ce1bdf84: it is the ContentViewController backdropView didSet-style helper (its body is in the controller file's comments; not ported here).
  - Slot 0x1e790e888: the field map (docs/mcui-notes/controller-fields.md) names it `subscriptions` (Set<AnyCancellable>), but this code nil-checks it and compares it with `==` as an object. This conflicts. Left as `unreadField0x888` (type ContentViewController?). Resolve by proving the slot's field name from the init (0x1cded4854 stores nil at this slot).
  - Argument type: the code writes incoming.contentView, so incoming must be a ContentViewController. The caller in the AnimationController cast goes through `NowPlayingViewController`, which is not a ContentViewController. That call is still the comment `// UNREAD 0x1ce1b57ec` in the controller file, so nothing is wired yet.
  - 0x1ce1b5aa0 (safe area freeze, "Handling fullscreen video change") is a separate function. Not ported.
- Lifecycle setter 0x1ce18f6c8 (`transitionPhase` setter with explicit value):
  - Reads old value (+0x10), registrar access on keypath, if old != new notifies objectWillChange (ObservableObject publisher send), stores new value, then calls 0x1ce18f328(old) (unread).
  - Port: `unread_1ce18f6c8` stores via the macro-generated `transitionPhase` setter; notify and 0x1ce18f328 are UNREAD.
- `.dark` in setSystemGlass is `UIUserInterfaceStyle.dark`, the value passed to `UITraitOverrides.userInterfaceStyle`. No error was reported for it.
- `NowPlayingPresentationSnapshot` (0x39 bytes, returned by 0x1ce1ba3cc):
  - Layout from the copy: +0x00 two Doubles (f00 width, f08 height, per the 0x1cdf3f7f4 writes), +0x10 8-byte tag word (byte +0x10 = 0, byte +0x11 = mode), +0x18, +0x20, +0x28, +0x30 Doubles, +0x38 byte.
  - Mode 5 (tag word & 0xff00 == 0x500) means "not measured": the getter then measures the view with 0x1cdf3f7f4.
  - Real Apple names unknown. The controller file has `Result1cdf3f7f4` with the same layout (not compiled there). Merge them later (one way to do each thing).
- `unreadField0xa8` is the view model's `windowProperties` (WindowProperties, field +0xa8). It already existed as a member; uses now call `windowProperties`.
- `unreadSnapshot260`: the copy reads windowProperties + slot 0x1e6362260 (a 0x39-byte struct). It is not in WindowProperties' field list (13 fields listed). Left as an UNREAD stub on WindowProperties (declared in the Transitions file).
- `unreadField0xb90`: slot 0x1e6368b90 on the controller (self), read as a non-optional UIView with no nil check. It is not in the field map. The init stores nil there (wave10 notes), which conflicts with non-optional. Left as an UNREAD stub.
- Slot-map conflict to fix in docs/mcui-notes/controller-fields.md: slot 0x1e790ea90 is used as nowPlayingController in 0x1ce1ba3cc (witness call on it), but the field map lists ea90 = 0x8 as uiHostingController.
- `unread_1cdf3f7f4(host, windowProperties) -> NowPlayingPresentationSnapshot` and `unread_1ce18b42c(backdrop)` are stubs in my file. Whoever ports those functions should replace the stubs.

## A1

# w13 A1 notes: MiniPlayerAccessoryView ForEach content

## What the content closure is
- 0x1ce13a7b8 (row function) passes the content closure to the ForEach creation thunk 0x1cdee8944 as a function pointer at call 0x1ce13b0b0: x2 = 0x1ce13d210 (signed with a PAC key; the closure address is 0x1ce13d000 + 0x210).
- 0x1ce13d210 is a thin closure, not the body. It reads four words from its context box (x20+0x10..0x28, the row's captures x2,x3,x4,x5), reads the element from the box at an offset computed from the element type's value witness table (flags low byte, alignment), calls the generic metadata accessor 0x1cdeee930 once, then tail-calls 0x1ce13b0d4 with: x0 = the closure's own first argument (passed through unchanged), x1 = element address, x2..x5 = the four captures, x8 = the indirect result buffer.
- 0x1ce13b0d4 is the real view body (910 lines, dumped to d-1ce13b0d4.s). This replaces the earlier wave12 statement that the content was only a call to 0x1cdee8944.

## What the body (0x1ce13b0d4) builds, from the call order
- Element copy: element is 18 bytes (two words at +0x0 and +0x8, a halfword at +0x10). The byte at +0x11 is compared with 0x81: when equal, the element is treated as nil (csel xzr). So the element is an optional-like value with a spare-bit nil.
- 0x1cdee2dac is called on the element with its metadata. It returns (x0, w1), stored at x19+0xf0 and w1 at +0xc. Meaning UNREAD.
- Helper calls not read: 0x1cdec5608, 0x1cdee709c, 0x1cdedf9bc, 0x1cdee2878, 0x1cdee0c74, 0x1cdee2d84 (called with a closure at 0x1ce13d2cc, signed; that closure is UNREAD), 0x1cdeeea4c, 0x1cdeef930, 0x1cdeefac4, 0x1cdee2dac.
- Type metadata: _ConditionalContent, PlainButtonStyle (0x1d0148d90), ModifiedContent, Group, ContentShapeKinds, DynamicTypeSize, Alignment.center, OpaqueType metadata.
- Modifier calls seen, in order (SwiftUI symbols):
  - View.modifier(_:) (0x1d014ba30), applied to the element view with a ModifiedContent type.
  - fixedSize(horizontal:vertical:) (0x1d014baf0): horizontal = (w8 == 0x8100 test result), vertical from w22 path.
  - frame(width:height:alignment:) (0x1d014b8f0) with alignment .center (0x1d014c730).
  - dynamicTypeSize(_:) (0x1d014b250), argument from global 0x1e0107000+0x4b8.
  - contentShape(_:_:eoFill:) with ContentShapeKinds.hoverEffect (0x1d016c6f0) (0x1d014b0a0).
  - contentShape(_:eoFill:) (0x1d014b090).
  - hoverEffect(_:isEnabled:) (0x1d014afa0) with AutomaticHoverEffect (0x1d0149be0) as the effect.
  - Two extra View-modifier witness calls at the end (0x1d0148ba0 chains) wrap the result.
- Button style: PlainButtonStyle witness (0x1ce1f9310) is passed in, so the item is wrapped as a Button with PlainButtonStyle, or the style is applied to a button value. Exact wrapping is UNREAD.
- The ForEach element is not the ID of the accessory item. The row function only passes the ID-producing closure data through. The identity lookup and per-ID branches (standard ID vs lookup, sizing square/idealWidth) are not in 0x1ce13b0d4 as direct comparisons. The only compare on the element is the 0x81 nil check. The per-ID switch must be in 0x1cdee2dac or 0x1cdee2d84, both UNREAD.

## What was written
- File: /Users/ab/Projects/AppleMusicReplica/AppleMusicReplica/Views/MCUI/MCUIMiniPlayerAccessoryItem.swift
- `extension MCUI { struct MiniPlayerAccessoryItem: View }`, gated `#if MCUI_NEEDS_MCUI` (same gate as the row layout in MCUINowPlayingView+MiniPlayerContent.swift).
- Init signature the row should call (A2 must call it from inside the same `#if MCUI_NEEDS_MCUI` gate):

      MCUI.MiniPlayerAccessoryItem(unread_element: UnsafeRawPointer, unread_x2: UInt, unread_x3: UInt, unread_x4: UInt, unread_x5: UInt)

- body is `fatalError("UNREAD 0x1ce13b0d4")`. No SwiftUI modifiers are emitted yet.

## Why it is not ported
- The element's Swift type is not decided (18-byte optional-like value, meaning of 0x1cdee2dac not read). Captures x2..x5 are generic metadata/witness words of the outer row, so no Swift types are known. They are stored as raw words under unread_ names.
- The modifier chain can be ported only after each helper above is read (type of the element view, the Button/PlainButtonStyle wrapper, the hover effect arguments, the fixedSize flags, the frame sizes). None of these arguments are decoded yet.
- Next reads: 0x1cdee2dac, 0x1cdee2d84, the closure at 0x1ce13d2cc, 0x1cdee2878, 0x1cdedf9bc.

## Gaps and what was not done
- Typecheck was NOT run. The system rule for this agent is no build or compile, so the lead must run scripts/mcui-typecheck.sh (no flags, then with MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM MCUI_APPLE_INTERNAL). The new file should parse and have no errors because the body is a single fatalError call, but this is unverified. The `fatalError` body under `some View` is the one construct to watch.
- The parent file's row (MCUINowPlayingView+MiniPlayerContent.swift, around line 739) still has the UNREAD line. Not edited (A2 owns it).
- The file is not committed.

## A2

# Wave 13 - A2 notes: mini bar accessory row body shell

File ported: AppleMusicReplica/Views/MCUI/MCUINowPlayingView+MiniPlayerContent.swift
(NowPlayingView.MiniPlayerAccessoryView, 0x1ce24863c, and NowPlayingMiniPlayerAccessoryLayout, 0x1ce24cc0c)

## What each assembly file really is

- 0x1cdec3734 (631 lines, read fully): the `body` getter of MiniPlayerAccessoryView (protocol witness 0x1cdedd858).
  - Prologue: saves the view's fields. Pulls out the `layout` closure and the other fields the body needs.
  - Calls 0x1cdee09d8 with self, which returns the flattened `values` array (layout evaluation, group handling, RTL reversal). This matches the `let values` line in Swift.
  - Builds type metadata only (ConditionalContent, Group, ModifiedContent, PlainButtonStyle, AutomaticHoverEffect, ForEach, HStack). This metadata is needed by the row content, not by the outer shell.
  - Creates HStack(alignment: itemAlignment, spacing: spacing) with a content closure. The closure's function pointer is 0x1ce13d200 and its context holds the captured `values` and types. Spacing is passed with its "not nil" flag, so it is a plain CGFloat value. HStack init is 0x1cdec3fec.
  - Applies `.frame(...)` with minWidth, idealWidth, minHeight and idealHeight nil, maxWidth and maxHeight = +infinity, alignment = frameAlignment (two words read from self). Call 0x1cdec4070.
  - Applies `.layoutPriority(-1)` (d0 = -1.0). Call 0x1cdec40c4.
  - One witness copy of the HStack value (0x1cdec4078) has no effect on the result.
- 0x1cdec4000 (not a function of its own): the tail of 0x1cdec3734, the part after the HStack init. It loads frameAlignment, makes the frame call, then the copy above. Contains no separate logic beyond that.
- 0x1cdec40b4 (not a function of its own): the last instructions of 0x1cdec3734: layoutPriority(-1) and the epilogue. Same content as the end of 0x1cdec4000.
- 0x1ce13a7b8 (586 lines total, only the first ~150 read): the ForEach content row builder. The thunk 0x1ce13d200 calls it. It builds the captured context, makes ConditionalContent values, uses a key path (0x1ce20f000+0xa08), and uses PlainButtonStyle and a hover effect. The per-item body is NOT ported (lines 150-586 unread).
- 0x1cdee8944: named in the task as SwiftUI's ForEach creation thunk. Not read by me, so this is unverified.

## What the Swift body now is

- `values` from layout(environment) (unchanged, from the previous wave).
- `HStack(alignment: itemAlignment, spacing: spacing) { ForEach(values, id: \.self) { id in EmptyView() // UNREAD 0x1ce13a7b8 } }`
- `.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: frameAlignment)`
- `.layoutPriority(-1)`

## Decisions and open points

- The ForEach id is `\.self`. Basis: NowPlayingMiniPlayerAccessoryID is Hashable, not Identifiable. The ForEach init itself (its key-path argument) is not in the body dump; only its metadata is. So the choice of `\.self` is inferred from the element type, not read from a call. Mark as inferred.
- The ForEach content is `EmptyView()` because helper A1's file MCUIMiniPlayerAccessoryItem.swift did not exist when I checked. Closure address to port: 0x1ce13a7b8 (called through thunk 0x1ce13d200).
- `accessoryModifier` and `defaultItemSize` are not used in the outer body. Any use is in the row builder (unread).
- The `id in` parameter is unused, which gives a warning, not an error.
- Explanations that were in comments in this region (bodytype notes, the MCUI_NEEDS_MCUI notes, the wave notes) were removed from the code, to comply with the bare-address-only rule. They are kept here.

## Typecheck

- `scripts/mcui-typecheck.sh` (no flags): exit 0, no output (run after another helper's edit settled; one earlier run failed with "MCUIMiniBarParts.swift was modified during the build", a race caused by another helper, not this file).
- `scripts/mcui-typecheck.sh MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM MCUI_APPLE_INTERNAL`: exit 1, 18 error lines in other files (MCUINowPlayingViewController+Transitions.swift and others). Zero errors in MiniPlayerContent or in the accessory view/layout code. Output saved at /private/tmp/claude-503/-Users-ab/df4e5c52-b11e-475a-bcb5-dcd38488dc47/scratchpad/w13-A2-flags.txt

## Still unread

- 0x1ce13a7b8 lines 150-586 (the per-item content, standard/lookup branches, sizing, modifiers).
- 0x1cdee8944 (not read by me).
- 0x1cdee09d8 (only used as the `values` source; not re-read in this wave).

## M1

# w13 M1: Marquee helper types (MCUIMarqueeParts.swift)

## Ported (ungated, in MCUIMarqueeParts.swift)
- BadgeConfiguration (0x1ce249388): fields placement (Placement), display (Display), in that order. Memberwise init assumed, not read.
- BadgeConfiguration.Placement (0x1ce2495a4): cases appended, embedded. Hashable and == (0x1cdece1c0 byte compare) are the synthesized ones; hash thunks 0x1cdef322c / 0x1cdf21234 / 0x1cdef3230 not read in full.
- BadgeConfiguration.Display (0x1ce249588): badges: [MCUI.NPVM.TrailingBadge], foregroundColor: Color?, font: Font?. Memberwise init assumed.
  - UNREAD: the validation init at 0x1ce14e43c (function start; full dump in scratchpad m1/full-1ce14e43c.s). It logs "Initialized BadgeConfiguration.Display with an empty badge list; this configuration is unsupported." (error type) when the value at self+0x10 is zero. The meaning of +0x10 and what it does after the log (the log path is skipped if non-zero) is not confirmed, so the init is NOT ported.
- __Key_marqueeCanExtendContentBeyondFrame (0x1ce249364): defaultValue = true (0x1cdeef33c stores byte 1). _valuesEqual is the default Bool one (0x1cdec8190, generic EnvironmentKey equality).
- EnvironmentValues.marqueeCanExtendContentBeyondFrame: getter/setter are the subscript form. Its keypath getter is not in kp-all.txt, so not read.

## Ported but gated (MCUI_UNREAD, parse-only)
- __Key_badge (0x1ce249450): defaultValue 0x1ce02138c writes 32 zero bytes. Whether that is nil for Optional<BadgeConfiguration> is NOT confirmed. Left as unread_1ce02138c().
- EnvironmentValues.badge: getter 0x1cdec7324 reads self[key] where key is type metadata from global 0x1ee6b5af8 (keypath kp-all line 161). Setter not read.
- __Key_marqueeBoundsRestrictedEdges (0x1ce2493ac): defaultValue 0x1cdeef354 loads a pointer from global 0x1e0169458 (not identified; probably an empty Set singleton, NOT confirmed). valuesEqual 0x1ce14b954 is a wrapper of the SwiftUI default for a Set value. Left as unread_1cdeef354().
- __Key_marqueeFeathering (0x1ce24942c): defaultValue 0x1cdeef364 loads a pointer from global 0x1e0169450 (not identified; probably an empty Dictionary singleton, NOT confirmed). Left as unread_1cdeef364().

## Not ported (no code yet, all UNREAD)
- ContentWithBadge (descriptor 0x1ce249314): field `_badge: Environment<Optional<BadgeConfiguration>>` and `content`. Its generic parameter list is not decoded (the bodytype in MCUIMiniBarParts uses ContentWithBadge<A, A>, which is an assumption from that file). body witness 0x1ce143c38 is a thunk to 0x1ce143558 (72 lines, read). That body builds HStack(alignment: .center, spacing: nil) with a TupleContent of 2 elements. Element 0 is the content value (self+0x10..0x30). Element 1 is a type from 0x1cdeb0ba8 with a generic argument from the global at 0x1e790c000+0xe40. The second element and the badge view (BadgeView 0x1ce2494fc, not read) are not decoded. The `_badge` field offset is not confirmed (the read is at self+0x28).
- ShownWhenAppeared (descriptor 0x1ce24d6f4): fields content: A, placeholder (opaque/generic, the render '<?q> <_>' is not resolved), __isPresented: LazyState<Bool>. body witness 0x1ce1de6e8 is a thunk to 0x1ce1de0a4 (283 lines, NOT read).
- MarqueeingContent (descriptor 0x1ce2492ac): fields content: A, configuration: MarqueeConfiguration, _animationDuration: Binding<Double>, _badge, _boundsRestrictedEdges, _feathering. body witness 0x1ce145c64 is a thunk to 0x1ce143ec8 (584 lines, NOT read). Its appear log uses MarqueeingContent in string 0x1ce277000+0x3f0 (site 0x1ce150f44).
- BadgeConfiguration.Display validation init (see above).
- BadgeView (0x1ce2494fc) and CoordinatedMarquees (0x1ce2493d0, references from 0x1ce14e61c): not read.
- Marquee env keys: all four are now named (__Key_badge, __Key_marqueeBoundsRestrictedEdges, __Key_marqueeCanExtendContentBeyondFrame, __Key_marqueeFeathering). Only CanExtend is ungated. Keypath for _canExtendContentPastFrame: the Marquee field is listed as _canExtendContentPastFrame in MCUIMiniBarParts; the key type is __Key_marqueeCanExtendContentBeyondFrame. The naming mismatch is not resolved by reading code.

## Dumps (scratchpad m1/)
- d-1ce143558.s (ContentWithBadge body), d-1ce143ec8.s (MarqueeingContent body, not read), d-1ce1de0a4.s (ShownWhenAppeared body, not read), d-1cdec7324.s and d-1cdec72fc.s (badge keypath), d-1ce14b954.s / d-1ce14b8f0.s (key valuesEqual wrappers), d-1cdeef33c.s / d-1cdeef354.s / d-1cdeef364.s / d-1ce02138c.s (key defaults), full-1ce14e43c.s (Display init).
- Reference scan: scratchpad m1/xref.py (adrp+add to descriptor address in mcui27-annotated.s). Hits for the 0x1ce249300-0x1ce249400 range: 0x1ce14e6e4 -> ContentWithBadge descriptor 0x1ce249314, and 0x1ce14e61c -> CoordinatedMarquees 0x1ce2493d0. BadgeConfiguration itself has no direct adrp+add hit.

## Checks
- scripts/mcui-typecheck.sh (no flags): exit 0 (after retries; early runs failed only with "modified during the build" from other helpers' edits).
- Flagged run (MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM MCUI_APPLE_INTERNAL): 2 errors, both in MCUINowPlayingViewController.swift (not my file). 0 in MCUIMarqueeParts.swift.

## M2

# w13 M2 notes: Marquee (MCUIMiniBarParts.swift)

## Code state
- Old pseudo body (file-scope, MCUI_UNREAD) replaced by `extension MCUI.Marquee: View where Content: View` with `body` = `ViewThatFits(in: .horizontal)` around one call `unread_1ce14e750(self)`. Gated under MCUI_UNREAD. Not compiled with gate off.
- Struct `Marquee<Content>` unchanged (fields still content, isActive, configuration, legacyFeathering). Env fields and __animationDuration not added.
- No init written. Memberwise init is still the only one.

## Body 0x1ce141d4c (223 lines, read in full)
- ViewThatFits(in: .horizontal). Axis getter 0x1d014a730 (Axis.Set.horizontal).
- Builds T1 via 0x1ce14e768 (UNREAD), M1 = ModifiedContent<T1, P>, M2 = ModifiedContent<M1, Q>; P/Q are metadata accessed via GOT (P at 0x1e0107000+0x3a0, Q at 0x1e0109000+0x888). Names not confirmed by symbol.
- Tb via 0x1ce14e780 (UNREAD). X via 0x1ce1ddd48 (UNREAD) on pack [M3, M4]. Result TupleContent<pack{M2, Optional<X>}>.
- Closure 0x1ce14e750 (UNREAD; forwards to 0x1ce150f0c, then contents 0x1ce1420c0) builds the tuple. Passed to ViewThatFits.init(in:content:) 0x1d01483a0.
- Still missing in Swift: T1, Tb, X, P, Q, R1..R3 types and the closure.

## Init 0x1ce140ff0 (104 lines, read in full)
- Is the Marquee init (sret x8). Takes flattened MarqueeConfiguration fields plus isActive (w5). Writes:
  - +0x24 isActive (from w5)
  - +0x28 configuration block: spacing (d10) @0, rate (d9) @8, delay (d8) @0x10, isAnimating (w27) @0x18, preferredFrameRateRange min/max (x26) @0x1c, preferred (w25) @0x24, optional tag (w19) @0x28, loggingContext (x24,x23) @0x30. Same layout as MarqueeConfiguration in the file.
  - +0x2c: a lazy state initialized via UNREAD 0x1ce1418e4 (__animationDuration, not confirmed).
  - +0x30, +0x34, +0x38, +0x3c: four env keypaths (0x1ce210260, 0x1ce210288, 0x1ce1002b0, 0x1ce210210) via swift_getKeyPath, with a flag byte each. Keypath names unknown: these are the _boundsRestrictedEdges, _badge, _canExtendContentPastFrame, _feathering env wrappers, mapped by order only (not confirmed).
  - +0x40: legacyFeathering = nil (flag 1).
- Not ported: the Swift init is not written. Field offsets and keypath targets are not named.

## Contents 0x1ce1420c0 (662 lines)
- Lines 1-300: read in wave 12 (see wave12.md). Lines 301-662 read now.
- Flow: reads Marquee fields (+0x30, +0x34, +0x3c, +0x24) through UNREAD helpers: 0x1ce001be8, 0x1ce140f20, 0x1cdedae08, 0x1ce001db4, 0x1ce001fa8, 0x1ce095de4, 0x1cdec023c, 0x1cdec7280, 0x1cdebcc50, 0x1cdeb0ba8.
- Padding length: 8.0 default; 0.0 or -8.0 by branch; a table value when the array count is non-zero (table not read).
- Calls SwiftUI padding(_:_:) (0x1d014ba00) with edge trailing (0x1d014a7c0) and a length.
- Builds an onAppear closure (0x1ce150ed0; logs "Marquee did appear as RegularContent", via log helper 0x1ce14305c).
- Not ported. Key helpers UNREAD.

## Log helper 0x1ce14305c (140 lines, read)
- os.Logger log helper. Takes (format string, context string, args). Checks os_log_type_enabled for info. Builds a 12-byte record (Float at +0, String-ish at +4 via 0x1cdebcb1c). Calls __os_log_impl with info type and format string at 0x1cdeaa000. Uses a Logger static at 0x1e790d000+0x200 (swift_once). Not ported.

## Still unread
- 0x1ce14e768, 0x1ce14e780, 0x1ce1ddd48, 0x1ce14e750, 0x1ce150f0c, 0x1ce1420c0 callers, 0x1ce1418e4, all listed UNREAD helpers above, the closure 0x1ce150ed0 body.
- Env keypath names (0x1ce210260/288/2b0/210).
- M1 types ContentWithBadge, MarqueeingContent, ShownWhenAppeared, BadgeConfiguration: not in repo at the time of the read (MCUIMarqueeParts.swift absent).

## Typecheck (last run)
- No-flag run: exit 0, no output.
- Flagged run (MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM MCUI_APPLE_INTERNAL): 6 errors, all in other owners' files (MCUINowPlayingViewController+Transitions.swift etc.); none in MCUIMiniBarParts.swift. Output: $S/w13-M2-flagged.txt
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

## w14 K2 (source edits, no build)
- j61 0x1ce1ba3cc is ported as nowPlayingPresentationState() -> NPVM.DeviceMetrics (the 0x39-byte struct is DeviceMetrics?; keypath root WindowProperties leaf DeviceMetrics?). Fallback needs j31 (0x1ce1b5df8, still UNREAD).
- j64 isMiniPlayerInstalled uses it: layout nil traps, compact/compactLandscape reads presentation, else false.
- port1cdf3f7f4 (0x1cdf3f7f4) fully ported; its helpers 0x1cdf40404, 0x1cdfda3dc, 0x1cdeacd2c and __UIEnhancedLandscapeEnabled are unread_ stubs.
- Full list of what is still unread: $S/notes-w14-K2.md (scratchpad).

## K4 (wave 14): collapse end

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
