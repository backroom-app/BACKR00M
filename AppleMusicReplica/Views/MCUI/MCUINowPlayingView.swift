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
import Combine

// 0x1ce18fac8 delegates Lifecycle.objectWillChange to Combine's default publisher getter.
extension MCUI.NPVM.Lifecycle: ObservableObject {}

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
    // Stored properties, field descriptor order (mang.fields(0x1ce24a558)). The field records keep the wrapper heads symbolic, so:
    //   0 _presentation      Environment, Observable form: MCUI.NPVM.Presentation (symbolic ref 0x1ce23854c)
    //   1 _lifecycle         EnvironmentObject<MCUI.NPVM.Lifecycle>  (indicated: its error() call is on the nil path of the disabled read, 0x1cdeb48ec)
    //   2 _miniPlayerNotice  Environment, Observable form: MCUI.NPVM.MiniPlayerNotice
    //   3 _windowProperties  Environment, Observable form: MCUI.NPVM.WindowProperties
    //   4 _deviceMetrics     Environment<DeviceMetrics> in keypath form (EnvironmentValues member not in our files)
    // Lifecycle also conforms to ObservableObject (allconf.txt:934); its default publisher witness
    // 0x1ce18fac8 is supplied by the conformance extension above. Remaining content dependencies stay gated.
    // body witness 0x1cdec7cd4 -> 0x1cdedd84c -> 0x1cdedd86c (opaque body; see below)
    fileprivate struct MiniPlayerView<A>: View {
        @Environment(MCUI.NPVM.Presentation.self) var presentation                // field 0
#if MCUI_NEEDS_MCUI
        @EnvironmentObject var lifecycle: MCUI.NPVM.Lifecycle                    // field 1; ObservableObject conformance above
#endif
        @Environment(MCUI.NPVM.MiniPlayerNotice.self) var miniPlayerNotice        // field 2
        @Environment(MCUI.NPVM.WindowProperties.self) var windowProperties        // field 3
#if MCUI_NEEDS_MCUI
        @Environment(\.deviceMetrics) var deviceMetrics: MCUI.NPVM.DeviceMetrics  // field 4, keypath name not verified (see modifier)
#endif

        // bodytype: (verbatim, $PY bodytype.py MiniPlayerView)
        // ModifiedContent<ModifiedContent<ModifiedContent<ModifiedContent<Color, _OverlayModifier<TupleContent<Pack{ModifiedContent<ModifiedContent<ModifiedContent<ModifiedContent<NowPlayingView.MiniPlayerContentView<A>, AccessibilityAttachmentModifier>, _EnvironmentKeyTransformModifier<Bool>>, _OffsetEffect>, AccessibilityAttachmentModifier>, Optional<ModifiedContent<NowPlayingView.MiniPlayerNoticeView<A>, _TraitWritingModifier<TransitionTraitKey>>>}>>>, MiniPlayerDeviceMetricsModifier<A>>, OpacityModifier>, _SafeAreaRegionsIgnoringLayout>
        var body: some View {
            // body 0x1cdedd86c, outer chain. Call order checked with funcdis: Color.clear, overlay(alignment:content:), modifier(DeviceMetrics), modifier(Opacity), ignoresSafeArea.
            Color.clear                                                             // 0x1cdeddd2c Color.clear getter
                .overlay(alignment: .top) {                                         // 0x1cdeddd38 Alignment.top, 0x1cdeddd80 View.overlay(alignment:content:); content 0x1cdee71b8 -> builder 0x1cdeb39e0
#if MCUI_NEEDS_MCUI && MCUI_NEEDS_NPVM && MCUI_APPLE_INTERNAL
                    // builder child 1: MiniPlayerContentView<A>(...). Init arguments UNREAD (init helper 0x1cdeb9554).
                    MiniPlayerContentView<A>(/* UNREAD init arguments */)
                        // 0x1cdeb3ff8 accessibilityAddTraits. Byte +0x12 of the Presentation (cbz w20 at 0x1cdeb3efc): mini -> AccessibilityTraits.isModal (0x1cdeb3fb8), else AccessibilityTraits([]) (SetAlgebra init 0x1cdeb3fac)
                        .accessibilityAddTraits(presentation.playerStyle == .mini ? .isModal : AccessibilityTraits([]))
                        // 0x1cdeb4058 accessibilityAutomationType(_: UInt64) with mov w0,#3, and 0x1cdeb40a0 accessibilityCustomAttribute(_:value:). Both are
                        // ModifiedContent members where Modifier == AccessibilityAttachmentModifier (no new wrapper in the bodytype). Access level not verified.
                        .accessibilityAutomationType(3)
                        .accessibilityCustomAttribute("AXHitTestShouldFallbackToNearestChild", true)
                        // 0x1cdeb41b0 View.disabled(_:), which is the bodytype's _EnvironmentKeyTransformModifier<Bool>. Bool = (byte +0x10 of the EnvironmentObject == 2), see NOTES
                        .disabled(lifecycle.transitionPhase == .expanded)
                        // 0x1cdeb4368 View.offset(x:y:) with x = 0 (0x1cdeb434c). y is computed as described in NOTES
                        .offset(x: 0, y: miniPlayerNotice.miniPlayerContentPosition == .above ? -windowProperties.miniPlayerContainerSize.height : (miniPlayerNotice.miniPlayerContentPosition == .default ? 0 : windowProperties.miniPlayerContainerSize.height))
                        // 0x1cdeb4514 accessibilityHidden: playerStyle != .mini -> true (cbz at 0x1cdeb43d8 skips the noticeSession read); else noticeSession != nil
                        .accessibilityHidden(presentation.playerStyle != .mini || miniPlayerNotice.noticeSession != nil)
#endif
#if MCUI_NEEDS_MCUI
                    // builder child 2: Optional<MiniPlayerNoticeView<A>>, present when noticeSession != nil (0x1cdeb456c..0x1cdeb4608)
                    if miniPlayerNotice.noticeSession != nil {
                        MiniPlayerNoticeView<A>(/* UNREAD init arguments */)
                            // 0x1cdfb48d0: move(edge: 0), move(edge: 2), asymmetric(insertion:removal:).
                            // SwiftUICore.Edge 0x18939fad4: top, leading, bottom, trailing.
                            .transition(.asymmetric(insertion: .move(edge: .top), removal: .move(edge: .bottom)))
                    }
#endif
                }
#if MCUI_NEEDS_MCUI
                // 0x1cdeddd88..0x1cdedde38: Environment(WindowProperties) via Environment.init(_: Observable.Type) (0x1cdedddd4), then View.modifier
                .modifier(MiniPlayerDeviceMetricsModifier<A>(_windowProperties: Environment(MCUI.NPVM.WindowProperties.self)))
                // 0x1cdedde5c OpacityModifier(opaqueForPlayerStyle: byte 0 = .mini), builder 0x1cdedd1bc. The init label comes from the old comment and is not checked against a symbol.
                .modifier(OpacityModifier(opaqueForPlayerStyle: .mini))
#endif
                // 0x1cdeddecc SafeAreaRegions.all, 0x1cdedded4 Edge.Set.all, 0x1cdeddf40 View.ignoresSafeArea(_:edges:)
                .ignoresSafeArea(.all, edges: .all)
        }
        // NOTES (MiniPlayerView, this pass; the older builder notes were replaced by the code above)
        //  - The old `.environment(<key>, <Bool>)` step is NOT in the binary. Builder 0x1cdeb39e0 has no View.environment call, and
        //    0x1cdeb4140..0x1cdeb416c is the keypath access for .disabled. The bodytype's _EnvironmentKeyTransformModifier<Bool> is View.disabled.
        //  - .disabled Bool: the object comes from box x19+0xe0 at +0x10 (ldr at 0x1cdeb40b8/0x1cdeb40bc). Its nil path calls
        //    SwiftUI.EnvironmentObject.error() (0x1cdeb48ec). Byte +0x10 is Lifecycle._transitionPhase, the only user-declared stored property at +0x10.
        //    Raw 2 = .expanded (MCUINowPlayingViewModel.swift, LifecycleTransitionPhase). Keypath 0x1ce213f80 has a symbolic root and leaf,
        //    so the keypath identity rests on the offset and the enum order, not on the keypath record.
        //  - .offset y: height = WindowProperties.miniPlayerContainerSize.height (ldr d8,[wp+0x58] at 0x1cdeb4254; keypath 0x1ce213fa8 has leaf CGSize).
        //    Position = MiniPlayerNotice.miniPlayerContentPosition (keypath 0x1ce213fd0; byte read at 0x1cdeb42d0). fcsel 0x1cdeb42e0..0x1cdeb42ec gives
        //    (position == .above) ? -height : (position == .default ? 0 : height).
        //  - accessibilityHidden: cbz at 0x1cdeb43d8 is the playerStyle test; the noticeSession test is read only for .mini (matches ||).
        //  - UNREAD, kept as placeholders: MiniPlayerContentView<A> init arguments (helper 0x1cdeb9554); MiniPlayerNoticeView<A> init arguments.
        //  - Notice transition initializer 0x1cdfb48d0 stores the asymmetric top-in/bottom-out transition at 0x1e63781f0 (once token 0x1e6360ea8).
        //  - Gate for child 1: MiniPlayerContentView exists only under MCUI_NEEDS_MCUI && MCUI_NEEDS_NPVM && MCUI_APPLE_INTERNAL
        //    (struct MiniPlayerContentView in MCUINowPlayingView+MiniPlayerContent.swift).
    }
}

extension MCUI {
    // MARK: - MiniPlayerDeviceMetricsModifier (file-private struct) 0x1ce24a648 : ViewModifier
    // Generic over A (bodytype MiniPlayerDeviceMetricsModifier<A>); the name is ours. No stored property uses A.
    // field 0: _windowProperties  Environment, Observable form: MCUI.NPVM.WindowProperties (field descriptor 0x1ce24a648)
    // bodytype: (verbatim, $PY bodytype.py MiniPlayerDeviceMetricsModifier)
    //   ModifiedContent<_ViewModifier_Content<MiniPlayerDeviceMetricsModifier<A>>, _EnvironmentKeyWritingModifier<DeviceMetrics>>
    // body(content:) witness 0x1ce176aec loads self+0 and self+8 and tail-calls body 0x1ce176654. Call order checked with funcdis:
    //   Environment read 0x1cdebcc98; registrar access 0x1ce176818 (deviceMetrics) and 0x1ce1768a0 (miniPlayerHorizontalSizeClass);
    //   swift_beginAccess 0x1ce1768c4; UserInterfaceSizeClass.== 0x1ce1769f0; View.environment 0x1ce176ac0.
    // Gated as a whole: the last step writes the DeviceMetrics EnvironmentValues member, which is not in our files.
    // Steps 1-6 need no UNREAD values: the two size-class constants were resolved (see steps 3-5).
#if MCUI_NEEDS_MCUI
    fileprivate struct MiniPlayerDeviceMetricsModifier<A>: ViewModifier {
        @Environment(MCUI.NPVM.WindowProperties.self) var windowProperties

        func body(content: Content) -> some View {
            let wp = windowProperties                                              // step 1: Environment read (runtime issue "WindowProperties" if missing)
            var newValue = wp.deviceMetrics!                                       // step 2: WindowProperties.deviceMetrics (0x1ce2141b8); nil -> brk #1 (force unwrap)
            // step 3-4: sizeClass = miniPlayerHorizontalSizeClass (0x1ce2141e0); nil -> UserInterfaceSizeClass.regular.
            //   The constant at 0x1e0108fc0 is a pointer to the symbol SwiftUI.UserInterfaceSizeClass.regular.
            let sizeClass = wp.miniPlayerHorizontalSizeClass ?? .regular
            // step 5: layout = (sizeClass == UserInterfaceSizeClass.compact) ? 0 (compact) : 2 (regular).
            //   The constant at 0x1e0108fb0 is a pointer to the symbol SwiftUI.UserInterfaceSizeClass.compact. csel wzr/#2 at 0x1ce176a2c.
            let layout: MCUI.DeviceMetricsLayout = sizeClass == .compact ? .compact : .regular
            // step 6: the DeviceMetrics copy with the layout replaced is the new value
            newValue.layout = layout
            // step 7: content.environment(\.deviceMetrics, newValue); keypath 0x1ce213a50 (getter 0x1cdee1ad4). The member name comes from a
            //   comment in MCUIArtwork.swift and is NOT verified against the binary.
            return content.environment(\.deviceMetrics, newValue)
        }
    }
#endif
}

// ===== Wave 4 Haiku micro-ports (Nov 16 2026). Pseudo-Swift / notes, gated: never compiled until finished and checked.
#if MCUI_UNREAD
// ---- 1cdeb9554: MiniPlayerContentView init: no real args; Environment + keypath + Bool false + 2 Environments (size 0x39)
// Literal port of MediaCoreUI 0x1cdeb9554: init helper of MiniPlayerContentView<A: NowPlayingController>.
// Shape only. Not compiled. Unclear callees are marked UNREAD and are not guessed.
//
// ABI: x8 = indirect result pointer (saved in x19). Incoming x0/x1 are not touched here,
// they are forwarded unchanged to 0x1cdebdf88 at 0x1cdeb9568.
// Result is written at sret + 0x00 ... sret + 0x38 (size 0x39 bytes as stored).

// Stored layout (offset: width, source)
//   0x00: 8  x0 returned by 0x1cdebdf88            UNREAD (0x1cdebdf88 read; inner 0x1cded78b0 and swift_getWitnessTable not read)
//   0x08: 1  w1 returned by 0x1cdebdf88            UNREAD (same as above)
//   0x10: 8  swift_getKeyPath(pattern @0x1ce1f9000+0xa40)   // 0x1cdeb9580
//   0x18: 1  Bool false (wzr)                       // 0x1cdeb9584
//   0x20: 8  SwiftUI.Environment init #1, x0         // 0x1cdeb95d8 (sym: $s7SwiftUI11EnvironmentVyACyxGxmcRlzC11Observation10ObservableRzlufC)
//   0x28: 1  SwiftUI.Environment init #1, w1         // 0x1cdeb95dc
//   0x30: 8  SwiftUI.Environment init #2, x0         // 0x1cdeb9630 (same symbol)
//   0x38: 1  SwiftUI.Environment init #2, w1         // 0x1cdeb9634

// 0x1cdeb9554 (prologue/epilogue 0x1cdeb9558..0x1cdeb9640 are frame setup only)
func initHelper(x0: UnsafeRawPointer?, x1: UnsafeRawPointer?, sret: UnsafeMutableRawPointer) {
    // 0x1cdeb9568: bl 0x1cdebdf88 (UNREAD target, see header). Result x0 -> +0x00, w1 -> +0x08.
    let (r0, r1) = unread_0x1cdebdf88(x0, x1)
    sret.storeBytes(of: r0, toByteOffset: 0x00, as: UInt.self)   // 0x1cdeb956c
    sret.storeBytes(of: r1, toByteOffset: 0x08, as: UInt8.self)  // 0x1cdeb9570

    // 0x1cdeb9574-0x1cdeb957c: keypath from pattern at 0x1ce1f9000 + 0xa40
    let keyPath = swift_getKeyPath(pattern: keyPathPattern_0xa40)
    sret.storeBytes(of: keyPath, toByteOffset: 0x10, as: UnsafeRawPointer.self) // 0x1cdeb9580

    // 0x1cdeb9584
    sret.storeBytes(of: false, toByteOffset: 0x18, as: Bool.self)

    // 0x1cdeb9588: bl 0x1cdeb0e54 with x0 = 0. UNREAD: callee not read.
    let x20 = unread_0x1cdeb0e54(0)

    // 0x1cdeb9594-0x1cdeb95c4: witness via 0x1cdeb0cdc, args (metadata x20, protocol-ish ptr at 0x1e7911000+0x7a8, pacda'd 0x1ce1f9000+0x7a8).
    // UNREAD: 0x1cdeb0cdc not read. Its result is passed as x2 below.
    let witness1 = unread_0x1cdeb0cdc(x20, /* 0x1e7911000+0x7a8 */ nil, /* 0x1ce1f9000+0x7a8 */ nil)

    // 0x1cdeb95d0-0x1cdeb95d4: Environment init #1 with x0 = x20, x1 = x20, x2 = witness1
    let env1 = SwiftUI_Environment_init(x20, x20, witness1)      // 0x1d0148150
    sret.storeBytes(of: env1.x0, toByteOffset: 0x20, as: UInt.self)     // 0x1cdeb95d8
    sret.storeBytes(of: env1.w1, toByteOffset: 0x28, as: UInt8.self)    // 0x1cdeb95dc

    // 0x1cdeb95e0: bl 0x1cdecf7c8 with x0 = 0. Named: NowPlayingViewModel.Presentation metadata accessor (...12PresentationCMa).
    let presentationMeta = NowPlayingViewModel_Presentation_metadataAccessor(0)  // 0x1cdeb95e4
    let y20 = presentationMeta

    // 0x1cdeb95ec-0x1cdeb9624: witness via 0x1cdeb0cdc again, args (y20, 0x1e7910000+0xa70, 0x1cdecf000+0x7c8 / 0x1ce1ec000+0x3f0).
    // UNREAD: 0x1cdeb0cdc (same callee as above) with these args is not separately verified here.
    let witness2 = unread_0x1cdeb0cdc(y20, nil, nil)

    // 0x1cdeb9628-0x1cdeb962c: Environment init #2 with x0 = y20, x1 = y20, x2 = witness2
    let env2 = SwiftUI_Environment_init(y20, y20, witness2)      // 0x1d0148150
    sret.storeBytes(of: env2.x0, toByteOffset: 0x30, as: UInt.self)     // 0x1cdeb9630
    sret.storeBytes(of: env2.w1, toByteOffset: 0x38, as: UInt8.self)    // 0x1cdeb9634
}

// Not-read placeholders (do not implement from guesses):
// UNREAD 0x1cdebdf88 : first 4 instructions forward x0/x1 to 0x1cded78b0 (x0=0), then swift_getWitnessTable, then tail-call Environment init. Callee 0x1cded78b0 not read.
// UNREAD 0x1cded78b0 : why 0x1cdebdf88 calls it with x0=0 and what it returns not read.
// UNREAD 0x1cdeb0e54 : called with x0=0 at 0x1cdeb9588 and 0x1cdeb9590; result is the type value used everywhere. Not read.
// UNREAD 0x1cdeb0cdc : witness-table getter, called at 0x1cdeb95c4 and 0x1cdeb9618. Not read.
// UNREAD keyPathPattern_0xa40 / protocol-ish pointers 0x1e7911000+0x7a8 and 0x1e7910000+0xa70: contents not read.
#endif // wave 4
