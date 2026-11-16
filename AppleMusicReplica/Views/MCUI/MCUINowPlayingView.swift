// Literal port of the MiniPlayerView part of MediaCoreUI (iOS 27.0.1, 24A446). PARTIAL: see UNREAD markers.
// NOT IN THE BUILD TARGET YET.
//
// FILE MEMBERSHIP (reasoning, confidence medium)
// - MiniPlayerView (0x1ce24a558, anonymous parent 0x1ce24a538) and MiniPlayerDeviceMetricsModifier (0x1ce24a648, parent 0x1ce24a628)
//   sit in ONE contiguous descriptor run 0x1ce24a454..0x1ce24a648, in this order: NowPlayingView 0x1ce24a454, OptionalNamespaceKey
//   0x1ce24a498, NowPlayingView.MiniPlayerSnapshotView 0x1ce24a4b4, ActiveArtworkPlacementKey 0x1ce24a4f8, CurrentItemIDKey 0x1ce24a51c,
//   MiniPlayerView 0x1ce24a558, NowPlayingView.OverlayView 0x1ce24a594, WindowAspectRatio 0x1ce24a60c, MiniPlayerDeviceMetricsModifier 0x1ce24a648.
//   Code is contiguous too: EnvironmentKey / View / ViewModifier witnesses at 0x1ce176650..0x1ce176f2c
//   (MiniPlayerSnapshotView.body 0x1ce176650, MiniPlayerDeviceMetricsModifier.body(content:) 0x1ce176aec, OverlayView.body 0x1ce176ca8,
//   WindowAspectRatio key 0x1ce176cbc, OptionalNamespaceKey 0x1ce176d4c, ActiveArtworkPlacementKey 0x1ce176ec8, CurrentItemIDKey 0x1ce176f2c).
//   => this is the file that declares NowPlayingView (probably "NowPlayingView.swift"; the name is not in the binary).
//   MiniPlayer 0x1ce2488c4 is NOT in this file: it is NowPlayingViewModel.VolumeControl.MiniPlayer (private class, other file).
//   MiniPlayerContentPosition 0x1ce249a20 and MiniPlayerPositionKey 0x1ce23e388 are in other runs (not this file).
// - Not ported here (same file, not read): NowPlayingView, OptionalNamespaceKey, MiniPlayerSnapshotView, ActiveArtworkPlacementKey,
//   CurrentItemIDKey, OverlayView, WindowAspectRatio.
//
// Depends on (other files, not in our MCUI files yet): WindowProperties (@Observable class, descriptor 0x1ce23e0cc),
//   NowPlayingViewModel.Lifecycle, NowPlayingViewModel.MiniPlayerNotice (0x1ce2499d0), DeviceMetrics, OpacityModifier (0x1ce2385f0),
//   NowPlayingView.MiniPlayerContentView (0x1ce23e3a4), NowPlayingView.MiniPlayerNoticeView (0x1ce2384c0), MiniPlayerContentPosition (0x1ce249a20).
import SwiftUI

// MARK: - NowPlayingView (struct, descriptor 0x1ce24a454) : View   (generic over controller type A; the name A is ours)
// bodytype (from bodytype.py NowPlayingView, verbatim; "some(X)" = opaque SwiftUI type shown by its modifier name):
//   some(View.appEntityIdentifier(_:) opaque)<some(onChange)<
//    ModifiedContent<ModifiedContent<some(accessibilityElement)<
//     ModifiedContent<ZStack<TupleContent<Pack{
//       [0] Optional<ModifiedContent<NowPlayingView.ArtworkPlaceholder<A>, _SafeAreaRegionsIgnoringLayout>>,
//       [1] Optional<ModifiedContent<ModifiedContent<NowPlayingView.ArtworkView<A>, _SafeAreaRegionsIgnoringLayout>, _TraitWritingModifier<ZIndexTraitKey>>>,
//       [2] _ConditionalContent<
//             TupleContent<Pack{
//               ModifiedContent<ModifiedContent<ModifiedContent<ModifiedContent<ModifiedContent<ModifiedContent<
//                 NowPlayingView.FullScreenContentView<A>, _TraitWritingModifier<ZIndexTraitKey>>, OpacityModifier>, AccessibilityAttachmentModifier>,
//                 _OverlayModifier<NowPlayingView.OverlayView<A>>>, NowPlayingColorSchemeModifier>,
//                 _BackgroundModifier<ModifiedContent<ModifiedContent<BackdropLayerView, _AllowsHitTestingModifier>, AccessibilityAttachmentModifier>>>,
//               ModifiedContent<ModifiedContent<ModifiedContent<NowPlayingView.HeaderDismissButton<A>, OpacityModifier>, AccessibilityAttachmentModifier>, _TraitWritingModifier<ZIndexTraitKey>>}>,
//             Color>,
//       [3] MiniPlayerView<A>,
//       [4] Optional<ModifiedContent<ModifiedContent<ModifiedContent<NowPlayingView.ArtworkView<A>, _EnvironmentKeyWritingModifier<ColorScheme>>, _TraitWritingModifier<ZIndexTraitKey>>, AccessibilityAttachmentModifier>>,
//       [5] ModifiedContent<ModifiedContent<ModifiedContent<NowPlayingView.VideoArtworkView<A>,
//             ModifiedContent<ModifiedContent<ModifiedContent<NowPlayingView.HeaderDismissButton<A>, OpacityModifier>, AccessibilityAttachmentModifier>, _TraitWritingModifier<ZIndexTraitKey>>>,
//             _TraitWritingModifier<ZIndexTraitKey>>, AccessibilityAttachmentModifier>,
//       [6] Optional<ModifiedContent<NowPlayingView.TrackSectionsTouchDetectionView<A>, _SafeAreaRegionsIgnoringLayout>>}>>,   // ZStack content
//       NowPlayingView.BackdropConditionObserver<A>>>,                                                                         // .modifier(...) after the accessibilityElement
//     PPTRunnerModifier<A>>,
//    ModifiedContent<NowPlayingView.VideoArtworkView<A>, ModifiedContent<ModifiedContent<ModifiedContent<NowPlayingView.HeaderDismissButton<A>, OpacityModifier>, AccessibilityAttachmentModifier>, _TraitWritingModifier<ZIndexTraitKey>>>,
//    <?1>, <_><Optional<Namespace.ID>>>, NowPlayingViewModel.PlayerStyle>
// (outer: .onChange(of: PlayerStyle) generic over <_> Optional<Namespace.ID> ... then appEntityIdentifier; bodytype.py's placement of the
//  trailing arguments of the opaque types is NOT resolved: UNREAD which closure/argument each trailing type belongs to.)

// NowPlayingView stored properties, field descriptor order (from mang.fields(0x1ce24a454); the wrapper generic heads are unresolved
// symbolic refs "<?>" in the mangled field types, so wrapper kinds below are only what the mangling proves):
//   0 _namespace              <?>                 // wrapper = a property wrapper whose name is a symbolic ref (non-generic): Namespace (SwiftUI @Namespace) is the usual shape, UNREAD proof
//   1 _controller             <?><A>              // wrapper generic over A (x = first generic param)
//   2 _activeArtworkPlacement <?><NowPlayingArtwork.Placement>   // Environment-like wrapper over NowPlayingArtwork.Placement (ActiveArtworkPlacementKey 0x1ce24a4f8 lives in this file)
//   3 _artworkTreatment       <?><?>_p            // wrapper over an existential (protocol) type
//   4 _colorScheme            <?><?>              // Environment<ColorScheme> (colorScheme appears in bodytype as _EnvironmentKeyWritingModifier<ColorScheme>)
//   5 _deviceMetrics          <?><?>              // Environment<DeviceMetrics>
//   6 _presentation           <?><?>              // Environment<Presentation>
//   7 _appIntents             <?><?>              // UNREAD type (wrapper over a symbolic type)
//   8 _hostedContent          <?><?>Sg            // wrapper over Optional<...> (hosted content)
//   9 _miniPlayerNotice       <?><?>              // Environment<MiniPlayerNotice>
//  10 _windowProperties       <?><?>              // Environment<WindowProperties>
// body witness: View.body getter 0x1cdec7cd0 (allconf.txt line 886), thunk to the body implementation (see MiniPlayerView: 0x1cdec7cd4 pattern).
// BODY (read): View.body getter 0x1cdec7cd0 is `b 0x1cdeb753c`; the body function is 0x1cdeb753c (1232 insns to first ret; the first ~0x1cdeb8440
// is metadata/witness-table computation for the generic result type and carries no layout information). Outer chain, calls in order:
//   ZStack(alignment: .top) { <content closure, ZStack content type = TupleContent pack [0]..[6] above> }    // 0x1cdeb8458 Alignment.top, 0x1cdeb8494 ZStack.init(alignment:content:)
//     .modifier(<M1>)                       // 0x1cdeb84d0 View.modifier(_:); M1 = NowPlayingView.BackdropConditionObserver<A> by bodytype order (modifier value built at 0x1cdecd224, init args UNREAD)
//     .accessibilityElement(children: .contain)   // 0x1cdeb8514 AccessibilityChildBehavior.contain, 0x1cdeb8530 View.accessibilityElement(children:)
//     .modifier(<M2>)                       // 0x1cdeb8580..0x1cdeb85a8: builder 0x1cded78c8(self+8 object, byte self+0x10) then modifier-apply 0x1cdee1c54; this is PPTRunnerModifier<A> by bodytype order (UNREAD init)
//     .environment(<WritableKeyPath keyPath 0x1ce213960>, Namespace.wrappedValue (Namespace.ID, stored as Optional<Namespace.ID> byte tag 0 = some))
//                                           // 0x1cdeb85d8 getKeyPath(0x1ce213960), 0x1cdeb85e4 Namespace.wrappedValue getter (self+0 = _namespace), 0x1cdeb860c View.environment(_:_:)
//                                           // => the key is the OptionalNamespaceKey (0x1ce24a498) value Optional<Namespace.ID> (bodytype "<_><Optional<Namespace.ID>>"); keypath getter UNREAD
//     .modifier(<M3>) / helper 0x1cdeb7478 builds a value into frame+0x1bf (the onChange `of:` value, Equatable = NowPlayingViewModel.PlayerStyle per bodytype tail)
//     .onChange(of: <PlayerStyle>, initial: false) { <closure object 0x1ee6b7278, captures (x21,x24) = (self-bound registers)> }   // 0x1cdeb86f8 View.onChange(of:initial:_:); w1 = 0 => initial: false
//        of: value = presentation.playerStyle read via helper 0x1cdee2480 (Environment<Presentation> object at self+[x26+0x3c], byte at +8 flag) -- bodytype ends "NowPlayingViewModel.PlayerStyle"
//     .appEntityIdentifier(<EntityIdentifier?> from observable keyPath 0x1ce213990)   // 0x1cdeb873c getKeyPath(0x1ce213990); Observation registrar access(obj, keyPath) 0x1cdeb8794;
//        value read at offset var 0x1e7910f28 under swift_beginAccess then copied by 0x1cdf257ac (an Optional<...>); 0x1cdeb8824 View.appEntityIdentifier(_:) (AppIntents)
//        the object is the one loaded at self+[field offset] (= _appIntents / field 7, an Observable object) -> keyPath 0x1ce213990 is its stored property (name UNREAD)
//   => matches bodytype: some(appEntityIdentifier)<some(onChange)<ModifiedContent<ModifiedContent<some(accessibilityElement)<...>>, PPTRunnerModifier>>>.
// ZStack content closure: partial-apply forwarder 0x1ce177688 -> closure 0x1ce172340 (2683 insns; first ~0x1ce173340 is generic-type metadata).
//   Reads (self = captured NowPlayingView box, x[0x2f8]); child order as bodytype Pack:
//   [0] Optional<ArtworkPlaceholder<A>.ignoresSafeArea(.all, edges: .all)>     // gate: helper 0x1cdeb7478 byte==1 (0x1ce173374..0x1ce173380), helper 0x1cdece438 byte==1 (0x1ce173394..0x1ce17339c),
//                                                                              // then a Bool from 0x1cded84cc(1,...) + conformance call 0x1cdeefc48 (tbz at 0x1ce173544): UNREAD what those helpers read.
//        0x1ce1733c8 SafeAreaRegions.all, 0x1ce1733d0 Edge.Set.all, 0x1ce173428 View.ignoresSafeArea(_:edges:)
//        ArtworkPlaceholder init args: self fields at +0x28 (x23+0x28) copied via 0x1cded7934 (UNREAD which field), and the 0x30-byte block at [self + i32(x27+0x34)] (0x1ce1734d4..0x1ce1734e4)
//   [1] Optional<ArtworkView<A>.ignoresSafeArea(.all, edges: .all).zIndex(49.0)>   // 0x1ce173560 SafeAreaRegions.all, 0x1ce173568 Edge.Set.all, 0x1ce1735ac ignoresSafeArea,
//                                                                              // 0x1ce17362c..0x1ce173630 x8 = 0x4048800000000000 = 49.0, 0x1ce173640 View.zIndex(_:)
//   zIndex / sort constants found in the closure (all read): 49.0 (0x1ce173640, [1] artwork), 50.0 (0x1ce173790, [2] FullScreenContentView), accessibilitySortPriority(1.0)
//     (0x1ce173da4/0x1ce173dbc, HeaderDismissButton) then zIndex(1000.0) (0x1ce173e00..0x1ce173e18), zIndex(200.0) at 0x1ce17420c (child [4] ArtworkView, after .colorScheme(_:) 0x1ce174148
//     = _EnvironmentKeyWritingModifier<ColorScheme>) and zIndex(200.0) at 0x1ce1744f8 (child [5] VideoArtworkView group); accessibilityHidden(_) at 0x1ce1743a4 / 0x1ce174694;
//     accessibilityAutomationType argument is 3 (mov w0,#3 at 0x1ce173a0c) on the FullScreenContentView chain.
//                                                                              // gate: tbz w21 at 0x1ce173544 (result of 0x1cdeefc48(1, <array>) ) ; nil branch 0x1ce173670
// FIELD OFFSET NOTE: x27 in this closure = NowPlayingView<A> metadata (0x1cdee94e4(0, A, wt)); 32-bit field offsets are read at [x27 + 0x20 + 4*fieldIndex]
//   (proof: the onChange/appEntityIdentifier read at [metadata+0x3c] = field 7 _appIntents). So +0x34 = field 5 _deviceMetrics, +0x38 = field 6 _presentation,
//   +0x3c = field 7 _appIntents, +0x40 = field 8 _hostedContent. (Inference from one consistent use, confidence medium.)
//   [2] _ConditionalContent<TupleContent{FullScreen group, HeaderDismissButton group}, Color>   // selector at 0x1ce1736b0..0x1ce173740: object = self._presentation (field 6, +0x38; flag byte +8 -> helper 0x1cdeb0588),
//        Observation registrar access(keyPath getKeyPath(0x1ce2139e8)) then byte [obj+0x10] == 1  (= Presentation.hasBeenPresented per MCUIArtwork.swift's Presentation layout +0x10) -> first branch (0x1ce173744..), else (b.ne 0x1ce173fa0) -> Color.clear (0x1ce173fa0 Color.clear getter)
//        first branch, child a: FullScreenContentView<A>(...).zIndex(50.0)                 // 0x1ce17377c fmov d0 = 50.0 (printed d0=50), 0x1ce173790 View.zIndex(_:)
//          then OpacityModifier (builder 0x1cdedd1bc, same builder as MiniPlayerView's OpacityModifier(opaqueForPlayerStyle:), byte arg from [x19+0x4f8]) via View.modifier
//          then .accessibilityAddTraits(<traits>) 0x1ce1739b8 (traits via SetAlgebra init 0x1ce173930, a literal array), .accessibilityAutomationType(<UInt64>) 0x1ce173a1c,
//          then .overlay(alignment: .center) { OverlayView<A> } 0x1ce173a4c Alignment.center / 0x1ce173ae4 View.overlay(alignment:content:)
//          then NowPlayingColorSchemeModifier (0x1ce173b54 helper), then .background(alignment: .center) { BackdropLayerView.allowsHitTesting(..).accessibility..} 0x1ce173b74 center / 0x1ce173c2c background(alignment:content:)
//        child b: HeaderDismissButton<A> .modifier(OpacityModifier 0x1ce173ca0) .accessibilityAddTraits(.isButton 0x1ce173d1c, 0x1ce173d70) .accessibilitySortPriority(_) 0x1ce173dbc .zIndex(_) 0x1ce173e18
//   (children [2]..[6] follow from 0x1ce173660; UNREAD so far, call list for them: zIndex 0x1ce173790/0x1ce173e18, accessibilityAddTraits 0x1ce1739b8 / 0x1ce173d70 (isButton 0x1ce173d1c),
//    accessibilityAutomationType 0x1ce173a1c, overlay(alignment: .center) 0x1ce173ae4, background(alignment: .center) 0x1ce173c2c, accessibilitySortPriority 0x1ce173dbc,
//    Color.clear 0x1ce173fa0, colorScheme(_:) 0x1ce174148, zIndex 0x1ce17420c, accessibilityHidden 0x1ce1743a4 / 0x1ce174694, ignoresSafeArea 0x1ce174748 ...)
//   [3] MiniPlayerView<A>(...)   // init helper 0x1cdee1948 (0x1ce173fd8), after the [2] conditional is stored (Color.clear else-branch: 0x1ce173fa0, storeEnumTagMultiPayload tag 1)
//   [4] Optional<ArtworkView<A>.environment(\.colorScheme, <ColorScheme>).zIndex(200.0).accessibilityHidden(_)>    // ColorScheme-writing is View.colorScheme(_:) 0x1ce174148 per symbol
//        gate: array-valued read 0x1cded7934 / 0x1cded7ea4 (self+0x28 field, 0x30-byte block at [self + 0x1cdec2854 arg]) then 0x1cdeefc48(1, array) -> tbnz w25 at 0x1ce174080 (UNREAD gate meaning)
//        colorScheme value: byte from helper 0x1cdeb7478 == 0 -> self field 4 (_colorScheme, offset [metadata+0x30]) via helper 0x1cdeccfe0; else the Optional-witness constant (0x1ce1740c0 [+0x68])
// UNREAD: children [5],[6] detail (calls listed above), M1/M2 initializers, onChange closure, gates' meaning (helpers 0x1cdeb7478, 0x1cdece438, 0x1cdeefc48, 0x1cdee33cc).
// needs NowPlayingViewModel, NowPlayingArtwork.Placement, DeviceMetrics, MiniPlayerNotice, WindowProperties (other files): fields stay comments.

// MARK: - Environment keys declared in this file (Value = associated-type witness, defaultValue read from its witness)
// _valuesEqual witnesses (0x1ce176d4c / 0x1ce176ec8 / 0x1ce176f2c / 0x1ce176cbc) sit in this file's code run; bodies UNREAD.
// The EnvironmentValues property names are not exported (private): the names below are ours.
extension MCUI {
    struct OptionalNamespaceKey: EnvironmentKey {                    // 0x1ce24a498, Value witness 0x1ce233e83 = Namespace.ID?
        static var defaultValue: Namespace.ID? { nil }               // 0x1cdee2784 -> 0x1cdee2788: str xzr, tag byte 1 = nil
    }
    struct ActiveArtworkPlacementKey: EnvironmentKey {               // 0x1ce24a4f8, Value witness 0x1ce222b01 = NowPlayingArtwork.Placement
        static var defaultValue: ArtworkPlacement { .default }       // 0x1cdeef2a8: strb wzr = case 0 (.default)
    }
    struct CurrentItemIDKey: EnvironmentKey {                        // 0x1ce24a51c, Value witness 0x1ce222ae3 = AnyHashable?
        static let defaultValue: AnyHashable? = nil                  // 0x1cdee7930 copies static storage 0x1e790c010 (40 zero bytes = nil)
    }
    struct WindowAspectRatio: EnvironmentKey {                       // 0x1ce24a60c, Value witness 0x1ce21d021 = CGFloat?
        static var defaultValue: CGFloat? { nil }                    // 0x1cdee2784 (shared with OptionalNamespaceKey): nil
    }
}

extension EnvironmentValues {
    // keypath 0x1ce213960 (NowPlayingView body .environment) / 0x1ce1fc470 2nd component (ArtworkView init)
    var mcuiOptionalNamespace: Namespace.ID? {
        get { self[MCUI.OptionalNamespaceKey.self] } set { self[MCUI.OptionalNamespaceKey.self] = newValue }
    }
    // keypath 0x1ce1fc578 (ArtworkView init)
    var mcuiActiveArtworkPlacement: MCUI.ArtworkPlacement {
        get { self[MCUI.ActiveArtworkPlacementKey.self] } set { self[MCUI.ActiveArtworkPlacementKey.self] = newValue }
    }
    // keypath 0x1ce1fc500 (ArtworkView init)
    var mcuiCurrentItemID: AnyHashable? {
        get { self[MCUI.CurrentItemIDKey.self] } set { self[MCUI.CurrentItemIDKey.self] = newValue }
    }
    // keypath UNREAD (no reader found yet)
    var mcuiWindowAspectRatio: CGFloat? {
        get { self[MCUI.WindowAspectRatio.self] } set { self[MCUI.WindowAspectRatio.self] = newValue }
    }
}

extension MCUI {
    // MARK: - OverlayView (struct) 0x1ce24a594 : View. field: _controller (wrapper<A>).
    // Body witness 0x1ce234099/0x1ce223139: Body = Optional<A.<ViewLookup associated type>> -> the overlay is a view the
    // NowPlayingController supplies through its ViewLookup. Needs the NowPlayingController protocol: UNREAD (body 0x1ce176ca8).

    // MARK: - MiniPlayerSnapshotView (struct) 0x1ce24a4b4 : View
    // fields: _namespace, _deviceMetrics (Environment<DeviceMetrics>), controller: A, routeObserver, __presentation (Environment<Presentation>)
    // Body: ModifiedContent chain over VStack { _ConditionalContent<MiniPlayerNoticeView<A>, MiniPlayerContentView<A>>, Spacer }
    //   .overlay(Optional<ArtworkView<A>>) .modifier(MiniPlayerDeviceMetricsModifier<A>) .environment(Placement) .modifier(NowPlayingEnvironmentModifier<A>)
    //   .environment(Optional<Namespace.ID>) .allowsHitTesting(...)   (body 0x1ce176650; UNREAD in detail)

    // MARK: - MiniPlayerView (file-private struct) 0x1ce24a558 : View
    // Generic over the controller type A (bodytype shows MiniPlayerContentView<A>); the parameter name is ours, not in the binary.
    // Stored properties, field descriptor order:
    //   _presentation  Environment<NowPlayingViewModel.Presentation>   (symbolic ref 0x1ce23854c)
    //   _lifecycle     EnvironmentObject<NowPlayingViewModel.Lifecycle>
    //   _miniPlayerNotice Environment<MiniPlayerNotice>
    //   _windowProperties Environment<WindowProperties>
    //   _deviceMetrics Environment<DeviceMetrics>
    // body witness 0x1cdec7cd4 -> 0x1cdedd84c -> 0x1cdedd86c (opaque body; the closures below are what it calls)
    fileprivate struct MiniPlayerView {
        @Environment(Presentation.self) var presentation                // field 0
        // @EnvironmentObject var lifecycle: NowPlayingViewModel.Lifecycle   // field 1, needs Lifecycle (other file)
        // @Environment(MiniPlayerNotice.self) var miniPlayerNotice          // field 2, needs MiniPlayerNotice (other file)
        // @Environment(WindowProperties.self) var windowProperties          // field 3, needs WindowProperties (other file)
        // @Environment(<DeviceMetrics key>) var deviceMetrics               // field 4, needs DeviceMetrics (other file); Environment init form (keypath vs type) UNREAD

        // bodytype:
        //   ModifiedContent<ModifiedContent<ModifiedContent<ModifiedContent<Color,
        //     _OverlayModifier<TupleContent<Pack{
        //        ModifiedContent<ModifiedContent<ModifiedContent<ModifiedContent<NowPlayingView.MiniPlayerContentView<A>, AccessibilityAttachmentModifier>,
        //            _EnvironmentKeyTransformModifier<Bool>>, _OffsetEffect>, AccessibilityAttachmentModifier>,
        //        Optional<ModifiedContent<NowPlayingView.MiniPlayerNoticeView<A>, _TraitWritingModifier<TransitionTraitKey>>>}>>>,
        //     MiniPlayerDeviceMetricsModifier<A>>, OpacityModifier>, _SafeAreaRegionsIgnoringLayout>
        //
        // body 0x1cdedd86c, outer chain (calls in order):
        //   Color.clear                                                    // 0x1cdeddd2c  Color.clear getter
        //     .overlay(alignment: .top) { <content closure> }              // 0x1cdeddd38 Alignment.top, 0x1cdeddd80 View.overlay(alignment:content:), content closure 0x1cdee71b8
        //     .modifier(MiniPlayerDeviceMetricsModifier(...))              // 0x1cdeddd88..0x1cdedde38: Environment(WindowProperties) built via
        //                                                                  //   Environment.init(_ : Observable.Type) 0x1cdedddd4, then View.modifier 0x1cdedde38
        //     .modifier(OpacityModifier(opaqueForPlayerStyle: <byte 0 = PlayerStyle.mini>))   // 0x1cdedde5c (byte at frame+0x8f = 0), builder 0x1cdedd1bc:
        //                                                                  //   stores the byte, __playerStyle = LazyState(wrappedValue:) 0x1cdedd264,
        //                                                                  //   _presentation = Environment(Presentation) 0x1cdedd28c, then View.modifier 0x1cdedd2ac
        //     .ignoresSafeArea(SafeAreaRegions.all, edges: Edge.Set.all)   // 0x1cdeddecc SafeAreaRegions.all, 0x1cdedded4 Edge.Set.all, 0x1cdeddf40
        // (Swift form of the above is UNREAD-compile: needs the other-file types, kept as comment)
        //
        // overlay content closure 0x1cdee71b8 = thunk (loads captured box [ctx+0x20], metadata [ctx+0x10], witness [ctx+0x18]) -> generic builder 0x1cdeb39e0.
        // Builder 0x1cdeb39e0 (ViewBuilder with two children; read parts, in call order):
        //   child 1 = MiniPlayerContentView<A>(...)                       // init helper 0x1cdeb9554 (Environment(Presentation) 0x1cdeb95d4/0x1cdeb962c inside)
        //     .accessibilityAddTraits(traits)                             // 0x1cdeb3ff8; traits chosen by Presentation.playerStyle (byte +0x12, keypath 0x1ce2139b8,
        //                                                                 //   registrar access 0x1cdeb3eec): playerStyle == .mini (0) -> AccessibilityTraits.isModal getter 0x1cdeb3fb8,
        //                                                                 //   otherwise -> AccessibilityTraits(<empty array literal>) via SetAlgebra init 0x1cdeb3fac
        //     .accessibilityAutomationType(3)                             // 0x1cdeb4058  (mov w0,#3)
        //     .accessibilityCustomAttribute("AXHitTestShouldFallbackToNearestChild", true)   // 0x1cdeb4078 str, 0x1cdeb40a0 (value w2=1)
        //     .disabled(<Bool>)                                           // 0x1cdeb41b0; Bool = (byte +0x10 of the object loaded from captured box +0x10 [keypath 0x1ce213f80,
        //                                                                 //   access 0x1cdeb4128] == 2)  (cmp w8,#2; cset eq at 0x1cdeb4134); that object's type UNREAD
        //     .environment(<key>, <Bool>)                                 // _EnvironmentKeyTransformModifier<Bool>, key and write site UNREAD (0x1cdeb4140..0x1cdeb416c)
        //     .offset(x: 0, y: <CGFloat>)                                 // 0x1cdeb4368 (d0 = 0 at 0x1cdeb4350 as x)
        //        y = value d8 from: miniPlayerNotice.<CGSize via WindowProperties keypath 0x1ce213fa8>.height (ldr d8,[wp+0x58] 0x1cdeb4254, access 0x1cdeb424c);
        //            then MiniPlayerNotice.miniPlayerContentPosition (keypath 0x1ce213fd0, access 0x1cdeb42c0, byte read at 0x1cdeb42d0):
        //            position == .default(1)  -> 0 ; position == .above(0) -> -height ; otherwise (.below) -> height
        //            (fcmp/fcsel at 0x1cdeb42e0..0x1cdeb42ec: eq 1 -> 0.0, eq 0 -> fneg(d8), else d8)
        //     .accessibilityHidden(<Bool>)                                // 0x1cdeb4514; Bool computed at 0x1cdeb43cc..0x1cdeb44ac:
        //                                                                 //   Presentation.playerStyle (keypath 0x1ce2139b8, byte +0x12) != .mini -> true (0x1cdeb43d8 cbz -> 0x1cdeb44cc skips),
        //                                                                 //   else MiniPlayerNotice.noticeSession (keypath 0x1ce213a10, access 0x1cdeb4424) compared to nil via
        //                                                                 //   Optional equality 0x1cdeb446c/0x1cdeb4478 and witness tag (cmp w0,#1; cset ne): hidden = (noticeSession != nil)
        //   child 2 = Optional<MiniPlayerNoticeView<A>>.transition(...)   // 0x1cdeb46bc View.transition(AnyTransition); gated on noticeSession (keypath 0x1ce213a10 access 0x1cdeb456c,
        //                                                                 //   Optional-equality 0x1cdeb45ac/0x1cdeb45b8, witness tag test 0x1cdeb45ec cbz -> nil child at 0x1cdeb4608);
        //                                                                 //   transition value from static (swift_once 0x1e6360ea8 -> 0x1e63781f0 0x1cdeb466c..0x1cdeb4684)
        //   result = TupleContent pack of the two children (0x1cdec023c at 0x1cdeb4794)
        // UNREAD 0x1cdeb3e00..0x1cdeb4940 exact argument values of accessibilityAutomationType/offset/transition, the _EnvironmentKeyTransformModifier<Bool> key,
        //        and which Environment fields feed each keypath root (box layout of MiniPlayerView in the closure context).
    }
}

extension MCUI {
    // MARK: - MiniPlayerDeviceMetricsModifier (file-private struct) 0x1ce24a648 : ViewModifier
    // Generic over A (bodytype MiniPlayerDeviceMetricsModifier<A>); name ours.
    // field: _windowProperties  Environment<WindowProperties>   (field descriptor)
    // body(content:) witness 0x1ce176aec: loads self+0 (Environment object) and self+8 (flag byte), tail-calls 0x1ce176654 with them.
    // bodytype: ModifiedContent<_ViewModifier_Content<MiniPlayerDeviceMetricsModifier<A>>, _EnvironmentKeyWritingModifier<DeviceMetrics>>
    //
    // body 0x1ce176654 (read, in order):
    //   1. wp = windowProperties (Environment read helper 0x1cdebcc98; runtime-issue text "WindowProperties" 0x1cdebcd98 if missing)
    //   2. registrar.access(wp, keyPath 0x1ce2141b8 = WindowProperties.deviceMetrics: DeviceMetrics?)   // 0x1ce176818
    //      raw read of the stored optional DeviceMetrics at wp+<offset var 0x1e6362260> (0x1ce17682c..0x1ce176848);
    //      nil test: (tag & 0xff00) == 0x500 -> brk #1 (force unwrap)                                  // 0x1ce176854..0x1ce17685c
    //   3. registrar.access(wp, keyPath 0x1ce2141e0 = WindowProperties.miniPlayerHorizontalSizeClass: UserInterfaceSizeClass?)  // 0x1ce1768a0
    //      value read at offset var 0x1e6362248 under swift_beginAccess (0x1ce1768ac..0x1ce1768c4), copied by 0x1cdf257ac
    //   4. sizeClass: if the optional is nil (Optional getEnumTag == 1, witness +0x30 at 0x1ce176904) -> take the UserInterfaceSizeClass
    //      default constant (0x1e0108fc0 / witness +0x68 call 0x1ce176940), else use the stored value (witness +0x20 at 0x1ce176994)
    //   5. layout tag = (UserInterfaceSizeClass.== (sizeClass, <constant at 0x1e0108fb0>) ? 0 : 2)       // 0x1ce1769f0 ==, 0x1ce176a24..0x1ce176a30: csel wzr/2, stored at DeviceMetrics layout byte (frame-0xcf)
    //      i.e. DeviceMetrics.Layout.compact (0) or .regular (2) (MCUI.DeviceMetricsLayout order: compact, compactLandscape, regular, regularExtended)
    //   6. the DeviceMetrics copy (nonoptional fields from step 2, 0x1ce1769a8..0x1ce1769c4) with the layout byte replaced is the new value
    //   7. content.environment(\.deviceMetrics, newValue)                                                // keypath 0x1ce213a50 (getter 0x1cdee1ad4), View.environment 0x1ce176ac0
    // Swift form UNREAD-compile: needs WindowProperties and DeviceMetrics (other files). Which UserInterfaceSizeClass constant is compared (0x1e0108fb0) is UNREAD.
    //
    // UNREAD 0x1ce176aec stored-property order check of Environment<WindowProperties> (obj, flag)
}
