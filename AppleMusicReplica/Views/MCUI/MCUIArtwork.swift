// Literal port of Apple's MediaCoreUI (iOS 27.0.1, 24A446) Now Playing artwork views.
// One Swift declaration = one Apple declaration; every line cites the address it was read from.
// `UNREAD <addr>` = not read yet: left empty on purpose, never filled with a guess.
// NOT IN THE BUILD TARGET YET: added to the pbxproj once ArtworkView and its children are complete.
import SwiftUI

enum MCUI {}

// MARK: - Enums (field descriptors; case order = raw value)

extension MCUI {
    /// NowPlayingViewModel.PlayerStyle, descriptor 0x1ce238530.
    enum PlayerStyle: Hashable { case mini, fullScreen }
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
        var playerStyle: PlayerStyle        // +0x12 (setter 0x1cdf35360, getter keypath 0x1ce1fc448)
        // playerStyleSubject, isEnabled, overrideIcon, primaryActionHandler: UNREAD types
        init(hasBeenPresented: Bool, isMiniPlayerInstalled: Bool, playerStyle: PlayerStyle) {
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

// MARK: - ArtworkView (descriptor 0x1ce23f5c0; body witness 0x1cdec2844 -> 0x1cdec1990)

extension MCUI {
    struct ArtworkView: View {
        // Field order = Apple's.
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
        @Environment(Presentation.self) var presentation
        @Environment(MiniPlayerAppearance.self) var miniPlayerAppearance
        let isBackgroundArtworkSupported: Bool          // self+0xa9
        let geometryID: ArtworkGeometryID
        let namespace: Namespace.ID                     // stand-in for the env value above until its key is read

        var body: some View {
            Color.clear                                                         // 0x1cdec1e48
                .background(alignment: .top) {                                  // 0x1cdec1ea4, closure 0x1ce00faf8
                    // if isBackgroundArtworkSupported,                         // self+0xa9 == 1 (0x1ce00fb1c)
                    //    let t = artworkTreatment as? NowPlayingBackgroundStaticArtworkTreatment {  // 0x1ce00fb68
                    //     BackgroundArtwork(treatment: t)                       // init 0x1ce00fc10
                    // }                                                         // else nil (0x1ce015f78)
                    // (BackgroundArtwork: see its section below)
                }
                // .modifier(ArtworkCornerModifier(isVideo: false))            // helper 0x1cdee9044, w0 = 0 (0x1cdec1ef0)
                // (ArtworkCornerModifier: see its section below)
                .background(alignment: .top) {                                  // 0x1cdec1fc4, closure 0x1ce00fdec
                    // if activeArtworkPlacement != .background {               // self+0/+8 env; raw 1 -> nil (0x1ce00feb0, 0x1ce0100c4)
                    //     PrimaryArtworkView(                                  // init 0x1ce01023c
                    //         artworkTreatment: artworkTreatment,              // self+0x10 (0x1ce00fec0)
                    //         layout: layout ?? .compact,                      // self+0x70; nil(4) -> 0 (csel 0x1ce00fedc)
                    //         playerStyle: presentation.playerStyle,           // 0x1cdee8f24 (0x1ce00ff00)
                    //         presentationStyle: (layout == .compact || layout == .compactLandscape || layout == nil)
                    //                            && presentation.isMiniPlayerInstalled   // mask 0x13 (0x1ce00ff38), +0x11 (0x1ce00ffac)
                    //                            ? .morphWithArtworkTranslation : .sheet) // w3 = 1 / 0 (0x1ce00ffb8 / 0x1ce0100e0)
                    //     .opacity(miniPlayerAppearance.isHidden && presentation.playerStyle == .mini ? 0 : 1)
                    //                                                           // self+0xa0 env, +0x13 (0x1ce010178); 0x1ce010234
                    // }
                    // (Commented until activeArtworkPlacement / artworkTreatment / layout env keys are ported.)
                }
                .matchedGeometryEffect(id: geometryID, in: namespace,           // 0x1cdec2070
                                       properties: .frame, anchor: .center,
                                       isSource: false)                         // w3 = 0 (0x1cdec2060)
                .ignoresSafeArea(.all, edges: .all)                             // 0x1cdec2108
                .compositingGroup()                                             // 0x1cdec2160
                .allowsHitTesting(presentation.playerStyle == .fullScreen)      // 0x1cdec218c..0x1cdec2194
                // .id(currentItemID)                                           // 0x1cdec2268 (AnyHashable?, CurrentItemIDKey)
        }
    }
}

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
//   t.animationReasons = 2                                               // 0x1ce0aadc4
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

// MARK: - PrimaryArtworkView (descriptor 0x1ce23f68c; body witness 0x1ce014b50 -> 0x1ce013160)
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
