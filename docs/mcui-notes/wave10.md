# Wave 10 notes (Nov 18 2026)

Targets from the Stage 1 column: controller setup (A-D = 0x1cded4854 in 4 ranges), presentation-state helper (E 0x1ce1ba3cc), collapse to mini bar (F 0x1ce1b9694, J second half), play/pause icon (G 0x1cdec7cd8 + 0x1ce0ec1b8, H 0x1cdef1934 + 0x1ce0eb650), artwork corner style (I 0x1ce0a93e4).
Ports: MCUINowPlayingViewController.swift, MCUICAPackageView.swift, MCUIArtwork.swift, `#if MCUI_UNREAD` blocks at the end.


## A

# Range 1 of 4 notes (0x1cded4854 to 0x1cded4c74)

Scope: all 264 instructions in the range were read. The range ends one instruction before 0x1cded4c74, so the call at 0x1cded4c74 belongs to range 2.

## Register roles
- x20 is self on entry. It stays self until 0x1cded4ae0, where it becomes the helper object. Stores before that use x20 as self; later stores use x21 (self, copied at 0x1cded4878).
- x24 is the nowPlayingController argument.
- x19 is self's class pointer (isa), loaded at 0x1cded4890.
- x22 is a pointer-auth mask loaded from a global at 0x1e0169000+0x4c8.

## Stored properties (offset read from a slot at the listed page address)
Slot values are not decoded to names. The slot address is the only identity I have.
- slot 0x1e790e898: set to nil (0x1cded4a94)
- slot 0x1e790e880: set to nil (0x1cded4aa0)
- slot 0x1e790e888: set to nil (0x1cded4aac)
- slot 0x1e790e7d0: set to a pointer loaded from global 0x1e0169458 (0x1cded4ac0). The pointer's meaning is not decoded.
- slot 0x1e790e7d8: set to the helper object created at 0x1cded4adc and initialized at 0x1cded4ae4 (0x1cded4ae8)
- slot 0x1e790e790: set to nil (0x1cded4af4)
- slot 0x1e790e788: weak reference, set to nil. Its second 8-byte word is also zeroed first (0x1cded4b04, then weak init at 0x1cded4b0c)
- slot 0x1e790e7c0: set to nil (0x1cded4b18)
- slot 0x1e790ea88: weak reference, set to nil (0x1cded4b2c)
- slot 0x1e6368b90 (different page): set to nil (0x1cded4b38)
- slot 0x1e6368b98 (different page): 16-bit value 2 (0x1cded4b48)
- slot 0x1e790e7b0: set to nil (0x1cded4b54)
- slot 0x1e790e7b8: set to nil (0x1cded4b60)
- slot 0x1e790e8a0: set to nil (0x1cded4b6c)
- slot 0x1e790e7c8: set to nil (0x1cded4b78)
- slot 0x1e790eaa0: set to nil (0x1cded4b84)
- slot 0x1e790e7a8: set to nil (0x1cded4b90)
- slot 0x1e790e7a0: 40 bytes zeroed (two 16-byte stores at 0x1cded4ba4 and one 8-byte store at 0x1cded4ba8)
- slot 0x1e790ea90: set to nowPlayingController (0x1cded4bb4)

Property names are not known from this range. Naming them needs the class's field table, which is outside this range.

## Objects created
- Helper object: class metadata comes from the call at 0x1cded4ad0 (UNREAD). Its size is read from metadata +0x30 and its alignment mask from metadata +0x34 (0x1cded4ad4, 0x1cded4ad8). swift_allocObject is called at 0x1cded4adc. Its init is the call at 0x1cded4ae4 (UNREAD). The result goes to slot 0x1e790e7d8.
- NSNotificationCenter.Publisher metadata: accessor called with 0 at 0x1cded48a4 (symbol `$sSo20NSNotificationCenterC10FoundationE9PublisherVMa`). Its value buffer is only allocated on the stack and spilled. Nothing in this range uses it.
- Stack buffers: three stack allocations are made, sized from metadata. Their values are only spilled here.

## Superclass init
- Superclass metadata comes from the call at 0x1cded4be8 (UNREAD). Its arguments are two generic words read from self's class metadata at +0x50 and +0x58 (0x1cded4bc8, 0x1cded4bdc).
- The objc super struct is {receiver: self, superclass: result of 0x1cded4be8} (0x1cded4bf0).
- Selector is `initWithNibName:bundle:` (0x1cded4bf8). Nib and bundle are nil.
- super.init(nibName: nil, bundle: nil) is the objc_msgSendSuper2 call at 0x1cded4c14.

## After super.init
- A witness function is read from generic word +0x28 (0x1cded4c1c).
- The witness is called at 0x1cded4c40 (UNREAD). Its arguments are the two generic words.
- The result's field at +0x50 is read and called closureContext (0x1cded4c54).
- A code address 0x1ee6b9720 is stored at closureContext +0x20 (0x1cded4c68).
- The next two register setups are closureContext +0x18 (x0) and self (x1), at 0x1cded4c6c and 0x1cded4c70. The call that uses them is at 0x1cded4c74, in range 2.

## Skipped as plumbing (not ported)
- Prologue and epilogue saves, pointer-auth instructions (pacibsp, autda, xpacd, blraa, brk checks), and stack-pointer arithmetic for stack buffers.
- Retain and release calls: swift_getObjectType is kept; swift_unknownObjectRetain at 0x1cded4c00, objc_retain_x0 at 0x1cded4c24, swift_retain_x20 at 0x1cded4c58, swift_release_x21 at 0x1cded4c5c are skipped.
- Spills to the frame.
- Calls to the metadata accessor 0x1cded7d00 are kept as UNREAD.

## UNREAD calls (7)
- 0x1cded4930: generic metadata accessor, args are two symbol addresses (0x1e7913000+0x5d0, 0x1ce20c000+0xbe0). Result spilled only.
- 0x1cded49bc: same accessor family, args 0x1e7913000+0x7b0 and 0x1ce1f3000+0x9d0. Result spilled only.
- 0x1cded4a0c: same accessor family, args 0x1e790d000+0x1a0 and 0x1ce217000+0xda0. Result spilled only.
- 0x1cded4ad0: class metadata accessor, arg 0. Its result is the helper class metadata.
- 0x1cded4ae4: init of the helper object. Its result goes to slot 0x1e790e7d8.
- 0x1cded4be8: superclass metadata getter, args are the two generic words.
- 0x1cded4c40: witness call through generic word +0x28, args are the two generic words. Its result is the witness result.

## Open questions
- Names of the helper class and of the properties.
- What the pointer from global 0x1e0169458 is.
- What the three 0x1cded4930/49bc/4a0c accessors produce, and where those values go in range 2.
- What 0x1ee6b9720 is (a function pointer for the subscriber closure).

## B

# Range 2 notes (0x1cded4c74..0x1cded5098), NowPlayingViewController init

## Status
- All instructions in the range were read (the input listing covers 0x1cded4c74 to 0x1cded5094).
- UNREAD lines in the Swift port: 0. Callees below were NOT read.
- Skipped on purpose (plumbing): objc/swift retain and release calls, register-to-register moves, and spill stores into the x29-relative frame. Spill values are named where the reload is seen.

## Self
- At entry x19 is retained (objc_retain_x19 at 0x1cded4c78) and the result is kept in x27. So self = x27 for the rest of the range. Notes said x20/x19; in this range self is x27, not x20.
- Self is stored weakly into two boxes (see below). Self is never stored directly into a property in this range.

## Stored properties written in this range
- self + offset read from memory at 0x1e790e000+0x7d0 (the actual offset is loaded at runtime, not known here): `cancellables` set. The AnyCancellable from the first sink is stored into it at 0x1cded4ddc, wrapped in beginAccess (kind 0x21, modify) at 0x1cded4dd4 and endAccess at 0x1cded4de4.
- No other stores into self fields in this range.

## Objects created (swift_allocObject) in this range
1. Box A at 0x1cded4cdc: metadata 0x1ee6b9000+0xba0, size 0x18, align 7. Field +0x10 is a weak reference to self (unknownObjectWeakInit at 0x1cded4cf4). Used as a back-pointer for closure ctx 1 and ctx 2.
2. Closure context 1 at 0x1cded4d08: metadata 0x1ee6b9000+0xee8, size 0x30. Fields: +0x10 = carried x22 (value from range 1), +0x18 = carried x26, +0x20 = box A, +0x28 = carried x24.
3. Box B at 0x1cded4fc0: same metadata as box A. Field +0x10 is a weak reference to self (unknownObjectWeakInit at 0x1cded4fd8).
4. Closure context 2 at 0x1cded4fec: metadata 0x1ee6b9000+0xf10, size 0x28. Fields: +0x10 = carried x22, +0x18 = carried x26, +0x20 = box B.
5. Closure context 3 at 0x1cded5010: metadata 0x1ee6b9000+0xf38, size 0x20. Fields: +0x10 = signed function pointer 0x1ce1c2000+0xb84 (pacia key 0xf73), +0x18 = closure context 2. This is the receive closure for the second sink.

## Closures and subscriptions set up
- Closure fn 1 = 0x1ce1c2000+0xb78 (signed, key 0x489d), context = closure context 1. Used in the first sink.
- Closure fn 2 = 0x1ce1c2000+0xb90 (signed, key 0x489d), context = closure context 3. Used in the second sink.
- Closure fn 3 = 0x1ce1c2000+0xb84 (signed, key 0xf73), stored in closure context 3 (see above).
- First subscription (0x1cded4da0): Combine `Publisher.sink(receiveValue:)` (symbol `$s7Combine9PublisherPAAs5NeverO7FailureRtzrlE4sink12receiveValueAA14AnyCancellableCy6OutputQzc_tF`). The publisher value is the object read from the first call's result at +0xb8 (carried in the indirect self slot). Result is an AnyCancellable, stored into `cancellables` at 0x1cded4ddc through `AnyCancellable.store(in:)` (symbol `$s7Combine14AnyCancellableC5store2inyShyACGz_tF`).
- Second subscription (0x1cded508c): another `sink(receiveValue:)`. Its publisher is the result of `receive(on:)` (see below), passed by its indirect address (x28). Its result (AnyCancellable) is left in x20 at the end of the range. NOT stored into `cancellables` in this range. Expect the store in the next range.
- Observation: at 0x1cded4e80 the code calls ObservationRegistrar.access (symbol `$s11Observation0A9RegistrarV6access_7keyPathyx_s03KeyE0Cyxq_GtAA10ObservableRzr0_lF`) for a key path made at 0x1cded4e28 (swift_getKeyPath, pattern 0x1ce217000+0xdb0). The observed object is the object at +0x78 of the result of the method call at 0x1cded4e0c. The value at +0x50 of that object is read into a local (observedValue).
- Scheduler: `receive(on:options:)` at 0x1cded4f8c (symbol `$s7Combine9PublisherPAAE7receive2on7optionsAA10PublishersO9ReceiveOnVy_xqd__Gqd___16SchedulerOptionsQyd__SgtAA0I0Rd__lF`). Scheduler = `DispatchQueue.main` (getter at 0x1cded4eb8, symbol `$sSo17OS_dispatch_queueC8DispatchE4mainABvgZ`). The options type is `DispatchQueue.SchedulerOptions` (metadata accessor at 0x1cded4ec8, symbol `...SchedulerOptionsVMa`). Its value is built at 0x1cded4f14 with a call through a slot at +0x38 (uncertain: looks like a value-witness slot, not verified).
- Publisher type comparisons: none.

## Calls in this range
Calls with a read callee body are NOT in this list (none were read). Each callee below is unread.
- 0x1cded4c80 call to 0x1cdf5b094: args x0 = retained self. Unread.
- 0x1cded4cac: indirect method call through x25 (signed, discriminator from x28 with 0x3906). Args x0 = carried x22, x1 = carried x26. Returns an object. Unread.
- 0x1cded4d48 call to 0x1cdeb0b54: args x0 = metadata descriptor 0x1e790d000+0xe0, x1 = 0x1ce215000+0xb80. Returns publisher metadata. Unread.
- 0x1cded4d78 call to 0x1cdebcc50: args x0 = descriptor 0x1e790d000+0xf0, x1 = publisher metadata, x2 = 0x1ce215000+0xb80, x3 = GOT pointer 0x1e00e4000+0x188 (signed). Returns a witness table. Unread.
- 0x1cded4e0c: indirect method call through x28 (same method pointer as 0x1cded4cac). Args x0 = carried x22, x1 = carried x26. Unread.
- 0x1cded4e28 swift_getKeyPath: pattern 0x1ce217000+0xdb0. Unread (system function).
- 0x1cded4e70 call to 0x1cdeb0dfc: args x0 = descriptor 0x1e7910000+0xa00, x1 = signed 0x1cdeb1000+0x300 (key 0x38ce), x2 = signed 0x1ce1fa000+0x960 (key 0xc6eb). Returns metadata. Unread.
- 0x1cded4e80 ObservationRegistrar.access: see above. Unread.
- 0x1cded4eac call to 0x1cdead640: args x0 = 0, x1 = 0x1e7913000+0x790, x2 = 0x1e016a000+0xce0. Returns scheduler metadata. Unread.
- 0x1cded4eb8 DispatchQueue.main getter. Unread (system function).
- 0x1cded4ec8 SchedulerOptions metadata accessor (0x1d014d270). Unread (system function).
- 0x1cded4f14 indirect call through the metadata slot at +0x38. Args x0 = carried x24, w1 = 1, w2 = 1. Unread; the callee is not identified.
- 0x1cded4f30 call to 0x1cdeb0b54: args x0 = 0x1e790d000+0xc0, x1 = 0x1ce1fa000+0xb28. Returns metadata. Unread.
- 0x1cded4f4c call to 0x1cdebcc50: args x0 = 0x1e790d000+0xc8, x1 = 0x1e790d000+0xc0, x2 = 0x1ce1fa000+0xb28, x3 = GOT pointer (x19). Returns a witness. Unread.
- 0x1cded4f54 call to 0x1cded7d94 (same class area, not in this range): no args. Result is stored into a spill slot and used as the options value of receive(on:). Unread.
- 0x1cded4f8c receive(on:options:): args x0 = address of the DispatchQueue.main spill, x1 = carried x24, x2 = scheduler type metadata (0x1cded4f30 result), x3 = scheduler metadata (0x1cded4eac result), x4 = receive-on witness (0x1cded4f4c result), x5 = 0x1cded7d94 result, indirect result x8 = x28 (value loaded from a spill slot not written in this range). Unread.
- 0x1cded4f90 call to 0x1cdebd834: args x0 = carried x24, x1 = 0x1e7913000+0x7b0, x2 = 0x1ce1f3000+0x9d0. Unread.
- 0x1cded5040 GOT pointer 0x1e00e4000+0xc8 (signed). Read as a pointer load, not a call.
- 0x1cded5058 call to 0x1cdebcc50: args x0 = 0x1e790d000+0x1b0, x1 = 0x1e790d000+0x1a0, x2 = 0x1ce217000+0xda0, x3 = GOT pointer (0xc8). Returns a witness. Unread.
- 0x1cded508c sink (second): see above. Unread.
- 0x1cded4d88 / 0x1cded5070: pacia-signed function pointers, not calls.

## Open items / things I could not confirm
- The `indirectSelf` argument for the first sink is the value at +0xb8 of the first call's result (stored in a spill slot at 0x1cded4cc8, then read at 0x1cded4da0 via x20). I did not verify the exact calling convention for the publisher argument.
- The second sink's selfType is loaded from a spill slot at x29-0x170 that is not written in range 2. Its origin is in range 1 or earlier. Unverified.
- The value of x28 used as the receive(on:) indirect result address is loaded from a spill slot at x29-0x178, also not written in range 2. Unverified.
- Carried-in registers at range start (x22, x23, x24, x26, x0, x1) come from range 1. Their meaning is not confirmed here.
- The weak assign at 0x1cded4c74 (before the range's first Swift call) stores into a slot passed in from range 1. Target not identified.
- `super.init(nibName:bundle:)` is NOT in this range (it is in range 3 or 4, not checked).
- No Tasks are created in this range.
- The `cancellable2` result is not stored in this range.

## C

# Range 3 notes (0x1cded5098..0x1cded54bc), NowPlayingViewController init

## Registers
- x28 looks like self. It is the receiver for the first method call (0x1cded50a4, x0=x28) and is copied to x20 as the Swift self register before the sink calls (0x1cded52c8, 0x1cded5498).
- x20 is also used as scratch for return values, so do not read it as self.
- x22 is overwritten at 0x1cded5118 with the value from stack slot x29-0x58, and at 0x1cded5124 it serves as the indirect return address for the publisher call.
- x27 holds the NSNotificationCenter class (0x1cded50f4), then is set to slot x29-0xe8 usage later (0x1cded5468).
- x24 is an incoming value used as the weak target (0x1cded5248) and as an argument to the sink calls.
- x19 is passed as an argument at 0x1cded5290.

## Stored properties / stack slots touched
- Slot x29-0x20 (x21 after load): the Combine cancellable set. Accessed with swift_beginAccess (flags 0x21, exclusive modify) and swift_endAccess around each AnyCancellable.store(in:) call (0x1cded50d8, 0x1cded5320). Offset of the property inside self: unknown (not read).
- Slot x29-0x68: result of the call to 0x1cdeb0dfc (0x1cded51a8), later reused as a method argument (0x1cded53cc).
- Slot x29-0x90: exclusivity access buffer, not a property.
- Slot x29-0x88: holds DispatchQueue.main (set at 0x1cded512c, 0x1cded5364).
- Slot x29-0xe0: receiver for the receive(on:) step, used at 0x1cded5144 and 0x1cded537c.
- Slot x29-0xd8 and x29-0xd0: method-table pointers (witness tables) loaded for blraa calls (0x1cded5200, 0x1cded52d8).
- Slot x29-0xf0, x29-0xe8: values passed to the second half of each pipeline (0x1cded51cc, 0x1cded546c).
- Slots x29-0x30, x29-0x48, x29-0x78, x29-0x80, x29-0x70: intermediate values (publisher / sink results). Not named.

## Objects created (swift_allocObject, 0x1d013fa40)
1. Metadata 0x1ee6b9000+0xba0, size 0x18: a weak box. It stores x24 weakly at offset 0x10 via swift_unknownObjectWeakInit (0x1cded5248). Created at 0x1cded523c. Second one at 0x1cded542c, weak target = slot x29-0x38.
2. Metadata 0x1ee6b9000+0xf60, size 0x28: a closure context. It holds x23 and x26 at offsets 0x10 and 0x18, and the weak box at offset 0x20. Created at 0x1cded5260. Second one (metadata 0x1ee6b9000+0xf88) at 0x1cded5460 holds slot x29-0xe8 and x27 at 0x10/0x18 and the weak box at 0x20.

## Closures set up
- Sink closure 1: function 0x1ce1c2000+0xbbc (pointer-signed, key 0x489d), context = object 2 above. Used in the sink at 0x1cded52cc.
- Sink closure 2: function 0x1ce1c2000+0xbc8 (signed, key 0x489d), context = second object 2. Used in the sink at 0x1cded5498.
- Both closures capture the same weak box pattern: self is weak, so the subscription does not keep self alive.
- The two closures are not named. Their bodies are not read.

## Subscriptions / publishers (all Combine)
1. NotificationCenter.default.publisher(for: <global name A at 0x1e0160000+0xdd0>, object: nil) (0x1cded5124). Then receive(on: DispatchQueue.main, options: nil) (0x1d0147640). Then sink with closure 1, result AnyCancellable, which is stored in the cancellable set (0x1cded52d0 to 0x1cded5320).
2. NotificationCenter.default.publisher(for: <global name B at 0x1e0160000+0xdd8>, object: nil) (0x1cded5358). Same receive(on: main) step (0x1cded53d0 region). Sink with closure 2, result AnyCancellable, stored in the same cancellable set (0x1cded54a0 onward).
- Global name A is at data slot 0x1e0160000+0xdd0 and global name B at +0xdd8. The strings are not read.

## Calls (not read; address and what the disassembly shows)
- 0x1cdeb0dfc: called at 0x1cded51a8. Args: x0 = metadata 0x1e7913000+0x490, x1 = pointer loaded from 0x1e00f2000+0xba0 (signed, key 0x38ce), x2 = pointer from 0x1e00f2000+0xb98 (signed, key 0xc6eb). Result in x0, saved to slot x29-0x68. Unread.
- 0x1cdebd834: called at 0x1cded51fc and 0x1cded53f4. x0 = receiver (x26), x1 = 0x1e7913000+0x7b0, x2 = 0x1ce1f3000+0x9d0. Unread.
- 0x1cdebcc50: called at 0x1cded5294 and 0x1cded5486. x0 = 0x1e7913000+0x5e0, x1 = 0x1e7913000+0x5d0, x2 = 0x1ce20c000+0xbe0, x3 = x19 (first call) or slot x29-0x78. Returns a value stored at slot x29-0x78 / x29-0x70. Unread.
- Witness calls via blraa (signed method at offset 8 of an object in slot x29-0xd8 / x29-0xd0 / x29-0x28 / x29-0x10): at 0x1cded50b4, 0x1cded5174, 0x1cded5224, 0x1cded52fc, 0x1cded53ac, 0x1cded5414, 0x1cded54b8 region. Their targets are not read.
- Called library functions (named by their symbols in the .s):
  - Combine.Publisher.receive(on:options:) at 0x1d0147640
  - Combine.Publisher.sink(receiveValue:) at 0x1d0147670
  - AnyCancellable.store(in:) at 0x1d01474f0
  - NotificationCenter.publisher(for:object:) at 0x1d014d3a0
  - NSNotificationCenter.defaultCenter msgSend at 0x1d001b460
  - DispatchQueue.main getter at 0x1d013e170
  - swift_beginAccess / swift_endAccess at 0x1d013faa0 / 0x1d013fc90
  - swift_allocObject at 0x1d013fa40
  - swift_unknownObjectWeakInit at 0x1d0140250
- Retain, release, and autorelease calls were skipped as plumbing.

## Not done
- The file's last line is malformed. It reads `UNREAD 0x1cded54bc` with no `//` marker, so it will not parse. It should be `// UNREAD 0x1cded54bc`. The file was not corrected because the tool budget was used up.
- Several names in the Swift file are placeholders for unnamed stack slots (for example slot_e0, slot8, slot10, slot28, slot_stored_at_0x2e8). Several identifiers are undefined (x23, x24, x25, x26, x27, globalNotificationNameA/B, closureFunction*, unnamedCall_*). The file is a progress record and does not compile.
- The fraction read: the whole .s file was read (0x1cded5098 to 0x1cded54bc), so every address is covered by the notes. The Swift port has about 60 lines and is incomplete at 0x1cded54b8 onward.
- Not checked: exact Swift types, property offsets in self, the bodies of the two closures, and the global name strings.
- Possible self-reference bug to check later: the first sink's weak box at 0x1cded5244 is set from x24, not from x28 (self). Verify that x24 is the view controller before trusting the weak-capture claim.

## D

# Range 4 of 4 (0x1cded54bc to 0x1cded58d8), NowPlayingViewController init tail

Status: all 66 instructions in the range are ported. UNREAD lines: 0. Port file: /private/tmp/claude-503/-Users-ab/df4e5c52-b11e-475a-bcb5-dcd38488dc47/scratchpad/port-w10-D.swift

## Self and registers
- Self is carried in x20 at entry to the subscription part. At 0x557c it is copied with objc retain into x21, and x21 is the self used for all later calls (traitCollection, accessibility checks, the return).
- The function returns x21 (mov x0, x21 at 0x58b0), then retab at 0x58d0. So the init returns self, retained.
- x19 is a class metadata value at 0x5504 (result of metadata accessor 0x1cdeb0b54), used as the `isa` for allocObject calls at 0x5510, 0x55c8, 0x56b8. Later x19 is reused for other values (the 0x57e4 load and the 0x5760 result).
- Caveat: the first x19 at 0x54bc to 0x54e0 is used as the access address for swift_beginAccess and as the AnyCancellable receiver for store(in:). I could not confirm which it is. The x1 inout buffer at 0x54e0 is not set in this range, so it relies on what earlier ranges left.

## Stored properties written in this range
- None are written directly to self's stored properties in this range. The only direct writes go to newly allocated objects (below) and to a stack-allocated key path object at 0x5830.
- Stack slot x29-0x90 holds a saved two-word value (x23, x19 pair stored at 0x5818) and is a Set/cancellable buffer used with exclusivity access (flags 0x21) at 0x54d8 to 0x54e8.

## Objects created (allocObject calls)
- 0x5510: object size 0x30, metadata from 0x5504. Stored at +0x10: the 16-byte value saved at x29-0xd0. Stored at +0x20: type metadata from 0x1cdeb0 region for UITraitUserInterfaceStyle (call at 0x552c) and a value at 0x1e015e000+0x198. Later passed as the traits list for registerForTraitChanges (first call).
- 0x554c: object size 0x20 (x24). Stored at +0x10 and +0x18: x25 and x23 (values loaded from frame slots x29-0x60 and x29-0x40, offset -0x100).
- 0x55c8: object size 0x30 (x22). Same +0x10 value as above. +0x20: UITraitAccessibilityContrast metadata (call 0x55dc) and value at 0x1e015e000+0x220.
- 0x55fc: object size 0x18 (x24). +0x10: x23.
- 0x56b8: object size 0x30 (x19). +0x10: same 16-byte value. +0x20: UITraitPreferredContentSizeCategory metadata (call 0x56cc) and value at 0x1e015e000+0x3e8.
- 0x56ec: object size 0x18 (x22). +0x10: x23.
- 0x5848: stack object via swift_initStackObject (x19), 0x10 header plus 16-byte value from 0x1ce1ed000+0x250. Two key paths are created (swift_getKeyPath at 0x5864 and 0x5878) and stored at +0x20 and +0x28. Then swift_arrayDestroy runs on the array at +0x10.

## Trait change registrations (UIViewController.registerForTraitChanges)
- Registration 1 at 0x55a4: traits list x22 (object from 0x5510), handler function pointer signed with discriminator 0xebca at 0x1ce1c2000+0xc0c (address of code block at 0x1ce1c2000+0xc0c, function not read), context x24 (object from 0x554c).
- Registration 2 at 0x562c: traits list x22 (object from 0x55c8), handler at 0x1ce1c2000+0xc24 (not read), context x24 (object from 0x55fc).
- Registration 3 at 0x571c: traits list x19 (object from 0x56b8), handler at 0x1ce1c2000+0xc28 (not read), context x22 (object from 0x56ec).
- Each registration returns a UITraitChangeRegistration in x0. It is kept in x20 and released with swift_unknownObjectRelease. The registration result is not stored anywhere in this range.
- The handlers' function bodies are not in this range. Their addresses are 0x1ce1c2000 + 0xc0c, +0xc24, +0xc28 (the code addresses are page base plus these offsets, signed with key 0xebca).

## Calls made to functions I did not read (address and what I see)
- 0x1cdeb0b54: metadata accessor, called with x0 = 0x1e7913000+0x3f0 and x1 = 0x1ce210000+0xbc0 (0x5500), and with 0x1e7913000+0x3e0 and 0x1ce1ed000+0x360 (0x5840). Returns class metadata.
- 0x1cded617c: called at 0x56a4 with x0 = accessibilityContrast result. Helper, not read.
- 0x1cdeec1e4: called at 0x57b8 with w0 = isAccessibilityCategory result (0 or 1). Helper, not read.
- 0x1cdff9710: called at 0x5820 with x0 = address of stack slot x29-0x90 (after the pair store). Helper, not read.
- 0x1cdeea448: called at 0x5884 with x0 = the stack key-path object (x19). Helper, not read.
- Objective-C and Swift runtime calls: swift_beginAccess, swift_endAccess, swift_release, swift_retain, swift_allocObject, swift_getKeyPath, swift_initStackObject, swift_arrayDestroy, swift_setDeallocating, swift_bridgeObjectRelease, swift_unknownObjectRetain and Release, objc_msgSend (traitCollection, accessibilityContrast, preferredContentSizeCategory), objc retain and release stubs. These are standard calls; the port keeps them as calls.
- UIKit getters: UIContentSizeCategory.isAccessibilityCategory getter at 0x57a4, UITraitUserInterfaceStyle metadata (0x552c), UITraitAccessibilityContrast metadata (0x55dc), UITraitPreferredContentSizeCategory metadata (0x56cc). Not read.
- Indirect calls through signed pointers (blraa): 0x54c4 (x8, discriminator x9 with 0x4f8), 0x5660 (x8, discriminator 0x3906), 0x575c (x9, 0x3906), 0x57e0 (x10, 0x4b7 on x9), 0x5804 (x26, 0x3906). The target functions are not read. Their identity is not known from this range.

## Traits read in this range
- Reads of trait values: traitCollection of self (0x5678, 0x5774), accessibilityContrast of that trait collection (0x5690), preferredContentSizeCategory of that trait collection (0x578c), and isAccessibilityCategory of the size category (0x57a4). The results feed the helper calls at 0x56a4 (contrast) and 0x57b8 (accessibility size).
- Result of 0x57b8 helper is passed the boolean for accessibility category (w0 = x19 & 1).

## Cold paths and error paths
- No cold or error path is in this range. The only branch is cbz at 0x57f0 (x19 == 0 skips 0x57f4 to 0x582c). The skip path goes to 0x5830.
- After the final retab (0x58d0) there is no code in this range. The range ends at 0x58d8.

## Gaps to check later
- Which value x19 is at 0x54bc to 0x54e0 (access address vs cancellable).
- What the three trait-change handlers do (addresses 0x1ce1c2000+0xc0c, +0xc24, +0xc28).
- What the helpers at 0x1cded617c, 0x1cdeec1e4, 0x1cdff9710, 0x1cdeea448 do.
- What the signed indirect calls at 0x54c4, 0x5660, 0x575c, 0x57e0 and 0x5804 point to.
- The key-path pair written at 0x5864 to 0x5878 has no name in this range.

## E

# Notes for function 0x1ce1ba3cc (w10-E)

## What it is
- Method on MediaCoreUI's generic `NowPlayingViewController<Controller>`. `self` arrives in x20 and is kept as x24. The result is returned through the hidden return pointer (x8, kept in x19), so the result is a 57-byte value (0x39 bytes).
- Suggested name: `nowPlayingPresentationState` (alt: `resolvedPresentationState`). It is a getter that returns the current presentation snapshot of Now Playing, and it falls back to a computed value when the stored one has no real case.
- No log strings (`str:`) appear in the file, so the name is a guess from the code shape, not from a log.

## Step by step (what it reads, writes, calls, returns)
1. Reads the controller's class object (isa). From that object it reads two generic pieces: the metadata at +0x58 and the witness table at +0x50. It also reads a function pointer at +0x50 of the metadata. These are the generic `Controller` parameter, not view state.
2. Calls that function pointer (a static/class method on `Controller`) with the witness table and the metadata as arguments. Its result is the controller model object. Address of this call: 0x1ce1ba45c (target is only known at runtime, UNREAD).
3. Reads field +0xa8 of that model object. This is the observable model that holds presentation state (the "view model" the user described).
4. Builds a key path (Swift `KeyPath`) from a fixed pattern at 0x1ce217c20 and reads the Observation registrar. It calls `ObservationRegistrar.access(_:keyPath:)`, so this getter is tracked by SwiftUI/Observation. That is the usual `@Observable` getter pattern.
5. Reads the stored presentation snapshot: a 57-byte struct at offset 0x260 of the observable model. Byte 1 of the 16-byte word at offset 0x10 (i.e. result byte 0x11) is the tag.
   - Byte 0x11 is the key tag. The caller at 0x1ce1ba620 reads byte 0x11 of the result and compares it to 4 (traps) and to 0/1 (then reads a flag). So 0 and 1 look like the two normal player styles (mini and fullScreen), 4 is a trap case, and 5 is the "no stored value" case handled here. The mapping to mini/fullScreen is a hypothesis, not verified.
6. If the tag (word & 0xff00) is NOT 0x500 (not 5): copy the stored 57 bytes into the return value unchanged, and return.
7. If the tag IS 0x500 (5): compute the value instead.
   a. Calls a helper on self at 0x1ce1ba514 (UNREAD) and reads `.window` of its result.
   b. If that window is nil: take `self.view`; if view is nil, trap (brk #1 at 0x1ce1ba618 and 0x1ce1ba61c). Otherwise use `view.window`; if that is also nil, use `view` itself.
   c. If the window from (a) is not nil: use the ivar at offset from global 0x1e6368000+0xb90 on self (name unknown, read in 0x1ce1ba538-0x1ce1ba544).
   d. Calls the witness function again (0x1ce1ba5b8, UNREAD), reads field +0xa8 of its result.
   e. Calls 0x1ce1ba5d8 (UNREAD) with the return pointer, the chosen host view/window, and the field from (d). That call writes the return value. The function returns it.

## Reads and writes
- Reads: class metadata of self (+0x50, +0x58), a witness/metadata function pointer, the controller model field +0xa8, the presentation snapshot at +0x260 of the observable model, the registrar offset, a global ivar offset (0x1e790e000 region), self.view, view.window, and one self ivar at global offset 0xb90.
- Writes: only into the return buffer. No stored property is written here. Retain/release calls are not counted as writes.
- Calls to known system functions (names confirmed by symbol): `swift_getKeyPath`, `Observation.ObservationRegistrar.access(_:keyPath:)`, `objc msgSend:view`, `msgSend:window`, `objc_retainAutoreleasedReturnValue`, `objc_release`, `swift_retain`, `swift_release`.

## Addresses of calls that were NOT read (UNREAD)
- 0x1ce1ba45c: dynamic call through the witness pointer (target is a runtime pointer, not a fixed address). It is the generic `Controller` static getter that returns the model.
- 0x1ce1ba4b8: call to 0x1cdeb0dfc. It is a generic accessor (args: metadata 0x1e7911000+0x7a8, function 0x1cdeb0e54, context 0x1ce1f97a8). It returns the witness for the key path value type.
- 0x1ce1ba514: call to 0x1ce1b5df8. A helper on self that returns an object whose `.window` is checked. Likely a view or host accessor, name unknown.
- 0x1ce1ba5b8: dynamic call through the same witness pointer again (stored on the stack at sp+8). Same as 0x1ce1ba45c.
- 0x1ce1ba5d8: call to 0x1cdf3f7f4. It takes the return pointer, the host view/window, and the model field. It computes the fallback presentation value. Likely the most important unknown.
- Total UNREAD lines in the port: 5.

## Other notes
- Traps: brk #1 at 0x1ce1ba618 and 0x1ce1ba61c. The port names the trap `breakpointTrap1()`. That name is not defined anywhere; it must be a real trap (same as brk #1), not a placeholder.
- Pointer-auth and retain/release lines are skipped on purpose (plumbing): 0x1ce1ba3d0-0x1ce1ba3ec (prologue/frame), 0x1ce1ba414-0x1ce1ba440 (auth loads of the metadata, most masks), 0x1ce1ba454-0x1ce1ba458, 0x1ce1ba468-0x1ce1ba474 (pointer-auth set-up), 0x1ce1ba48c-0x1ce1ba4b0 (pointer-auth set-up for the accessor args), 0x1ce1ba4cc, 0x1ce1ba500, 0x1ce1ba524-0x1ce1ba52c, 0x1ce1ba534, 0x1ce1ba540-0x1ce1ba548 (retain of field), 0x1ce1ba590-0x1ce1ba59c, 0x1ce1ba5c4-0x1ce1ba5c8, 0x1ce1ba5cc-0x1ce1ba5dc (release/argument shuffling), 0x1ce1ba5e0, and the epilogue 0x1ce1ba5e4-0x1ce1ba5fc.
- Dead value: `ldr x21, [x20, x10]` at 0x1ce1ba410 is an ivar read whose result is overwritten before use (x21 is reloaded at 0x1ce1ba5c0). It is kept in the port as `unusedControllerIvar`. Also the registrar address computed at 0x1ce1ba480 (`registrarFieldAddress`) is never used again in this function; the access call uses the model object itself.
- Caller: 0x1ce1ba620 (the next function in the file) calls this at 0x1ce1ba6ac. It is not ported here. Its name is unknown.
- Other functions in the file: 0x1ce1ba774 and 0x1ce1ba784 are setters (they release an object); 0x1ce1ba788 starts another function whose body is not in the file. Neither is ported.
- Not checked: the three UNREAD callees, the exact struct layout and enum case meanings, and whether 0x1cdf3f7f4 writes only into the return buffer.

## Checklist for the next step
- ⏭ Read 0x1ce1ba45c's target (the generic Controller getter), 0x1ce1b5df8, 0x1cdf3f7f4, 0x1cdeb0dfc, and the witness at +0x50 on the metadata.
- ⏭ Confirm byte 0x11 meanings from the caller at 0x1ce1ba620 (what 0, 1, 4 mean).
- ⏭ Decide final name after the callees are read.

## F

# Notes w10-F: arm64 range 0x1ce1b9694 to 0x1ce1b9bec

Port file: /private/tmp/claude-503/-Users-ab/df4e5c52-b11e-475a-bcb5-dcd38488dc47/scratchpad/port-w10-F.swift

## Suggested names
- Main function (0x1ce1b9694): `collapseToMiniBar(animated:)`. Guess, from the one true-or-false input it reads and from the collapse call site. Not proven.
- Second function in range (0x1ce1b9b08): not a collapse step. It only sets up scratch space for a UI trait-overrides value and an os.Logger type, then stops reading. Name not known yet.

## What the main function does, in order (plain words)
1. Starts a lazy global (one-time setup) at 0x1cdeb0b54 and reads one value from it. That value sets the size of a temporary stack buffer.
2. Reads a stored object from self (field 0x8a0). If it is empty, it jumps to a crash trap (0x1ce1b9b00). Otherwise it calls 0x1ce18b42c on it.
3. Reads a second stored object from self (field 0x880). If empty, crash trap (0x1ce1b9b04). Otherwise calls 0x1ce1b57ec with that object and self.
4. Calls 0x1cdeec340 with the value 1 (true). Meaning unknown.
5. Loads a third field from self (0xa90) and keeps it in a register. It is overwritten before use.
6. Builds a pair (function pointer and context) from a value at offset 0x50 of the same object, then calls a function through a protocol-style table at offset 0x28. The result is used only for retain and release.
7. Zeros a local Bool at the stack.
8. Calls 0x1cdf35360 on that local.
9. Loads a weak reference stored at self field 0x788.
   - If it is empty, skip to step 11.
   - If it has a value: gets its type, sets two local Bools (first = true, second = false), then calls a protocol method on it with: the two Bools by reference, the input Bool (x0 of this function, masked to 1 bit), and the type. This is the one call that uses the caller's true/false input. Its method is not read (address of the method is the table entry at +0x10 of the weak object's table, not resolved).
   - Releases the weak object.
10. Calls the same table function as step 6 again, this time reading field 0x28 of the result into a register.
11. Checks a byte at offset 0x10 of that result against 5.
    - If equal to 5: calls 0x1ce18f6c8 with the value 5, then releases, and jumps to step 13.
    - If not equal to 5: makes a key path (0x1ce217000+0xc80, read by swift_getKeyPath), then writes a property at offset 0x778 of that object through the Observation system (withMutation of key path). The value written comes from closures at 0x1cdeb0dfc (not read) and 0x1ce1c3000+0x2f0 (not read). Step 13 follows.
12. (Part of step 11, not-equal branch.) This is the observable change to the view model.
13. Creates a new Task on the main actor:
    - Gets MainActor.shared and the Task-related metadata.
    - Allocates a closure context (0x20 bytes) that holds the closure function at 0x1ce217000+0xd08 and self.
    - Chooses the task priority from a value at the buffer (raw value, UInt8). Default flags word is 0x1c00.
    - If the object at step 10 (field 0x28) is an actor, takes its unowned executor (0x1d013dae0) and uses it as the task executor. If not, the executor is nil.
    - Calls swift_task_create with those flags, the executor (or nil), and the closure at 0x1ce217000+0xd10 (not read).
    - Releases the task and the temp buffer.

Plain summary: the method takes one Bool (animated-like), tells a weak protocol-typed helper about it, changes an observable property on a view model (when the view model's state is not 5), and then starts a main-actor Task that runs a closure capturing self (the closure body is not read).

## Reads (from self, or from objects reached from self)
- self+0x8a0: object, must not be empty (trap otherwise).
- self+0x880: object, must not be empty (trap otherwise).
- self+0xa90: object, loaded and then overwritten, not used.
- self+0x788: weak protocol-typed reference, the only Bool-taking call.
- result object + 0x20 (retain only), + 0x28 (actor or view model), + 0x10 (byte, state tag compared with 5).
- global at 0x1e7913000+0x7e0 (lazy once), 0x1e790f000+0x770 and +0x778 is an offset from self-like object, 0x1e790e000+0x430 metadata.
- Input: x0 (one Bool, masked to bit 0), used only in the weak-helper call.

## Writes
- Local stack: two Bools (true, false) for the weak-helper call, a zero Bool before 0x1cdf35360, the key-path roots.
- Observable property at offset 0x778 of the object from step 10 via Observation withMutation (0x1d0143920). Which property is not identified.
- Stack buffer for the task setup, closure context (0x20 bytes) for the Task.
- Task created with swift_task_create (0x1d0140180).

## Calls (name guessed from the symbol where there is one)
- 0x1cdeb0b54: lazy global accessor (swift_once style). Not read.
- 0x1ce18b42c: method on the field-0x8a0 object. Not read.
- 0x1ce1b57ec: call with field-0x880 object and self. Not read.
- 0x1cdeec340: called with the value 1. Not read. Could be a UIKit setting, unknown.
- 0x1cdf35360: called on a zeroed local Bool. Not read.
- 0x1ce18f6c8: called with 5 (state tag 5 branch). Not read.
- 0x1cdeb0dfc: builds the mutation closure value. Not read.
- 0x1d0143920: Observation withMutation(of:keyPath:). This is Apple's own function, the mutation hook.
- 0x1ce217000+0xc80: key path object for the observable property. Not decoded.
- 0x1ce217000+0xd08 and +0xd10: closures (the Task body and the Task entry). Not read.
- 0x1ce1f3000+0xfb0: init function for the lazy global at 0x1e7913000+0x7e0. Not read.
- 0x1cdee9000+0xf48: closure used as the 2nd argument of 0x1cdeb0dfc. Not read.
- 0x1ce216000+0x218: closure used as 3rd argument of 0x1cdeb0dfc. Not read.
- 0x1ce1c3000+0x2f0: mutation closure for withMutation. Not read.
- Protocol method on the weak helper (table at weak object +0x10). Not read, address not resolved.
- Table function at offset 0x28 of the object returned in step 6 and 10. Not read.
- 0x1cdebd834: called at the end with the temp buffer and the lazy global. Not read.
- 0x1d013cc00, 0x1d0146d10: metadata accessors (os.Logger, UITraitOverrides). Plumbing, not read.
- Runtime helpers (retain/release/getObjectType/allocObject/task_create/getKeyPath etc.): listed in the port as plain calls. Their bodies are not read and not needed here.

## Constants
- Durations: none in this range.
- Spring values: none in this range.
- Other numbers that matter: state tag 5 (byte at offset 0x10), task flags 0x1c00 (bits 10 to 12), priority from raw value (low 8 bits), ptr-auth keys/discriminators: 0x6ae1, 0x2e3f, 0x3906, 0xe693, 0x60f0, 0xa0d1, 0x38ce, 0xc6eb, 0x720f, 0x2e3f. The discriminators are plumbing.
- Animation timing is not in this range. It is probably in the weak helper method (0x1ce1b57ec or the protocol method), which is not read.

## Player style (mini and full screen)
- The only style-like check is the byte at offset 0x10 of the step-10 object compared with 5. This may be the player style or a view-model state. Not proven. Next step: read the object's type and what 5 means.

## Second function (0x1ce1b9b08 to 0x1ce1b9bec)
- Starts with a stack frame, saves self, reads the first word of self (isa), gets the metadata of UITraitOverrides (0x1d0146d10) and of os.Logger (0x1d013cc00), and allocates a stack buffer for each size.
- Reading stopped at 0x1ce1b9be8, the last instruction in the range. Its tail (after 0x1ce1b9bec) is not in this range.
- No Swift-level meaning found yet.

## Skipped lines (plumbing kept out of the Swift, kept in order as "break" or not written)
- Pointer-auth check groups (mov, xpacd, cmp, b.eq, brk after each authenticate): 0x1ce1b96e0, 0x1ce1b96e4, 0x1ce1b96e8, 0x1ce1b96ec, 0x1ce1b96f0, 0x1ce1b994c, 0x1ce1b9950, 0x1ce1b9954, 0x1ce1b9958, 0x1ce1b995c, 0x1ce1b9bb0, 0x1ce1b9bb4, 0x1ce1b9bb8, 0x1ce1b9bbc, 0x1ce1b9bc0.
- Pacibsp (signing return address) at 0x1ce1b9694 and 0x1ce1b9b08: written as break.
- Each of these is a case with break, so the order is still literal.

## Notes on the port
- Registers: m.x[n] is xn. m.sp is sp. m.zeroFlag is the last compare result.
- Calls to other code: m.call(address). Indirect (blraa): m.callIndirect(target, discriminator).
- Brk traps (0x1ce1b9b00, 0x1ce1b9b04 and the default) are m.trap().
- Retain and release calls are kept as calls, because they change x0. Their bodies are not modelled.
- Pointer signing and checking are modelled as functions on the machine (authenticateData, signCodePointer, signDataPointer), not as real bits.
- This file has not been built and is not run. It is a model in Swift syntax.

## Unread
- UNREAD lines: 0 in the range. Reading stopped at 0x1ce1b9be8, and 0x1ce1b9bec is the range end.
- Not read: all the callee bodies listed in Calls above.

## Not checked
- No build or run. The Swift is a port, not compiled.
- Meanings above are guesses from the instructions, unless stated.
- The name Task-spawn meaning (what the closure at 0x1ce217000+0xd10 does) is unknown.
- The protocol method and weak helper were not identified by name.

## J

# Port notes w10-J (0x1ce1b9bec to end of input)

## What the code does (plain words)
- When the Now Playing screen goes back to the mini bar, this code decides whether the screen should use dark system glass.
- Dark is chosen only when the screen is expanded (state byte = 2) AND high contrast is off (accessibility contrast != 1).
- If a debug log is enabled, it writes a line: "NowPlayingViewController setting system glass to dark=... because expanded=... and highContrast=...".
- If dark is on, it sets the controller's user interface style override to dark (value 2).
- If dark is off, it removes the user interface style override from the controller's trait overrides, then writes the overrides back.
- The high contrast value is read from accessibilityContrast on the trait collection; 1 = high.

## Range and function ends
- Ported: 0x1ce1b9bec through 0x1ce1b9efc (the swift_once cold block), skipping the three brk traps at 0x1ce1b9f00, 0x1ce1b9f04, 0x1ce1b9f08.
- Main return: retab at 0x1ce1b9edc. Cold block 0x1ce1b9ee0 to 0x1ce1b9efc is reached from 0x1ce1b9d14 and jumps back to 0x1ce1b9d18.
- Brk traps (crash on unexpected nil): 0x1ce1b9f00 (from 0x1ce1b9cd8, nil controller field), 0x1ce1b9f04 (from 0x1ce1b9e44, nil object), 0x1ce1b9f08 (from 0x1ce1b9e78, nil object). Not written in the port.
- The function ends at 0x1ce1b9f08. The next function starts at 0x1ce1b9f0c (pacibsp). Nothing from 0x1ce1b9f0c to 0x1ce1ba138 is ported. That function contains the spring animation setup (calls at 0x1ce1ba028 to 0x1ce1ba620 and spring parameters at 0x1ce1ba068 / 0x1ce1ba0a8), and a call to 0x1ce1b35e4 at 0x1ce1ba0d8.
- UNREAD: 1 line (`// UNREAD 0x1ce1b9694`). The first half 0x1ce1b9694 to 0x1ce1b9be8 was not in the input.

## View model
- Reads (in order): self field at +0x58 is used as a generic witness object; its witness at +0x28 is called with self field +0x50 to get an owner object; the owner's +0x28 field is the state object (x21).
- Observation tracking: the state object is registered with an observation registrar using a key path (0x1ce217000+0xc80) at 0x1ce1b9cbc.
- The state byte at state object +0x10 is read at 0x1ce1b9cc4. Value 2 = expanded.
- Second key path (0x1ce217000+0xcd8) is used in the next function, not in this port.
- Writes to the view model: none in this range.
- Other object reads: controller stored field at offset from global 0x1e790e000+0x898 (read at 0x1ce1b9cd4 and 0x1ce1b9e3c). Read at 0x1ce1b9cd4 is used for trait collection; read at 0x1ce1b9e3c is used for the override store.
- Cached global check: 0x1e790d000+0x268 compared to -1 (0x1ce1b9d10). If not initialized, swift_once runs (0x1ce1b9ef8) and the code returns to 0x1ce1b9d18 to load the logger.

## UIKit and system calls, in order
- traitCollection on the controller (msgSend at 0x1ce1b9cdc).
- accessibilityContrast on that trait collection (msgSend at 0x1ce1b9cec).
- Logger global accessor at 0x1ce1b9d24 (module at 0x1e7926000+0x7a0).
- Logger message call through an indirect witness at 0x1ce1b9d44 (target unidentified; first argument is the logger, second is the controller's flag from x23).
- Logger.logObject getter at 0x1ce1b9d4c (0x1d013cbe0).
- os_log default type getter at 0x1ce1b9d54 (0x1d013e0f0). os_log_type_enabled at 0x1ce1b9d64 (0x1d013f940).
- swift_slowAlloc at 0x1ce1b9d88 (0x1d0140110), 0x14 bytes.
- __os_log_impl at 0x1ce1b9de4 (0x1d013f470). Format string at 0x1ce278740: "NowPlayingViewController setting system glass to dark=%{bool}d because expanded=%{bool}d and highContrast=%{bool}d". Log type comes from w27 (default type).
- swift_slowDealloc at 0x1ce1b9df4 (0x1d0140120).
- Indirect witness calls on the controller's own object at 0x1ce1b9e10 and 0x1ce1b9e2c (target unidentified; key 0x4f8 witness offset). These are the "set system glass" path: taken when logging is off (0x1ce1b9e18) or on (0x1ce1b9dfc). Argument 1 is the logger object (x25) in the logging path; argument 1 is x23 in the non-logging path.
- Dark path (0x1ce1b9e78 is the light path, 0x1ce1b9e44 onward is dark path, branch at 0x1ce1b9e40 when dark == 0):
  - Dark path: traitOverrides getter (0x1d0178410), UIMutableTraits.userInterfaceStyle setter (0x1d0146d00) with value 2 (UIUserInterfaceStyle.dark), field 0x1e015e000+0x48 as witness. Branch to 0x1ce1b9eb0.
  - Light path: UITraitUserInterfaceStyle metadata accessor at 0x1ce1b9e80 (0x1d0146d90, skipped as metadata plumbing; result is in x21), traitOverrides getter, UITraitOverrides.remove (0x1d0177850) with the trait witness at 0x1e015e000+0x198.
  - Both paths end with traitOverrides setter (0x1d0178420) on the controller at 0x1ce1b9eb8.
- No animation calls in this range. No sheet dismissal in this range.

## Constants
- 0x14 (20): os_log buffer size and os_log size argument.
- 0x400: log buffer header value written at buffer offset 8 and 0xe.
- Buffer offsets: float at +0 (from 0x1ce217000+0x778, value not read), dark flag at +4, expanded flag at +0xa, high contrast flag at +0x10.
- Value 2: expanded state and UIUserInterfaceStyle.dark.
- Value 1: high contrast (accessibility contrast).
- 0x4f8 witness offset with movk 0x4f8 lsl 48 (pointer auth discriminator, 0x1ce1b9e0c and 0x1ce1b9e28).
- Pointer auth discriminators: 0x6ae1 (lsl 48, data address, at 0x1ce1b9c18 and 0x1ce1b9c34), 0x3906 (at 0x1ce1b9c44), 0x38ce (pacia at 0x1ce1b9c90), 0xc6eb (pacda at 0x1ce1b9ca4), 0xe3ba (at 0x1ce1b9d40), 0x4f8 (above).
- Global offsets: 0xa90, 0x778, 0x898, 0x268, 0x770, 0xc80, 0xf48, 0x218, 0x740, 0x7a0, 0x10, 0x8, 0x58, 0x50, 0x28, 0x10 (state byte), 0x48, 0x198.

## Calls not read (addresses), grouped
- Keypath and observation: 0x1cdeb0dfc (keypath accessor used at 0x1ce1b9cac), 0x1d0143930 (Observation registrar access, at 0x1ce1b9cbc), 0x1d0140060 (not in range; ignore).
- Keypath creation: swift_getKeyPath at 0x1ce1b9c64 (0x1d013fd80).
- Logger: 0x1cdeb13fc (logger global accessor at 0x1ce1b9d24), 0x1d013cbe0 (Logger.logObject getter), 0x1d013e0f0 (os_log_type default getter).
- os_log: 0x1d013f940 (os_log_type_enabled), 0x1d013f470 (__os_log_impl), 0x1d0140110 (swift_slowAlloc), 0x1d0140120 (swift_slowDealloc).
- UIKit / ObjC: 0x1d0045df0 (msgSend traitCollection), 0x1d008f3c0 (msgSend accessibilityContrast), 0x1d0178410 (UIViewController traitOverrides getter), 0x1d0178420 (traitOverrides setter), 0x1d0146d00 (UIMutableTraits userInterfaceStyle setter), 0x1d0146d90 (UITraitUserInterfaceStyle metadata accessor, skipped), 0x1d0177850 (UITraitOverrides.remove).
- Lazy once: 0x1d013feb0 (swift_once at 0x1ce1b9ef8).
- Indirect (unidentified witness/protocol calls): 0x1ce1b9c48 (blraa x9 with 0x3906), 0x1ce1b9d44 (blraa x9 with 0xe3ba, logger message), 0x1ce1b9e10 (blraa x8 with 0x4f8, logging-path), 0x1ce1b9e2c (blraa x8 with 0x4f8, non-logging path), 0x1ce1b9c1c/0x1ce1b9c38 (authenticated data address reads).
- Calls to addresses inside the next function (not ported): 0x1ce1ba620, 0x1ce1b35e4, 0x1ce1ba0... (see the next function).

## Skipped as plumbing (retain, release, metadata, no-op markers)
- Retain/release calls: 0x1ce1b9c54, 0x1ce1b9c58, 0x1ce1b9cc0, 0x1ce1b9cc8, 0x1ce1b9cf4, 0x1ce1b9df8, 0x1ce1b9e30, 0x1ce1b9e48 (retain x20), 0x1ce1b9e88 (retain x20), 0x1ce1b9ebc (release x22), 0x1ce1b9e64 area not used.
- Also skipped: 0x1ce1b9ce0 (mov x29,x29 no-op), 0x1ce1b9ce4 (retainAutoreleasedReturnValue), 0x1ce1b9e80 and 0x1ce1b9e84 (metadata accessor and result move; x21 holds the metadata after 0x1ce1b9e84).
- The Swift file writes x21 = metadata at 0x1ce1b9e84 only in the notes; the port uses x21 as-is at 0x1ce1b9ea4.

## Things I did not check
- Identity of self and x22 at entry (set in the unread first half).
- Exact property names behind the field offsets (0x1e790e000+0x898 and 0x1e790f000+0x778).
- Meaning of the state byte value 2 beyond "expanded" (inferred from the log text).
- Contents of the format string buffer for the float at +0 (not read).
- Whether the witness calls at 0x1ce1b9d44, 0x1ce1b9e10, 0x1ce1b9e2c, 0x1ce1b9c48 are the logger and the controller's trait witnesses (not identified).
- Helper names in the Swift file (load, store, call, msgSend, callAuthenticated, and so on) are labels for the instruction; the file is not compiled.

## G

# Notes w10-G: CAPackageView body port

Files: /private/tmp/claude-503/-Users-ab/df4e5c52-b11e-475a-bcb5-dcd38488dc47/scratchpad/port-w10-G.swift (port), this file (notes).

## Function 0x1cdec7cd8 (CAPackageView body)

What it builds, in order (confidence: medium, names of some types are not confirmed):
1. A layer view: `_CALayerView(type:onUpdate:)`. The type comes from a metadata call at 0x1cded2070 (name not resolved). The onUpdate closure is at 0x1cdec0838 and captures a copy of one state value (box at heap offset 0x8d0).
2. An appear modifier: `_AppearanceActionModifier` with appear closure 0x1ce0eda00 (captures a copy of the state value, box 0x8f8) and disappear = none (two zero words in the struct).
3. The two are combined as `ModifiedContent(content: layer view, modifier: appear modifier)`.
4. First onChange: `View.onChange(of:initial:_:)` with initial = false. Action closure 0x1ce0eda18 (captures a copy, box 0x920). The action takes two values (old and new), per the symbol name.
5. Second onChange: `onChange(of:initial:_:)` with initial = false. Action closure 0x1cded9120 takes no arguments (captures a copy, box 0x948).
6. Returns the result as `some View`. Opaque type conformance is looked up at 0x1d0152fa0 with the two content types.

Not confirmed:
- Which value each onChange watches. The port uses the same state copy for both. The argument mapping in the disassembly is inferred, not proven.
- The task said the body is a ModifiedContent over `_CAPackageView`. This code builds `_CALayerView`, not `_CAPackageView`. Mismatch, not resolved.
- The state value copy is read from self at 0x1cdecc504 (called 4 times, see unread list). Its name is not resolved.
- The state value's type (metadata at 0x1cdee47f8) is not named.

Skipped on purpose (plumbing): retain/release, metadata accessors (0x1cdeb0b54), value copies into boxes (0x1cdec5874), value-witness table calls, pointer-authentication checks, stack allocation.

## Function 0x1ce0ec1b8 (inner body wrapper)

- Copies the 57-byte input value (self) into a temp, then calls 0x1ce0ebd50 with the copy. The return slot is passed through unchanged.
- The inner body's real chain (the onChange of Bool over ModifiedContent of _CAPackageView and _AppearanceActionModifier) lives in 0x1ce0ebd50. That function is not in the .s file. So that chain is NOT verified here. Still unread.

## Unread addresses (exact)

Unread lines in the port file:
- 0x1cdec0838 (layer onUpdate closure body)
- 0x1ce0eda00 (appear closure body)
- 0x1ce0eda18 (first onChange action body)
- 0x1cded9120 (second onChange action body)
- 0x1ce0ebd50 (inner body, entire chain)

Calls in the outer body not read (called, not in port):
- 0x1cdecc504 (copies a field of self into a temp; 4 call sites: 0x1cdec7ee0, 0x1cdec7f44, 0x1cdec7f9c, 0x1cdec8060)
- 0x1cdebd834 (called at 0x1cdec8040 with a metadata; unclear purpose)
- 0x1cdec825c (called at 0x1cdec8054; unclear purpose)
- 0x1cded2070 (layer type metadata, not named)
- 0x1cdee47f8 (state type metadata, not named)
- 0x1cdee36b0 and 0x1cdee373c (witness calls near the onChange setup, not named)
- 0x1cdee4be4 (witness lookup for the onChange result)

Not read: the closure bodies and all the symbols above. Every `UNREAD` line in the port matches a real address in this list.

## Process
- Read the .s file once. Wrote the port once. Did not build or compile. No git.
- Identifiers like `selfStateField`, `layerUpdateAction`, `innerBodyOfPackage` are stand-ins for the unread helpers, so the Swift will not compile as is.

## H

# Port notes w10-H

Input: /private/tmp/claude-503/-Users-ab/df4e5c52-b11e-475a-bcb5-dcd38488dc47/scratchpad/w10-H.s
Output: /private/tmp/claude-503/-Users-ab/df4e5c52-b11e-475a-bcb5-dcd38488dc47/scratchpad/port-w10-H.swift

Every instruction in both functions was read. No line is marked UNREAD.

## Function 1: 0x1cdef1934, CAPackageViewForegroundColorKey._valuesEqual

What it does, in plain words:
- It does no comparing itself. It takes the two values it gets (four words), asks a helper for the type info of the key's value type, then passes everything on unchanged to SwiftUI's default equality check for that type (the one for values that can be compared with ==).
- The helper that returns the type info is at 0x1cdf25704. Its name is not visible in this file, so it is marked as an accessor only.
- The final step is a jump (tail call), so the answer is whatever SwiftUI's default check returns.

## Function 2: 0x1ce0eb650, package lookup and load

What it does, step by step:
1. Takes the bundle it is called on (self) and the package name (a Swift string, passed as two words).
2. Turns the name into a Foundation string and adds the extension "ca". The extension is a two-letter string literal (bytes "ca", stored as a short string).
3. Asks the bundle for the file URL: URLForResource:withExtension: with the name and "ca".
4. If the bundle finds no file, it returns nil. No error is raised.
5. If it finds the file, it converts the Objective-C URL to a Swift URL and makes copies of it in three temporary stack buffers. Two copies are destroyed or moved at the end.
6. It gets a class object from a lookup at 0x1cdead640 (first argument zero, two data addresses 0x1e790c028 and 0x1e0102380). This is probably the CAPackage class. Not confirmed, because the lookup's name is not in the file.
7. It calls a throwing function at 0x1ce0ed458 with: the URL, the type string, options = nil, and the error slot. The disassembly does not name it. Its arguments match CAPackage's packageWithContentsOfURL:type:options:error:, so that is the inferred identity.
8. If the load throws, the error is released silently and the function returns nil. If the load returns nothing, it returns nil. Otherwise it returns the package object.

Answers to the questions asked:
- Bundle: this function does not call Bundle(for:). It uses whatever bundle it is called on (self, passed in by the caller). Which class the caller passes to Bundle(for:) is not in these two addresses, so it is NOT answered here. It needs the caller.
- Resource name: the package name passed in by the caller (for example, the "NowPlaying.PlayPauseStop" name the task mentions). It is not a constant in this function.
- Resource extension: "ca" (literal, confirmed from the bytes).
- Type constant passed to packageWithContentsOfURL: an Objective-C string object loaded through a data slot at 0x1e0102f18, then converted to a Swift string. The actual text is NOT in these two functions. To name it, read the object behind the slot at 0x1e0102f18 from the binary (or from the caller's data). Not done.
- On failure: missing file gives nil with no error. A throwing load gives nil with the error discarded. Nothing is logged here.

## Addresses not identified (read, but the target name is not in the file)

- 0x1e8d38a30 slot, called three times with the URL size as argument (at 0x1ce0eb6dc, 0x1ce0eb704, 0x1ce0eb724). It is an indirect call through a global function pointer. Probably a stack-space helper. Not confirmed.
- 0x1cdead640: class or type lookup used for the CAPackage class object (see step 6). Not confirmed.
- 0x1ce0ed458: throwing package load (see step 7). Identified by arguments only.
- 0x1cdf25704: type info accessor for the value type in function 1. Not identified.
- 0x1e0102f18: data slot holding the type-string object (see above). Contents not read.
- The Foundation bridging calls and URL/String value-witness calls are named in the disassembly, so they are ported by name.

## Skipped in the port (read, not ported, as the rule allows)

- Pointer-authentication lines (pacibsp, autibsp, autda, xpacd, the auth compares and brk traps). Function 1: 0x1cdef1934, 0x1cdef1984, 0x1cdef1988 to 0x1cdef1990, 0x1cdef1998. Function 2: 0x1ce0eb650, 0x1ce0eb698 to 0x1ce0eb6ac, 0x1ce0eb6b8 to 0x1ce0eb6c4, 0x1ce0eb6d0, 0x1ce0eb6f4 range ignored, 0x1ce0eb6fc to 0x1ce0eb704 setup, 0x1ce0eb7a0 to 0x1ce0eb7a4, 0x1ce0eb7d0 to 0x1ce0eb7dc, 0x1ce0eb830, 0x1ce0eb6d4 to 0x1ce0eb6d8 setup.
- Frame save and restore (stp/ldp of link and callee-saved registers, sp adjustments): function 1 0x1cdef1938 to 0x1cdef1948 and 0x1cdef1974 to 0x1cdef1980; function 2 0x1ce0eb654 to 0x1ce0eb668, 0x1ce0eb848 to 0x1ce0eb85c.
- Objective-C retain/release and marker lines: 0x1ce0eb764 (mov x29,x29 marker), 0x1ce0eb768, 0x1ce0eb770, 0x1ce0eb774, 0x1ce0eb788.
- Register copies that only move values into the registers the call needs: mov lines already reflected in the Swift names. Not every mov line has its own Swift line.
- Epilogue branches 0x1ce0eb848, 0x1ce0eb864, 0x1ce0eb868, 0x1ce0eb86c: these only return the value already computed (the Swift return lines cover the same results).

## Things to watch

- The nil return at 0x1ce0eb778 happens before any temporary URL is filled in, so nothing needs cleanup there.
- On error, the URL copy in the third buffer is destroyed before the error is released. The copy passed to the load is consumed by it.
- The Swift file is a literal port, not something that builds. Helper names (valueTypeMetadataAccessor, unidentifiedClassLookup, caPackageClassLoadWithContentsOfURL, unidentifiedStackProbeThroughGOTSlot and others) are placeholders for the Apple symbols named above. Nothing was built, as instructed.

## I

# Notes for port of 0x1ce0a93e4 (w10-I)

## What the function is
- Sets up the stored state for the album art corner style (the `@LazyState var cornerStyle` the port needs).
- It has two paths, chosen by a check on the value at the end of the first protocol call (witness at slot 0x30 of the type at 0x1e790c3f8):
  - Path A (check returns 1): creates the LazyState with a default value. The default comes from the closure at 0x1ce0a9794. This is the initial value.
  - Path B (check returns anything else): copies an existing value into the storage, reads SwiftUI State.wrappedValue, sets a global flag, and copies a value into the target. Then it returns.

## Initial corner style (the answer)
- The default closure at 0x1ce0a9794 writes a SwiftUI `RoundedCornerStyle`, not `ArtworkCornerStyle`. That conflicts with the context given. Either the LazyState's value type is a wrapper around RoundedCornerStyle, or the context is wrong. Not resolved from this file.
- The case stored is a 32-bit number read from a global at 0x1e0108000 + 0x3c0 (pointer loaded from there, value read from it). The value of that global is NOT in the .s file. Need the bytes at that address to know the case. Case names (for example circular vs continuous) are not known from this file.
- The storage offset used for the write comes from an unread call (0x1ce0a97b4), so the exact field position is unknown.
- No radius numbers appear in this function. No constant radius value is present.
- Value type passed to LazyState init in path A is the result of the unread accessor at 0x1ce0a94ec (call to 0x1cdece110 with argument 0). Its identity is unknown.

## Other things the function sets or does
- Path A: calls LazyState init (0x1d014c870) with the default closure and the value type from 0x1ce0a94ec.
- Path B: calls SwiftUI State.wrappedValue getter (0x1d014c0f0) on the state value.
- Path B: reads a global flag at 0x1e010b000 + 0x5f8 (named dyld_v1 in the .s comments) and passes it into a witness call on the type at 0x1e790c370.
- Path B: zeroes the field of the type at 0x1e790c368 and writes a value into it.
- Traps (brk #1) at 0x1ce0a9790 and 0x1ce0a978c. 0x1ce0a9790 fires when the copy check returns 1 in path B. 0x1ce0a978c fires when the instance size of the type at 0x1e790c368 does not equal the size of the type at 0x1e790c300.
- All paths end at 0x1ce0a9788 (return). The release calls before return were skipped as plumbing.

## Lines I could not read (UNREAD in the port file)
- 0x1ce0a94ec: call to 0x1cdece110 (unknown accessor, argument 0). Gives the value type.
- 0x1ce0a9618: copy call to 0x1cdf257ac (unknown copy routine).
- 0x1ce0a9674: call to 0x1cdece3d4 (unknown routine, called with the function pointer for 0x1cdece110).
- 0x1ce0a971c: copy call to 0x1cdf257ac (unknown copy routine).
- 0x1ce0a9750: call to 0x1cdee9838 (unknown routine, called with a pointer for 0x1cdece110).
- 0x1ce0a97b4: call to 0x1cdece110 inside the default closure. Gives the field offset used for the initial value write.
- Total UNREAD lines: 6.

## Not read, not in the .s file
- Global data at 0x1e0108000 + 0x3c0 (the initial case number).
- Global data at 0x1e010b000 + 0x5f8 (dyld flag).
- Bodies of all called functions: 0x1cdeb0b54, 0x1cdece110, 0x1cdf257ac, 0x1cdebd834, 0x1d014c870, 0x1d014c0f0, 0x1d0149810, 0x1cdece3d4, 0x1cdee9838, and the witness functions in tables.
- The metadata at 0x1e790c300 through 0x1e790c3f8 and descriptors at 0x1ce206780 through 0x1ce2067f8 (only the addresses are known).

## Skipped as plumbing (not ported)
- Function prologue/epilogue saves, pointer authentication (pacia/autda/blraa auth steps), stack-size rounding, and release/destroy calls (0x1cdebd834) used only for cleanup.
- Metadata cache loads (adrp/add pairs) are folded into the typeMetadata lines.

## Still open
- Which case value the global holds, and what that case looks like on screen.
- Whether the value type in path A is ArtworkCornerStyle or RoundedCornerStyle.
- Radius numbers (none in this function).
- The animation for opening and closing Now Playing is not in this function. Not checked.

## Verification status
- No build, no run, no git. Port is literal as far as the .s allows, but it has not been compiled. Helper names (typeMetadata, witnessAt, lazyStateInit, etc.) are descriptive names for raw calls; they are not defined anywhere.
