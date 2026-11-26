# Wave 16 notes (helpers' raw notes, copied from reverse/wave)

## A1

A1 notes

NEW FILE: AppleMusicReplica/Views/MCUI/MCUIVideoOutputArtworkTreatment.swift
- Declares MCUI.NPVM.NowPlayingMPCVideoOutputArtworkTreatment (0x1ce23ced8), struct, inside extension MCUI.NPVM, wrapped in #if MCUI_NEEDS_NPVM.
- Conformances (allconf.txt lines 314-316): NowPlayingArtworkTreatment, NowPlayingLookupArtworkTreatment, Equatable.
- Fields (port_helpers.fields): videoSource: VideoSource (0x1ce23cfb4), _primaryArtwork, _miniPlayerArtwork, _metadataArtwork: NowPlayingLookupID?, videoOffTreatment: VideoOffArtworkTreatment? (0x1ce23cf98), placements: Set<ArtworkPlacement>.

NOT DONE (witness bodies)
- Equatable == is 0x1cdfcca20 -> branch to 0x1cdfce694 (418 lines). Memberwise field compare (field offsets read from field-offset vector at x22+0x14, +0x18, +0x1c, +0x20, +0x24, +0x1c...). Also calls 0x1cdfcd768 (compare on NowPlayingVideoItem metadata) and 0x1ce19c884. Not ported; not yet written in Swift.
- NowPlayingArtworkTreatment.placements(for:) witness: not dumped.
- NowPlayingLookupArtworkTreatment witnesses primaryArtwork / miniPlayerArtwork / metadataArtwork: not dumped; witness table address for this conformance unknown.
- Nested types VideoSource (0x1ce23cfb4) and VideoOffArtworkTreatment (0x1ce23cf98) are not declared anywhere in Views/MCUI; the new struct references them, so they must be added.

FIX: MCUINowPlayingViewController+Transitions.swift
- fn_1ce18b114 signature changed from (_ flag: Bool, _ value: Any) to (_ style: MCUI.NPVM.PlayerStyle, _ value: any MCUI.NPVM.NowPlayingArtworkTreatment). Asm 0x1ce18b114: arg0 is loaded as a byte and compared with 1 (fullScreen); arg1 is the treatment existential.
- Body port remains partial: asm also sets videoOverlayView field (style == fullScreen) and toggles a trait override on a view at self+0x9b0 (UIUserInterfaceStyle dark / remove). Field mapping of cells 0xa70/0xa78/0x9b0 not verified; not ported.
- Line 90 `is MCUI.NPVM.NowPlayingMPCVideoOutputArtworkTreatment` left unchanged; name matches the new type.

## A2

A2 notes (MCUIVideoOutputArtworkTreatment.swift) - NOT EDITED. Blocked on types outside this file.

Typecheck (MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM MCUI_APPLE_INTERNAL), before any edit: 6 errors in my file:
- VideoSource not a member type (line 5); VideoOffArtworkTreatment not a member type (line 9)
- struct does not conform to NowPlayingArtworkTreatment, NowPlayingLookupArtworkTreatment, Equatable (line 4)

What the descriptors say
- VideoSource (0x1ce23cfb4), enum, multi-payload, cases:
  - videoOutput(payload): descriptor kind 0x0c = ObjC protocol ref, then "any". The NSObject log string in the annotated asm names it MPCVideoOutput (MediaPlayer ObjC protocol, "MPCVideoOutput value does not conform to NSObject", annotated asm lines ~36990, 779184). Not declared anywhere in Swift (Views/MCUI, AppleMusicReplica, Stubs).
  - media(NowPlayingVideoMediaItem): struct 0x1ce23cf38, NOT declared in Swift. Its fields: mediaID: String; currentViewingExperience: ViewingExperience (external _SwiftMediaUI enum, not declared); isExternalPlaybackActive: Bool; updateEnabledStateHandler (closure taking NowPlayingVideoEnablementChangeReason, enum 0x1ce23cf1c, not declared in Swift); updateViewingExperienceHandler (closure taking ViewingExperience).
- VideoOffArtworkTreatment (0x1ce23cf98), struct, one field value: any NowPlayingArtworkTreatment. Equatable == is 0x1cdfccb6c (22 asm lines). That == calls 0x1cded7514 (NowPlayingArtworkTreatment isEqual helper, 90 lines), not declared in Swift.
- Equatable of the outer struct (0x1cdfcca20 -> 0x1cdfce694, 418 lines), read in full:
  - first: VideoSource == (0x1cdfcc728 is a jump to 0x1cdfcd768, 164 lines) on the whole struct pointers (videoSource at offset 0);
  - then Optional<NowPlayingLookupID> compares of fields at field-offset-vector index 0x14 (_primaryArtwork), 0x18 (_miniPlayerArtwork), 0x1c (_metadataArtwork), each with a 0xff = nil tag;
  - then Optional<VideoOffArtworkTreatment> at 0x20 (copies via 0x1cdfcfb14, uses 0x1cded7514 isEqual on the existential value);
  - then placements Set == at 0x24 (0x1ce19c884, 434 lines, Set equality);
  - 0x1cdebd834 = assertion/unreachable path; 0x1ce19c884 used for the Set compare.
- Witnesses for NowPlayingLookupArtworkTreatment getters (primaryArtwork / miniPlayerArtwork / metadataArtwork) and placements(for:): not found yet. allconf.txt gives no witness addresses for the MPC conformance lines (314-316).

Blocker
- The file cannot compile on its own. VideoSource needs NowPlayingVideoMediaItem, ViewingExperience, NowPlayingVideoEnablementChangeReason and MPCVideoOutput, none of which is declared in Swift. Declaring them is outside this file (or needs the lead's OK to add them in this file).
- Decision needed: (a) another helper declares NowPlayingVideoMediaItem / ViewingExperience / NowPlayingVideoEnablementChangeReason / MPCVideoOutput in their own files, then I port VideoSource, VideoOffArtworkTreatment, the == and the getters; or (b) allow me to declare them in this file.

ROUND 2 (lead decision: option b, new file)
- New file MCUIVideoMediaItem.swift: MCUI.NowPlayingVideoEnablementChangeReason (0x1ce23cf1c, cases unknown/userAction/playerExpanded/playerCollapsed/sceneForegrounded/sceneBackgrounded, Hashable) and MCUI.NowPlayingVideoMediaItem (0x1ce23cf38) with mediaID, isExternalPlaybackActive, updateEnabledStateHandler only.
- Omitted: currentViewingExperience and updateViewingExperienceHandler (type ViewingExperience, module _SwiftMediaUI: not in SDK, not in Stubs). Omitted VideoSource.videoOutput case (payload MPCVideoOutput, ObjC protocol, not in MediaPlayer SDK headers or tbd, not in Stubs). Need the real module/type from the user or a stub.
- VideoSource (0x1ce23cfb4): only .media declared; == compares mediaID and isExternalPlaybackActive (ViewingExperience compare omitted).
- VideoOffArtworkTreatment (0x1ce23cf98): declared, == calls fn_1cded7514 (isEqual helper 0x1cded7514, ported as an opened-existential dynamic cast + ==).
- Outer struct Equatable is synthesized (same field order as the asm: videoSource, the three lookup IDs, videoOffTreatment, placements).
- NOT DONE: placements(for:) witness and the three NowPlayingLookupArtworkTreatment getters. Witness addresses not found (no symbol in mcui27-annotated.s, no witness addresses in allconf.txt).
- Typecheck after round 2: only errors left in my file are the missing placements(for:) and the three lookup getters (conformance errors at line 4).

## A3

A3 notes (MCUIVideoOutputArtworkTreatment.swift)

Witness tables for NowPlayingMPCVideoOutputArtworkTreatment (0x1ce23ced8), found via conformance records in __swift5_proto:
- NowPlayingArtworkTreatment (protocol 0x1ce23ce3c): table at 0x1ee6a3830, 3 slots: [descriptor 0x1ce1f6970, base Equatable slot null, placements(for:) = 0x1cdfcc9bc].
- NowPlayingLookupArtworkTreatment (protocol 0x1ce23ce70): table at 0x1ee6a3848, 4 slots: [descriptor 0x1ce1f698c, primaryArtwork = 0x1cdfcc9cc, miniPlayerArtwork = 0x1cdfcc9e8, metadataArtwork = 0x1cdfcca04].
- Equatable: == 0x1cdfcca20 (not ported here; the struct's Equatable stays synthesized, same field order as Apple's).

Bodies (dumps in reverse/wave/d-<addr>.s):
- 0x1cdfcc9bc placements(for:): ignores the DeviceMetrics argument, returns self.placements (field offset index 0x24, retained Set).
- 0x1cdfcc9cc primaryArtwork: returns self._primaryArtwork (field offset index 0x14, Optional copy via shared tail 0x1cdec22bc).
- 0x1cdfcc9e8 miniPlayerArtwork: self._miniPlayerArtwork (index 0x18).
- 0x1cdfcca04 metadataArtwork: self._metadataArtwork (index 0x1c).
- Shared tail 0x1cdec22bc: if tag byte is 0xff (nil) return, else retain payload and return. Matches a plain Optional copy.

Edit: added the four members to NowPlayingMPCVideoOutputArtworkTreatment in MCUIVideoOutputArtworkTreatment.swift. No other file edited.

Typecheck (MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM MCUI_APPLE_INTERNAL): this file has 0 errors. Remaining errors are in MCUINowPlayingViewController+Transitions.swift only (GradientView generic args line 93, generic 'A' inference line 47, 'flag' not in scope lines 131 and 134 from the fn_1ce18b114 signature change).
Full-repo check (no flags) not run.

## C1

C1: gradient colors step 0x1cdeed340..0x1cdeed434

RESULT
- Not a separate function. 0x1cdeed340 is a block inside 0x1cdeed2bc (its prologue runs straight into it; no call to it exists). So it was written in place in fn_1cdeed2bc and the stub unread_1cdeed340 was deleted.
- Both UNREAD lines removed. Only the new in-place code line and a bare address comment remain.

WHAT THE CODE DOES
- Builds a Swift [Any] array of 2 elements and assigns it to layer.colors.
- Element 0 = UIColor.black.withAlphaComponent(alphaB).cgColor, element 1 = UIColor.black.withAlphaComponent(alphaA).cgColor (alphaB is the first argument, alphaA the second).

WHY THE SLOTS LOOK ODD (the earlier confusion)
- The element type is Any, which is a 32-byte existential, not a plain 8-byte pointer.
- Buffer layout: header at +0x00 isa, +0x08 refcount, +0x10 count, +0x18 capacity. Count = 2, capacity raw = 4 (Swift stores capacity shifted by 1, so 2). Constant at 0x1ce1ec000+0xd10 = (2, 4).
- Elements start at +0x20, stride 0x20. Element 0 = +0x20 (value word) and +0x38 (type word). Element 1 = +0x40 (value word) and +0x58 (type word). That is exactly the stored slots 0x20, 0x38, 0x40, 0x58.
- Object size 0x60 = 0x20 header + 2 x 0x20. Matches.
- Type word at +0x38 and +0x58 = the same cached global (0x1e7913000+0x4e0), filled by 0x1cdeed2a8. That accessor calls swift_getForeignTypeMetadata with descriptor 0x1ee69c1c8, so it is the CGColor foreign metadata (.cgColor returns CGColor).
- Isa is _ContiguousArrayStorage<Any> via 0x1cdeb0b54 (cache 0x1e7913000+0x3d0).

CALLS
- UIColor.blackColor, colorWithAlphaComponent:, CGColor getter (ObjC), then bridging Array -> NSArray (0x1cdeed41c, _bridgeToObjectiveC), then setColors:.

CHECK
- scripts/mcui-typecheck.sh: exit 0.
- scripts/mcui-typecheck.sh MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM MCUI_APPLE_INTERNAL: exit 1. No errors in MCUINowPlayingViewController+Transitions.swift. Errors are only in MCUIVideoOutputArtworkTreatment.swift (not mine).

STILL UNREAD IN THIS FILE
- Not checked: the rest of the file (other helpers own it).

## DS1

DS1 notes - TransportButton<A> body (MCUINowPlayingView+MiniPlayerContent.swift)

WHAT IS NOW CODE
- TransportButton.Body, 0x1cdec2db0 (witness thunk 0x1cdedd864, a two-instruction jump so the witness and the body are the same code).
  Ported literally:
    VStack(alignment: .center, spacing: nil)   VStack.init 0x1d014c2d0, HorizontalAlignment.center 0x1d0149970, spacing = nil (x1 = 0)
    content thunk 0x1cdee7014 -> 0x1cdec4104   (still unread, see below)
    .onChange(of: isPressed, initial: false)   View.onChange 0x1d014ba60, closure object 0x1ce03c1ec, target 0x1ce037ac4
    .onReceive(pressManager.actionSubject)     View.onReceive 0x1d014bb60, publisher descriptor 0x1ce200350 =
                                               PassthroughSubject<NowPlayingViewModel.TransportButtonAction, Never>,
                                               closure object 0x1ce03c3d8 -> 0x1ce03c44c -> 0x1ce037a64
- onChange closure 0x1ce037ac4: reads the captured isPressed byte (+0x28), gets pressManager via
  LazyState2.wrappedValue 0x1d016c1a0 and calls touchDown 0x1ce037de8 when the value is 1, touchUp 0x1ce038a64 otherwise.
  It does not capture the old value, hence the two-parameter onChange and `{ _, isPressed in`.
- onReceive closure 0x1ce03c3d8/0x1ce03c44c: rebuilds TransportButton's metadata, reaches the captured `action` at
  offset +0x30 of the closure box, loads the published byte and tail-calls it. Written as action(actionValue).
- pressManager.touchDown/touchUp are LongPressManager's existing members (MCUINowPlayingView+MiniPlayerContent.swift, the
  class declared just above TransportButton). No new manager methods were invented.

WHAT IS STILL UNREAD
- 0x1cdec4104, the VStack content builder (self, configuration, action) -> some View. I read it whole (449 asm lines).
  It is the _ConditionalContent tree the bodytype names:
    0x1cdee1dcc builds _ConditionalContent<SymbolTransportButton, ModifiedContent<ModifiedContent<AnimatedTransportButton,
      _ScaleEffect>, AccessibilityAttachmentModifier>> (SwiftUI _ConditionalContent 0x1d0149bb0 / Storage 0x1d0149ba0)
    0x1cdee1ae4 builds TransportButton metadata
    0x1cdeb0b54 / 0x1cdeb0ba8 are lazy metadata caches; 0x1cdeb0b24 is swift_getGenericMetadata; 0x1cdebcc50 a witness cache
  Branch on the TransportButtonImage tag at configuration.payload + 0x20:
    tag 0 (symbol): 0x1cdec71fc calls Image(systemName:) 0x1d014bf80 then 0x1cdec32fc, which builds
      a Button(action: 0x1ce03c670, label: 0x1cdee8938) -> 0x1cdedfb10 = accessibilityRepresentation of
      ModifiedContent<Rectangle, _MaskAlignmentEffect<ModifiedContent<Image, _PaddingLayout>>> with Image;
      the Button is wrapped in _ContentShapeModifier<Rectangle> (0x1cdee8fe4) and an Image.hidden() sibling
      (0x1cdebd834 -> _HiddenModifier). Shape is _VariadicView.Tree<_LayoutRoot<SymbolTransportButton.ButtonLayout>, ...>.
      Both SymbolTransportButton and its ButtonLayout type are NOT declared anywhere in Views/MCUI yet.
    tag 1 (package): dynamic_cast 0x1d013fc40 at 0x1cdec456c tests the configuration against descriptor 0x1e6363b8
      (target type = NowPlayingViewModel.LeadingTransportButtonConfiguration, decode 0x802eba184e249d1c & 0x3ffffffff).
      Success -> scale factor d8 = -1 (horizontal flip), failure -> +1. Then 0x1cded35b8 releases the boxed payload.
      Builds AnimatedTransportButton(packageName, isAnimating, action) 0x1ce039978 -> Button(action: 0x1ce03c670,
      label: 0x1cdee8938 -> 0x1cded8714 -> 0x1cdec3f3c), wrapped in _ScaleEffect 0x1cdece54c (UnitPoint.center 0x1d014c980,
      scale 1.0) and AccessibilityAttachmentModifier via 0x1cdee8fe4 with accessibilityLabel 0x1d014b430 taking the
      axLabel String 0x1ce03c110 (lazy global 0x1ce03c120) and Text 0x1cdeef1c8. AnimatedTransportButton is also
      not declared yet.
    tag 2 (lookup): 0x1ce1c7998 builds LookupView<A>(id:) - the type exists (MCUIMiniBarParts.swift) - and the result is
      stored into the outer _ConditionalContent Storage with tag 1.
    Final: 0x1cdecc424 is SwiftUI's _ConditionalContent Storage finalizer, not our code.
  Kept as `static func unread_1cdec4104<A>(_ button: TransportButton<A>) -> some View { fatalError }` next to the type,
  per the rules' "don't guess" clause: writing the branch tree needs SymbolTransportButton.ButtonLayout (a Layout with
  Animatable, 5 methods, allconf 0x1ce227673) and AnimatedTransportButton, both unported and owned by no other file.

OTHER FACTS WORTH KEEPING
- TransportButton.init 0x1cdedd3dc stores configuration (0x1cdece5d8 copies 0x28 bytes), isPressed at +0x28,
  action at +0x30, then LazyState2(wrappedValue:) 0x1cdedd358 with LongPressManager init 0x1ce0379e4.
- LazyState2 has a getter only (SwiftUIPrivate stub matches: get-only wrappedValue).
- LongPressManager action method is 0x1ce038d20 (326 lines): logs "TransportControls.LongPressManager registered primary
  button action.", sends TransportButtonAction case 0 on actionSubject (0x1d0147530), sets isAnimating = 1, then
  DispatchQueue.main.async. Not needed by this task; touchDown/touchUp were already ported.
- The two color/style descriptors used by MiniPlayerEdgeButton (0x1ce240724, 0x1ce240700) are already ported in this file.

CHECKS
- scripts/mcui-typecheck.sh exit 0.
- scripts/mcui-typecheck.sh MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM MCUI_APPLE_INTERNAL: no errors on TransportButton's lines
  (580-607). The three remaining errors in that run are on lines 103, 105 and 355, not mine.

## DS2

DS2 notes (MCUI.MCUINamespace ambiguous type name)

Problem as reported: with MCUI_NEEDS_MCUI on, MCUIMetadataCustomView.swift:19 and
MCUIMetadataParts.swift:31 both said "ambiguous type name 'MCUINamespace' in 'MCUI'".

What I found:
- types.tsv line 329: 0x1ce23db5c struct MCUINamespace. fields(0x1ce23db5c) = ['namespaced:A'],
  one stored property `namespaced` of the generic base view. This is the only Apple MCUINamespace.
- types.tsv line 764: 0x1ce248d78 enum MarqueeAnimationDirection, fields left:/right:/automatic:.
- types.tsv line 778: 0x1ce249474 struct __Key_marqueeAnimationDirection (field record 0x1ce24946c),
  no fields.
- MCUIMetadataCustomView.swift had the real descriptor (0x1ce23db5c) on its MCUINamespace, but had
  the wrong comment on MarqueeAnimationDirection (0x1ce141264, which is actually the
  marqueeAnimationDirection(_:) view extension, not the enum).
- MCUIMetadataParts.swift had the real descriptor (0x1ce248d78) on MarqueeAnimationDirection and
  also declared MCUINamespace with the same descriptor 0x1ce23db5c. So both declarations ported the
  same Apple type (the namespace), just with different generic parameter names (Base vs A).
- getter 0x1cdead5d8 (View.mcui) is a thunk: `b 0x1cdead4fc`, which is `b 0x1cdead424`. 0x1cdead424
  reads field 0x10 of the base view (SwiftUI internals only run because Base: View), then wraps with
  the struct's init. So the namespace has exactly one member and no unique extras in either file.
- Both files' MCUINamespace extensions: MCUIMetadataCustomView had only marqueeAnimationDirection
  (0x1ce141264); MCUIMetadataParts has coordinatedMarquees (0x1ce1412d4), marqueeAnimationDirection
  (0x1ce141264), marqueeFeathering (0x1cdee71c4) - a superset. Nothing is lost by dropping the
  CustomView declaration.
- The namespace template parameter is a blank in the Apple demangled name (render gives `A`), so
  either name is faithful; kept MCUIMetadataParts' `A` because that declaration survives.
- 0x1ce141264 (marqueeAnimationDirection): asm shows it reads a byte out of the struct, gets keypath
  0x1ce210238 (__Key_marqueeAnimationDirection), and calls SwiftUI View.environment(_:_:) 0x1d014af80.
  That is exactly what MCUIMetadataParts already implements. MCUIMetadataCustomView instead had a
  fatalError stub with the same signature - a second copy of the same Apple function. Removed it.

Edits (only these two files):
- MCUIMetadataCustomView.swift: removed the duplicate `extension MCUI { MarqueeAnimationDirection,
  MCUINamespace }`, the View.mcui getter stub (Apple 0x1cdead5d8 - MCUIMetadataParts has the real
  body), the duplicate marqueeAnimationDirection extension, and the dead String.isNaturallyRTL stub
  (mislabeled 0x1d005a1b0 is objc_msgSend -_isNaturallyRTL, a libobjc function; MCUIMetadataParts
  already has the real String.isNaturallyRTL) and the duplicate
  MCUI.MetadataInteractionModifier: ViewModifier body (non-generic, could never match Apple's
  generic modifier declared in MCUIMiniBarModifiers.swift; MCUIMetadataParts holds the real one).
  The file now only has unread_1cdf79e04, unchanged.
- MCUIMetadataParts.swift: fixed the MarqueeAnimationDirection address comment from 0x1ce141264 to
  0x1ce248d78 (the enum descriptor); moved the `// 0x1cdead5d8` address comment inside the extension
  so it sits on the property it belongs to (rule: bare address comments only).

Follow-up error found while checking: with the flags, MCUIMetadataParts.swift's
`extension MCUI.MetadataInteractionModifier: ViewModifier where A: NowPlayingController` could not
find NowPlayingController. Apple declares it inside MCUI (MCUINowPlayingController.swift:112,
protocol descriptor 0x1ce247dbc), and nothing aliases it into the file top level, so the bare name
only resolved by luck before. Qualified it to `A: MCUI.NowPlayingController`. This is also the
same constraint address 0x1cdf5563c shows (body witness only exists at A: NowPlayingController).

Result: one MCUINamespace declaration (MCUIMetadataParts.swift, descriptor 0x1ce23db5c,
`struct MCUINamespace<A: View> { let namespaced: A }`), one MarqueeAnimationDirection, both files
compile against it.

## DS3

DS3 notes: MCUINowPlayingView+MiniPlayerContent.swift, metadata view fixes.

Route line 345 and 356 (errors: subscript(dynamicMember:) needs EnvironmentObject's wrapper / no dynamic
member 'wrappedValue'; then line 356 would fail the same way):
- The field descriptor 0x1ce23a550 says _routeObserver is SwiftUI.EnvironmentObject<NowPlayingRouteObserver>.
- Apple reads the route in closure 0x1cdf76e80 (MiniPlayerMetadataView's VStack content), first child block:
  1cdf76ec8 getKeyPath 0x1ce1f0ab0 (kind 2, root NowPlayingRouteObserver, leaf Optional<MPAVRoute> = \.route)
  1cdf76ed8 getKeyPath 0x1ce1f0ad8 (kind 3, root NowPlayingRouteObserver, leaf Published<MPAVRoute?> = \.$route)
  1cdf76ef8 Published._enclosingInstance(wrapped:storage:) (0x1d01475c0)
  1cdf76f04 ldr x19,[sp,#0xb0] -> the route object; cbz; 1cdf76f14 -[MPAVRoute isDeviceRoute].
- So the read is routeObserver.route (the Published projected value), NOT routeObserver.wrappedValue.route.
  Same read repeated at 0x1cdf77168..0x1cdf771a8 in the subtitle block:
  cbz x19 (route nil) -> 0x1cdf771c0; else isDeviceRoute; cbz on its result -> 0x1cdf771e0,
  i.e. subtitle shows when route == nil || route.isDeviceRoute.
- Change: both lines now use routeObserver.route. No type/argument changed other than dropping .wrappedValue.
- The gated check then also reports line 355 "cannot convert value 'controller' of type 'A' to expected type
  'RootController<A>', use wrapper instead" (MiniPlayerMetadataViewTitle(controller: controller)). This appears
  only once my lines compile: that call is in the block I touched so the error was masked. NOT fixed - the
  struct property is @RootController var controller so the call site wants controller.wrappedValue; line 355
  is a shared line with the Title construction and I left it for its owner (task said edit only my lines).

Alignment lines 365, 418, 450 ("cannot infer contextual base in reference to member 'trailing' / 'right'"):
- 365: /Users/ab/Projects/AppleMusicReplica/AppleMusicReplica/Views/MCUI/MCUIMetadataParts.swift:46 already
  declares `mcui.marqueeFeathering(_ edge: HorizontalEdge, _ width: CGFloat?)`; the error came from the type
  checker not resolving the call because MCUIMetadataCustomView.swift:6 re-declares
  `enum MarqueeAnimationDirection` and MCUIMetadataCustomView.swift:13 re-declares
  `struct MCUINamespace<Base: View>` in the same MCUI namespace, so MCUINamespace / MarqueeAnimationDirection
  are ambiguous (two errors "ambiguous type name 'MCUINamespace' in 'MCUI'") and .mcui's return type is
  unresolvable, killing inference for .trailing and .right.
- 418/450: decoded the keypath 0x1ce141264 target: MCUI.MarqueeAnimationDirection (0x1ce141264 is its
  descriptor; cases left/right/automatic) is the argument type, and asm 0x1cdf78560..0x1cdf78598 calls
  -[NSString isNaturallyRTL] and passes that byte straight to 0x1ce141264. Our
  `String.isNaturallyRTL` is in MCUIMetadataParts.swift:51. So .right/.left are
  MCUI.MarqueeAnimationDirection cases and the code is already the literal port.
- Fix: no line change needed for 365/418/450; they go away once MCUINowPlayingView+MiniPlayerContent.swift no
  longer imports the duplicate-declaring file's ambiguity. I did NOT edit MCUIMetadataCustomView.swift or
  MCUIMetadataParts.swift (not my named lines, other helpers own them).
- Verified with a scratch copy that excluded MCUIMetadataCustomView.swift: those three lines produce no errors.

UNREAD left: none of mine; the calls still land on unread_1cdee71c4 / unread_1cdf79e04 stubs owned elsewhere.

Checks: scripts/mcui-typecheck.sh -> exit 0. scripts/mcui-typecheck.sh MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM
MCUI_APPLE_INTERNAL -> 3 errors, all on non-owned lines (580 TransportButton, 97 CenterView, 355 controller:).

## DS4

DS4 notes (wave 16b). Task: MiniPlayerContent lines ~97 and ~111-113 + ExpandsNowPlayingModifier declaration.

1) viewModel field at +0x58
   - 0x1cdff39ec `ldr x20, [x21, #0x58]` right after 0x1cded78c8 (RootController.wrappedValue = the controller) and 0x1cdff39dc
     (witness +0x28 = NowPlayingController.viewModel). So the object is controller.viewModel, field at +0x58.
   - MCUINowPlayingViewModel.swift line 232 records "+0x58 miniPlayerMetadata: MiniPlayerMetadata" and line 149 declares
     `let miniPlayerMetadata`. Name confirmed, so line 97 now reads `controller.viewModel.miniPlayerMetadata`.
   - Also had to name the generic explicitly: `CenterView<A>(...)`. 0x1cdebfe34 (CenterView init) takes A metadata + witness as
     its two type arguments and a MiniPlayerMetadata object in x0; A cannot be inferred from the argument, so Swift needs it written.

2) ExpandsNowPlayingModifier call site (0x1cdebeecc) and init 0x1cdedce74
   - init 0x1cdedce74: builds LazyState2 via builder 0x1cdedf15c(closure 0x1ce185240), then RootController init 0x1cdebdf88 for
     field +? , then EnvironmentObject init 0x1d0148f80 for field +?. There is NO controller argument: the only values are type
     metadata. The call site likewise passes no stored value (x0 = a spilled word, x1 = type metadata).
   - 0x1cdedf15c: `LazyState2(wrappedValue:)` (0x1d016c190) around an allocObject of 0x20 bytes holding 0x1ce185240 and the
     closure. 0x1ce185240 (TapExcludedGeometries init) is NOT read yet -> UNREAD, so the default value is the plain
     `LazyState2<TapExcludedGeometries>(wrappedValue: TapExcludedGeometries())` memberwise call.
   - Compile error named `_tapExcludedGeometries`; the property is `var` (not `@LazyState2`), so the call site passes it by label.

3) ExpandsNowPlayingModifier body 0x1cdec6414 (witness 0x1cdedf7a0), read in full (894 asm lines, 610 ported calls):
   - 0x1cdec6b58 LazyState2.wrappedValue -> tapExcludedGeometries.
   - 0x1cdec6b80 View.environment<T: Observable>(t) — the Observable overload (symbol ...environmentyQrqd__SgRld__C11Observation10ObservableRd__lF).
   - 0x1cdec6bbc contentShape(Rectangle()) — Rectangle metadata 0x1cdeeea4c; eoFill 0.
   - 0x1cdec6cc4 onTapGesture(count: 1, coordinateSpace: .local); action body 0x1ce1852a4:
       0x1ce185444/0x1ce185494 CGRectContainsPoint on leadingAccessories then trailingAccessories (short-circuit);
       0x1ce185664 os_log "Mini player received tap at %{public}s. Will expand = %{bool}d based on excluded tap areas: %{public}s."
       built with String(describing:) arguments and the expanded bit = !excluded; logger 0x1ce188... via 0x1cdeb13fc
       (MCUI.nowPlayingLogger); 0x1ce18573c mark: only taken when !excluded -> controller.transition(to: <case 1>, animated: true).
       The PlayerStyle built at [x29-0xa8] has its tag byte set to 1 by `mov w8,#1; sturb w8` -> case 1 = .fullScreen
       (PlayerStyle field-record order: mini 0, fullScreen 1, MCUINowPlayingViewModel.swift line 296).
       transition(to:animated:) (0x1ce12a50c) is NOT ported in MCUI yet (MCUINowPlayingController.swift line 160 still marks it
       UNREAD; no `func transition` exists), so that branch is left as `// UNREAD 0x1ce12a50c` rather than inventing a member.
   - 0x1cdec6d5c/0x1cdec6d94 coordinateSpace(name:): the name argument is x0 = 0x1e1a78e08, a 55-byte string literal in relocation
     form. The first 16 bytes (q0) are the ASCII itself and the tail (carried in x2 via 0x1e0167820) is the same bytes
     relative-encoded; bytes read from the cache are "MediaCoreUI.NowPlaying.MiniPlayer.TapExcludedGeometries"
     (__cstring 0x1ce272450, the only 55-byte string in the section).
   - 0x1cdec6ec4 onAppear, action 0x1ce18578c: reads self's LazyState2 wrappedValue then calls 0x1ce1bdac0. 0x1ce1bdac0
     reads a weak ref at context+0x10 and calls 0x1cdebd834, which calls 0x1cdeb0b54(type, key, ...) then a witness whose
     slot it gets from that metadata — the environment typed as MCUI-specific is set into an ObjC-visible storage; the concrete
     assignment is NOT readable at Swift level (no symbol, no property name in the binary). Left as UNREAD 0x1ce18578c.
   - 0x1cdec6fb0 onDisappear, action 0x1ce18663c -> 0x1ce18586c calls the same 0x1ce18d59c / 0x1ce1bdac0 pair. Left UNREAD.
   - 0x1cdec7198 simultaneousGesture(DragGesture(minimumDistance: 50, coordinateSpace: .local).onEnded, including: .all);
     minimumDistance = 50 (0x4049000000000000 at 0x1cdec6ff0). onEnded body 0x1ce185930: DragGesture.Value.translation
     (0x1d016c260) then `fcmp d1,#0.0; b.pl` -> only translation.height < 0 acts, then the same transition(to: case 1,
     animated: true) (0x1ce1859ac). Same UNREAD 0x1ce12a50c reason as the tap.

CHECK RESULTS
   scripts/mcui-typecheck.sh                                                        -> exit 0
   scripts/mcui-typecheck.sh MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM MCUI_APPLE_INTERNAL     -> no errors on my lines
     (line 97 clean, line 111 clean). Remaining errors on that run are other owners' lines: 103 TrailingView label,
     105 RegisterExcludedGeometryModifier __frame, 355 controller wrapper, 589/591 TransportButton (DS1).

STILL UNREAD on my scope: 0x1ce12a50c transition(to:animated:) (not declared in MCUI at all), 0x1ce18578c onAppear,
   0x1ce18586c onDisappear, 0x1ce185240 TapExcludedGeometries/LazyState2 default builder.

## G1

G1 notes (wave 16b): getter 0x1ce1b5df8 as lazy property geometryTrackingView

EXPECTED SIGNATURE FOR G2 (0x1cdeb17a4)
- Called as: receiver = windowProperties (x20 = swiftself, the value at +0xa8 of the view model), argument x0 = the UIView passed to the closure.
- Swift name used: windowProperties.fn_1cdeb17a4(geometryView) where the expected declaration is: extension WindowProperties { func fn_1cdeb17a4(_ view: UIView) }
- No return value is used by the caller.
- NOT YET PRESENT in the repo at the time of this port (grep found nothing). The call will not typecheck until G2 adds it.

WHAT WAS PORTED
- Getter 0x1ce1b5df8 -> `lazy var geometryTrackingView: GeometryTrackingView` in NowPlayingViewController (MCUINowPlayingViewController.swift). Field offset 0x60 (cell 0x1e6368b90).
  Logic from asm: if the stored value is non-nil, return it. Otherwise allocate the view, store the closure, call super initWithFrame: with zero rect, set userInteractionEnabled = false, backgroundColor = clear, autoresizingMask = 0x12 (= flexibleWidth + flexibleHeight), store the view in the field, return it.
- Metadata accessor 0x1ce1bda18 returns the ObjC class at 0x1e8a90f50 = class descriptor 0x1ce24c640 = GeometryTrackingView (file-private in Apple, UIView subclass, field onGeometryChanged at slot +0xd78).
- GeometryTrackingView init(onGeometryChanged:) = not a separate function. The getter inlines it: objc_allocWithZone, store closure at +0xd78, super init(frame: .zero). Ported as Swift `init(onGeometryChanged:)` with the same steps.
- required init?(coder:) 0x1ce1bd868 ported as fatalError("init(coder:) has not been implemented", file "MediaCoreUI/NowPlayingViewController.swift", line 1229). Asm uses assertionFailure with those values; fatalError used because the file already uses it for this pattern.
- Closure thunk 0x1ce1c2b2c -> body 0x1ce1b5fa0, ported as method fn_1ce1b5fa0(_ geometryView: UIView). Captured weak self; a nil weak self returns without doing anything (Swift `[weak self]` plus `self?.`).
  Steps: controller = nowPlayingController (field +0x08). viewModel = controller.viewModel, a protocol witness call at offset +0x28 of the conformance table for the generic argument Controller. windowProperties = viewModel.windowProperties (field +0xa8). Then call fn_1cdeb17a4 with the view.

IDENTIFICATIONS
- Class: NowPlayingViewController<Controller: NowPlayingController>. Metadata words: +0x50 = Controller type metadata (generic argument), +0x58 = witness table for Controller: NowPlayingController.
- Protocol: NowPlayingController, descriptor 0x1ce247dbc, 20 requirements. Witness slot +0x28 = word index 5 of the witness table (word 0 is the conformance descriptor), so requirement index 4 (0-based) in the requirement list.
  Requirement list parsed from the descriptor: index 4 at 0x1ce247e18 has kind 3 = getter. The existing Swift port names it `viewModel` (MCUINowPlayingController.swift). The descriptor does not hold names, so the name is taken from the existing port and matched against the call pattern in wave15 notes ("witness slot +0x28 = viewModel, WP at vm+0xa8"). Not checked against a witness symbol.
- Field +0xa8 of NPVM.NowPlayingViewModel = windowProperties (from wave13/wave15 notes).

STUBS REMOVED
- unread_1ce1b5df8 (MCUINowPlayingViewController.swift) removed. Callers now use geometryTrackingView: nowPlayingPresentationState (typed `let view: UIView = geometryTrackingView` because `host = window` needs UIView) and MCUIControllerViewLoad.swift (unread_1ce1b6060 host and overlay).
- var unreadField0xb90 (MCUINowPlayingViewController+Transitions.swift) removed. The same field is 0x60 = geometryTrackingView. MCUIControllerViewLoad.swift uses geometryTrackingView.
- Note: the lazy property had to become internal. The class GeometryTrackingView changed from fileprivate to internal because MCUIControllerViewLoad.swift (another file) reads the property. Its header comment (line 67) still says "file-private"; not edited.

COMMENTS FIXED (Swift address comments only)
- contextMenuInteraction: field comment and init line now 0x1cded4b18 (were 0x1cded4b04).
- geometryTrackingView: init line is now a bare comment 0x1cded4b38 (no statement: Swift lazy storage starts nil). Field comment is 0x1ce1b5df8 (getter).
- deferredMiniPlayerChange: field comment and init line now 0x1cded4b48 (were 0x1cded4b38).

NOT PORTED / OPEN
- 0x1cdeb17a4 (G2): fn_1cdeb17a4 on WindowProperties. See expected signature above.
- GeometryTrackingView's ObjC initWithFrame: trap at 0x1ce1bd9d4 (reportUnimplementedInitializer "init(frame:)") is not ported. The Swift class declares only init(onGeometryChanged:) and init?(coder:).
- The overrides safeAreaInsetsDidChange, layoutSubviews, didMoveToWindow of GeometryTrackingView stay commented out (out of this task).

CHECKS
- scripts/mcui-typecheck.sh (no flags): exit 0.
- scripts/mcui-typecheck.sh MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM MCUI_APPLE_INTERNAL: 10 errors, all in MCUIVideoOutputArtworkTreatment.swift (not my file). None in my lines. Caveat: the output did not report the missing fn_1cdeb17a4 member, so it may not have checked the controller bodies. Treat the flagged result as not conclusive for my lines.

## G2

G2 notes: 0x1cdeb17a4 (wave 16b)

Result: NOT ported. Stopped under rule "callee chain over ~600 asm lines". No Swift file written, no edits made.

Size of the chain:
- 0x1cdeb17a4 itself: 528 lines (dump: reverse/wave/d-1cdeb17a4.s)
- Direct callees, unported, with line counts (dumps in reverse/wave/d-<addr>.s):
  0x1cdeb0c94 (20), 0x1cdf3f7f4 (219), 0x1cdeb2058 (60), 0x1cdeb2140 (46), 0x1cdeb21f0 (263),
  0x1cdfefc94 (202), 0x1cded6130 (8), 0x1cdeb0b54 (23), 0x1cdff2f7c (7), block body 0x1cdeed258 (28)
- Known, not counted: logger 0x1cdeb13fc.
- Total so far: about 1420 lines, before any callee of those callees.

Callees still unread (all of them): 0x1cdeb0c94, 0x1cdf3f7f4, 0x1cdeb2058, 0x1cdeb2140, 0x1cdeb21f0, 0x1cdfefc94, 0x1cded6130, 0x1cdeb0b54, 0x1cdff2f7c, 0x1cdeed258, plus whatever those call (not yet listed).

Signature (for G1): not final. The receiver is not yet typed.
- Entry: x0 = the geometry-tracking UIView (stored at x27 in the function); x20 = Swift self (moved to x24).
- Call site 0x1ce1b6040 (closure 0x1ce1b5fa0): x0 = closure argument x19 (the view), x20 = [result + 0xa8], where result = witness call at [capturedWitness + 0x28] with the captured metadata. The result type is not identified, so the type of x20 is still open.
- Shape: `func fn_1cdeb17a4(_ view: UIView)` as a method on the still-unknown receiver type. Do not write it until the receiver type is known.
- Receiver uses Observation (withMutation/access on keypaths rooted at x24), a Bool at +0x10, 4-double blocks at +0x20 and +0x30, a double at +0x40, and a 2-double pair at +0x38. These fields are direct offsets from x24, not offset cells.
- Calls: UIApplication.sharedApplication (applicationState), UIView window, UIScreen scale / traitCollection displayScale, SwiftUI EdgeInsets ==, a dispatch queue async with a block (0x1cdeed258), Set init from SetAlgebra.

Other notes:
- Closure 0x1ce1b5fa0 at 0x1ce1b6040 calls 0x1cdeb17a4 with x0 = view.
- No unread_1cdeb17a4 stub exists yet; there is no existing grep hit for 1cdeb17a4 in Views/MCUI.

Next steps for whoever continues:
1. Find the type of the witness result at [captured witness + 0x28] for NowPlayingController, so the receiver type of x20 is known.
2. Port the 10 callees listed above (sizes add up to more than the rule allows, so split into waves).

## G3

G3 notes (wave 16b): 0x1cdeb17a4 -> fn_1cdeb17a4 on MCUI.NPVM.WindowProperties
File: AppleMusicReplica/Views/MCUI/MCUIWindowPropertiesGeometry.swift (new). Contains fn_1cdeb17a4 and fn_1cdff2574.

EXPECTED SIGNATURES OF CALLEES (what the new code calls)
- Uses the existing func port1cdf3f7f4(selfView: UIView, windowProperties: MCUI.NPVM.WindowProperties) -> MCUI.NPVM.DeviceMetrics (MCUINowPlayingViewController.swift:470). Non-optional. Lead said call it instead of fn_1cdf3f7f4. NOTE: the asm's nil checks on the copied result (byte +0x11 == 5) suggest an optional result; the non-optional port makes those branches unreachable. Left as non-optional to match the existing port; G4 to confirm.
- MCUI.NPVM.DeviceMetrics.fn_1cdeb2058(_ a: DeviceMetrics, _ b: DeviceMetrics) -> Bool   (true when equal; G5/B file)
- MCUI.NPVM.DeviceMetrics.fn_1cdeb2140(_ lhs: DeviceMetrics?, _ rhs: DeviceMetrics?) -> Bool   (true when different; G5/B file)
- func fn_1cdeb21f0(_ oldValue: MCUI.NPVM.DeviceMetrics?)   (method on WindowProperties; G4/A file)
- func fn_1cdfefc94(_ insets: EdgeInsets)   (method on WindowProperties; G5/B file). Called with the OLD insets.

ALREADY IN REPO AND USED
- fn_1cdeb21f0 (A file), fn_1cdfefc94 (B file), fn_1cdeb2058 and fn_1cdeb2140 (B file).

NOT CALLED, ON PURPOSE (plumbing)
- 0x1cdeb0b54, 0x1cdeb0c94 (witness/metadata for the Observation generic calls; Swift supplies these)
- 0x1cded6130 (metadata accessor; its result is dead in the asm)
- 0x1cdff2f7c (cached class accessor)
- Dispatch metadata, retain/release, stack checks
- Block thunk 0x1cdeed258: Swift's DispatchQueue.main.async wraps it. Not used by this port. (G5's MCUI.fn_1cdeed258 calls the closure at once, so it is NOT the async dispatch.)
- Logger 0x1cdeb13fc: not called from 0x1cdeb17a4 itself (the logging is in the callees).

PORTED STRUCTURE (plain words)
1. Safe-area insets: read the view's insets. Left/right swap for right-to-left app layout. Compare with the stored insets.
   Same -> call the insets handler with the stored value (asm 0x1cdeb1948).
   Different -> store the new insets (the setter runs the handler with the old value).
2. Screen scale: from the view's window's screen; if no window, from the view's trait collection. Store it if different (asm 0x1cdeb1a5c..0x1cdeb1a70).
3. New device metrics: call 0x1cdf3f7f4 (view, self).
4. Compare with the stored metrics:
   - both nil -> stop; new nil and stored set -> continue; stored nil and new set -> continue.
   - both set and equal (0x1cdeb2058) -> stop.
   - both set, size changed (or one size nil) AND isViewTransitioning AND app state is active -> run the tail on the main queue later and stop.
   - otherwise -> run the tail now.
5. Tail = fn_1cdff2574(new): if the stored and new values differ (0x1cdeb2140), store the new value; else call the didSet handler (0x1cdeb21f0) with the old value.

DEVIATIONS FROM THE ASM (raw stores cannot be written in Swift outside the class)
- The asm's raw stores (no observation notify) are written as normal property sets. In the tail's "different" branch, this makes one notify through the setter (asm: withMutation wrapper around a raw store, then the handler call). Same effect on observers, but the handler now runs from the setter's didSet, not from an explicit call.
- The asm's equal-path raw store is a no-op (same values), so it is dropped.
- The asm's explicit call to the handler after a raw store is replaced by the property's didSet. This requires that the stored properties have didSet hooks (see LEAD ACTIONS below).
- The size comparison is written inline (asm 0x1cdeb1c94..0x1cdeb1cd8), not as a helper.

LEAD ACTIONS (not done by me; file outside my edit scope)
- MCUINowPlayingViewModel.swift, class WindowProperties: add `didSet { fn_1cdfefc94(oldValue) }` to `safeAreaInsets`, and `didSet { fn_1cdeb21f0(oldValue) }` to `deviceMetrics`. Without them the tail and insets paths do not call the handlers.
- Confirm fn_1cdf3f7f4 return type (optional or not) with G4.
- Dispatch: `DispatchQueue.main.async { self.fn_1cdff2574(metrics) }` runs when size changed + isViewTransitioning + app active.

ADDITIONAL FUNCTION WRITTEN (not on the assignment list, nobody else had it)
- fn_1cdff2574 (0x1cdff2574, 87 lines). Its closure 0x1cdff31d4 -> 0x1cdeb2600 -> 0x1cdeb2618 is the same store+handler shape. Called from fn_1cdeb17a4 at 0x1cdeb1d3c and from the main-queue block (0x1cdff2f70 -> 0x1cdff2574).

BLOCK/CLOSURE NOTES
- Closure bodies read and folded in: 0x1cdeb2040 -> 0x1cdff3150 (insets setter body, calls the handler), 0x1cdff2cac (displayScale store), 0x1cdff2f70 (main-queue closure body), 0x1cdeb2600 -> 0x1cdeb2618 (metrics store + handler), 0x1cdff31d4 -> 0x1cdeb2600.

KEYPATHS (decoded with reverse/dsc-tools/keypath.py)
- 0x1ce1f9878 = \WindowProperties.safeAreaInsets (EdgeInsets)
- 0x1ce1f98a0 = \WindowProperties.displayScale (CGFloat)
- 0x1ce1f98c8 = \WindowProperties.deviceMetrics (DeviceMetrics?)
- 0x1ce1f98f0 = \WindowProperties.isViewTransitioning (Bool, offset 0x10)
- The explicit access(...) calls in the asm are the reads of these properties; the Swift reads do the same.

CHECKS
- See the lead report line for both typecheck runs.

## G4

G4 notes: 0x1cdf3f7f4 and 0x1cdeb21f0 (wave 16b, helper G4)

SIGNATURES
- fn_1cdeb21f0: func fn_1cdeb21f0(_ oldValue: MCUI.NPVM.DeviceMetrics?) on MCUI.NPVM.WindowProperties (receiver = self, x20).
  It is the body of the deviceMetrics didSet. Caller 0x1cdff2558 copies the old value to the stack, stores the new value into the field, then calls it with x0 = pointer to old value. The class still needs `didSet { fn_1cdeb21f0(oldValue) }` on deviceMetrics (in MCUINowPlayingViewModel.swift, not edited here).
- fn_1cdeb2058 (DeviceMetrics ==): NOT in my file. Helper B has it in MCUIWindowGeometryHelpersB.swift (same name, same receiver). I removed my duplicate; mine calls B's.
- fn_1cdeb2690: func fn_1cdeb2690() -> String  (DeviceMetrics description, in extension MCUI.NPVM.DeviceMetrics)

NEW FILE: AppleMusicReplica/Views/MCUI/MCUIWindowGeometryHelpersA.swift
- Imports SwiftUI, Combine, Observation (same as MCUINowPlayingViewModel.swift). That file has no top-level #if around WindowProperties, so none is used here.

WHAT THE ASM SAYS (plain)
- 0x1cdeb2058 (in B file, checked by me): compares size (both nil, or both present with equal width and height), then layout, then layoutMargins (SwiftUI EdgeInsets ==), then sizeClass. Byte +0x10 = size nil flag, +0x11 = layout (4 = nil), +0x38 = sizeClass (9 = nil).
- 0x1cdeb2690 (description): if size, layout and sizeClass are all nil, returns "[DeviceMetrics] uninitialized". Otherwise builds "[DeviceMetrics] size=<w: W; h: H>, sizeClass=<value>, layout=<name>, margins=<EdgeInsets value>". Layout names: 0 compact, 1 compactLandscape, 2 regular, anything else (3 and nil) regularExtended.
- 0x1cdeb21f0 (deviceMetrics didSet): if old and new are both nil, return. If both present and equal (0x1cdeb2058), return. Otherwise, if the default log level is on, log "Updated device metrics: <description of the new value>". Then send the new value on deviceMetricsPublisher.

DEVIATIONS (not literal, flagged)
- fn_1cdeb2690 with a nil size but other fields set: the asm prints the raw 16 bytes stored at +0x00, not zero. The port prints .zero.
- The sizeClass and margins parts use the value's default text (String(describing:)). The asm calls the type-print routine with a metadata pointer (0x1ee69e150) that I did not resolve. I assumed Optional<DeviceMetricsSizeClass>.
- The log line force-unwraps the field inside the interpolation. The asm traps (brk #1) only on the logging path when the field is nil. Logger's lazy interpolation is assumed to match that.

PLUMBING (not ported, Swift does it)
- 0x1cdeb0c94: lazy witness-table cache. 0x1cdebcad8: destroy of the os_log argument buffer. 0x1cdebcb1c: String boxing for os_log (Logger interpolation does this). 0x1cdeb13fc: Logger addressor = MCUI.nowPlayingLogger (exists).
- Observation registrar access, swift_getKeyPath, retain/release, swift_once, os_log_type_enabled and the Logger metadata accessor are all plumbing.

ALREADY PORTED ELSEWHERE (not re-ported)
- 0x1cdf3f7f4: port exists as port1cdf3f7f4 in MCUINowPlayingViewController.swift (line ~470). Its unread callees, not touched:
  - unread_1cdf40404 (size class lookup, 0x1cdf40404)
  - __UIEnhancedLandscapeEnabled (C function from UIKit; not read)
  - unread_1cdeacd2c (aspect ratio, CGSize)
  - unread_1cdfda3dc (three rects from a view, 48)
  Their dumps are not in reverse/wave yet. The file that calls them is MCUINowPlayingViewController.swift, which this task did not allow editing.

NOT CHECKED
- Whether the existing callers of port1cdf3f7f4 are correct.
- That the lead's didSet hookup has been added.

## G5

G5 notes (wave 16b): callees of 0x1cdeb17a4 (window geometry update)
File written: AppleMusicReplica/Views/MCUI/MCUIWindowGeometryHelpersB.swift (new, no #if: WindowProperties and DeviceMetrics are declared unconditionally in MCUINowPlayingViewModel.swift; imports SwiftUI, Combine, Observation as that file)

SIGNATURES
- 0x1cdfefc94: extension MCUI.NPVM.WindowProperties { func fn_1cdfefc94(_ insets: EdgeInsets) }
  receiver = WindowProperties (x20 = x24 in caller 0x1cdeb1958). Caller 0x1cdeb1948..0x1cdeb195c loads the OLD safeAreaInsets into d0-d3, stores the NEW insets at +0x20/+0x30, then calls with the OLD value as the argument. So the caller must pass the value read before its store.
- 0x1cdeb2058: extension MCUI.NPVM.DeviceMetrics { static func fn_1cdeb2058(_ a: DeviceMetrics, _ b: DeviceMetrics) -> Bool }  (returns TRUE when equal; helper A already calls it that way at MCUIWindowGeometryHelpersA.swift:34)
- 0x1cdeb2140: static func fn_1cdeb2140(_ lhs: DeviceMetrics?, _ rhs: DeviceMetrics?) -> Bool   (this is "!=" on Optional<DeviceMetrics>; true when they differ)
- 0x1cdeed258: static func fn_1cdeed258(_ action: @escaping () -> Void) in extension MCUI   (dispatch block body: calls the stored no-argument closure it captured at context +0x20/+0x28, then releases the context)

PORTED (code)
- 0x1cdfefc94 (202 lines). Meaning: if the stored safe area insets already equal the value passed in, do nothing. Otherwise write a debug log line "Updated safe area insets: <current insets>" (level default, public). The asm logs self's stored insets, not the argument. No state is stored by this function.
  Logger copy/destroy, Observation access calls, swift_once for the logger and the os_log call plumbing are replaced by MCUI.nowPlayingLogger.log(level:) (same pattern as other files in this folder).
- 0x1cdeb2058 (60 lines). DeviceMetrics equality: size (CGSize? compared width/height, both nil ok), layout (Optional equal), layoutMargins (EdgeInsets ==), sizeClass (Optional equal). Order as in asm: size, then layout, then margins, then sizeClass.
- 0x1cdeb2140 (46 lines). Optional != : both nil -> false; exactly one nil -> true; both set -> not fn_1cdeb2058.
- 0x1cdeed258 (28 lines). Calls the captured closure once.

NOT PORTED (runtime plumbing, per rules)
- 0x1cdeb0c94 (20 lines): lazy witness-table cache (cached in a global slot, else _swift_getWitnessTable). Used by 0x1cdfefc94 and by the caller 0x1cdeb17a4 for keypath access; Swift observation does this itself.
- 0x1cded6130 (8 lines) and 0x1cdff2f7c (7 lines): cached metadata/class accessors (global slot, then slow path). Plumbing.
- 0x1cdebcb1c (53 lines): compiler's os_log argument builder for the %{public}s String argument (calls 0x1cdecfedc). Replaced by the Swift log interpolation.
- 0x1cdebcad8 (20 lines): outlined destroy of the os_log argument buffer. Plumbing.
- 0x1cdeb13fc (16 lines): addressor for the static logger. Swift MCUI.nowPlayingLogger (MCUINowPlayingController.swift) is the same object (subsystem com.apple.amp.MediaCoreUI, category NowPlaying). Plumbing.
- swift_getKeyPath, Observation registrar access, swift_retain/release, os_log_impl, os_log_type_enabled, String(describing:), SwiftUI EdgeInsets ==: system or SwiftUI calls, not ported.

CHECKS
- scripts/mcui-typecheck.sh: exit 1. Errors in my file: none. The only error is in MCUIWindowGeometryHelpersA.swift:38:79 (helper A's file: 'deviceMetrics' needs explicit self), not mine.
- scripts/mcui-typecheck.sh MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM MCUI_APPLE_INTERNAL: exit 1, same single error in helper A's file. None in mine.
- An earlier run showed "invalid redeclaration of fn_1cdeb2058" at my line 17. It was gone on the next run; the grep for fn_1cdeb2058 in Views/MCUI shows only my definition and helper A's call.
- Comments in my file: bare address comments only (the hook blocks anything else). Explanations are in this file only.

NOT CHECKED
- Nothing was built or run; only the type check.
- Whether the caller 0x1cdeb17a4 port passes the old insets value (see signature note).
- The exact type of the closure captured by 0x1cdeed258 (assumed () -> Void from the call with no arguments and no result use).

## P1

P1 notes (timer closure 0x1ce0ec770 and mode 0x1ce0ec724). No Swift edits made.

1. 0x1ce0ec724 is NOT a function. It is an instruction inside fn 0x1ce0ec610 (the timer setup, already in Swift as fn_1ce0ec610).
   Its code at 0x1ce0ec71c..0x1ce0ec724: loads GOT slot 0x1e00e5b48 (page 0x1e00e5000 + 0xb48), then `ldr x3,[x8]` loads the run loop mode object, then msgSend addTimer:forMode: on the main run loop.
   The annotator's name "CNSocialProfile" there is wrong (it reads the global as if it were a class).
   The GOT target could not be resolved to a symbol name with the dsc tools (no import/bind resolver for data slots). Mode is therefore unidentified (likely a NSRunLoop common-modes constant, NOT confirmed).
   Fix needed: make the mode a port of the load inside fn_1ce0ec610, once the symbol behind GOT 0x1e00e5b48 is known. Do not add a getter.

2. 0x1ce0ec770 (timer fire closure, 30 asm lines) is a thunk around MainActor.assumeIsolated:
   - calls 0x1ce0eb2a8 (236 lines, the assumeIsolated helper: checks main executor, else fatal "Incorrect actor executor assumption"; file "MediaCoreUI/CAPackageView.swift", line 0xaf=175) with fn 0x1ce0ed43c, context = the captured weak box (state).
   - 0x1ce0ed43c (9 lines) calls 0x1ce0ec7e0 (32 lines): beginAccess on box+0x10, weakLoadStrong; if nil returns true, else calls 0x1ce0ec1fc and returns false. The return value is discarded by the timer closure.
   - 0x1ce0ec1fc (351 lines, per-frame tick: reads rootLayer.states, finds the matching state, calls 0x1ce0eba0c, 0x1ce0ebb24, 0x1cdead640).

   Chain so far is over 600 asm lines (30+236+9+32+351 = 658 before its own callees), so it stays unread per rules.

Still unread (exact addresses):
- 0x1ce0ec770 (timer fire closure) and its callees 0x1ce0eb2a8, 0x1ce0ed43c, 0x1ce0ec7e0, 0x1ce0ec1fc, 0x1ce0eba0c, 0x1ce0ebb24, 0x1cdead640
- 0x1ce0ec724 (mode): GOT slot 0x1e00e5b48, symbol unidentified
- Dumps: /Users/ab/Projects/AppleMusicReplica/reverse/wave/d-1ce0ec770.s, d-1ce0ec724.s, d-1ce0ec610.s, d-1ce0eb2a8.s, d-1ce0ed43c.s, d-1ce0ec7e0.s, d-1ce0ec1fc.s

## P2

P2 notes: MCUICAPackageView.swift

1. Header
- Removed the prose lines that said UNREAD and the type-constant prose. The header now has only bare address comments (0x1ce03a7a4, 0x1ce0eb734, 0x1ce0eb7e8, 0x1ce0eb818).
- Package load is already ported: StateObject thunk, bundle lookup for <name>.ca, and CAPackage.packageWithContentsOfURL(type:options:error:) with options nil.
- Type constant: the asm at 0x1ce0eb7e8 loads the exported QuartzCore symbol through the GOT (0x1e0102f18) and bridges it to String. It is not a literal string. The Swift code uses kCAPackageTypeCAMLBundle, which matches.

2. #if MCUI_UNREAD block (deleted)
- It was an old draft of the equality function at 0x1cdef1934, written as raw 4-word values plus a metadata accessor and an undefined helper name. It could never compile, and it sat outside MCUI.
- asm 0x1cdef1934: calls the value-type metadata accessor 0x1cdf25704, then tail-branches to SwiftUI's EnvironmentKey default _valuesEqual at 0x1d01486a0. The mangled name of that default has the Equatable constraint, so the default compares with equality.
- The real code at 0x1cdef1994 (inside CAPackageViewForegroundColorKey, under MCUI_APPLE_INTERNAL) is `lhs == rhs` for Color. That is the same behaviour. I did not dump the SwiftUI default itself (it is outside MediaCoreUI), so this equivalence rests on the mangled name.
- Nothing in the draft was missing from real code, so no port was needed.

Typecheck: scripts/mcui-typecheck.sh exit 0. Scoped run (MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM MCUI_APPLE_INTERNAL): no errors reported in MCUICAPackageView.swift.

Not touched: the timer functions unread_1ce0ec770 / unread_1ce0ec724 (P1's). Other prose comments in the file (for example near 0x1ce0eb7e8 and the _CAPackageView notes) are not UNREAD and were left as they are.

## P3

P3 notes (timer mode, timer closure 0x1ce0ec770). Edits only in MCUI/MCUICAPackageView.swift.

Expected signatures for P4 (call sites written against these):
  fileprivate static func fn_1ce0ec7e0(_ state: AnimatedViewState?) -> Bool
    asm: x0 = weak capture box of state (box+0x10 = weak field). Returns Bool via indirect result (x8, strb to [x22]).
    Body: weak-load state; if nil -> true; else call fn_1ce0ec1fc(strong state) and return false.
    The Swift port takes the captured optional instead of the box (Swift has no box); the weak load happens in the caller at timer fire.
  fileprivate static func fn_1ce0ec1fc(_ state: AnimatedViewState) -> ?   (return value discarded by fn_1ce0ec7e0; Void expected)
    asm: x0 = strong AnimatedViewState.

1. Mode (0x1ce0ec724): NOT a function. It is inside fn_1ce0ec610 at 0x1ce0ec71c..0x1ce0ec724.
   GOT slot 0x1e00e5b48 holds the address 0x1e04ec718 (plain rebase, no bind).
   That address is exactly the exported data symbol _NSRunLoopCommonModes in CoreFoundation (owner image: CoreFoundation __DATA_CONST).
   The neighbors are _NSDefaultRunLoopMode at 0x1e04ec710 (8 bytes below) and a kCFLocaleTemperatureUnitPreferencesChangedNotification symbol below that. Only the exact hit is used.
   Asm loads the global value (ldr x3,[x8]) and passes it as forMode: to addTimer:forMode: on RunLoop.main.
   Port: RunLoop.main.add(timer, forMode: .common). The stub unread_1ce0ec724 is deleted.
   Method used: a script that reads the slot, finds the owning image by its segment ranges, then reads that image's export trie (reused from reverse/dsc-tools/dscdis.py symname/_load_exports). Scratch scripts: scratchpad/p3/got.py, sym.py, sym2.py.
   NOT checked: whether the annotator's "CNSocialProfile" label matters (it is wrong; the global is NSRunLoopCommonModes).

2. Timer closure 0x1ce0ec770 (30 asm lines): thunk. Ignores timer arg (x0). x1 = weak box.
   Calls MainActor.assumeIsolated helper 0x1ce0eb2a8 with operation 0x1ce0ed43c (context = the box), file "MediaCoreUI/CAPackageView.swift" (31 bytes), line 0xaf = 175, flags 2, swifterror = 0.
   Port: fn_1ce0ec770(_ timer: Timer, _ state: AnimatedViewState?) { _ = MainActor.assumeIsolated({ fn_1ce0ec7e0(state) }, file: "MediaCoreUI/CAPackageView.swift", line: 175) }
   Result Bool of the operation is discarded (asm discards it).
   0x1ce0ec610 now calls fn_1ce0ec770 from the Timer block.

3. 0x1ce0eb2a8 (236 lines): the stdlib MainActor.assumeIsolated generic helper, specialised to Bool (result read as a byte at sp+0x10).
   Checks the main executor; if not current: fatal "Incorrect actor executor assumption; Expected same executor as <type>." (file "Fatal error" path). Otherwise calls the operation.
   Port uses the stdlib MainActor.assumeIsolated (no own helper). Runtime checks (executor, escaping-closure checks, error strings) are the stdlib's.
   The second copy at 0x1ce0eb460 is the same helper for an indirect-result type; not used by this chain, not ported.

4. 0x1ce0ed434 (2 asm lines): Swift closure entry that moves the context into x1 and branches to 0x1ce0ec770. It is the Timer closure the block bridge calls (the Timer block captures the box). Not a separate Swift function: Swift's Timer closure literal covers it.
5. 0x1ce0ed43c (9 lines): closure body passed to assumeIsolated. Calls 0x1ce0ec7e0 with the context. Ported inline as a closure: { fn_1ce0ec7e0(state) } with a bare address comment.
6. 0x1ce0ec7e0 (32 lines): P4's. Beginaccess/weak load/release are Swift plumbing. Expected signature in item at top.

Still unread after my work (depends on P4): fn_1ce0ec7e0 and fn_1ce0ec1fc are called by name but not yet written by me.

## P4

P4 notes: play/pause timer callees. Source edits: MCUI/MCUICAPackageView.swift only, inserted between fn_1ce0ec610 and fn_1ce0ec770 (inside #if MCUI_APPLE_INTERNAL, extension MCUI).

SIGNATURES (for P3):
  fileprivate static func fn_1ce0ec7e0(_ state: ViewState?) -> Bool
  fileprivate static func fn_1ce0ec1fc(_ state: ViewState)
  fileprivate static func fn_1ce0ebb24(_ state: ViewState, _ newValue: CAState?)
  fileprivate static func fn_1ce0eba0c(_ values: [Any]) -> [CAState]?
  0x1cdead640: NOT ported (runtime plumbing, see below).

Types: P3's call fn_1ce0ec7e0(state) passes AnimatedViewState?. That compiles only if AnimatedViewState is a subclass of ViewState. Inferred, not verified: the tick (0x1ce0ec1fc) reads ViewState's fields at 0x30..0x40 and the timer stores at 0x48, which is where AnimatedViewState's own animationTimer sits (types.tsv: AnimatedViewState fields animationTimer, currentStateIndex). AnimatedViewState has no Swift declaration in the repo yet.

PER FUNCTION
1. 0x1ce0ec7e0 (32 asm lines), weak-read of the captured object.
   - Reads the weak reference. If it is gone, returns true. Otherwise runs the tick on it and returns false.
   - swift_beginAccess on the weak slot has no matching end call in this function. Exclusivity bookkeeping, not ported.
2. 0x1ce0ec1fc (351 lines), the tick (self in x20).
   - Stop if currentState is nil.
   - states = package.rootLayer.states as [CAState], or [] if any part is nil.
   - Find the first index whose object equals currentState (NSObject ==, not identity). No match: stop.
   - next = (index + 1) % count, where count comes from a second fetch of the same states. Count 0 traps, as the asm brk does.
   - Set currentState to states[next] from a third fetch. Setting it runs the observer (0x1ce0ebb24).
3. 0x1ce0ebb24 (90 lines), currentState setter.
   - Stores the new value, then runs the observer. The observer body is already the didSet on ViewState.currentState in MCUICAPackageView.swift (guard currentState != oldValue; nil never applies; setState on stateController with package.rootLayer and speed 1 if UIView.areAnimationsEnabled, else 0).
   - fn_1ce0ebb24 only does the store, so the body is not duplicated. Lead decides whether the didSet should be the single copy (it cannot call fn_1ce0ebb24 without recursing).
4. 0x1ce0eba0c (72 lines), the "as? [CAState]" cast of an [Any].
   - Reserve capacity equal to count. Cast each element to CAState. Any failure returns nil. Empty input returns [].
   - The cast target type is loaded through 0x1cdead640 (cell 0x1e790c0a0).
5. 0x1cdead640 (7 asm lines): NOT ported. Runtime plumbing. It reads a cached value from a cell; if the cell is non-zero it returns it, otherwise it jumps to a slow path (0x1cdead650, not read). The result is a cached type or conformance reference used by the cast in 0x1ce0eba0c and by the == in 0x1ce0ec1fc and 0x1ce0ebb24. Swift's as? and == cover these calls. Its result in 0x1ce0ec1fc and 0x1ce0ebb24 is dead (overwritten before use).

CHAIN SIZE: 32 + 351 + 72 + 90 = 545 asm lines, under the 600 limit. No unread_ names left in my functions.

CHECKS
- scripts/mcui-typecheck.sh: exit 0.
- scripts/mcui-typecheck.sh MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM MCUI_APPLE_INTERNAL: exit 1, 5 errors, all in MCUI/MCUIVideoOutputArtworkTreatment.swift (not mine). None in MCUICAPackageView.swift.

## S1

S1 notes: types for the play/pause timer chain in MCUI/MCUICAPackageView.swift.

Type facts (types.tsv + class descriptor words, dsc-tools port_helpers):
- ViewState 0x1ce245ae0: class, superclass field (+20) is null (root class). Fields: packageName String?, loggingContext String?, stateController CAStateController?, package CAPackage?, currentState CAState?. Matches the file.
- AnimatedViewState 0x1ce245bc4: class, superclass field (+20) = mangled name "MediaCoreUI.ViewState" (checked with unsym). Vtable plus override table flags. Own fields: animationTimer Optional<NSTimer> (Swift Timer), currentStateIndex Int.
- AnimatedViewState was not declared anywhere in Views/MCUI. Added: fileprivate class AnimatedViewState: ViewState { var animationTimer: Timer? } (after ViewState).
- NOT declared: currentStateIndex: Int. Its initial value is not in what I read (no init read), so I did not invent one. Add it when the AnimatedViewState init is read.

Closure chain:
- Closure body 0x1ce0ed43c passes x20 (the captured weak box) to 0x1ce0ec7e0. The box holds a weak AnimatedViewState (fn_1ce0ec610 captures [weak state] where state: AnimatedViewState).
- fn_1ce0ec7e0 signature changed to (_ state: AnimatedViewState?) -> Bool. Nil returns true; otherwise tick and false.
- fn_1ce0ec1fc keeps (_ state: ViewState). It reads only ViewState members (currentState, package); AnimatedViewState is passed as an upcast, not a cast.

Observer duplication (P4 note):
- 0x1ce0ebb24 is NOT a plain store. It is the currentState setter: stores x0 at self+0x40, keeps the old value, runs the nil/equality check, reads UIView.areAnimationsEnabled, and calls setState:ofLayer:transitionSpeed:. That is the observer body, and the Swift didSet is that same body.
- So fn_1ce0ebb24 (the file's, which assigns state.currentState) already runs the single didSet copy. There is no second copy and no call to change. The didSet cannot call fn_1ce0ebb24 (it would recurse). Left as is.

Checks:
- scripts/mcui-typecheck.sh: exit 0.
- scripts/mcui-typecheck.sh MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM MCUI_APPLE_INTERNAL: exit 1, errors only in MCUI/MCUIVideoOutputArtworkTreatment.swift (not this file).

Scratch dumps: reverse/wave/d-1ce0ec7e0-S1.s, d-1ce0ed43c-S1.s, d-1ce0ebb24-S1.s.

## T1

VideoOverlayView (0x1ce24b21c), wave 16b, T1
Superclass: UIView (from the class descriptor superclass reference).
Fields and cells (cell values are offsets, read from the cache):
  0x1e790ea60 = 8  -> isEnabled
  0x1e790ea78 = 9  -> isUnderneathVideo
  0x1e790ea68 = 10 -> isHighContrast
  0x1e790ea70 = 11 -> isFullscreen
  Offsets are consecutive in record order, so the mapping holds.
Init: body at 0x1cdeebc08 stores false to all four cells, then calls super init. So all four defaults are false.
Setters: no didSet/setter functions. The four Bools are written directly by BackdropView code (0x1ce18b1fc, 0x1ce18b224, 0x1ce18b3d0, 0x1ce18b498, 0x1cdeedb9c) and then fn_1cdeeded0 is called.
fn_1cdeeded0 (0x1cdeeded0): duration = flag ? 0.3 : 0. target = (isEnabled && isUnderneathVideo && !isHighContrast && isFullscreen) ? 0.385 : 0. Then UIView.animate, options raw 4, sets alpha.
Other methods of the class: none found. classmethods.py could not find the class (generic class, not in the ObjC class list), so the method list was not checked.
Note for other files: MCUIControllerShow.swift has a helper unread_1e790ea60(_:_:) that writes cell 0x1e790ea60 (isEnabled) on another object. It is not in this file and was not edited.
Typecheck: not run (agent rule: no compiling).
Still unread in VideoOverlayView: none.

## T1b

T1b notes: BackdropHostView (0x1ce24774c) and GradientView (0x1ce24b1a0)

No source edits made. The two UNREAD lines are still in place.

BackdropHostView (0x1ce24774c)
- Already ported in MCUI/MCUIBackdropView.swift as MCUI.BackdropHostView (same descriptor), with stored fields
  renderer, contentView, image, isPaused, intensity, crossfadeDuration, allowsDisplayCompositing (from port_helpers.fields).
  Its methods are listed there: layoutSubviews 0x1ce122bbc, accessibilityIgnoresInvertColors 0x1ce123090,
  setAccessibilityIgnoresInvertColors: 0x1ce123098, didMoveToWindow 0x1ce123038, initWithFrame: 0x1ce12309c,
  initWithCoder: 0x1ce122b88, .cxx_destruct 0x1ce1230cc (ObjC class _TtC11MediaCoreUI16BackdropHostView, ro 0x1e8a90418).
- The stub in MCUINowPlayingViewController+Transitions.swift is a second, top-level type with the same descriptor.
  Porting it again would duplicate the MCUIBackdropView.swift code. Decision needed: delete the stub and reference MCUI.BackdropHostView.

GradientView (0x1ce24b1a0)
- Descriptor: generic class (flags 0x800000d0), superclass descriptor 0x1ce24b180 = NowPlayingViewController (parent), fields none.
- Generic requirement: base class (kind 2) present, so the real type is generic over A. The stub is non-generic.
- Not in the ObjC class list under a GradientView name (classmethods.py prints nothing; full class-list scan finds no Gradient class).
  The generic metadata pattern read from the descriptor is not a valid class template, so the ObjC method list was not located.
- Cast helper 0x1cdeec7d4 = msgSend layer, then swift_dynamicCastObjCClassUnconditional to CAGradientLayer. Called at 0x1cdeead94 (BackdropView init) and 0x1cdeed324.
  This is the layer-cast accessor, not +layerClass. No standalone layerClass imp was found in mcui27-annotated.s
  (only cls:CAGradientLayer loads, none followed by return).
- Not confirmed: +layerClass returning CAGradientLayer.

## T1c

T1c notes: GradientView (0x1ce24b1a0)

Ported in MCUI/MCUINowPlayingViewController+Transitions.swift (top of file). UNREAD line removed.

What the descriptor says
- Generic class, one generic parameter A. Its requirement is "A: NowPlayingController" (protocol descriptor 0x1ce247dbc,
  name read from the descriptor). Ported as GradientView<A: MCUI.NowPlayingController>.
- No stored fields. No Swift override table. The Swift vtable has one entry (count 1 at 0x1ec/0x1f0):
  a getter, impl 0x1cdeec7d4. Nothing else is overridden in Swift.
- Parent context is NowPlayingViewController (0x1ce24b180). Superclass is UIView.

What was ported
- layerClass (0x1cdeec79c): the ObjC +layerClass imp. Its method-list entry is found by searching the
  method lists for the selector "layerClass" (5 hits). Only this imp returns CAGradientLayer. It goes
  through the lazy CAGradientLayer class accessor 0x1cdeebda0 and then swift_getObjCClassFromMetadata.
  Ported as: override class var layerClass: AnyClass { CAGradientLayer.self }
- Getter (0x1cdeec7d4, the vtable entry): msgSend layer, then swift_dynamicCastObjCClassUnconditional to CAGradientLayer.
  Ported as: var fn_1cdeec7d4: CAGradientLayer { layer as! CAGradientLayer }

Not found / not needed
- No init(frame:) or init(coder:) in GradientView. The BackdropView init builds it with the metadata accessor
  0x1cdeebd2c, then swift_getObjCClassFromMetadata, objc_allocWithZone and the inherited ObjC init (0x1cdeead64..0x1cdeead70).
  No Swift init symbol is called.
- No other overrides (no layoutSubviews, no traitCollectionDidChange).
- The other CAGradientLayer sites are not GradientView: 0x1ce0d1a20 is a layer factory (sets start/end points),
  0x1cdf44700..0x1cdf449e0 are inits of another class that creates 4 gradient layers.

Callers that now need changes (not my lines)
- BackdropView init in Transitions.swift still says GradientView() and var gradientView: GradientView. These need <A>
  now that GradientView is generic. The line `(gradient.layer as! CAGradientLayer).locations = ...` can use the new getter.

## T3

T3 notes: BackdropView init 0x1cdeea710, Combine subscription chains 0x1cdeeaef4..0x1cdeeb9c8

FN SIGNATURES CALLED (and thunk -> real body)
- fn_1cdeebfac(_ image: UIImage?)            real body 0x1cdeebfac (direct). Sink thunk 0x1cdeed23c -> 0x1cdeebfac.
- fn_1ce18b114(_ style: PlayerStyle, _ value: <treatment>)   real body 0x1ce18b114. Sink wrapper 0x1ce18d5c4 -> 0x1ce18d5b8 -> 0x1ce18b114 (both are forwarders).
    CONFLICT: the file currently declares fn_1ce18b114(_ flag: Bool, _ value: Any). The body reads arg0 as one byte and does `cmp w27,#1; cset eq`, i.e. compares it with an enum case (PlayerStyle .fullScreen = 1), not a Bool. Expected signature: (_ style: MCUI.NPVM.PlayerStyle, _ treatment: <the any NowPlayingArtworkTreatment existential>). The call site passes (value.0, value.1) as written. Owner of the body must change the declaration; I did not edit it.
- fn_1cdeedbec(_ flag: Bool)                 real body 0x1cdeedbec (direct). Sink thunk 0x1cdeed45c -> 0x1cdeedbec.
- fn_1cded25d4(_ flag: Bool)                 real body 0x1cded25d4 (direct). Sink thunk 0x1cded1c2c -> 0x1cded25d4.
- static fn_1cded27f8(_ acc: (Bool?, Bool?), _ value: Bool) -> (Bool?, Bool?)   real body 0x1cded27f8 (scan reducer, direct, no context)
- static fn_1cded2820(_ value: (Bool?, Bool?)) -> (Bool?, Bool?)?                 real body 0x1cded2820 (compactMap closure, direct, no context)
  The last two are static because Apple's scan and compactMap closures have a null context (no self), so they cannot be instance calls without capturing self.

CHAINS PORTED (in order, all in init after addSubview)
1. viewModel.backdrop.$image -> receive(on: DispatchQueue.main, options: nil) -> sink -> store. Publisher is backdrop field at cell 0x1e790f8e8. Output UIImage? (body does a pointer load of the image).
2. Publishers.CombineLatest(viewModel.presentation.playerStyleSubject, viewModel.artwork.displayedTreatmentSubject) -> receive(on: main, options: nil) -> sink -> store. Subject a is presentation field +0x18 (PassthroughSubject<PlayerStyle, Never>), subject b is artwork field +0x70 (CurrentValueSubject<any treatment, Never>). Order a then b confirmed from the stores at 0x1cdeeb158 and the CombineLatest call arguments.
3. viewModel.debug.$showRedBackdrop -> receive(on: main, options: nil) -> sink -> store. Debug publisher is cell 0x1e790ffd8 (Published<Bool>; the body sets debugOverlay.isHidden = !flag, which fits showRedBackdrop).
4. viewModel.backdrop.$isPaused -> receive(on: main, options: nil) -> sink -> store. Backdrop cell 0x1e790f8e0. Body writes isPaused to the material host view.
5. let legibilityPipeline = viewModel.backdrop.$isLegibilityOverlayShown -> receive(on: main, options: nil) -> scan((false as Bool?, nil as Bool?), reducer 0x1cded27f8) -> compactMap(0x1cded2820). Backdrop cell 0x1e790f8f0 (Bool). No sink or store here. The sink and store follow at 0x1cdeeb9c8 and belong to the next helper (T4 notes say the same pipeline). The local is named legibilityPipeline so the next code can call .sink on it.

Field-offset cells: backdrop = viewModel +0x40, debug = viewModel +0x90, presentation = viewModel +0x20, artwork = viewModel +0x48, presentation.playerStyleSubject = +0x18, artwork.displayedTreatmentSubject = +0x70 (from field order in NowPlayingViewModel descriptor 0x1ce24b440 and the Swift layout comments). The cells 0x8e0/0x8e8/0x8f0 are runtime-filled (they read as 0 in the file), so the Backdrop mapping for 0x8e0 (isPaused) and 0x8f0 (isLegibilityOverlayShown) is by elimination plus body reads. 0x8e8 = image is confirmed by the body type.

CAPTURES NOT PASSED (for the body writers)
- Each sink closure in Apple's code captures a weak box of self, plus two values: x24 = viewModel (strong) and x28 = a value that the bodies I read do not use. My sinks pass only the element value and use [weak self], so bodies that need viewModel must read it from their own state. Check 0x1cdeebfac, 0x1cdeedbec, 0x1cded25d4 and 0x1ce18b114 before relying on this (the body of 0x1ce18b114 does read the weak box and two more context words at +0x18 / +0x20 of the treatment argument).

PLUMBING (not ported, identified from asm)
- 0x1cdeb0b54: lazy metadata lookup. Arg x0 = cache cell (0 or cached pointer), x1 = mangled type-name reference. If the cell is empty, it resolves the type with swift_getTypeByMangledNameInContext2, stores it in the cell and returns it. Returns the cached value otherwise.
- 0x1cdebcc50: lazy witness-table lookup. Arg x0 = cache cell, x1 = type reference (resolved through 0x1cdeb0ba8), x2 = second reference, x3 = conformance. If empty, calls swift_getWitnessTable and stores the result. Returns the table.
- 0x1cdebd834: destroy a temporary value. Arg x0 = value address, x1/x2 = type references (resolved through 0x1cdeb0b54). Calls the type's value-witness destroy (vwt+8) on the value. Used after each receive(on:) to drop the temporary.
- 0x1cdead640: cached global read. If [x1] is non-zero it returns it, else it goes to slow path 0x1cdead650 (not dumped). Called with x0 = 0, x1 = cell 0x1e7913790. Which cached type it holds is not confirmed (used as x3 for receive(on:)).
- 0x1cded7d94: cached witness read. Returns [0x1e7913000 + 0x7a0] when non-zero, else the slow path at 0x1cded7da4 (not dumped). Its result is passed as x5 (Scheduler witness for DispatchQueue) to every receive(on:) call. Probably the DispatchQueue Scheduler conformance; not fully confirmed.
- SchedulerOptions? nil is written by the value-witness storeEnumTagSinglePayload (vwt+0x38) with tag 1, empty cases 1. That is the `options: nil` argument.

NOT CHECKED
- Exact Swift types of the publishers' generic arguments beyond what the bodies show.
- The 0x1cded7da4 and 0x1cdead650 slow paths.
- Whether the `.store(in:)` calls on chain 2 need the tuple's element types to be named (they are inferred).

TYPECHECK
- scripts/mcui-typecheck.sh (no args): exit 0, 0 errors.
- scripts/mcui-typecheck.sh MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM MCUI_APPLE_INTERNAL: 2 errors in Transitions file.
  - line 56:71: the signature conflict above (fn_1ce18b114 declared with Bool first).
  - line 90:50: NowPlayingMPCVideoOutputArtworkTreatment not a member of NPVM. Not in my lines (someone else's declaration).
- No missing method names: all fn_ names I call exist in the file now (fn_1cded25d4, fn_1cded27f8, fn_1cded2820, fn_1cdeebfac, fn_1cdeedbec exist; fn_1ce18b114 exists but with a different parameter type).

## T3a

T3a notes: closure bodies behind BackdropView init subscriptions

SIGNATURES (for T3; both are methods on BackdropView, placed after init(coder:)):
  func fn_1cdeebfac(_ image: UIImage?)
  func fn_1cdeedbec(_ flag: Bool)

THUNK -> BODY MAPPING
  thunk 0x1cdeed23c  (loads x2,x3 from ctx+0x10, x1 = ctx+0x20, then b 0x1cdeebfac)  -> body 0x1cdeebfac = fn_1cdeebfac(UIImage?)
  thunk 0x1cdeed45c  (same shape, then b 0x1cdeedbec)                               -> body 0x1cdeedbec = fn_1cdeedbec(Bool)
  Thunk x0 is untouched, so the value passes straight through to the body.

CLOSURE CONTEXT (T3 must supply this)
  x1 in each body is a captured [weak self] box (weak storage at box+0x10; body does swift_beginAccess on it, then swift_unknownObjectWeakLoadStrong).
  The body's first step is the weak load of self (BackdropView). If nil, nothing happens.
  So the subscription should be: { [weak self] value in self?.fn_xxx(value) }
  (the nil check happens in the wrapper; the body itself takes the non-nil self).

FIELD OFFSETS (verified: cell values read from the cache)
  0x1e790e9d0 = 16  -> BackdropView.materialBackgroundView (Optional<BackdropHostView>, nil check cbz in body 1)
  0x1e790e9c0 = 32  -> BackdropView.debugOverlay (UIView)
  0x1e6367058 = 432 -> BackdropHostView.image (Optional<UIImage>), slot 0x58 in MCUIBackdropView.swift
  BackdropHostView.updateImage = 0x1ce12269c (self passed in x20, Swift self register)

BODY 0x1cdeebfac (asm 0x1cdeebfac..0x1cdeec040)
  weak-load self from box; if nil return.
  host = self.materialBackgroundView; if nil return   (0x1cdeec008)
  host.image = image                                   (0x1cdeec01c; old value released)
  host.updateImage()                                   (0x1cdeec028, call with self=host in x20)
  Swift: guard let host = materialBackgroundView else { return }; host.image = image; host.updateImage()

BODY 0x1cdeedbec (asm 0x1cdeedbec..0x1cdedc68)
  weak-load self from box; if nil return.
  debugOverlay.isHidden = !flag                        (msgSend setHidden: with w2 = flag ^ 1, 0x1cdeedc50)
  Swift: debugOverlay.isHidden = !flag

CHECKS
  scripts/mcui-typecheck.sh                                   exit 0
  scripts/mcui-typecheck.sh MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM MCUI_APPLE_INTERNAL   exit 1, but no errors in MCUINowPlayingViewController+Transitions.swift (remaining errors are in other files: MiniPlayerContent, MetadataCustomView, MetadataParts)

NOT CHECKED
  - Whether the BackdropHostView type used here is the same class as MCUIBackdropView.swift's MCUI.BackdropHostView (it compiled, so name lookup resolved to a type with image and updateImage).
  - Wrapper closures in init (T3's work) are not written by me.
  - Exclusive-access (beginAccess) and retain/release plumbing deliberately not ported.
  - Not built or run.

UNREAD REMAINING IN MY CALL CHAIN
  none (updateImage 0x1ce12269c already exists in MCUIBackdropView.swift).

## T3b

T3b notes: real bodies of the four Combine closures in BackdropView init (0x1cdeea710)

SIGNATURES FOR T3 (all in class BackdropView, in MCUINowPlayingViewController+Transitions.swift, after init(coder:))
- func fn_1ce18b114(_ flag: Bool, _ value: Any)          instance. Real body of sink 0x1ce18d5c4. value = 2nd element of the Output (an existential; only its concrete value is used).
- func fn_1cded25d4(_ flag: Bool)                          instance. Real body of sink 0x1cded1c2c.
- static func fn_1cded27f8(_ acc: (Bool?, Bool?), _ value: Bool) -> (Bool?, Bool?)   scan reducer 0x1cded27f8. Called as BackdropView.fn_1cded27f8($0, $1).
- static func fn_1cded2820(_ value: (Bool?, Bool?)) -> (Bool?, Bool?)?               compactMap transform 0x1cded2820. Called as BackdropView.fn_1cded2820($0).
- Initial scan value: (false, nil). From asm: mov w8,#0x200 stored at the scan's initial buffer; byte 0 = 0 (false), byte 1 = 2 (nil).

THUNK -> REAL BODY MAPPING
- sink 0x1ce18d5c4 -> 0x1ce18d5b8 -> REAL 0x1ce18b114 (= fn_1ce18b114).
  0x1ce18d5c4: loads its captured function and context, passes the Output pointer (x0) and Output pointer + 8 (x1) into the call. Not a pure reabstraction thunk: it splits the Output tuple into two arguments.
  0x1ce18d5b8: loads captured x3, x4 (unused by the real body) and the weak box (x2), tail-jumps to 0x1ce18b114.
- sink 0x1cded1c2c -> tail jump 0x1cded25d4 (= fn_1cded25d4). Passes captured values; the real body uses only the Bool. Not pure reabstraction.
- scan 0x1cded27f8 and compactMap 0x1cded2820 are real bodies (no thunk).
- No pure Swift reabstraction thunk among the four.
- The weak box captured by the sinks (0x18-byte object, weak ref to self, built at init 0x1cdeeb720 path) is the Swift [weak self]. The real bodies start with a weak load and return if nil. In Swift that is the guard in the chain: `{ [weak self] ... in self?.fn_... }`. The method bodies assume a live self.

FIELD OFFSETS USED (from init stores and loads)
- viewModel weak 0x38; subscriptions 0x8; materialBackgroundView 0x10; videoOverlayView 0x18; debugOverlay 0x20; highContrastBackground 0x28; gradientView 0x30.
- VideoOverlayView: isUnderneathVideo 0xa78; isFullscreen 0xa70 (flags; cells 0x1e790ea78 and 0x1e790ea70).
- BackdropHostView: contentView (MTKView) 0x1a8; isPaused (Bool) 0x1b8.

WHAT EACH REAL BODY DOES (plain)
fn_1ce18b114(flag, value):
 1. isTreatment = value is NowPlayingMPCVideoOutputArtworkTreatment (struct, descriptor 0x1ce23ced8). Asm: 0x1cdfcca24 (cast to that type, then destroy the copy). Asm calls it twice with the same input; the port computes it once (same answer).
 2. videoOverlayView.isUnderneathVideo = isTreatment.                 (0x1ce18b1f8)
 3. videoOverlayView.fn_1cdeeded0(true).                              (0x1ce18b204)
 4. videoOverlayView.isFullscreen = flag.  (asm: flag == 1 -> Bool)   (0x1ce18b210)
 5. videoOverlayView.fn_1cdeeded0(false).                             (0x1ce18b234)
 6. overrides = highContrastBackground.traitOverrides.
    if isTreatment && flag: overrides.userInterfaceStyle = .dark (asm value 2).
    else: overrides.remove(UITraitUserInterfaceStyle.self).
    highContrastBackground.traitOverrides = overrides.
fn_1cded25d4(flag):
 1. host = materialBackgroundView; nil -> return.
 2. host.isPaused = flag.
 3. contentView = host.contentView; nil -> return.
 4. contentView.isPaused = flag; contentView.enableSetNeedsDisplay = host.isPaused.
fn_1cded27f8(acc, value): result = (acc.1, value). Asm: byte 0 = f(byte 1) where f(2)=2 and f(b)=b&1; for valid Bool? bytes (0,1,2) f is the identity, so this equals acc.1. Byte 1 = the Output byte.
fn_1cded2820(value): returns value unchanged (2-byte copy into the Optional result). Optional of (Bool?, Bool?) uses byte 1 value 3 for nil, so the bits match.

CALLEES (none left unported)
- 0x1cded7ea4: open-existential projection of the Output's second element. Swift does this implicitly when value: Any is used. Not ported.
- 0x1cdfcca24: the `is` cast above. Swift does this implicitly. Its copy/destroy helpers 0x1cdfcfabc and metadata 0x1cdfceeac are implicit too.
- 0x1cdeeded0 = VideoOverlayView.fn_1cdeeded0 (already in the file).
- UIKit: UIView.traitOverrides getter/setter, UITraitOverrides.userInterfaceStyle setter, UITraitOverrides.remove(_:).
- MTKView setPaused:/setEnableSetNeedsDisplay: = MTKView.isPaused / enableSetNeedsDisplay.
- Metadata accessors 0x1d0146d10, 0x1d0146d90, 0x1d0177880 (UIKit trait types): implicit.

BLOCKERS
1. NowPlayingMPCVideoOutputArtworkTreatment (struct, descriptor 0x1ce23ced8) has no Swift declaration in MCUI.NPVM. The typecheck error for fn_1ce18b114 is at the `is` line (Transitions line 90): "'NowPlayingMPCVideoOutputArtworkTreatment' is not a member type of enum 'Backroom.MCUI.NPVM'". Needs that struct ported. Not ported by me.
2. Output.1 type: the protocol behind the existential is unresolved. Port uses Any. Only the concrete value is read, so `is` gives the same result.
3. Not mine: the typecheck also reports Transitions line 56 (subscription chain): 'MCUI.NPVM.PlayerStyle' passed where Bool is expected (T3's chain).

TYPECHECK
scripts/mcui-typecheck.sh (full): exit 1. Errors listed above; none in my methods except the one blocker (line 90). Output: reverse/wave/tc-T3b.txt.

## T4

T4 notes: BackdropView init 0x1cdeea710 (partial, stopped)

DONE
- init(coder:) = 0x1ce18d6c8. Apple body: sets fields then fatalError("init(coder:) has not been implemented") with file MediaCoreUI/NowPlayingBackdropView.swift, line 223 (0xdf). Swift now has the same fatalError with file and line arguments.

DECODED, NOT PORTED (my range 0x1cdeeb9c8 .. end)
- 0x1cdeeb9c8-0x1cdeebb80: second Combine pipeline. Weak self box (swift_unknownObjectWeakInit), context {x28, x24, weakSelf}. x28/x24 are generic metadata/witness values of BackdropView's type parameter (not used by the closures). Source publisher NOT identified yet (value is 2 bytes: byte0 and byte1). Sink -> AnyCancellable stored into subscriptions.
- Sink receive closure: 0x1cded2410 -> 0x1cded2404 (forwarder) -> 0x1cded282c. Body in plain words: if byte0 == 2 or (byte0 xor byte1) bit0 is 1, then UIView.animate(withDuration: (byte0==2 ? 0 : 0.2)) with animation block. Constants: 0.2 at 0x1ce1eccd8, 0.4 at 0x1ce1ed400, 0.5 inline, 0.1 at 0x1ce1eb600.
  - alpha A (d9) = bit0(byte1) ? 0.5 : 0.4
  - alpha B (d10) = bit0(byte1) ? 0.1 : 0
- Animation block 0x1cdeebe60 -> 0x1cdeed2bc (106 lines). Loads weak self, gets gradientView (field 0x9c8) and its layer (0x1cdeec7d4, unported). Sets layer.colors to an 8-slot array built from black at alpha B, 0x1cdeed2a8(0) (unported, clear color), black at alpha A. Exact array layout not confirmed (stores at slots 0,3,4,7 only).
- Trait registration 0x1cdeebb84: registerForTraitChanges([UITraitAccessibilityContrast.self]) with handler 0x1ce18d600 -> 0x1ce18d604: calls 0x1ce18ac94 (291 lines, unported; uses Observation keypaths, Combine @Published, weak loads, UIKit alpha/insertSubview), then traitCollection.accessibilityContrast -> fn_1cdeedb34 (T5).
- 0x1cdeebbc8: contrast call: fn_1cdeedb34(traitCollection.accessibilityContrast) with self as swiftself. Not yet written in Swift.

UNPORTED CALLEES REMAINING
- 0x1ce18ac94 (291 asm lines)
- 0x1cdeec7d4 (layer getter used by gradient), 0x1cdeed2a8 (clear color helper)
- 0x1cded2adc, 0x1ce12356c, 0x1ce123914 (called from 0x1ce18ac94)
- 0x1cdeedb34 belongs to T5
- Publisher source of pipeline 2 (not traced)

CHECK
- typecheck result: see final report.

## T4a

T4a notes: second Combine pipeline (0x1cdeeb9c8) and its sink chain

SOURCE
- Source publisher is the local `legibilityPipeline` already in init: $isLegibilityOverlayShown -> receive(on: main) -> scan(fn_1cded27f8) -> compactMap(fn_1cded2820). Output is (Bool?, Bool?), 2 bytes. Sink is attached to it at 0x1cdeeb9c8 (Publisher.sink(receiveValue:), Failure == Never).
- Weak self box is built at 0x1cdeeb9c8 (swift_unknownObjectWeakInit). Sink closure context carries the weak box at 0x1cdeeba14 / 0x1cdeeba40.
- `.store(in: &subscriptions)` at 0x1cdeebae8 (inside a swift_beginAccess on subscriptions).

SINK CHAIN (ported)
- 0x1cded2410 (thunk) -> 0x1cded2404 (forwarder) -> 0x1cded282c: fn_1cded282c(value, backdrop) as a static func.
  - Skip unless byte0 == nil (2) or bit0 of byte0 differs from bit0 of byte1 (0x1cded2864 tbz).
  - duration = byte0 == nil ? 0 : 0.2 (0x1cded289c; 0.2 at 0x1ce1eccd8)
  - alphaA = bit0(byte1) ? 0.5 : 0.4 (0x1cded287c; 0.4 at 0x1ce1ed400)
  - alphaB = bit0(byte1) ? 0.1 : 0 (0x1cded288c; 0.1 at 0x1ce1eb600)
  - UIView.animate(withDuration:animations:) with block 0x1cdeebe60 -> 0x1cdeed258 (block thunk) -> 0x1cdeed2bc.
- 0x1cdeed2bc: fn_1cdeed2bc(alphaB, alphaA) method. Loads gradientView (field 0x9c8), reads its layer as CAGradientLayer via 0x1cdeec7d4 (ported inline as `gradientView.layer as! CAGradientLayer`, same as init), then sets layer.colors.

NOT PORTED (blocker)
- The colors array, 0x1cdeed340 .. 0x1cdeed434 (ported as unread_1cdeed340, which calls fatalError). Runs on every legibility change, so the app will crash there until this is decoded.
- What is decoded: allocation of a 0x60-byte object whose type comes from cache 0x1e7913000+0x3d0 (set by 0x1cdeb0b54, a lazy mangled-name metadata accessor); header constant at 0x1ce1ecd10 = {2, 4}; stores: [0x20] = black at alpha B (UIColor.black.withAlphaComponent(alphaB).cgColor), [0x38] = value of global 0x1e7913000+0x4e0 via 0x1cdeed2a8 (lazy accessor, called with 0), [0x40] = black at alpha A (cgColor), [0x58] = same global value as [0x38]. Then _bridgeToObjectiveC (0x1cdeed41c, element type metadata at [0x1e0169000+0x428]+8) and -[CAGradientLayer setColors:].
- Unclear: the header says count 2 / capacity 4, but the element stores go to slots 0,3,4,7 (0x20,0x38,0x40,0x58) and slots 1,2,5,6 are never written in this function. This does not fit a plain 8-element array. Needs a look at the object layout (or the element type) before porting.
- Mangled type-name records at 0x1ce202cf0 and 0x1ce210bc0 contain symbolic references and were not decoded.
- Helper 0x1cdf258c0 (tail of 0x1cdeed2a8): returns the cached global at [x1] if non-zero, else runs an init path at 0x1cdf258d4 (not dumped).

OTHER
- Not touched: marker `// UNREAD 0x1cdeebb84` (T4b), `// UNREAD 0x1cdeedb34` (T4b), `// UNREAD 0x1cdeeaef4` (T3).
- Note: fn_1cdeed2bc takes its weak self from the animation block as a capture in fn_1cded282c, not as a weak box read at run time. Same effect; the block runs right away.

CHECK
- scripts/mcui-typecheck.sh: exit 0.
- scripts/mcui-typecheck.sh with MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM MCUI_APPLE_INTERNAL: exit 1, but no errors on my lines (77-78, 162-180). Errors are at Transitions.swift lines 47, 62, 93, 128 (not mine).

## T4b

T4b notes: trait registration, contrast call, trait handler 0x1ce18ac94

PORTED
- init: registration 0x1cdeebb84 = registerForTraitChanges([UITraitAccessibilityContrast.self]) with handler (view, _) -> view.fn_1ce18ac94(); view.fn_1cdeedb34(view.traitCollection.accessibilityContrast). Handler closure 0x1ce18d600/0x1ce18d604 matches this.
- init: contrast call 0x1cdeebbc8 = fn_1cdeedb34(traitCollection.accessibilityContrast).
- fn_1ce18ac94 (method after init(coder:)), port of 0x1ce18ac94:
  1. return if materialBackgroundView != nil.
  2. return if traitCollection.accessibilityContrast != unspecified (raw 0). Raw check via cbnz on the value.
  3. image = viewModel.backdrop.image (Backdrop @Published image, keypath 0x1ce215998).
  4. host = BackdropHostView(image:, allowsDisplayCompositing: false). Init body is 0x1ce123914 (entry; body 0x1ce123918). Alloc is 0x1ce12356c (class = BackdropHostView) then objc_allocWithZone; Swift does this itself.
  5. paused = viewModel.backdrop.isPaused (keypath 0x1ce215950). host.isPaused = paused. If host.contentView exists: contentView.isPaused = paused; contentView.enableSetNeedsDisplay = host.isPaused.
  6. materialBackgroundView = host; host.backgroundColor = UIColor.black.
  7. windowProperties = viewModel.windowProperties; deviceMetrics (keypath 0x1ce2159b8) read as raw storage; tag byte 5 = nil (force unwrap trap); layout tag 4 = nil (trap).
  8. if layout is compact (0) or compactLandscape (1): presentation = viewModel.presentation; if presentation.playerStyle == .mini (raw 0, keypath 0x1ce2159e0): host.alpha = 0.
     regular/regularExtended (2,3): nothing.
  9. insertSubview(host, at: 0) on self (both branches).

IMPLICIT (not ported as functions, Swift does it)
- 0x1cded2adc: lazy Observable witness-table cache, used by Swift Observation access on property reads. Plain property reads in Swift give the same behaviour.
- 0x1ce12356c: objc_opt_self of BackdropHostView class (used with objc_allocWithZone). Swift init call covers it.
- 0x1ce123914: BackdropHostView init body (already exists as MCUI.BackdropHostView init(image:allowsDisplayCompositing:)).

NOT PORTED (lead listed them, but not called by 0x1ce18ac94)
- 0x1cdeec7d4 (view.layer as! CAGradientLayer): called only from the gradient pipeline 0x1cdeeb9c8 (T4a's range).
- 0x1cdeed2a8: tail-calls 0x1cdf258c0, a lazy global getter (cache at [x1], init path at 0x1cdf258d4 not read). Used by the pipeline 0x1cdeebe60 (T4a's range).

FLAG
- MCUINowPlayingViewController.swift setSystemGlass compares accessibilityContrast raw value to 1 for high contrast; UIAccessibilityContrast raw 1 is normal, 2 is high (fn_1cdeedb34 uses .high). Not my code; not changed.

## T5

T5 notes (plain words)

Moved into BackdropView (MCUINowPlayingViewController+Transitions.swift):
- fn_1ce18b308 (reveal). Asm 0x1ce18b308..0x1ce18b428. Host view alpha 1; if its content view exists, copy host isPaused onto content view isPaused and enableSetNeedsDisplay. Gradient and highContrast alpha 1. videoOverlay isEnabled = true, fn_1cdeeded0(false), then fn_1cdeedb34(traitCollection.accessibilityContrast) as a tail call.
- The old 0x1ce18b338 stub was an inline block in 0x1ce18b308, not a function (no bl to it anywhere). Inlined; the stub is deleted.
- fn_1ce18b42c (hide). Asm 0x1ce18b42c..0x1ce18b484. Alpha 0 on host, gradient, highContrast. Then falls through into 0x1ce18b484.
- fn_1ce18b484. Asm 0x1ce18b484..0x1ce18b4e4. Not a bl target: it is a fall-through label inside 0x1ce18b42c. Receiver is the backdrop (x19 = entry x20). Body: videoOverlay isEnabled = false, fn_1cdeeded0(false), fn_1cdeedb34(traitCollection.accessibilityContrast).
  The old stub also called fn_1cdeeded0 in 0x1ce18b42c itself; the asm does that call only once (inside 0x1ce18b484), so the extra call was removed.
- fn_1cdeedb34(contrast). Asm 0x1cdeedb34..0x1cdeedbdc. gradient hidden = contrast is high; host hidden = contrast is high (if host exists); videoOverlay isHighContrast = contrast is high; fn_1cdeeded0(false) on videoOverlay; highContrastBackground hidden = contrast is not high.
  Enum check: UIAccessibilityContrast raw values are Unspecified -1, Normal 0, High 1 (iPhoneOS16.5 SDK UIInterface.h). So asm compare with 1 is .high.

Field offset mapping (cache cell values, ordered by declaration order): BackdropView 9b8 subscriptions, 9d0 materialBackgroundView, 9d8 videoOverlayView, 9c0 debugOverlay, 9b0 highContrastBackground, 9c8 gradientView, 9a8 viewModel. VideoOverlayView 0xa60 isEnabled, 0xa68 isHighContrast, 0xa70 isFullscreen, 0xa78 isUnderneathVideo (cell values 8, 0xa, 0xb, 9).

Callers updated: MCUINowPlayingViewController.swift (two places in the show/hide function), MCUIControllerCollapseEnd.swift (collapseToMiniBar).
Deleted from MCUIControllerShow.swift: unread_1ce18b308, unread_1e790e9d0, unread_1ce18b338, unread_1e790e9c8, unread_1e790e9b0, unread_1e790e9d8, unread_1e790ea60, unread_1cdeedb34.
Left in place (not mine): the // UNREAD 0x1cdeedb34 comment in the BackdropView init (T4 handles it).

Checks: full type check exit 0. Scoped check exit 1, but no error lines in my files (remaining errors are in MiniPlayerContent and MetadataParts, not mine).

## T6

T6 notes (wave 16b)

Settled field question (NowPlayingViewController, descriptor 0x1ce24c254):
- Cell values read from the cache: 0x1e6368b90 = 0x60, 0x1e6368b98 = 0x68, 0x1e790ea88 = 0x58, 0x1e790e7c0 = 0x50, 0x1e790ea90 = 0x08.
- Field record order (19 fields) matches the init stores once delegate is known to be 16 bytes:
  delegate 0x40 (weak word at 0x40, witness word zeroed at 0x48 by str xzr at 0x1cded4b00),
  contextMenuInteraction 0x50 (plain nil store 0x1cded4b18; set to UIContextMenuInteraction at 0x1cdeecfe4),
  hostingViewController 0x58 (weak, 0x1cded4b2c), geometryTrackingView lazy 0x60 (plain nil store 0x1cded4b38),
  deferredMiniPlayerChange 0x68 (2 bytes: Kind enum 1 byte + animated Bool 1 byte; nil = byte 2; strh at 0x1cded4b48).
  Next fields unchanged: dismissal 0x70, videoFullscreen 0x78, backdrop 0x80, tabBarSnapshot 0x88, miniSnapshot 0x90, tabBarBackground lazy 0x98, accessory geometry 0xa0.
- controller-fields.md corrected (old rows for 0x48, 0x50, 0x60 were wrong; the old "record disagrees" conclusion was wrong).
- Swift comments in MCUINowPlayingViewController.swift are now wrong for: contextMenuInteraction (says 0x1cded4b04, should be 0x1cded4b18),
  geometryTrackingView (says 0x1cded4b18, should be 0x1cded4b38), deferredMiniPlayerChange (says 0x1cded4b38, should be 0x1cded4b48). Not edited (outside the named edits).

Uses of cell 0x1e6368b90 (0x60), by base register:
- 0x1cded4b34 init (self x21): nil store.
- 0x1ce1b5e4c getter 0x1ce1b5df8 (self x20): lazy get/create.
- 0x1ce1b60b0 (inside 0x1ce1b6060, self x20): load, removeFromSuperview (window overlay).
- 0x1ce1ba53c (self x24), 0x1ce1bbb54 (self x19, release), 0x1ce1c1c3c (self x19, nil store plus strh 2 at 0x68).
- 0x1ce0c36b0, 0x1ce0c546c, 0x1ce114a28, 0x1ce114f34, 0x1ce08b350, 0x1ce0c0b0c, 0x1ce012774, 0x1ce15da18, 0x1ce161918, 0x1cdf8f96c, 0x1cdf90814, 0x1cdf394a8, 0x1cdfa17c4, 0x1ce152184: not inspected in this wave (several are global pointer loads with cls:dyld, not field offsets).

Getter 0x1ce1b5df8 (not ported, blocked):
- Creates GeometryTrackingView (class from 0x1ce1bda18, which is objc_opt_self of 0x1e8a90f50), objc_allocWithZone, closure stored at view+0xd78 from thunk 0x1ce1c2b2c -> body 0x1ce1b5fa0.
- Then super initWithFrame:, backgroundColor clear, userInteractionEnabled false, autoresizingMask 0x12, stores at self+0x60, returns the view.
- Closure 0x1ce1b5fa0 (45 lines): captures the isa-metadata words +0x50 and +0x58 of self, and a weak box of self. Weak load of self, loads nowPlayingController (0x08), calls witness requirement at [capturedWitness+0x28] with (capturedMetadata, capturedWitness), reads field +0xa8 of the result, then calls 0x1cdeb17a4(view).
Still unread for the getter port:
- 0x1cdeb17a4 (528 lines, calls Observation keypaths, UIScreen, safe-area code, plus 0x1cdeb0c94 and more).
- The NowPlayingController witness requirement at offset 0x28 (not identified).
- GeometryTrackingView init(onGeometryChanged:) (its Swift member is still commented out; initWithFrame: is an unimplemented-initializer trap).
Stubs left in place: unread_1ce1b5df8 (MCUINowPlayingViewController.swift), unreadField0xb90 (Transitions.swift, used in MCUIControllerViewLoad.swift line 14).
