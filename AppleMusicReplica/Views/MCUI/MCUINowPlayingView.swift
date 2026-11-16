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

extension MCUI {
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
