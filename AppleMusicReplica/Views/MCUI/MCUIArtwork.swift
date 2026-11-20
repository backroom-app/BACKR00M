// Literal port of Apple's MediaCoreUI (iOS 27.0.1, 24A446) Now Playing artwork views.
// One Swift declaration = one Apple declaration; every line cites the address it was read from.
// `UNREAD <addr>` = not read yet: left empty on purpose, never filled with a guess.
// NOT IN THE BUILD TARGET YET: added to the pbxproj once ArtworkView and its children are complete.
import SwiftUI
#if MCUI_APPLE_INTERNAL
import SwiftUIPrivate
import UIKit
#endif

enum MCUI {}

// MARK: - Enums (field descriptors; case order = raw value)

extension MCUI {
    /// PresentationStyle, descriptor 0x1ce238640.
    enum PresentationStyle: Hashable { case sheet, morphWithArtworkTranslation }
    /// DeviceMetrics.Layout (cases read from its field descriptor via PrimaryArtworkView.layout).
    enum DeviceMetricsLayout: Hashable { case compact, compactLandscape, regular, regularExtended }
    /// ArtworkGeometryID, descriptor 0x1ce23f748.
    enum ArtworkGeometryID: Hashable { case primary, background, header, video }
    /// NowPlayingArtwork.Placement, descriptor 0x1ce23f478.
    enum ArtworkPlacement: Hashable { case `default`, background, header, metadata, miniPlayer }
    /// ArtworkCornerStyle, descriptor 0x1ce2439b8 (a struct, not an enum).
    struct ArtworkCornerStyle: Equatable { var radius: CGFloat; var style: RoundedCornerStyle }   // Equatable only (allconf); Key default 0x1ce0ac988
}

// MARK: - Observable models (field lists; initial values UNREAD)

extension MCUI {
    /// NowPlayingViewModel.Presentation (@Observable class). Offsets read at use sites.
    @Observable final class Presentation {
        var hasBeenPresented: Bool          // +0x10
        var isMiniPlayerInstalled: Bool     // +0x11 (read 0x1ce010e74)
        var playerStyle: NPVM.PlayerStyle        // 0x1cdf35360, 0x1ce1fc448
        // playerStyleSubject, isEnabled, overrideIcon, primaryActionHandler: UNREAD types
        init(hasBeenPresented: Bool, isMiniPlayerInstalled: Bool, playerStyle: NPVM.PlayerStyle) {
            self.hasBeenPresented = hasBeenPresented
            self.isMiniPlayerInstalled = isMiniPlayerInstalled
            self.playerStyle = playerStyle
        }
    }

    /// NowPlayingViewModel.Artwork.MiniPlayerAppearance (@Observable class).
    @Observable final class MiniPlayerAppearance {
        var isSubdued: Bool                 // +0x10
        var isFloating: Bool                // +0x11
        var showsExpansionIndicator: Bool   // +0x12
        var isHidden: Bool                  // +0x13 (getter 0x1ce01551c)
        init(isSubdued: Bool, isFloating: Bool, showsExpansionIndicator: Bool, isHidden: Bool) {
            self.isSubdued = isSubdued
            self.isFloating = isFloating
            self.showsExpansionIndicator = showsExpansionIndicator
            self.isHidden = isHidden
        }
    }
}

// MARK: - Environment keys read by the artwork views (names ours; keys/defaults from the binary)

extension MCUI {
    /// DeviceMetricsKey (allconf; Value witness 0x1ce230871). defaultValue 0x1cdeef2b0 copies a swift_once static (0x1e7911990)
    /// built by 0x1cdf3fe88: size = nil (+0x10 tag 1), layout = nil (+0x11 = 4), layoutMargins = zeros, sizeClass = nil (+0x38 = 9).
    struct DeviceMetricsKey: EnvironmentKey {
        static var defaultValue: NPVM.DeviceMetrics { NPVM.DeviceMetrics(size: nil, layout: nil, layoutMargins: EdgeInsets(), sizeClass: nil) }
    }
    /// __Key_displayedArtworkTreatment (@Entry displayedArtworkTreatment, Value witness 0x1ce21ddc5), defaultValue 0x1cdee2894 -> 0x1cdee1d44:
    /// boxed Standard treatment: primary = mini = .internal("PlaceholderArtwork"), metadata = nil (0xff), ratio 1.0 (0x3ff0...).
    struct DisplayedArtworkTreatmentKey: EnvironmentKey {
        static var defaultValue: any NPVM.NowPlayingArtworkTreatment {
            NPVM.NowPlayingStandardArtworkTreatment(
                primaryArtwork: NowPlayingLookupID(id: .internal("PlaceholderArtwork")),
                miniPlayerArtwork: NowPlayingLookupID(id: .internal("PlaceholderArtwork")),
                metadataArtwork: nil, primaryArtworkIdealAspectRatio: 1.0)
        }
    }
}

extension EnvironmentValues {
    var mcuiArtworkNamespace: Namespace.ID {                         // 0x1cded8504 -> 0x1cdec819c; nil traps at 0x1cdec81f8
        self[MCUI.OptionalNamespaceKey.self]!
    }
    var mcuiDeviceMetrics: MCUI.NPVM.DeviceMetrics {            // getter reads DeviceMetricsKey (0x1cdeef2b0 default)
        get { self[MCUI.DeviceMetricsKey.self] } set { self[MCUI.DeviceMetricsKey.self] = newValue }
    }
    var mcuiDisplayedArtworkTreatment: any MCUI.NPVM.NowPlayingArtworkTreatment {   // keypath 0x1ce1fc4b0, getter 0x1cdf03b78
        get { self[MCUI.DisplayedArtworkTreatmentKey.self] } set { self[MCUI.DisplayedArtworkTreatmentKey.self] = newValue }
    }
}

// MARK: - NowPlayingLookupArtworkTreatment + the lookup helpers PrimaryArtworkView calls

extension MCUI.NPVM {
    /// protocol NowPlayingLookupArtworkTreatment (descriptor 0x1ce23ce70). Requirement order read from the Standard witness
    /// table 0x1ee6a37d8: [1] primaryArtwork, [2] miniPlayerArtwork, [3] metadataArtwork (names ours: taken from the Standard fields returned).
    protocol NowPlayingLookupArtworkTreatment {
        var primaryArtwork: MCUI.NowPlayingLookupID? { get }
        var miniPlayerArtwork: MCUI.NowPlayingLookupID? { get }
        var metadataArtwork: MCUI.NowPlayingLookupID? { get }
    }
}
extension MCUI.NPVM.NowPlayingStandardArtworkTreatment: MCUI.NPVM.NowPlayingLookupArtworkTreatment {}   // allconf line 309

extension MCUI {
    /// primaryArtworkAspectRatio (0x1cdee96e0).
    static func primaryArtworkAspectRatio(_ t: any NPVM.NowPlayingArtworkTreatment) -> CGFloat? {
        guard let s = t as? NPVM.NowPlayingStandardArtworkTreatment else { return nil }   // cast 0x1cdee97a4
        return max(min(s.primaryArtworkIdealAspectRatio, 1.7777777777777777), 0.5625)      // const 0x1ce1f68b0; fcsel gt / ls
    }

    /// miniPlayerStillArtwork (0x1ce012d8c).
    static func miniPlayerStillArtwork(_ t: any NPVM.NowPlayingArtworkTreatment) -> NowPlayingLookupID? {
        // UNREAD-port: first branch `if let v = t as? NowPlayingMPCVideoOutputArtworkTreatment, v.videoOffTreatment == nil { return
        //   (t as? any NowPlayingLookupArtworkTreatment)?.miniPlayerArtwork }` (0x1ce012e54, 0x1cdfcc72c, 0x1cdec2b70): the MPC video
        //   treatment type is not ported (descriptor 0x1ce23ced8, fields in the notes below).
        guard let mini = (t as? any NPVM.NowPlayingLookupArtworkTreatment)?.miniPlayerArtwork else { return nil }   // 0x1ce012ef0
        return mini != (t as? any NPVM.NowPlayingLookupArtworkTreatment)?.primaryArtwork ? mini : nil               // 0x1ce012f20.., 0x1ce013104
    }

    /// miniPlayerStillAspectRatio (0x1cdede3d8).
    static func miniPlayerStillAspectRatio(_ t: any NPVM.NowPlayingArtworkTreatment) -> CGFloat? {
        guard let s = t as? NPVM.NowPlayingStandardArtworkTreatment else { return nil }   // cast 0x1cdede4a0
        return s.primaryArtwork == s.miniPlayerArtwork ? primaryArtworkAspectRatio(t) : nil   // 0x1cdede4d0.., 0x1cdede6b0
    }
}

// MARK: - ArtworkView (descriptor 0x1ce23f5c0; body witness 0x1cdec2844 -> 0x1cdec1990)

// Gate MCUI_NEEDS_MCUI: needs the NowPlayingController protocol (other file) via PrimaryArtworkView<A>, and ArtworkClipShape /
//   ArtworkShadowModifier / ArtworkInnerStrokeModifier, which MCUIArtworkModifiers.swift declares fileprivate (must become internal).
// Gate MCUI_APPLE_INTERNAL: ArtworkCornerModifier uses SwiftUI.LazyState (SwiftUIPrivate).
// bodytype (bodytype.py NowPlayingView.ArtworkView, verbatim):
//   IDView<ModifiedContent<ModifiedContent<ModifiedContent<ModifiedContent<ModifiedContent<ModifiedContent<ModifiedContent<Color,
//   _BackgroundModifier<Optional<BackgroundArtwork<A>>>>, ArtworkCornerModifier>,
//   _BackgroundModifier<Optional<ModifiedContent<PrimaryArtworkView<A>, _OpacityEffect>>>>, _MatchedGeometryEffect<ArtworkGeometryID>>,
//   _SafeAreaRegionsIgnoringLayout>, _CompositingGroupEffect>, _AllowsHitTestingModifier>, Optional<AnyHashable>>
#if MCUI_NEEDS_MCUI && MCUI_APPLE_INTERNAL
extension MCUI {
    struct ArtworkView<A: NowPlayingController>: View {
        // Field order = Apple's (field descriptor 0x1ce23f5c0; types resolved from it).
        // @Environment(\.activeArtworkPlacement) var activeArtworkPlacement: ArtworkPlacement  (ActiveArtworkPlacementKey)
        // init(isBackgroundArtworkSupported:geometryID:) = 0x1ce01039c (callers 0x1ce17355c/0x1ce17409c/0x1ce17657c);
        // keypath patterns it stores, with the EnvironmentKey each getter reads:
        //   +0x00 activeArtworkPlacement   0x1ce1fc578 -> ActiveArtworkPlacementKey
        //   +0x10 artworkTreatment         0x1ce1fc4b0 -> __Key_displayedArtworkTreatment (@Entry displayedArtworkTreatment)
        //   +0x40 currentItemID            0x1ce1fc500 -> CurrentItemIDKey
        //   +0x70 layout                   0x1ce1fc528 -> 2-component path; 2nd getter reads DeviceMetricsKey (deviceMetrics.layout;
        //                                   1st component getter is ICF-folded at 0x1cded860c, name UNREAD)
        //   +0x80 namespace                0x1ce1fc470 -> 2-component path; 2nd getter reads OptionalNamespaceKey (same caveat)
        // @Environment(\.displayedArtworkTreatment) var artworkTreatment: any NowPlayingArtworkTreatment
        // @Environment(\.currentItemID) var currentItemID: AnyHashable?        // field type Environment<AnyHashable?>
        // @Environment(\.layout) var layout: DeviceMetricsLayout?
        // @Environment(\.namespace) var namespace: Namespace.ID
        @Environment(\.mcuiActiveArtworkPlacement) var activeArtworkPlacement           // +0x00, keypath 0x1ce1fc578
        @Environment(\.mcuiDisplayedArtworkTreatment) var artworkTreatment              // +0x10, keypath 0x1ce1fc4b0
        @Environment(\.mcuiCurrentItemID) var currentItemID                             // +0x40, keypath 0x1ce1fc500
        @Environment(\.mcuiDeviceMetrics.layout) var layout                             // +0x70, keypath 0x1ce1fc528 (path = deviceMetrics.layout; 1st component UNREAD 0x1cded860c)
        @Environment(\.mcuiArtworkNamespace) var namespace                               // +0x80; keypath 0x1ce1fc470, leaf 0x1cdec819c force-unwraps OptionalNamespaceKey
        @Environment(NPVM.Presentation.self) var presentation                           // +0x90
        @Environment(NPVM.Artwork.MiniPlayerAppearance.self) var miniPlayerAppearance   // +0xa0
        let isBackgroundArtworkSupported: Bool          // self+0xa9
        let geometryID: ArtworkGeometryID

        var body: some View {
            Color.clear                                                         // 0x1cdec1e48
                // .background(alignment: .top) { Optional<BackgroundArtwork<A>> }  // 0x1cdec1ea4, closure 0x1ce00faf8. BackgroundArtwork is
                //   comment-only below (background path not ported); on the mini path the closure yields nil:
                //   `if isBackgroundArtworkSupported, let t = artworkTreatment as? NowPlayingBackgroundStaticArtworkTreatment`
                //   (self+0xa9 == 1 (0x1ce00fb1c); cast 0x1ce00fb68; BackgroundArtwork init 0x1ce00fc10; else nil 0x1ce015f78)
                .modifier(ArtworkCornerModifier(isVideo: false))                // helper 0x1cdee9044, w0 = 0 (0x1cdec1ef0)
                .background(alignment: .top) {                                  // 0x1cdec1fc4, closure 0x1ce00fdec
                    if activeArtworkPlacement != .background {                  // raw 1 -> nil (0x1ce00feb0, 0x1ce0100c4)
                        PrimaryArtworkView<A>(                                  // init 0x1ce01023c
                            artworkTreatment: artworkTreatment,                 // self+0x10 (0x1ce00fec0)
                            layout: layout ?? .compact,                         // nil(4) -> 0 (csel 0x1ce00fedc)
                            playerStyle: presentation.playerStyle,              // 0x1cdee8f24 (0x1ce00ff00)
                            presentationStyle: (layout == .compact || layout == .compactLandscape || layout == nil)
                                               && presentation.isMiniPlayerInstalled   // mask 0x13 (0x1ce00ff38), +0x11 (0x1ce00ffac)
                                               ? .morphWithArtworkTranslation : .sheet) // w3 = 1 / 0 (0x1ce00ffb8 / 0x1ce0100e0)
                            .opacity(miniPlayerAppearance.isHidden && presentation.playerStyle == .mini ? 0 : 1)
                                                                                // self+0xa0 env, +0x13 (0x1ce010178); 0x1ce010234
                    }
                }
                .matchedGeometryEffect(id: geometryID, in: namespace,           // 0x1cdec2070
                                       properties: .frame, anchor: .center,
                                       isSource: false)                         // w3 = 0 (0x1cdec2060)
                .ignoresSafeArea(.all, edges: .all)                             // 0x1cdec2108
                .compositingGroup()                                             // 0x1cdec2160
                .allowsHitTesting(presentation.playerStyle == .fullScreen)      // 0x1cdec218c..0x1cdec2194
                .id(currentItemID)                                              // 0x1cdec2268 (IDView<_, AnyHashable?>, CurrentItemIDKey)
        }
    }
}
#endif

// 0x1ce23e5c8
#if MCUI_NEEDS_MCUI && MCUI_APPLE_INTERNAL
extension MCUI {
    struct Artwork<A: NowPlayingController> {
        @ObservedObject var metadataModel: NPVM.MiniPlayerMetadata                  // 0x1ce23a260
        @RootController<A> var controller                                           // 0x1cdebdf88
        @Environment(NPVM.Presentation.self) var presentation                       // 0x1d0148150
        @Environment(\.layout) var layout: DeviceMetricsLayout?                     // 0x1ce1f9a40
        // UNREAD 0x1ce1fa180

        // 0x1cdff5220
        init(metadataModel: NPVM.MiniPlayerMetadata) {
            _metadataModel = ObservedObject(wrappedValue: metadataModel)            // 0x1d0148850
            _controller = RootController<A>()                                       // 0x1cdebdf88
            _presentation = Environment(NPVM.Presentation.self)                     // 0x1d0148150
            _layout = Environment(\.layout)                                         // 0x1ce1f9a40
        }
    }
}

extension MCUI.Artwork: View {
    // 0x1cdede7b0
    var body: some View {
        let specs = (layout == nil || layout == .compact || layout == .compactLandscape)   // 0x1cdede8f0
            ? MCUI.NowPlayingMiniPlayerSpecs.compactSpecs : MCUI.NowPlayingMiniPlayerSpecs.regularSpecs
        let label = String(localized: LocalizationValue("Mini Player Artwork"), table: nil, bundle: nil, locale: .current,
                           comment: "Accessibility label for Mini Player artwork")   // 0x1cdededc0
        let treatment = unread_0x1cded78c8(controller)                                 // UNREAD 0x1cded78c8
        let stillAspectRatio = MCUI.miniPlayerStillAspectRatio(treatment)              // 0x1cdedebe0
        Color.clear                                                                    // 0x1cdedebac
            .overlay(alignment: .center) {                                             // 0x1cdedec84
                unread_0x1cdff7624()                                                   // UNREAD 0x1cdff7624
            }
            .frame(maxHeight: unread_0x1cdedebf8(), alignment: .center)                // UNREAD 0x1cdedebf8
            .accessibilityLabel(label)                                                 // 0x1cdedee48
            .accessibilityInputLabels(unread_0x1cdeef1c8())                            // UNREAD 0x1cdedef00
            .accessibilityAddTraits(.isButton)                                         // 0x1cdedef30
            .accessibilityHint(unread_0x1cdedff00())                                   // UNREAD 0x1cdedff00
            .modifier(unread_0x1cdee9428())                                            // UNREAD 0x1cdeded48
            .modifier(unread_0x1cdedfc50())                                            // UNREAD 0x1cdedf044
    }
}
#endif

// MARK: - BackgroundArtwork (descriptor 0x1ce23f6e8)
// Fields: treatment: NowPlayingBackgroundStaticArtworkTreatment; @Environment(\.activeArtworkPlacement)
// (ActiveArtworkPlacementKey); @Environment(\.activeHostedContentTransition) (ContentActiveTransitionKey);
// @Environment(NowPlayingViewModel.BackgroundArtwork.self); @Environment(\.layout);
// @EnvironmentObject lifecycle: NowPlayingViewModel.Lifecycle; @Environment(Presentation.self);
// @Environment(WindowProperties.self)   (init 0x1ce00fc10)
// Body type (from conformance): Color + _BackgroundModifier<ModifiedContent<ModifiedContent<Group<_ConditionalContent<
//   ModifiedContent<Image,_AspectRatioLayout>, _ConditionalContent<NowPlayingBackgroundStaticArtworkTreatmentView<T>,
//   ModifiedContent<_CALayerView<NowPlayingArtworkMirrorReplicatorLayer>, _OverlayModifier<NowPlayingArtworkBackgroundEffect>>>>>?,
//   _OpacityEffect>, _AnimationModifier<Placement>>> + ArtworkClipShape + _EnvironmentKeyWritingModifier<Bool>
// body (0x1ce012d88 -> 0x1ce0118cc):
//   Color.clear
//     .background(alignment: .top) {                                       // 0x1ce011cac, closure 0x1ce0165f0 -> 0x1ce011dd0
//         content()                                                         // 0x1cdee2d84 calls closure 0x1ce0165fc -> 0x1ce012258
//           .opacity(activeArtworkPlacement == .background ? 1 : 0)         // self+0x58/+0x60 (0x1ce011fc4..0x1ce011fd4)
//           .animation(shouldAnimate                                        // 0x1ce012114 -> 0x1ce012b04
//               ? Animation.timingCurve(0.42, 0, 0.58, 1,                   // consts 0x1ce1f1510 / 0x1ce1f1518 (0x1ce012170..0x1ce012180)
//                     duration: activeArtworkPlacement == .background ? 0.15 : 0.2)   // 0x1ce01214c; 0.2 = 0x1ce1eccd8
//                   .delay(activeArtworkPlacement == .background ? 0 : 0.15)          // 0x1ce012168
//               : nil,
//               value: activeArtworkPlacement)                              // 0x1ce01220c
//     }
//     .modifier(ArtworkClipShape())                                         // 0x1ce011cfc -> 0x1ce0a8720 (cornerStyle env, unresolved)
//     .environment(\.contentTransitionAddsDrawingGroup, true)               // kp 0x1ce1fd628 (getter 0x1cdf045dc), w8 = 1 (0x1ce011d28)
//
//   shouldAnimate (0x1ce012b04):
//     if lifecycle.transitionPhase == .expanded { return !windowProperties.isInteractivelyResizing }  // +0x10 == 2; WP +0x11
//     return (layout == .compact || layout == .compactLandscape || layout == nil) && presentation.isMiniPlayerInstalled  // mask 0x13
//
//   content (0x1ce012258), Group { ... } :
//     var useLookup: Bool
//     if activeArtworkPlacement == .background, lifecycle.transitionPhase == .expanded {   // 0x1ce012558, 0x1ce0125d4
//         if layout == .regularExtended { useLookup = true }                // == 3 (0x1ce0125f8); nil(4) falls through
//         else { useLookup = <activeHostedContentTransition word == 1> }    // 0x1cded8b28 resolve, cmp x23 #1 (0x1ce012634)
//     } else { useLookup = false }
//     if !useLookup, let image = backgroundArtwork.snapshotImage {          // env +0x90; keypath 0x1ce1fd6a8 (+0x10) (0x1ce01274c)
//         Image(uiImage: image).resizable(capInsets: .zero, resizingMode: <global 0x1e010ab90>)  // 0x1ce012768, 0x1ce0127b0
//             .aspectRatio(nil, contentMode: .fill)                         // strh 0x0101 (0x1ce0127e4)
//     } else if let image = treatment.image {                               // treatment +0 (0x1ce0127f0); nil -> nothing
//         if FeatureFlags.isEnabled(MediaCoreUI/EnhancedFullBleed) {        // domain "MediaCoreUI", feature "EnhancedFullBleed" (0x1ce012874)
//             NowPlayingBackgroundStaticArtworkTreatmentView(image: image)  // 0x1ce117fe8 -> init; body 0x1ce118b00 (partly read, below)
//         } else {
//             _CALayerView(type: NowPlayingArtworkMirrorReplicatorLayer.self) { layer in layer.<0x1ce1d6af8>(image) }  // 0x1ce012964
//               .overlay(alignment: .center) { NowPlayingArtworkBackgroundEffect(...) }  // 0x1ce01664c; fields isBlurEnabled,
//                                                                        //   isColorAdjustmentEnabled (env Bool keypaths 0x1ce1fd6d8/718), artworkAspectRatio
//         }
//     }
// NowPlayingBackgroundStaticArtworkTreatmentView (descriptor 0x1ce247128): image: UIImage,
//   @Environment(WindowProperties.self) windowProperties, @Environment(\.layoutDirection) layoutDirection,
//   @Environment(<key UNREAD>) hostedContentID: <type UNREAD>?, @Environment(\.displayScale) displayScale
//   body (0x1ce118b00 -> 0x1ce11833c), from its code:
//   Color.clear
//       .overlay(alignment: .topLeading) { <content 0x1ce118540> }
//       .environment(\.layoutDirection, .leftToRight)                         // SwiftUI keypath 0x1ce20ccb0
//   content 0x1ce118540 (PARTLY READ):
//     let size = windowProperties.deviceMetrics!.size!                        // keypath 0x1ce20cdc0; traps 0x1ce118a74/a78
//     let scale = displayScale                                                // 0x1ce118770
//     let safeArea = windowProperties.safeAreaInsets                          // keypath 0x1ce20cde8
//     let margins = windowProperties.deviceMetrics!.layoutMargins             // trap 0x1ce118a7c
//     let metrics = windowProperties.deviceMetrics!                           // trap 0x1ce118a80
//     let hasHostedContent = hostedContentID != nil                           // 0x1cdec8c80, 0x1ce1188fc
//     let x = <0x1cdf5f7b0>(metrics, hasHostedContent)                        // switch metrics.layout; compact -> (0, 2),
//                                                                             //   compactLandscape -> (1, 2), regular/regularExtended ->
//                                                                             //   max(0, ? - margins? - (<0x1cdf5e894> + 92|84 + 8 + static 0x1e6378618))  UNREAD in full
//     let r = <0x1ce1940ac>(size, scale, safeArea, margins, x, layoutDirection, ...)  // 1802 lines, UNREAD
//     AnimatableArtworkBackground(image: image, layoutRegion: r.<rect>, effectConfiguration: r.<+0x24>)   // 0x1ce119908
//       .overlay(alignment: .center) {                                        // 0x1ce118a84
//           if r.<+0x28 Bool> { NowPlayingArtworkBackgroundEffect(isBlurEnabled: Environment(0x1ce20ce18),
//                                   isColorAdjustmentEnabled: Environment(0x1ce20ce58), artworkAspectRatio: 0) }  // else nil
//       }
//   AnimatableArtworkBackground (descriptor 0x1ce24716c): image, layoutRegion: CGRect,
//     effectConfiguration: NowPlayingCustomArtworkBackgroundEffectConfiguration   body UNREAD
// WindowProperties (descriptor 0x1ce23e0cc) fields: isViewTransitioning, isInteractivelyResizing, grabberTopPadding,
//   safeAreaInsets, displayScale, miniPlayerPosition, miniPlayerContainerSize, miniPlayerHorizontalSizeClass, isFullscreen,
//   toolbarHeight, deviceMetrics: DeviceMetrics?, deviceMetricsPublisher
// DeviceMetrics (0x1ce238b84): size: CGSize? (+0), layout: Layout? (+0x11), layoutMargins: EdgeInsets (+0x18), sizeClass? (+0x38)
// NowPlayingArtworkBackgroundEffect (0x1ce2437a4): Body = EffectLayer (UIViewRepresentable-like; fields isBlurEnabled,
//   isColorAdjustmentEnabled, artworkAspectRatio, blurLayer, colorAdjustmentsLayer)   body 0x1ce09cab8 UNREAD
// NowPlayingArtworkMirrorReplicatorLayer (update 0x1ce1d6af8): UNREAD

// MARK: - ArtworkCornerModifier (descriptor 0x1ce243c00)
// Fields: isVideo: Bool; @Environment(\.activeArtworkPlacement); @Environment(\.layout);
// @Environment(Artwork.DefaultArtwork.self); @Environment(Presentation.self);
// @EnvironmentObject lifecycle; @State cornerStyle: ArtworkCornerStyle (initial via 0x1ce0a93e4)
// (helper 0x1cdee9044)
// struct ArtworkCornerStyle { var radius: CGFloat; var style: RoundedCornerStyle }   // descriptor 0x1ce2439b8
// Body type: _ViewModifier_Content + _EnvironmentKeyWritingModifier<ArtworkCornerStyle> + _AppearanceActionModifier
//   + onChange(DeviceMetrics.Layout?) + onChange(TransitionPhase) + onChange(Placement) + onChange(Bool)
// body(content:) (0x1cded78ac -> 0x1cdebce64):
//   content
//     .environment(\.artworkCornerStyle, cornerStyle)                    // LazyState.wrappedValue 0x1cdebd144
//     .onAppear { cornerStyle = cornerStyle(for: activeArtworkPlacement, layout: layout) }   // action -> 0x1ce0a9b10
//     .onChange(of: layout, initial: true) { <same 0x1ce0a9b10> }        // 0x1cdebd2d0, w1 = 1  (closure 0x1ce0ae268)
//     .onChange(of: lifecycle.transitionPhase, initial: false) {          // 0x1cdebd454 -> 0x1ce0a9c40
//         if activeArtworkPlacement == .background,                       // == 1 (0x1ce0a9e48)
//            (1...3).contains(lifecycle.transitionPhase.rawValue) {       // phase - 1 < 3 (0x1ce0a9ed0)
//             cornerStyle = .init(radius: 0, style: .circular)            // static 0x1e6378598 (once 0x1ce0a9144)
//         }
//     }
//     .onChange(of: activeArtworkPlacement, initial: false) { old, new in // 0x1cdebd534 -> 0x1ce0a9fec
//         let deferred: Bool
//         if old == .miniPlayer || new == .miniPlayer {                   // raw 4 (0x1ce0aa1f4, 0x1ce0aa2e4, 0x1ce0aa2f0)
//             deferred = (layout == .compact || layout == .compactLandscape || layout == nil)  // mask 0x13 (0x1ce0aa230)
//                        && presentation.isMiniPlayerInstalled           // +0x11 (0x1ce0aa2cc)
//         } else {
//             deferred = old == .background || new == .background         // (0x1ce0aa2dc, 0x1ce0aa2f8)
//         }
//         if deferred {
//             cornerStyle = cornerStyle(for: old, layout: layout)          // 0x1ce0aa32c
//             DispatchQueue.main.async {                                   // qos .unspecified, flags [] (0x1ce0aa54c)
//                 animateCornerStyle(to: new)                              // block 0x1ce0addf8 -> 0x1ce0aaae8
//             }
//         } else {
//             cornerStyle = cornerStyle(for: new, layout: layout)          // 0x1ce0aa5c8
//         }
//     }
//     .onChange(of: defaultArtwork.isExpanded, initial: false) {          // 0x1cdebd68c -> 0x1ce0aa650
//         guard isVideo, activeArtworkPlacement == .default,              // self+0 (0x1ce0aa6ec); env (0x1ce0aa80c)
//               layout == .compact || layout == .regular else { return }  // 0 or 2; nil(4) returns (0x1ce0aa824..)
//         withAnimation(.default) {                                       // 0x1ce0aa83c, 0x1ce0aa86c; body 0x1ce0aa894
//             cornerStyle = defaultArtwork.isExpanded
//                 ? .init(radius: 0, style: .circular)                    // static 0x1e6378598
//                 : .init(radius: 10, style: .circular)                   // 0x4024000000000000, global 0x1e01083c0
//         }
//     }
//
// animateCornerStyle(to placement:) (0x1ce0aaae8):
//   let p = defaultSheetMetrics.transitionSpringParameters(highSpeed: false)
//   var t = Transaction(animation: .spring(response: p.response * 0.8,     // const 0.8 at 0x1ce1eb5c8
//                                          dampingFraction: p.dampingRatio, blendDuration: 0))
//   t.animationFrameInterval = Double(Float(1.0 / 120.0) / UIAnimationDragCoefficient())  // 0x3c088889 / drag, once 0x1cdfb49a8
//   t.animationReasons = 0x00290002                                      // mov w0,#2; movk w0,#0x29,lsl#16 (0x1ce0aadc4..0x1ce0aadc8)
//   t.addAnimationCompletion(criteria: .logicallyComplete) {             // 0x1ce0aae14, closure 0x1ce0adfd8 -> 0x1ce0ab000
//       if placement == .background, (1...3).contains(lifecycle.transitionPhase.rawValue) {
//           cornerStyle = .init(radius: 0, style: .circular)             // static 0x1e6378598
//       }
//   }
//   withTransaction(t) { cornerStyle = cornerStyle(for: placement, layout: layout) }   // 0x1ce0aae60 -> 0x1ce0aaecc
//
// cornerStyle(for placement:, layout:) (0x1ce0a9860):
//   switch placement {
//   case .default:                                                        // raw 0 (0x1ce0a98f4)
//       if isVideo, defaultArtwork.isExpanded,                            // self+0 (0x1ce0a98f8); DefaultArtwork +0x10 (0x1ce0a997c)
//          layout == .compact || layout == .regular {                     // (raw & ~2) == 0 (0x1ce0a9984..0x1ce0a998c)
//           return .init(radius: 0, style: .circular)                     // static once 0x1ce0a9144
//       }
//       return .init(radius: 10, style: .circular)                        // 0x4024000000000000, global 0x1e01083c0 (0x1ce0a9994)
//   case .background:                                                     // raw 1 -> static once 0x1ce0a907c
//       return .init(radius: UITraitCollection.current.displayCornerRadius, style: .continuous)
//   case .header, .metadata:                                              // raw 2, 3 (0x1ce0a9894)
//       return .init(radius: 6.5, style: .continuous)                     // 0x401a000000000000, global 0x1e01083b0
//   case .miniPlayer:                                                     // raw 4 (0x1ce0a99ec)
//       return .init(radius: layout == .compact ? 5 : 7, style: .continuous)
//   }
// DefaultArtwork (@Observable, descriptor 0x1ce23fdb8): isExpanded: Bool (+0x10)

// MARK: - CODE: ArtworkCornerModifier (see the notes above for addresses)
// Gate MCUI_APPLE_INTERNAL: __cornerStyle is SwiftUI.LazyState (import SwiftUIPrivate). Gate MCUI_NEEDS_MCUI: @EnvironmentObject lifecycle
//   (Apple's field is EnvironmentObject; NPVM.Lifecycle is @Observable there, so its declaration/lookup must be reconciled by its owner).
// bodytype: ModifiedContent<ModifiedContent<ModifiedContent<ModifiedContent<ModifiedContent<ModifiedContent<_ViewModifier_Content<ArtworkCornerModifier>,
//   _EnvironmentKeyWritingModifier<ArtworkCornerStyle>>, _AppearanceActionModifier>, onChange<DeviceMetrics.Layout?>>, onChange<TransitionPhase>>,
//   onChange<Placement>>, onChange<Bool>>   (from the notes above)
#if MCUI_NEEDS_MCUI && MCUI_APPLE_INTERNAL
extension MCUI {
    struct ArtworkCornerModifier: ViewModifier {
        let isVideo: Bool                                                                // self+0
        @Environment(\.mcuiActiveArtworkPlacement) var activeArtworkPlacement
        @Environment(\.mcuiDeviceMetrics.layout) var layout
        @Environment(NPVM.Artwork.DefaultArtwork.self) var defaultArtwork
        @Environment(NPVM.Presentation.self) var presentation
        @EnvironmentObject var lifecycle: NPVM.Lifecycle
        @LazyState var cornerStyle = ArtworkCornerStyle(radius: 0, style: .circular)     // 0x1ce0a9794

        func body(content: Content) -> some View {                                       // 0x1cded78ac -> 0x1cdebce64
            content
                .environment(\.artworkCornerStyle, cornerStyle)                          // LazyState.wrappedValue 0x1cdebd144
                .onAppear { cornerStyle = cornerStyle(for: activeArtworkPlacement, layout: layout) }   // 0x1ce0a9b10
                .onChange(of: layout, initial: true) { cornerStyle = cornerStyle(for: activeArtworkPlacement, layout: layout) }   // 0x1cdebd2d0, w1 = 1
                .onChange(of: lifecycle.transitionPhase, initial: false) {               // 0x1cdebd454 -> 0x1ce0a9c40
                    if activeArtworkPlacement == .background,                            // == 1 (0x1ce0a9e48)
                       Self.isMidTransition(lifecycle.transitionPhase) {                 // phase - 1 < 3 (0x1ce0a9ed0)
                        cornerStyle = ArtworkCornerStyle(radius: 0, style: .circular)    // static 0x1e6378598
                    }
                }
                .onChange(of: activeArtworkPlacement, initial: false) { old, new in      // 0x1cdebd534 -> 0x1ce0a9fec
                    let deferred: Bool
                    if old == .miniPlayer || new == .miniPlayer {                        // raw 4 (0x1ce0aa1f4, 0x1ce0aa2e4)
                        deferred = (layout == .compact || layout == .compactLandscape || layout == nil)   // mask 0x13 (0x1ce0aa230)
                                   && presentation.isMiniPlayerInstalled                 // +0x11 (0x1ce0aa2cc)
                    } else {
                        deferred = old == .background || new == .background              // (0x1ce0aa2dc, 0x1ce0aa2f8)
                    }
                    if deferred {
                        cornerStyle = cornerStyle(for: old, layout: layout)              // 0x1ce0aa32c
                        DispatchQueue.main.async { animateCornerStyle(to: new) }         // 0x1ce0aa54c; block 0x1ce0addf8 -> 0x1ce0aaae8
                    } else {
                        cornerStyle = cornerStyle(for: new, layout: layout)              // 0x1ce0aa5c8
                    }
                }
                .onChange(of: defaultArtwork.isExpanded, initial: false) {               // 0x1cdebd68c -> 0x1ce0aa650
                    guard isVideo, activeArtworkPlacement == .default,                   // self+0 (0x1ce0aa6ec); env (0x1ce0aa80c)
                          layout == .compact || layout == .regular else { return }       // 0 or 2 (0x1ce0aa824..)
                    withAnimation(.default) {                                            // 0x1ce0aa83c, 0x1ce0aa86c; body 0x1ce0aa894
                        cornerStyle = defaultArtwork.isExpanded
                            ? ArtworkCornerStyle(radius: 0, style: .circular)            // static 0x1e6378598
                            : ArtworkCornerStyle(radius: 10, style: .circular)           // 0x4024000000000000, global 0x1e01083c0
                    }
                }
        }

        private static let cornerAnimationFrameInterval = Double(Float(bitPattern: 0x3c088889) / UIAnimationDragCoefficient()) // once 0x1cdfb49a8

        func animateCornerStyle(to placement: ArtworkPlacement) {                        // 0x1ce0aaae8
            let parameters = _UIPresentationControllerDefaultVisualStyleProvider.sharedInstance().defaultSheetMetrics()
                .transitionSpringParametersHighSpeed(false)                              // 0x1ce0aac4c..0x1ce0aac84
            var transaction = Transaction(animation: .spring(response: parameters._response * 0.8,
                                                              dampingFraction: parameters._dampingRatio,
                                                              blendDuration: 0))         // 0x1ce0aac98..0x1ce0aacc8
            transaction.animationFrameInterval = Self.cornerAnimationFrameInterval        // 0x1ce0aadbc
            transaction.animationReasons = 0x00290002                                     // mov w0,#2; movk w0,#0x29,lsl#16 (0x1ce0aadc4)
            transaction.addAnimationCompletion(criteria: .logicallyComplete) {            // 0x1ce0aae14 -> 0x1ce0ab000
                if placement == .background, Self.isMidTransition(lifecycle.transitionPhase) {
                    cornerStyle = ArtworkCornerStyle(radius: 0, style: .circular)
                }
            }
            withTransaction(transaction) {                                               // 0x1ce0aae60 -> 0x1ce0aaecc
                cornerStyle = cornerStyle(for: placement, layout: layout)
            }
        }

        static func isMidTransition(_ p: NPVM.LifecycleTransitionPhase) -> Bool {         // raw 1...3 (0x1ce0a9ed0)
            p == .expandingAfterCancelledDismissal || p == .expanded || p == .dismissingInteractively
        }

        /// cornerStyle(for:layout:) 0x1ce0a9860
        func cornerStyle(for placement: ArtworkPlacement, layout: DeviceMetricsLayout?) -> ArtworkCornerStyle {
            switch placement {
            case .default:                                                               // raw 0 (0x1ce0a98f4)
                if isVideo, defaultArtwork.isExpanded,                                   // self+0 (0x1ce0a98f8); +0x10 (0x1ce0a997c)
                   layout == .compact || layout == .regular {                            // (raw & ~2) == 0 (0x1ce0a9984..0x1ce0a998c)
                    return ArtworkCornerStyle(radius: 0, style: .circular)               // static once 0x1ce0a9144
                }
                return ArtworkCornerStyle(radius: 10, style: .circular)                  // 0x4024000000000000, global 0x1e01083c0 (0x1ce0a9994)
            case .background:                                                            // raw 1 -> static once 0x1ce0a907c
                return ArtworkCornerStyle(radius: UITraitCollection.current.displayCornerRadius, style: .continuous)
            case .header, .metadata:                                                     // raw 2, 3 (0x1ce0a9894)
                return ArtworkCornerStyle(radius: 6.5, style: .continuous)               // 0x401a000000000000, global 0x1e01083b0
            case .miniPlayer:                                                            // raw 4 (0x1ce0a99ec)
                return ArtworkCornerStyle(radius: layout == .compact ? 5 : 7, style: .continuous)
            }
        }
    }
}
#endif

// MARK: - CODE: ArtworkStyleModifier + AppliedArtworkStyle + StrokeStyle + ArtworkMacHoverEffect
// Gate MCUI_NEEDS_MCUI: uses ArtworkClipShape / ArtworkInnerStrokeModifier / ArtworkShadowModifier (fileprivate in MCUIArtworkModifiers.swift)
//   and ArtworkCornerModifier above. Gate MCUI_APPLE_INTERNAL: StrokeStyle.resolve(in:) + ShapeStyle.blendMode.
// bodytype (bodytype.py ArtworkStyleModifier, verbatim): ModifiedContent<ModifiedContent<_ViewModifier_Content<ArtworkStyleModifier>,
//   ArtworkStyleModifier.AppliedArtworkStyle<ArtworkStyleModifier.StrokeStyle>>, _AnimationModifier<Bool>>
#if MCUI_NEEDS_MCUI && MCUI_APPLE_INTERNAL
extension MCUI {
    struct ArtworkStyleModifier: ViewModifier {
        @Environment(\.mcuiActiveArtworkPlacement) var activeArtworkPlacement
        @Environment(\.mcuiDeviceMetrics) var deviceMetrics
        @Environment(NPVM.Presentation.self) var presentation
        @Environment(NPVM.Artwork.MiniPlayerAppearance.self) var miniPlayerAppearance
        @Environment(\.pixelLength) var pixelLength
        @Environment(NPVM.Artwork.DefaultArtwork.self) var defaultArtwork

        func body(content: Content) -> some View {                                       // 0x1cdee2c54 -> 0x1cdeddf80
            content
                .modifier(AppliedArtworkStyle(
                    innerStrokeStyle: StrokeStyle(isArtworkFloating: isArtworkFloating,  // 0x1cdec03a4
                                                  playerStyle: presentation.playerStyle),  // +0x12 (0x1cdede130)
                    innerStrokeWidth: innerStrokeWidth,                                   // 0x1cdede154..0x1cdede180
                    shadow: shadow))                                                      // 0x1cdedf1e0
                .animation(.default, value: defaultArtwork.isExpanded)                    // 0x1cdede2e0, +0x10 (0x1cdede360)
        }

        var innerStrokeWidth: CGFloat {
            switch activeArtworkPlacement {
            case .default: return pixelLength                                             // env read 0x1cdee2a98
            case .background, .metadata: return 0
            case .header, .miniPlayer: return 0.5
            }
        }

        /// 0x1cdec03a4: miniPlayerAppearance.isFloating (+0x11) && playerStyle == .mini (+0x12) && presentation.isEnabled (+0x20)
        var isArtworkFloating: Bool {
            miniPlayerAppearance.isFloating && presentation.playerStyle == .mini && presentation.isEnabled
        }

        /// 0x1cdedf1e0 (statics in MCUIArtworkModifiers.swift, 0x1e63784a8..0x1e6378570)
        var shadow: ArtworkShadow {
            switch activeArtworkPlacement {
            case .default:
                if deviceMetrics.sizeClass == .class1 {                                   // DeviceMetrics +0x38, raw 0 (0x1cdedf4c0)
                    return defaultArtwork.isExpanded ? .defaultClass1Expanded : .defaultClass1
                } else {                                                                  // other classes and nil (9)
                    return defaultArtwork.isExpanded ? .defaultOtherExpanded : .defaultOther
                }
            case .header: return .header
            case .miniPlayer: return isArtworkFloating ? .miniPlayerFloating : .none
            case .background, .metadata: return .none
            }
        }

        // ArtworkStyleModifier.AppliedArtworkStyle<S> (descriptor 0x1ce243a04; body 0x1ce0ac3a8 -> 0x1ce0abc20)
        struct AppliedArtworkStyle<S: ShapeStyle>: ViewModifier {
            let innerStrokeStyle: S
            let innerStrokeWidth: CGFloat
            let shadow: ArtworkShadow
            func body(content: Content) -> some View {
                content
                    .modifier(ArtworkMacHoverEffect())
                    .modifier(ArtworkClipShape())
                    .modifier(ArtworkInnerStrokeModifier(shapeStyle: innerStrokeStyle, lineWidth: innerStrokeWidth))
                    .modifier(ArtworkShadowModifier(shadow: shadow))
            }
        }

        // ArtworkStyleModifier.StrokeStyle (descriptor 0x1ce243b60): resolve(in:) 0x1ce0ac660 -> 0x1ce0ac3ac
        struct StrokeStyle: ShapeStyle {
            let isArtworkFloating: Bool                                                   // byte +0 (0x1ce0ac4c4)
            let playerStyle: NPVM.PlayerStyle                                             // byte +1
            func resolve(in environment: EnvironmentValues) -> AnyShapeStyle {
                if isArtworkFloating {
                    return AnyShapeStyle(Color.white.opacity(0.2).blendMode(.plusLighter))   // 0.2 @0x1ce1eccd8
                } else if environment.colorScheme == .dark && playerStyle == .mini {      // 0x1ce0ac5b4, byte +1 == 0 (0x1ce0ac5ec)
                    return AnyShapeStyle(Color.white.opacity(0.12))                       // 0x1ce1f8fa0
                } else {
                    return AnyShapeStyle(Color.black.opacity(0.08))                       // 0x1ce1f9190
                }
            }
        }
    }

    // Descriptor 0x1ce23f72c; body witness 0x1ce014dfc -> 0x1ce014be0.
    struct MiniPlayerArtworkOpacityAnimation: ViewModifier {
        let playerStyle: NPVM.PlayerStyle
        let presentationStyle: NPVM.PresentationStyle
        @Environment(\.mcuiDisplayedArtworkTreatment) var artworkTreatment

        func body(content: Content) -> some View {
            let parameters = _UIPresentationControllerDefaultVisualStyleProvider.sharedInstance().defaultSheetMetrics()
                .transitionSpringParametersHighSpeed(false)                              // 0x1ce014c60..0x1ce014c98
            let response = parameters._response
            let duration = response * 0.43                                               // 0x1ce014cc4; double at 0x1ce1fc0c8
            let delay: Double
            if let video = artworkTreatment as? NPVM.NowPlayingMPCVideoOutputArtworkTreatment,
               video.videoOffTreatment == nil {                                          // 0x1ce014d04..0x1ce014d24 -> 0x1cdfcc72c
                delay = 0
            } else {
                delay = response - duration                                              // 0x1ce014d28
            }
            return content.animation(presentationStyle == .morphWithArtworkTranslation
                ? .easeInOut(duration: duration).delay(playerStyle == .mini ? delay : 0)
                : nil, value: playerStyle == .mini)                                       // 0x1ce014d2c..0x1ce014df8
        }
    }

    // Body witness 0x1ce185cf8 -> 0x1ce185b94; Body = ModifiedContent<Image, _AnimationModifier<String>>.
    struct NowPlayingExpansionGlyph: View {
        @Environment(NPVM.Presentation.self) var presentation
        var body: some View {
            Image(_internalSystemName: presentation.overrideIcon ?? "arrow.down.backward.and.arrow.up.forward") // 0x1ce185c38..0x1ce185c6c
                .animation(nil, value: presentation.overrideIcon ?? "arrow.down.backward.and.arrow.up.forward") // 0x1ce185cb4..0x1ce185cd4
        }
    }

    // ArtworkMacHoverEffect (descriptor 0x1ce243b44; body 0x1ce0abae4)
    struct ArtworkMacHoverEffect: ViewModifier {
        @Environment(NPVM.Artwork.MiniPlayerAppearance.self) var artworkAppearance
        @Environment(NPVM.Presentation.self) var presentation
        func body(content: Content) -> some View {
            content.animation(.interpolatingSpring(mass: 1, stiffness: 350, damping: 40)) { c in   // static, once 0x1cdfb492c
                c.overlay(alignment: .center) {                                          // 0x1ce0ab75c
                    if artworkAppearance.showsExpansionIndicator                          // +0x12 (0x1ce0ab934)
                        && presentation.playerStyle == .mini                              // +0x12 == 0 (0x1ce0ab9c8)
                        && presentation.isEnabled {                                       // +0x20 (0x1ce0aba0c)
                        Color.black.opacity(0.25)                                         // 0x1ce0aba24
                        NowPlayingExpansionGlyph()                                       // 0x1ce0aba44..0x1ce0aba7c
                            .font(.title2.weight(.medium))
                            .foregroundStyle(.white)
                    }
                }
            }
        }
    }
}
#endif

// MARK: - CODE: PrimaryArtworkView (descriptor 0x1ce23f68c; body witness 0x1ce014b50 -> 0x1ce013160)
// Gate MCUI_NEEDS_MCUI: NowPlayingController protocol (+ its `Lookup: ViewLookup` associated type), RootController<A>, HostedContent, AutomationModifier.
// bodytype (decoded from bodytype.py's raw type, Body witness 0x1ce2258f9):
//   ModifiedContent<ModifiedContent<ModifiedContent<Color, _OverlayModifier<Optional<ModifiedContent<ModifiedContent<ModifiedContent<ModifiedContent<
//     ModifiedContent<A.Lookup.Lookup, _AspectRatioLayout>, ArtworkStyleModifier>, some(onTapGesture)>, AutomationModifier>, ArtworkCornerModifier>>>>,
//     _OpacityEffect>, _OverlayModifier<Optional<ModifiedContent<ModifiedContent<ModifiedContent<ModifiedContent<A.Lookup.Lookup, _AspectRatioLayout>,
//     ArtworkStyleModifier>, _OpacityEffect>, ArtworkCornerModifier>>>>, MiniPlayerArtworkOpacityAnimation>
// HOW THE IMAGE GETS IN: `A.Lookup` (NowPlayingController's `Lookup: ViewLookup`, a getter at witness +0x30) supplies, per NowPlayingLookupID,
//   `view(for:) -> Optional<A.Lookup.Lookup>` (ViewLookup requirement at witness +0x30: _ViewLookupNode.view 0x1cdeea158 does
//   `ids.firstIndex(of: id)` then `storage.view(atIndex:)`, nil when absent). The app must supply that view per lookup ID.
#if MCUI_NEEDS_MCUI
extension MCUI {
    struct PrimaryArtworkView<A: NowPlayingController>: View {
        let artworkTreatment: any NPVM.NowPlayingArtworkTreatment                        // +0x00 (copy 0x1cdece5d8)
        let layout: DeviceMetricsLayout                                                  // +0x28
        let playerStyle: NPVM.PlayerStyle                                                // +0x29
        let presentationStyle: NPVM.PresentationStyle                                    // +0x2a
        @RootController<A> var controller                                                // +0x30/+0x38 (built by 0x1cdebdf88; wrapper API UNREAD)
        @Environment(NPVM.HostedContent.self) var hostedContent                          // +0x40/+0x48

        var body: some View {                                                            // 0x1ce013160
            Color.clear                                                                  // 0x1ce013688
                .overlay(alignment: .center) {                                           // 0x1ce0136f0, closure 0x1ce0166b4 -> 0x1ce01399c
                    if let lookup = (artworkTreatment as? any NPVM.NowPlayingLookupArtworkTreatment)?.primaryArtwork,   // 0x1cdeed468..0x1ce013e6c
                       let view = controller.viewProvider.view(for: lookup) {                  // 0x1cded78c8 + 0x1cdeebf70 -> 0x1cdeea158 (member names UNREAD)
                        view
                            .aspectRatio(MCUI.primaryArtworkAspectRatio(artworkTreatment), contentMode: .fit)   // 0x1ce013f7c, w2 = 0
                            .modifier(ArtworkStyleModifier())                            // helper 0x1cdec13f8
                            .onTapGesture(count: 1) {                                    // 0x1ce01408c, action 0x1ce016714 -> 0x1ce01420c
                                guard layout != .regularExtended else { return }         // self+0x28 == 3 (0x1ce0142ac)
                                if hostedContent.displayedContent != nil {               // keypath 0x1ce1fd758 (0x1ce014344)
                                    // UNREAD logger.log("Dismissing selected content because artwork was tapped")   // default level (0x1ce0143dc)
                                    // UNREAD hostedContent.<0x1cdff8f38>(nil, reason: .layoutDependent)             // x1 = 0, w2 = 1 (0x1ce01446c)
                                }
                            }
                            .modifier(AutomationModifier(identifier: "artwork", attributes: []))   // 0x1cdee9428, "artwork" (0x1ce0140e0)
                            .modifier(ArtworkCornerModifier(isVideo: false))             // 0x1cdee9044, w0 = 0 (0x1ce014168)
                    }                                                                    // else nil (0x1ce0141a0)
                }
                .opacity(MCUI.miniPlayerStillArtwork(artworkTreatment) == nil ? 1 : (playerStyle == .mini ? 0 : 1))   // 0x1ce013708..0x1ce013824
                .overlay(alignment: .center) {                                           // 0x1ce0138e0, closure 0x1ce0166c0 -> 0x1ce0144b0
                    if let still = MCUI.miniPlayerStillArtwork(artworkTreatment),        // 0x1ce014814
                       let view = controller.viewProvider.view(for: still) {                   // 0x1cded78c8, 0x1cdeebf70
                        view
                            .aspectRatio(MCUI.miniPlayerStillAspectRatio(artworkTreatment), contentMode: .fit)   // 0x1ce014984, w2 = 0
                            .modifier(ArtworkStyleModifier())                            // 0x1cdec13f8
                            .opacity(playerStyle == .mini ? 1 : 0)                       // self+0x29 (0x1ce014a14..0x1ce014a24)
                            .modifier(ArtworkCornerModifier(isVideo: false))             // 0x1cdee9044, w0 = 0 (0x1ce014aac)
                    }                                                                    // else nil (0x1ce014ae0)
                }
                .modifier(MiniPlayerArtworkOpacityAnimation(playerStyle: playerStyle,
                                                           presentationStyle: presentationStyle)) // 0x1ce013954 -> 0x1ce011770
        }
    }
}
#endif

// MARK: - PrimaryArtworkView notes (descriptor 0x1ce23f68c; body witness 0x1ce014b50 -> 0x1ce013160)
// init 0x1ce01023c stores, in order:
//   artworkTreatment: any NowPlayingArtworkTreatment   (+0x00, existential copy 0x1cdece5d8)
//   layout: DeviceMetricsLayout                        (+0x28)
//   playerStyle: PlayerStyle                           (+0x29)
//   presentationStyle: PresentationStyle               (+0x2a)
//   @RootController<T> var controller                  (+0x30/+0x38, built by 0x1cdebdf88 -> Environment(Observable) init)
//   @Environment(HostedContent.self) var hostedContent (+0x40/+0x48)
// body (0x1ce013160), Body type 0x1ce2258f9:
//   Color.clear                                                          // 0x1ce013688
//     .overlay(alignment: .center) {                                     // 0x1ce0136f0, closure 0x1ce0166b4 -> 0x1ce01399c
//         if let lookup = (artworkTreatment as? any NowPlayingLookupArtworkTreatment)?.primaryArtwork {
//                                                                        // 0x1cdeed468: VWT copy, cast 0x1cdeed538,
//                                                                        // witness[1]; nil tag 0xff (0x1ce013e6c)
//             controller.<T witness +0x30>.lookup(lookup)                // UNREAD as a whole; pieces read:
//               // controller = Environment<RootController<T>>.wrappedValue (+0x10, unknown object) (0x1cded78c8)
//               // lookup 0x1cdeebf70 -> 0x1cdeea158 (_ViewLookupNode):
//               //   if let i = ids.firstIndex(of: lookup) { storage.view(atIndex: i) }   // exports 0x1cdec22d0, 0x1cdee9a88
//               //   else <empty branch>                                   // 0x1cdeea1d0
//               // = the HOST's registered view for this NowPlayingLookupID (our art view plugs in here)
//               .aspectRatio(primaryArtworkAspectRatio(artworkTreatment), contentMode: .fit)  // 0x1ce013f7c, w2 = 0
//               .modifier(ArtworkStyleModifier())                        // helper 0x1cdec13f8
//               .onTapGesture(count: 1) {                                // 0x1ce01408c, action 0x1ce016714 -> 0x1ce01420c
//                   guard layout != .regularExtended else { return }      // self+0x28 == 3 -> return (0x1ce0142ac)
//                   if hostedContent.displayedContent != nil {            // keypath 0x1ce1fd758, +0x48 bridge word (0x1ce014344)
//                       logger.log("Dismissing selected content because artwork was tapped")  // default level (0x1ce0143dc)
//                       hostedContent.<setSelectedContent 0x1cdff8f38>(nil, reason: .layoutDependent)  // x1 = 0, w2 = 1 (0x1ce01446c)
//                   }
//               }
//               .modifier(AutomationModifier(identifier: "artwork", attributes: []))  // 0x1cdee9428; "artwork" = small
//                                                                        //   string 0x006b726f77747261 (0x1ce0140e0)
//               .modifier(ArtworkCornerModifier(isVideo: false))         // 0x1cdee9044, w0 = 0 (0x1ce014168)
//         }                                                              // else nil (0x1ce0141a0)
//     }
//     .opacity(miniPlayerStillArtwork(artworkTreatment) == nil ? 1 : (playerStyle == .mini ? 0 : 1))  // 0x1ce013708..0x1ce013824
//     .overlay(alignment: .center) {                                     // 0x1ce0138e0, closure 0x1ce0166c0 -> 0x1ce0144b0
//         if let still = miniPlayerStillArtwork(artworkTreatment) {      // 0x1ce014814, nil tag 0xff (0x1ce01481c)
//             <view for `still` from controller (same path as closure A)> // 0x1cded78c8, 0x1cdeebf70  UNREAD
//               .aspectRatio(miniPlayerStillAspectRatio(artworkTreatment), contentMode: .fit)  // 0x1ce014984, w2 = 0
//               .modifier(ArtworkStyleModifier())                        // 0x1cdec13f8
//               .opacity(playerStyle == .mini ? 1 : 0)                   // self+0x29 (0x1ce014a14..0x1ce014a24)
//               .modifier(ArtworkCornerModifier(isVideo: false))         // 0x1cdee9044, w0 = 0 (0x1ce014aac)
//         }                                                              // else nil (0x1ce014ae0)
//     }
//     .modifier(MiniPlayerArtworkOpacityAnimation(playerStyle: playerStyle,    // 0x1ce011770 (x0 = self+0x29)
//                                                 presentationStyle: presentationStyle))  // self+0x2a (0x1ce013904)
//
// primaryArtworkAspectRatio (0x1cdee96e0):
//   guard let s = <treatment witness +0x10 value> as? NowPlayingStandardArtworkTreatment  // cast 0x1cdee97a4
//   else { return nil }
//   return max(min(s.primaryArtworkIdealAspectRatio, 1.7777777777777777), 0.5625)       // const 0x1ce1f68b0; fcsel gt / ls
//
// miniPlayerStillArtwork (0x1ce012d8c) -> NowPlayingLookupID?:
//   if let v = t as? NowPlayingMPCVideoOutputArtworkTreatment, v.videoOffTreatment == nil {   // 0x1ce012e54, 0x1cdfcc72c
//       return (t as? any NowPlayingLookupArtworkTreatment)?.miniPlayerArtwork               // 0x1cdec2b70 (witness[2])
//   }
//   guard let mini = (t as? any NowPlayingLookupArtworkTreatment)?.miniPlayerArtwork else { return nil }  // 0x1ce012ef0
//   return mini != (t as? any NowPlayingLookupArtworkTreatment)?.primaryArtwork ? mini : nil  // 0x1ce012f20.., 0x1ce013104
//
// miniPlayerStillAspectRatio (0x1cdede3d8) -> CGFloat?:
//   guard let s = t as? NowPlayingStandardArtworkTreatment else { return nil }               // cast 0x1cdede4a0
//   return s.primaryArtwork == s.miniPlayerArtwork ? primaryArtworkAspectRatio(t) : nil      // 0x1cdede4d0.., 0x1cdede6b0
//
// NowPlayingMPCVideoOutputArtworkTreatment (descriptor 0x1ce23ced8) fields: videoSource: VideoSource,
//   primaryArtwork, miniPlayerArtwork, metadataArtwork: NowPlayingLookupID?,
//   videoOffTreatment: VideoOffArtworkTreatment?, placements: Set<Placement>
//   (MiniPlayerArtworkOpacityAnimation's "flag" 0x1cdfcc72c = videoOffTreatment == nil)
//
// protocol NowPlayingLookupArtworkTreatment (descriptor 0x1ce23ce70), witness order read from
// NowPlayingStandardArtworkTreatment's table 0x1ee6a37d8:
//   [1] primaryArtwork: NowPlayingLookupID?     (Standard: returns +0x00, 0x1cdeedaf0)
//   [2] miniPlayerArtwork: NowPlayingLookupID?  (Standard: returns +0x18, 0x1cdee9320)
//   [3] metadataArtwork: NowPlayingLookupID?    (Standard: returns +0x30, 0x1cdfcc194)
//   (requirement names are not stored in the binary; named after the Standard fields they return)
// struct NowPlayingStandardArtworkTreatment { primaryArtwork, miniPlayerArtwork, metadataArtwork: NowPlayingLookupID?
//   (16 bytes + tag each); primaryArtworkIdealAspectRatio: CGFloat (+0x48) }
//   static func standard(primaryArtwork:miniPlayerArtwork:metadataArtwork:) sets the ratio to 1.0 (0x1cdfcc1f0)
// NowPlayingLookupID: a key into the HOST's view registry (ViewProvider / NowPlayingViewProviderProxy.register,
//   exports 0x1cdeb03b8 / 0x1cdeb05a8): the art image itself is a view supplied by the app, not MediaCoreUI.
//
// ArtworkStyleModifier (descriptor 0x1ce2439e8) fields: @Environment(\.activeArtworkPlacement),
//   @Environment(\.deviceMetrics), @Environment(Presentation.self), @Environment(MiniPlayerAppearance.self),
//   @Environment(\.pixelLength), @Environment(Artwork.DefaultArtwork.self)
// body(content:) (0x1cdee2c54 -> 0x1cdeddf80):
//   content
//     .modifier(AppliedArtworkStyle(
//         innerStrokeStyle: StrokeStyle(isArtworkFloating: isArtworkFloating,      // 0x1cdec03a4
//                                       playerStyle: presentation.playerStyle),     // +0x12 (0x1cdede130)
//         innerStrokeWidth: { switch activeArtworkPlacement {                       // 0x1cdede154..0x1cdede180
//             case .default: pixelLength                                            // env read 0x1cdee2a98
//             case .background, .metadata: 0
//             case .header, .miniPlayer: 0.5 } }(),
//         shadow: shadow))                                                          // 0x1cdedf1e0
//     .animation(.default, value: defaultArtwork.isExpanded)                        // 0x1cdede2e0, +0x10 (0x1cdede360)
//
//   isArtworkFloating (0x1cdec03a4) = miniPlayerAppearance.isFloating             // +0x11 (0x1cdec0444)
//       && presentation.playerStyle == .mini                                     // +0x12 (0x1cdec04d0)
//       && presentation.isEnabled                                                // +0x20 (0x1cdec053c; name by field order)
//
//   shadow (0x1cdedf1e0) -> ArtworkShadow(color, opacity, radius, xOffset, yOffset)  // descriptor 0x1ce243a40
//     switch activeArtworkPlacement {
//     case .default:
//         if deviceMetrics.sizeClass == .class1 {                                 // DeviceMetrics +0x38, raw 0 (0x1cdedf4c0)
//             defaultArtwork.isExpanded ? (.black, 0.45, 24, 0, 10) : (.black, 0.15, 6, 0, 1)   // 0x1e6378520 / 0x1e63784f8
//         } else {                                                                 // other classes and nil (9)
//             defaultArtwork.isExpanded ? (.black, 0.45, 32, 0, 16) : (.black, 0.15, 8, 0, 4)   // 0x1e63784d0 / 0x1e63784a8
//         }
//     case .header: (.black, 0.3, 8, 0, 2)                                         // 0x1e6378570
//     case .miniPlayer: isArtworkFloating ? (.black, 0.5, 4, 0, 4) : .none          // 0x1e6378548
//     case .background, .metadata: .none                                           // .none = (.clear, 0, 0, 0, 0) 0x1e79268a8
//     }
//     (constants at 0x1ce205e40..0x1ce205ee0, read as (opacity, radius), (x, y) pairs)
//
// AppliedArtworkStyle<S: ShapeStyle> (descriptor 0x1ce243a04): innerStrokeStyle: S, innerStrokeWidth: CGFloat,
//   shadow: ArtworkShadow.  body(content:) (0x1ce0ac3a8 -> 0x1ce0abc20), from its Body type:
//   content.modifier(ArtworkMacHoverEffect(...))                                  // UNREAD
//          .modifier(ArtworkClipShape())
//          .modifier(ArtworkInnerStrokeModifier(shapeStyle: innerStrokeStyle, lineWidth: innerStrokeWidth))
//          .modifier(ArtworkShadowModifier(shadow: shadow))
// ArtworkInnerStrokeModifier<S: ShapeStyle> (descriptor 0x1ce243ad0): shapeStyle: S, lineWidth: CGFloat,
//   @Environment(\.artworkCornerStyle) cornerStyle
//   body(content:) (0x1ce0a8e64 -> 0x1ce0a8a74, overlay closure 0x1ce0a8be8 -> 0x1ce0a8dc0):
//   content.overlay(alignment: .center) {
//       RoundedRectangle(cornerSize: CGSize(width: cornerStyle.radius, height: cornerStyle.radius),
//                        style: cornerStyle.style)
//           .stroke(shapeStyle, style: StrokeStyle(lineWidth: lineWidth))   // cap .butt, join .miter, miterLimit 10, dash [] (0x1ce0a8e08..0x1ce0a8e18)
//   }
// ArtworkMacHoverEffect (descriptor 0x1ce243b44): @Environment(MiniPlayerAppearance) artworkAppearance,
//   @Environment(Presentation) presentation
//   body(content:) (0x1ce0abae4): no platform check in the body.
//   content.animation(.interpolatingSpring(mass: 1, stiffness: 350, damping: 40)) { c in   // static, once 0x1cdfb492c
//       c.overlay(alignment: .center) {                                         // 0x1ce0ab75c
//           if artworkAppearance.showsExpansionIndicator                         // +0x12 (0x1ce0ab934)
//               && presentation.playerStyle == .mini                             // +0x12 == 0 (0x1ce0ab9c8)
//               && presentation.isEnabled {                                      // +0x20 (0x1ce0aba0c)
//               Color.black.opacity(0.25)                                        // 0x1ce0aba24
//               NowPlayingExpansionGlyph()                                       // @Environment(Presentation) (0x1ce0aba44); body UNREAD
//                   .font(.title2.weight(.medium))                               // 0x1ce0aba50..60
//                   .foregroundStyle(.white)                                     // 0x1ce0aba7c
//           }
//       }
//   }
// StrokeStyle: ShapeStyle (descriptor 0x1ce243b60): isArtworkFloating: Bool, playerStyle: PlayerStyle
//   resolve(in environment:) -> AnyShapeStyle  (0x1ce0ac660 -> 0x1ce0ac3ac):
//     if isArtworkFloating {                                                  // byte +0 (0x1ce0ac4c4)
//         AnyShapeStyle(Color.white.opacity(0.2).blendMode(.plusLighter))       // 0.2 @0x1ce1eccd8; BlendMode.plusLighter
//     } else if environment.colorScheme == .dark && playerStyle == .mini {      // 0x1ce0ac5b4, byte +1 == 0 (0x1ce0ac5ec)
//         AnyShapeStyle(Color.white.opacity(0.12))                              // 0x1ce1f8fa0
//     } else {
//         AnyShapeStyle(Color.black.opacity(0.08))                              // 0x1ce1f9190
//     }
//
// ArtworkShadowModifier (descriptor 0x1ce243a88): shadow: ArtworkShadow, @Environment(\.artworkCornerStyle) cornerStyle
//   body(content:) (0x1ce0ab624 -> background builder 0x1ce0ab214):
//   content
//     .background(alignment: .center) {
//         if shadow != .none {                                                     // Color == + 4 doubles == (0x1ce0ab360..0x1ce0ab3a0)
//             RoundedRectangle(cornerSize: CGSize(width: cornerStyle.radius, height: cornerStyle.radius),
//                              style: cornerStyle.style)
//                 .inset(by: 1)                                                     // _Inset 1.0 (0x1ce0ab488)
//                 .fill(Color.white)                                                // FillStyle 0x0100 (0x1ce0ab4c0)
//                 .shadow(color: shadow.color.opacity(shadow.opacity), radius: shadow.radius,
//                         x: shadow.xOffset, y: shadow.yOffset)                     // 0x1ce0ab4d0..0x1ce0ab508
//                 .transition(AnyTransition(.identity))                             // 0x1ce0ab510, 0x1ce0ab574
//         }
//     }
//     .compositingGroup()
//
// ArtworkClipShape (descriptor 0x1ce243b14): @Environment(\.artworkCornerStyle) cornerStyle (ArtworkCornerStyleKey)
//   body(content:) (0x1ce0a91dc): content.clipShape(RoundedRectangle(cornerSize: CGSize(width: cornerStyle.radius,
//       height: cornerStyle.radius), style: cornerStyle.style))                     // FillStyle 0x0100 = default
//
// AutomationModifier (descriptor 0x1ce24a858): identifier: String, attributes: [String],
//   @Environment(\.playerStyle) placement: PlayerStyle
//   body(content:) (0x1ce17c700 -> 0x1ce17c5c4):
//     content.accessibilityIdentifier(
//         automationID((placement == .mini ? "miniPlayer" : "nowPlaying") + "." + identifier, attributes))
//   automationID (0x1ce0ae700): prefix + "." + id + (attributes.isEmpty ? "" : "[" + attributes.<0x1ce0aeb40>.joined(",") + "]")
//     prefix (0x1ce0ae860) = last "."-component of Bundle.main.bundleIdentifier, else
//       Bundle.main.executableURL?.lastPathComponent, else "MediaCoreUI"
//     (0x1ce0aeb40 per-attribute mapping not read: attributes is [] at the only call site read)

#if MCUI_UNREAD
func wave10_artworkCornerStyleInitial_0x1ce0a93e4() {
    func artworkCornerStyleLazyStateSetup(receiver: UnsafeMutableRawPointer, resultBuffer: UnsafeMutableRawPointer) { // 0x1ce0a93e4
        let receiverSaved = receiver // 0x1ce0a9408
        let resultBufferSaved = resultBuffer // 0x1ce0a940c
        let typeAMetadata = typeMetadata(cacheSlot: 0x1e790c368, descriptor: 0x1ce206800) // 0x1ce0a9420
        let typeAInstanceSize = instanceSize(of: typeAMetadata) // 0x1ce0a9440
        let typeAScratch = stackScratch(bytes: typeAInstanceSize) // 0x1ce0a9460
        let typeBMetadata = typeMetadata(cacheSlot: 0x1e790c370, descriptor: 0x1ce206808) // 0x1ce0a9478
        let typeBInstanceSize = instanceSize(of: typeBMetadata) // 0x1ce0a94bc
        let typeBScratch = stackScratch(bytes: typeBInstanceSize) // 0x1ce0a94e0
        // UNREAD 0x1ce0a94ec
        let sharedScratch = stackScratch(bytes: instanceSize(of: sharedMetadata)) // 0x1ce0a952c
        let typeCMetadata = typeMetadata(cacheSlot: 0x1e790c3f0, descriptor: 0x1ce206780) // 0x1ce0a9544
        let typeCScratch = stackScratch(bytes: instanceSize(of: typeCMetadata)) // 0x1ce0a9578
        let typeDMetadata = typeMetadata(cacheSlot: 0x1e790c3f8, descriptor: 0x1ce2067f8) // 0x1ce0a9590
        let typeDValue = typeDMetadata // 0x1ce0a9594
        let typeDWitnessCheck = witnessAt(typeDMetadata, 0x30)(receiverSaved, 1, typeDValue) // 0x1ce0a95c4
        if typeDWitnessCheck == 1 { // 0x1ce0a95c8
            let defaultCornerStyleValue = defaultCornerStyleClosure // 0x1ce0a95d0
            let lazyStateResult = resultBufferSaved // 0x1ce0a95e4
            lazyStateInit(wrappedValue: defaultCornerStyleValue, into: lazyStateResult, valueType: sharedMetadata) // 0x1ce0a95f0
        } else { // 0x1ce0a95f8
            let existingResult = resultBufferSaved // 0x1ce0a95f8
            // UNREAD 0x1ce0a9618
            let copyCheck = witnessAt(typeDMetadata, 0x30)(typeCScratch, 1, typeDValue) // 0x1ce0a9628
            if copyCheck == 1 { // 0x1ce0a9630
                trapBreakpoint(1) // 0x1ce0a9790
            } // 0x1ce0a9630
            swiftUIStateWrappedValueGet(into: sharedScratch, from: typeDValue) // 0x1ce0a963c
            let unknownAccessorPointer = pointerTo1cdece110() // 0x1ce0a9664
            // UNREAD 0x1ce0a9674
            let dyldFlag = loadWord(globalPointer(0x1e010b000, slot: 0x5f8)) // 0x1ce0a9678
            witnessAt(typeBMetadata, 0x68)(typeBScratch, dyldFlag, typeCScratch) // 0x1ce0a96a0
            let typeAFieldOffset = typeAMetadata.fieldOffset(0x30) // 0x1ce0a96a8
            let typeAFieldStorage = typeAScratch + typeAFieldOffset // 0x1ce0a96ac
            witnessAt(typeBMetadata, 0x20)(typeAScratch, typeBScratch, typeCScratch) // 0x1ce0a96c8
            typeAFieldStorage.initialize(to: 0) // 0x1ce0a96cc
            let typeEMetadata = typeMetadata(cacheSlot: 0x1e790c300, descriptor: 0x1ce206810) // 0x1ce0a96e0
            if typeAInstanceSize != instanceSize(of: typeEMetadata) { // 0x1ce0a9700
                trapBreakpoint(1) // 0x1ce0a978c
            } // 0x1ce0a9700
            // UNREAD 0x1ce0a971c
            let unknownAccessorPointerAlt = pointerTo1cdece110Alt() // 0x1ce0a9738
            // UNREAD 0x1ce0a9750
        } // 0x1ce0a95f8
        return // 0x1ce0a9788
    } // 0x1ce0a9788
    
    func defaultCornerStyleClosure(into resultBuffer: UnsafeMutableRawPointer) { // 0x1ce0a9794
        let closureResult = resultBuffer // 0x1ce0a97a8
        closureResult.initialize(to: 0) // 0x1ce0a97ac
        // UNREAD 0x1ce0a97b4
        let storedFieldOffset = loadInt32(zeroArgumentMetadata, offset: 0x14) // 0x1ce0a97b8
        let caseIndexPointer = globalPointer(0x1e0108000, slot: 0x3c0) // 0x1ce0a97bc
        let caseIndex = caseIndexPointer.load(as: Int32.self) // 0x1ce0a97c4
        let roundedCornerStyleMetadata = swiftUIRoundedCornerStyleMetadata() // 0x1ce0a97cc
        let storeWitness = witnessAt(roundedCornerStyleMetadata, 0x68) // 0x1ce0a97e8
        storeWitness(closureResult + storedFieldOffset, caseIndex, roundedCornerStyleMetadata) // 0x1ce0a9814
    } // 0x1ce0a9814
}
#endif
