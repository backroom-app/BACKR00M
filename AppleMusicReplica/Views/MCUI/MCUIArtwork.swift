import SwiftUI
import Foundation
#if MCUI_APPLE_INTERNAL
import SwiftUIPrivate
import UIKit
#endif

// 0x1cdeacd2c
func fn_1cdeacd2c(_ size: CGSize) -> CGFloat {
    let width = size.width
    let height = size.height
    if height == 0 { return 0 }
    let magnitude = Double(height).magnitude
    if magnitude.bitPattern > 0x7fef_ffff_ffff_ffff { return width / height }
    let minimum = max(magnitude * 0x1p-52, Double.leastNonzeroMagnitude)
    if magnitude <= minimum { return 0 }
    return width / height
}

// 0x1cdeac8ec
func fn_1cdeac8ec(_ bounds: CGRect, _ insets: UIEdgeInsets) -> CGRect {
    let horizontal = insets.left + insets.right
    let vertical = insets.top + insets.bottom
    return CGRect(
        x: bounds.origin.x + insets.left,
        y: bounds.origin.y + insets.top,
        width: bounds.size.width - horizontal,
        height: bounds.size.height - vertical
    )
}

enum MCUI {}


extension MCUI {
    // 0x1ce238640
    enum PresentationStyle: Hashable { case sheet, morphWithArtworkTranslation }
    enum DeviceMetricsLayout: Hashable { case compact, compactLandscape, regular, regularExtended }
    // 0x1ce23f748
    enum ArtworkGeometryID: Hashable { case primary, background, header, video }
    // 0x1ce23f478
    enum ArtworkPlacement: Hashable { case `default`, background, header, metadata, miniPlayer }
    // 0x1ce2439b8
    struct ArtworkCornerStyle: Equatable { var radius: CGFloat; var style: RoundedCornerStyle }   // 0x1ce0ac988
}


extension MCUI {
    @Observable final class Presentation {
        var hasBeenPresented: Bool
        var isMiniPlayerInstalled: Bool   // 0x1ce010e74
        var playerStyle: NPVM.PlayerStyle        // 0x1cdf35360, 0x1ce1fc448
        init(hasBeenPresented: Bool, isMiniPlayerInstalled: Bool, playerStyle: NPVM.PlayerStyle) {
            self.hasBeenPresented = hasBeenPresented
            self.isMiniPlayerInstalled = isMiniPlayerInstalled
            self.playerStyle = playerStyle
        }
    }

    @Observable final class MiniPlayerAppearance {
        var isSubdued: Bool
        var isFloating: Bool
        var showsExpansionIndicator: Bool
        var isHidden: Bool   // 0x1ce01551c
        init(isSubdued: Bool, isFloating: Bool, showsExpansionIndicator: Bool, isHidden: Bool) {
            self.isSubdued = isSubdued
            self.isFloating = isFloating
            self.showsExpansionIndicator = showsExpansionIndicator
            self.isHidden = isHidden
        }
    }
}


extension MCUI {
    // 0x1ce230871, 0x1cdeef2b0, 0x1e7911990
    // 0x1cdf3fe88
    struct DeviceMetricsKey: EnvironmentKey {
        static var defaultValue: NPVM.DeviceMetrics { NPVM.DeviceMetrics(size: nil, layout: nil, layoutMargins: EdgeInsets(), sizeClass: nil) }
    }
    // 0x1ce21ddc5, 0x1cdee2894, 0x1cdee1d44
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
    var mcuiArtworkNamespace: Namespace.ID {   // 0x1cded8504, 0x1cdec819c, 0x1cdec81f8
        self[MCUI.OptionalNamespaceKey.self]!
    }
    var mcuiDeviceMetrics: MCUI.NPVM.DeviceMetrics {   // 0x1cdeef2b0
        get { self[MCUI.DeviceMetricsKey.self] } set { self[MCUI.DeviceMetricsKey.self] = newValue }
    }
    var mcuiDisplayedArtworkTreatment: any MCUI.NPVM.NowPlayingArtworkTreatment {   // 0x1ce1fc4b0, 0x1cdf03b78
        get { self[MCUI.DisplayedArtworkTreatmentKey.self] } set { self[MCUI.DisplayedArtworkTreatmentKey.self] = newValue }
    }
}


extension MCUI.NPVM {
    // 0x1ce23ce70
    // 0x1ee6a37d8
    protocol NowPlayingLookupArtworkTreatment {
        var primaryArtwork: MCUI.NowPlayingLookupID? { get }
        var miniPlayerArtwork: MCUI.NowPlayingLookupID? { get }
        var metadataArtwork: MCUI.NowPlayingLookupID? { get }
    }
}
extension MCUI.NPVM.NowPlayingStandardArtworkTreatment: MCUI.NPVM.NowPlayingLookupArtworkTreatment {}

extension MCUI {
    // 0x1cdee96e0
    static func primaryArtworkAspectRatio(_ t: any NPVM.NowPlayingArtworkTreatment) -> CGFloat? {
        guard let s = t as? NPVM.NowPlayingStandardArtworkTreatment else { return nil }   // 0x1cdee97a4
        return max(min(s.primaryArtworkIdealAspectRatio, 1.7777777777777777), 0.5625)   // 0x1ce1f68b0
    }

    // 0x1ce012d8c
    static func miniPlayerStillArtwork(_ t: any NPVM.NowPlayingArtworkTreatment) -> NowPlayingLookupID? {
        // 0x1ce012e54, 0x1cdfcc72c, 0x1cdec2b70
        // 0x1ce23ced8
        guard let mini = (t as? any NPVM.NowPlayingLookupArtworkTreatment)?.miniPlayerArtwork else { return nil }   // 0x1ce012ef0
        return mini != (t as? any NPVM.NowPlayingLookupArtworkTreatment)?.primaryArtwork ? mini : nil   // 0x1ce012f20, 0x1ce013104
    }

    // 0x1cdede3d8
    static func miniPlayerStillAspectRatio(_ t: any NPVM.NowPlayingArtworkTreatment) -> CGFloat? {
        guard let s = t as? NPVM.NowPlayingStandardArtworkTreatment else { return nil }   // 0x1cdede4a0
        return s.primaryArtwork == s.miniPlayerArtwork ? primaryArtworkAspectRatio(t) : nil   // 0x1cdede4d0, 0x1cdede6b0
    }
}

// 0x1ce23f5c0, 0x1cdec2844, 0x1cdec1990

#if MCUI_NEEDS_MCUI && MCUI_APPLE_INTERNAL
extension MCUI {
    struct ArtworkView<A: NowPlayingController>: View {
        // 0x1ce23f5c0
        // 0x1ce01039c, 0x1ce17355c, 0x1ce17409c, 0x1ce17657c
        // 0x1ce1fc578
        // 0x1ce1fc4b0
        // 0x1ce1fc500
        // 0x1ce1fc528
        // 0x1cded860c
        // 0x1ce1fc470
        @Environment(\.mcuiActiveArtworkPlacement) var activeArtworkPlacement   // 0x1ce1fc578
        @Environment(\.mcuiDisplayedArtworkTreatment) var artworkTreatment   // 0x1ce1fc4b0
        @Environment(\.mcuiCurrentItemID) var currentItemID   // 0x1ce1fc500
        @Environment(\.mcuiDeviceMetrics.layout) var layout   // 0x1cded860c
        @Environment(\.mcuiArtworkNamespace) var namespace   // 0x1ce1fc470, 0x1cdec819c
        @Environment(NPVM.Presentation.self) var presentation
        @Environment(NPVM.Artwork.MiniPlayerAppearance.self) var miniPlayerAppearance
        let isBackgroundArtworkSupported: Bool
        let geometryID: ArtworkGeometryID

        var body: some View {
            Color.clear                                                         // 0x1cdec1e48
                // 0x1cdec1ea4, 0x1ce00faf8
                // 0x1ce00fb1c, 0x1ce00fb68, 0x1ce00fc10, 0x1ce015f78
                .modifier(ArtworkCornerModifier(isVideo: false))   // 0x1cdee9044, 0x1cdec1ef0
                .background(alignment: .top) {   // 0x1cdec1fc4, 0x1ce00fdec
                    if activeArtworkPlacement != .background {   // 0x1ce00feb0, 0x1ce0100c4
                        PrimaryArtworkView<A>(   // 0x1ce01023c
                            artworkTreatment: artworkTreatment,   // 0x1ce00fec0
                            layout: layout ?? .compact,   // 0x1ce00fedc
                            playerStyle: presentation.playerStyle,   // 0x1cdee8f24, 0x1ce00ff00
                            presentationStyle: (layout == .compact || layout == .compactLandscape || layout == nil)
                                               && presentation.isMiniPlayerInstalled   // 0x1ce00ff38, 0x1ce00ffac
                                               ? NPVM.PresentationStyle.morphWithArtworkTranslation : NPVM.PresentationStyle.sheet)   // 0x1ce00ffb8, 0x1ce0100e0
                            .opacity(miniPlayerAppearance.isHidden && presentation.playerStyle == .mini ? 0 : 1)
                                                                                // 0x1ce010178, 0x1ce010234
                    }
                }
                .matchedGeometryEffect(id: geometryID, in: namespace,           // 0x1cdec2070
                                       properties: .frame, anchor: .center,
                                       isSource: false)   // 0x1cdec2060
                .ignoresSafeArea(.all, edges: .all)                             // 0x1cdec2108
                .compositingGroup()                                             // 0x1cdec2160
                .allowsHitTesting(presentation.playerStyle == .fullScreen)      // 0x1cdec218c..0x1cdec2194
                .id(currentItemID)   // 0x1cdec2268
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
        // 0x1ce1fa180

        // 0x1cdff5220
        init(metadataModel: NPVM.MiniPlayerMetadata) {
            _metadataModel = ObservedObject(wrappedValue: metadataModel)            // 0x1d0148850
            _controller = RootController<A>()                                       // 0x1cdebdf88
            _presentation = Environment(NPVM.Presentation.self)                     // 0x1d0148150
            _layout = Environment(\.layout)                                         // 0x1ce1f9a40
        }
    }
}

// UNREAD 0x1cded78c8
func unread_0x1cded78c8<A: MCUI.NowPlayingController>(_ controller: A) -> any MCUI.NPVM.NowPlayingArtworkTreatment { fatalError("UNREAD 0x1cded78c8") }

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
                // 0x1cdff7624
                fn_1cdff6934(unread_1cdff6934_owner(), unread_1cdff6934_a(), unread_1cdff6934_b())                                                   // UNREAD 0x1cdff6934
            }
            .frame(maxHeight: specs.artworkMaxHeight, alignment: .center)              // 0x1cdedebf8
            .accessibilityLabel(label)                                                 // 0x1cdedee48
            // 0x1cdeef1c8
            .accessibilityInputLabels(unread_0x1cdeef1c8())                            // 0x1cdedef00
            .accessibilityAddTraits(.isButton)                                         // 0x1cdedef30
            .accessibilityHint(fn_1e7926858())                                         // 0x1cdedefcc
            .fn_1cdee9428(unread_0x1cdeded48_identifier(), attributes: unread_0x1cdeded48_attributes())  // UNREAD 0x1cdeded48
            // 0x1cdedf044
    }

    // 0x1cdff6934
    func fn_1cdff6934(_ owner: Any, _ a: Any, _ b: Any) -> AnyView {
        let observed = fn_1cdeb0588(unread_1cdff6934_field20(owner), unread_1cdff6934_field28(owner)) // 0x1cdeb0588
        // 0x1cdeb0cdc
        unread_1cdff6934_observationAccess(observed, unread_1cdff6934_keyPath()) // UNREAD 0x1cdff6934
        if unread_1cdff6934_flag12(observed) { // 0x1cdff69e0
            return AnyView(unread_1cdff6934_flagged()) // 0x1cdff69ec
        }
        let kind0 = fn_1cded84cc(0) // 0x1cded84cc
        let kind1 = fn_1cded84cc(1) // 0x1cded84cc
        let kind3 = fn_1cded84cc(3) // 0x1cded84cc
        let entry = unread_1cdeb08f4(0, a, b) // 0x1cdeb08f4
        // 0x1cdeeeab4
        // 0x1cdeb48f4
        return MCUI.unread_1cdec023c([kind0, kind1, kind3], [entry, entry, entry]) // 0x1cdec023c
    }

    // 0x1cdeb0588
    func fn_1cdeb0588(_ object: Any, _ flag: Any) -> Any {
        return unread_1cdeb3038(object, flag, "Presentation")
    }

    // UNREAD 0x1cdeb3038
    func unread_1cdeb3038(_ object: Any, _ flag: Any, _ name: String) -> Any {
        fatalError("UNREAD 0x1cdeb3038")
    }

    // 0x1cded84cc


    // UNREAD 0x1cdff6934
    func unread_1cdff6934_owner() -> Any {
        fatalError("UNREAD 0x1cdff6934")
    }

    // UNREAD 0x1cdff6934
    func unread_1cdff6934_a() -> Any {
        fatalError("UNREAD 0x1cdff6934")
    }

    // UNREAD 0x1cdff6934
    func unread_1cdff6934_b() -> Any {
        fatalError("UNREAD 0x1cdff6934")
    }

    // UNREAD 0x1cdff6934
    func unread_1cdff6934_field20(_ owner: Any) -> Any {
        fatalError("UNREAD 0x1cdff6934")
    }

    // UNREAD 0x1cdff6934
    func unread_1cdff6934_field28(_ owner: Any) -> Bool {
        fatalError("UNREAD 0x1cdff6934")
    }

    // UNREAD 0x1cdff6934
    func unread_1cdff6934_flag12(_ observed: Any) -> Bool {
        fatalError("UNREAD 0x1cdff6934")
    }

    // UNREAD 0x1cdff6934
    func unread_1cdff6934_flagged() -> some View {
        fatalError("UNREAD 0x1cdff6934")
    }

    // UNREAD 0x1cdff6934
    func unread_1cdff6934_keyPath() -> AnyKeyPath {
        fatalError("UNREAD 0x1cdff6934")
    }

    // UNREAD 0x1cdff6934
    func unread_1cdff6934_observationAccess(_ subject: Any, _ keyPath: AnyKeyPath) {
        fatalError("UNREAD 0x1cdff6934")
    }

    // UNREAD 0x1cdeb08f4
    func unread_1cdeb08f4(_ a: Int, _ b: Any, _ c: Any) -> Any {
        fatalError("UNREAD 0x1cdeb08f4")
    }

    // UNREAD 0x1cdeded48
    func unread_0x1cdeded48_identifier() -> String {
        fatalError("UNREAD 0x1cdeded48")
    }

    // UNREAD 0x1cdeded48
    func unread_0x1cdeded48_attributes() -> [String] {
        fatalError("UNREAD 0x1cdeded48")
    }

    // 0x1e7926858
    func fn_1e7926858() -> String {
        String(localized: LocalizationValue("Double-tap and hold to show more options"), table: nil, bundle: unread_1e7926858_bundle(), locale: .current, comment: "Accessibility hint informing the user they can long-press the mini player to reveal a context menu of more options.")
    }

    // UNREAD 0x1e7926858
    func unread_1e7926858_bundle() -> Bundle? {
        fatalError("UNREAD 0x1e7926858")
    }

    // 0x1cdeef1c8
    func unread_0x1cdeef1c8() -> Any {
        fatalError("UNREAD 0x1cdeef1c8")
    }

    // 0x1cdedfc50
}
#endif

// 0x1ce23f6e8
// 0x1ce00fc10
// 0x1ce012d88, 0x1ce0118cc
// 0x1ce011cac, 0x1ce0165f0, 0x1ce011dd0
// 0x1cdee2d84, 0x1ce0165fc, 0x1ce012258
// 0x1ce011fc4, 0x1ce011fd4
// 0x1ce012114, 0x1ce012b04
// 0x1ce1f1510, 0x1ce1f1518, 0x1ce012170, 0x1ce012180
// 0x1ce01214c, 0x1ce1eccd8
//                   .delay(activeArtworkPlacement == .background ? 0 : 0.15)          // 0x1ce012168
//               value: activeArtworkPlacement)                              // 0x1ce01220c
// 0x1ce011cfc, 0x1ce0a8720
// 0x1ce1fd628, 0x1cdf045dc, 0x1ce011d28
// 0x1ce012b04
// 0x1ce012258
//     if activeArtworkPlacement == .background, lifecycle.transitionPhase == .expanded {   // 0x1ce012558, 0x1ce0125d4
// 0x1ce0125f8
// 0x1cded8b28, 0x1ce012634
// 0x1ce1fd6a8, 0x1ce01274c
//         Image(uiImage: image).resizable(capInsets: .zero, resizingMode: <global 0x1e010ab90>)  // 0x1ce012768, 0x1ce0127b0
// 0x1ce0127e4
// 0x1ce0127f0
// 0x1ce012874
// 0x1ce117fe8, 0x1ce118b00
//             _CALayerView(type: NowPlayingArtworkMirrorReplicatorLayer.self) { layer in layer.<0x1ce1d6af8>(image) }  // 0x1ce012964
// 0x1ce01664c
// 0x1ce1fd6d8
// 0x1ce247128
// 0x1ce118b00, 0x1ce11833c
// 0x1ce118540
// 0x1ce20ccb0
// 0x1ce118540
// 0x1ce20cdc0, 0x1ce118a74
//     let scale = displayScale                                                // 0x1ce118770
// 0x1ce20cde8
// 0x1ce118a7c
// 0x1ce118a80
//     let hasHostedContent = hostedContentID != nil                           // 0x1cdec8c80, 0x1ce1188fc
// 0x1cdf5f7b0
// 0x1e6378618
// 0x1cdf5e894
func fn_1cdf5e894<Input>(_ input: Input) -> Double {
    let base = fn_1ce12b58c(input)
    let tail = fn_1ce0ba210(input)
    let kind = unread_1cdf5e894_byte11(input)
    let value = unread_1cdf5e894_byte38(input)
    var extra: Double = 0
    if kind <= 1 {
        let d3a: Double = value == 3 ? 4 : 2
        let d3: Double = value == 0 ? 10 : d3a
        let d2: Double = value == 9 ? 2 : d3
        extra = kind == 0 ? d2 : 0
    } else if kind == 2 {
        extra = value == 9 ? 28 : (value == 6 ? 26 : 28)
    } else if kind == 3 {
        let index = Int(value) - 2
        let table: [Double] = [16, 9, 20, 9, 4]
        extra = index >= 0 && index <= 4 ? table[index] : 9
    }
    return base + 40 + 8 + 100 + tail + 8 + 30 + extra
}
func unread_1cdf5e894_byte11<Input>(_ input: Input) -> UInt8 { fatalError("UNREAD 0x1cdf5e894") }
func unread_1cdf5e894_byte38<Input>(_ input: Input) -> UInt8 { fatalError("UNREAD 0x1cdf5e894") }
// 0x1ce12b58c
func fn_1ce12b58c<Input>(_ input: Input) -> Double {
    let kind = unread_1ce12b58c_kind(input)
    let index = unread_1ce12b58c_index(input)
    if kind <= 1 {
        if kind == 1 { return 0 }
        if index >= 6 { return 24 }
        return [-10, 5, 10, 14, 17, 23][Int(index)]
    }
    if kind == 2 {
        if index >= 6 { return 19 }
        return [41, -10, -10, 27, -10, 27][Int(index)]
    }
    if kind == 3 {
        return index == 0 || index == 5 ? -11 : -10
    }
    return 0
}
// UNREAD 0x1ce12b58c
func unread_1ce12b58c_kind<Input>(_ input: Input) -> UInt8 { fatalError("UNREAD 0x1ce12b58c") }
// UNREAD 0x1ce12b58c
func unread_1ce12b58c_index<Input>(_ input: Input) -> UInt8 { fatalError("UNREAD 0x1ce12b58c") }
// 0x1ce0ba210
func fn_1ce0ba210<Input>(_ input: Input) -> Double {
    let kind = unread_1ce0ba210_byte11(input)
    let index = unread_1ce0ba210_byte38(input)
    if kind <= 1 {
        if kind != 0 { return 0 }
        if index >= 6 { return 30 }
        return [-2, 11, 16, 18, 22, 28][Int(index)]
    }
    if kind == 2 {
        if index >= 6 { return 30 }
        return [52, 1, 1, 38, 1, 38][Int(index)]
    }
    if kind == 3 {
        return index == 0 || index == 5 ? 5 : 4
    }
    return 0
}
// UNREAD 0x1ce0ba210
func unread_1ce0ba210_byte11<Input>(_ input: Input) -> UInt8 { fatalError("UNREAD 0x1ce0ba210") }
// UNREAD 0x1ce0ba210
func unread_1ce0ba210_byte38<Input>(_ input: Input) -> UInt8 { fatalError("UNREAD 0x1ce0ba210") }
struct NowPlayingCustomArtworkBackgroundEffectConfiguration {
    var blur: Blur
    var scrim: Scrim
    var replica: Replica

    struct EffectLength {
        var value: Value

        enum Value {
            case length(CGFloat)
            case toEdge
        }
    }

    struct Blur {
        var maxRadius: CGFloat
        var top: Edge
        var left: Edge
        var bottom: Edge
        var right: Edge

        struct Edge {
            var startInset: CGFloat
            var length: EffectLength
            var intensityCurve: UnitCurve
            var maxIntensity: CGFloat
        }
    }

    struct Scrim {
        var color: Color
        var intensityCurve: UnitCurve
        var top: Edge
        var left: Edge
        var bottom: Edge
        var right: Edge

        struct Edge {
            var startInset: CGFloat
            var length: EffectLength
            var isHidden: Bool
            var usesLegibilityFilter: Bool
        }
    }

    struct Replica {
        var horizontal: AxisConfiguration
        var vertical: AxisConfiguration

        struct AxisConfiguration {
            var minScale: CGFloat
        }
    }
}
struct fn_1ce1940ac_Layout {
    var size: CGSize
    var field16: CGFloat
    var field24: CGFloat
    var field32: CGFloat
    var field40: CGFloat
    var field48: CGFloat
    var field56: CGFloat
    var field64: CGFloat
    var field72: CGFloat
    var field80: CGFloat
}
struct fn_1ce1940ac_Result {
    var layoutRegion: CGRect
    var effectConfiguration: NowPlayingCustomArtworkBackgroundEffectConfiguration
    var flag: Bool
}
// 0x1cdf46e40
func fn_1cdf46e40(_ maxIntensity: CGFloat) -> NowPlayingCustomArtworkBackgroundEffectConfiguration.Blur.Edge {
    NowPlayingCustomArtworkBackgroundEffectConfiguration.Blur.Edge(
        startInset: 0,
        length: .init(value: .toEdge),
        intensityCurve: .linear,
        maxIntensity: maxIntensity
    )
}
// 0x1cdf47918
func fn_1cdf47918() -> NowPlayingCustomArtworkBackgroundEffectConfiguration.Scrim.Edge {
    NowPlayingCustomArtworkBackgroundEffectConfiguration.Scrim.Edge(
        startInset: 0,
        length: .init(value: .toEdge),
        isHidden: true,
        usesLegibilityFilter: false
    )
}
// 0x1cdf47710
func fn_1cdf47710() -> Color {
    Color.black.opacity(0.4)
}
// UNREAD 0x1cdf47680
func unread_1cdf47680() -> NowPlayingCustomArtworkBackgroundEffectConfiguration.Replica {
    fatalError("UNREAD 0x1cdf47680")
}
// 0x1ce0f7f5c
func fn_1ce0f7f5c() -> CGFloat {
    51
}
// 0x1ce03cc94
func fn_1ce03cc94(_ width: CGFloat, _ height: CGFloat, _ maxScale: CGFloat) -> (size: CGSize, rect: CGRect, field48: CGFloat, field56: CGFloat) {
    let referenceRatio = fn_1cdeacd2c(CGSize(width: 1188, height: 856))
    let ratio = fn_1cdeacd2c(CGSize(width: width, height: height))
    let fit: CGFloat = referenceRatio < ratio ? height / 856 : width / 1188
    let inverse = 1 / maxScale
    let limited = inverse < fit ? inverse : fit
    let scale = maxScale > 0 ? limited : fit
    let rect = CGRect(x: 430 * scale, y: 350 * scale, width: 1188 * scale, height: 856 * scale)
    return (
        CGSize(width: 2048 * scale, height: 2732 * scale),
        rect,
        2048 * scale - rect.maxX,
        2732 * scale - rect.maxY
    )
}
// 0x1ce195ff8
func fn_1ce195ff8(_ flag: Bool, _ field48: CGFloat) -> NowPlayingCustomArtworkBackgroundEffectConfiguration.Blur.Edge {
    NowPlayingCustomArtworkBackgroundEffectConfiguration.Blur.Edge(
        startInset: flag ? field48 : 0,
        length: .init(value: .length(200)),
        intensityCurve: .easeIn,
        maxIntensity: 0.4
    )
}
// UNREAD 0x1ce1ecd8
func unread_1ce1ecd8() -> CGFloat {
    fatalError("UNREAD 0x1ce1ecd8")
}
// UNREAD 0x1ce09cfa4
func unread_1ce09cfa4_enhancedFullBleedEnabled() -> Bool {
    fatalError("UNREAD 0x1ce09cfa4")
}
// 0x1ce09cfa4
func fn_1ce09cfa4(_ mode: UInt8, _ width: CGFloat, _ height: CGFloat) -> CGRect {
    if width <= 0 { return .zero }
    let ratio = height / width
    let value: CGFloat
    if mode == 1 {
        let scaled = height / 1180
        let squared = scaled * scaled
        let clamped = max(squared, 0.9)
        value = (height - width) + (ratio / 1.44) * (clamped * 180)
    } else {
        var scale: CGFloat = 1
        if unread_1ce09cfa4_enhancedFullBleedEnabled() {
            var progress: CGFloat = 0
            if height > 450 {
                progress = 1
                if height < 700 { progress = (height + -450) / 250 }
            }
            scale = (1 - progress) * unread_1ce1ecd8() + 1
        }
        value = (width * 1.2295918367346939) * (ratio * 9 / 19.5) * scale
    }
    let rounded = value.rounded()
    return CGRect(x: 0, y: height - rounded, width: width, height: rounded)
}
// 0x1cdf40564
func fn_1cdf40564(_ a: CGFloat, _ b: CGFloat) -> Bool {
    if a < 852 { return false }
    if b == 0 { return false }
    if b.magnitude > .greatestFiniteMagnitude {
        if a / b >= 2 { return b <= 600 }
        return false
    }
    let eps = max(b.magnitude * 0x1p-52, .leastNonzeroMagnitude)
    if b.magnitude > eps && a / b >= 2 { return b <= 600 }
    return false
}
// 0x1cdf82c5c
func fn_1cdf82c5c(_ flag: Bool, _ rect: CGRect, _ second: (CGFloat, CGFloat, CGFloat, CGFloat), _ first: (CGFloat, CGFloat, CGFloat, CGFloat)) -> (CGRect, CGRect, CGRect) {
    let s56 = second.0
    let s64 = second.1
    let s72 = second.2
    let s80 = second.3
    let f24 = first.0
    let f32 = first.1
    let f40 = first.2
    let f48 = first.3
    let a = f48 + (f32 + rect.width)
    let b = f40 + (f24 + rect.height)
    let flag1 = fn_1cdf40564(a, b)
    // 0x1ce12003c
    let g: CGFloat = 38
    let k = rect.width - 44 - s64 - s80
    let p0 = s56 + f24
    let p: CGFloat = p0 <= 38 ? 38 : p0
    let q0 = f40 + (s72 + (g + 16))
    let q: CGFloat = q0 <= 38 ? 38 : q0
    let w = flag1 ? p : q
    let pm = p - f24
    let wm = w - f40
    let h = (rect.height - pm) - wm
    let half = k * 0.5
    let m1 = half < h ? half : h
    let v = k - m1
    let t0 = k - 280
    let t: CGFloat = t0 <= 100 ? 100 : t0
    let x: CGFloat = v < 280 ? k - t : v
    let y: CGFloat = v < 280 ? t : m1
    let z = pm + (h - y) * 0.5
    let top = rect.minY + z
    let zr = (rect.maxX - s80) - x
    let rx = rect.minX
    let ry = rect.minY
    let d13: CGFloat
    let d8: CGFloat
    let e38: CGFloat
    let e50: CGFloat
    let e28: CGFloat
    if flag1 {
        d13 = y - g
        e38 = zr
        e50 = top + d13
        d8 = (f40 + rect.maxY) - e50
        e28 = x
    } else {
        e38 = s64 + rx
        e50 = rect.maxY - s72 - g
        e28 = rect.width - s64 - s80
        d8 = (f40 + rect.maxY) - e50
        d13 = y
    }
    let r0 = CGRect(x: s64 + rx, y: pm + ry, width: y, height: h)
    let r1: CGRect
    let r2: CGRect
    if flag {
        r1 = CGRect(x: zr, y: top, width: x, height: d13)
        r2 = CGRect(x: e38, y: e50, width: e28, height: d8)
    } else {
        r1 = CGRect(x: zr, y: top, width: x, height: d13 + d8)
        r2 = CGRect(x: e38, y: e50 + d8, width: e28, height: d8)
    }
    return (r0, r1, r2)
}
// 0x1ce1940ac
func fn_1ce1940ac(_ layout: fn_1ce1940ac_Layout, _ payload: CGFloat, _ tag: UInt8, _ layoutDirection: LayoutDirection) -> fn_1ce1940ac_Result {
    typealias Configuration = NowPlayingCustomArtworkBackgroundEffectConfiguration
    let width = layout.size.width
    let height = layout.size.height
    let bounds = CGRect(x: 0, y: 0, width: width, height: height)
    let isLeftToRight = layoutDirection == .leftToRight
    let region: CGRect
    let blur: Configuration.Blur
    let scrim: Configuration.Scrim
    let replica: Configuration.Replica
    if tag == 0 {
        let topSum = layout.field56 + layout.field24
        let contentHeight = max(payload - topSum - 24, 0)
        let o = fn_1ce03cc94(width - layout.field64 - layout.field80, contentHeight, layout.field16)
        let x = (width - o.size.width) * 0.5
        let y = (topSum - o.rect.minY) + (contentHeight - o.rect.height) * 0.5
        region = CGRect(x: x, y: y, width: o.size.width, height: o.size.height)
        let inset: CGFloat = region.minX > 0 ? 24 : 0
        let edge1 = Configuration.Blur.Edge(startInset: inset, length: .init(value: .length(96)), intensityCurve: .easeIn, maxIntensity: 0.5)
        let bottomLength = min(3 * (payload - (region.maxY - o.field56)), 200)
        let edge2 = Configuration.Blur.Edge(startInset: o.field56, length: .init(value: .length(200)), intensityCurve: .easeIn, maxIntensity: 1.0)
        blur = Configuration.Blur(maxRadius: 50, top: fn_1cdf46e40(0), left: edge1, bottom: edge2, right: edge1)
        scrim = Configuration.Scrim(
            color: fn_1cdf47710(),
            intensityCurve: .easeInOut,
            top: fn_1cdf47918(),
            left: Configuration.Scrim.Edge(startInset: inset, length: .init(value: .length(100)), isHidden: false, usesLegibilityFilter: true),
            bottom: Configuration.Scrim.Edge(startInset: o.field56, length: .init(value: .length(bottomLength)), isHidden: false, usesLegibilityFilter: true),
            right: Configuration.Scrim.Edge(startInset: inset, length: .init(value: .length(100)), isHidden: false, usesLegibilityFilter: true)
        )
        replica = Configuration.Replica(horizontal: .init(minScale: 2.5), vertical: .init(minScale: 1.0))
    } else if tag == 1 {
        let topSum = layout.field56 + layout.field24
        let leadSum = layout.field64 + layout.field32
        let bottomSum = layout.field72 + layout.field40
        let trailSum = layout.field80 + layout.field48
        let insets = UIEdgeInsets(top: topSum, left: isLeftToRight ? leadSum : trailSum, bottom: bottomSum, right: isLeftToRight ? trailSum : leadSum)
        let inner = fn_1cdeac8ec(bounds, insets)
        let slice = inner.divided(atDistance: inner.width * 0.5 + -30, from: .minXEdge).slice
        let available = payload - topSum
        var q = CGRect(x: slice.minX, y: topSum, width: slice.width - fn_1ce0f7f5c(), height: available >= 0 ? available : 0)
        if !isLeftToRight {
            q = CGRect(x: bounds.maxX - q.maxX, y: q.minY, width: q.width, height: q.height)
        }
        let o = fn_1ce03cc94(q.width, q.height, layout.field16)
        region = CGRect(x: q.midX - o.rect.midX, y: q.midY - o.rect.midY, width: o.size.width, height: o.size.height)
        let leftFlag = region.minX > 0
        let rightFlag = region.maxX < width
        let edge = Configuration.Blur.Edge(startInset: o.field56, length: .init(value: .length(200)), intensityCurve: .easeIn, maxIntensity: 1.0)
        blur = Configuration.Blur(maxRadius: 50, top: fn_1cdf46e40(0), left: fn_1ce195ff8(leftFlag, o.field48), bottom: edge, right: fn_1ce195ff8(rightFlag, o.field48))
        let leftInset: CGFloat = region.minX > 0 ? o.field48 : 0
        let rightInset: CGFloat = region.maxX < width ? o.field48 : 0
        scrim = Configuration.Scrim(
            color: fn_1cdf47710(),
            intensityCurve: .easeInOut,
            top: fn_1cdf47918(),
            left: Configuration.Scrim.Edge(startInset: leftInset, length: .init(value: .length(100)), isHidden: false, usesLegibilityFilter: true),
            bottom: Configuration.Scrim.Edge(startInset: o.field56, length: .init(value: .length(100)), isHidden: false, usesLegibilityFilter: true),
            right: Configuration.Scrim.Edge(startInset: rightInset, length: .init(value: .length(100)), isHidden: false, usesLegibilityFilter: true)
        )
        replica = unread_1cdf47680()
    } else if payload.native.bitPattern == 0 {
        let r = fn_1ce09cfa4(0, width, height)
        let top = max(layout.field56 + layout.field24, 24)
        let o = fn_1ce03cc94(width + -48, r.minY - top, layout.field16)
        region = CGRect(x: (width - o.size.width) * 0.5, y: min(r.minY - o.rect.maxY, 0), width: o.size.width, height: o.size.height)
        let inset: CGFloat = region.minX > 0 ? 24 : 0
        let edge = Configuration.Blur.Edge(startInset: inset, length: .init(value: .length(96)), intensityCurve: .easeIn, maxIntensity: 1.0)
        blur = Configuration.Blur(maxRadius: 25, top: fn_1cdf46e40(0), left: edge, bottom: fn_1cdf46e40(0), right: edge)
        scrim = Configuration.Scrim(
            color: fn_1cdf47710(),
            intensityCurve: .easeInOut,
            top: fn_1cdf47918(),
            left: Configuration.Scrim.Edge(startInset: inset, length: .init(value: .length(100)), isHidden: false, usesLegibilityFilter: true),
            bottom: fn_1cdf47918(),
            right: Configuration.Scrim.Edge(startInset: inset, length: .init(value: .length(100)), isHidden: false, usesLegibilityFilter: true)
        )
        replica = Configuration.Replica(horizontal: .init(minScale: 2.5), vertical: .init(minScale: 1.0))
    } else {
        let insets = UIEdgeInsets(
            top: layout.field24,
            left: isLeftToRight ? layout.field32 : layout.field48,
            bottom: layout.field40,
            right: isLeftToRight ? layout.field48 : layout.field32
        )
        let inner = fn_1cdeac8ec(bounds, insets)
        let p = fn_1cdf82c5c(
            true,
            inner,
            (layout.field56, layout.field64, layout.field72, layout.field80),
            (layout.field24, layout.field32, layout.field40, layout.field48)
        ).0
        var q = p
        if !isLeftToRight {
            q = CGRect(x: bounds.maxX - p.maxX, y: p.minY, width: p.width, height: p.height)
        }
        let o = fn_1ce03cc94(q.width, q.height, layout.field16)
        region = CGRect(x: q.midX - o.rect.midX, y: q.midY - o.rect.midY, width: o.size.width, height: o.size.height)
        let edge1 = Configuration.Blur.Edge(startInset: o.field48, length: .init(value: .length((width - p.maxX) / 3)), intensityCurve: .easeIn, maxIntensity: 1.0)
        let edge2 = Configuration.Blur.Edge(startInset: 20, length: .init(value: .toEdge), intensityCurve: .easeIn, maxIntensity: 1.0)
        blur = Configuration.Blur(
            maxRadius: 25,
            top: region.minY > 0 ? edge2 : fn_1cdf46e40(0),
            left: region.minX > 0 ? edge1 : fn_1cdf46e40(0),
            bottom: region.maxY < height ? edge2 : fn_1cdf46e40(0),
            right: region.maxX < width ? edge1 : fn_1cdf46e40(0)
        )
        let scrimInset = o.field48 + 50
        let scrimEdge = Configuration.Scrim.Edge(startInset: scrimInset, length: .init(value: .length(150)), isHidden: false, usesLegibilityFilter: true)
        scrim = Configuration.Scrim(
            color: Color.black.opacity(0.3),
            intensityCurve: .easeInOut,
            top: fn_1cdf47918(),
            left: region.minX > 0 ? scrimEdge : fn_1cdf47918(),
            bottom: fn_1cdf47918(),
            right: region.maxX < width ? scrimEdge : fn_1cdf47918()
        )
        replica = unread_1cdf47680()
    }
    return fn_1ce1940ac_Result(
        layoutRegion: region,
        effectConfiguration: Configuration(blur: blur, scrim: scrim, replica: replica),
        flag: false
    )
}
//     AnimatableArtworkBackground(image: image, layoutRegion: r.<rect>, effectConfiguration: r.<+0x24>)   // 0x1ce119908
//       .overlay(alignment: .center) {                                        // 0x1ce118a84
// 0x1ce20ce18
// 0x1ce20ce58
// 0x1ce24716c
// 0x1ce23e0cc
// 0x1ce238b84
// 0x1ce2437a4
// 0x1ce09cab8
func fn_1ce09cab8<Input>(_ input: Input) -> some View {
    _CALayerView(type: fn_1ce09ce48()) { layer in
        fn_1ce09d75c(layer, (unread_1ce09cab8_field0(input), unread_1ce09cab8_field8(input), unread_1ce09cab8_field16(input), unread_1ce09cab8_field24(input), unread_1ce09cab8_field25(input)))
    }
}
// UNREAD 0x1ce09cab8
func unread_1ce09cab8_field0<Input>(_ input: Input) -> Any { fatalError("UNREAD 0x1ce09cab8") }
// UNREAD 0x1ce09cab8
func unread_1ce09cab8_field8<Input>(_ input: Input) -> UInt8 { fatalError("UNREAD 0x1ce09cab8") }
// UNREAD 0x1ce09cab8
func unread_1ce09cab8_field16<Input>(_ input: Input) -> Any { fatalError("UNREAD 0x1ce09cab8") }
// UNREAD 0x1ce09cab8
func unread_1ce09cab8_field24<Input>(_ input: Input) -> UInt8 { fatalError("UNREAD 0x1ce09cab8") }
// UNREAD 0x1ce09cab8
func unread_1ce09cab8_field25<Input>(_ input: Input) -> UInt8 { fatalError("UNREAD 0x1ce09cab8") }
// 0x1ce09ce48
func fn_1ce09ce48() -> CALayer.Type {
    NSClassFromString("_TtCV11MediaCoreUI33NowPlayingArtworkBackgroundEffect11EffectLayer") as! CALayer.Type
}
// 0x1ce09d75c
func fn_1ce09d75c(_ layer: CALayer, _ fields: (Any, UInt8, Any, UInt8, UInt8)) {
    fn_1ce09b73c(layer, (fields.0, fields.1), (fields.2, fields.3), fields.4)
}
// 0x1ce09b73c
func fn_1ce09b73c(_ layer: CALayer, _ first: (Any, Any), _ second: (Any, Any), _ flag: UInt8) {
    let firstFlag = unread_1cdedae08(first.0, first.1)
    unread_1ce09b73c_setFirstFlag(layer, firstFlag)
    fn_1ce09b7f0(layer)
    let secondFlag = unread_1cdedae08(second.0, second.1)
    unread_1ce09b73c_setSecondFlag(layer, secondFlag)
    fn_1ce09b7f0(layer)
    let oldFlag = unread_1ce09b73c_flag(layer)
    unread_1ce09b73c_setFlag(layer, flag)
    if oldFlag != flag {
        fn_1ce09b7f0(layer)
        layer.setNeedsLayout()
    }
}
// UNREAD 0x1cdedae08
func unread_1cdedae08(_ a: Any, _ b: Any) -> Bool { fatalError("UNREAD 0x1cdedae08") }
// 0x1ce09b7f0
func fn_1ce09b7f0(_ layer: CALayer) {
    fn_1ce09b5ec(layer, unread_1ce205930_keyPath(), unread_1ce09b73c_firstFlag(layer), fn_1ce09ce6c)
    fn_1ce09b5ec(layer, unread_1ce205950_keyPath(), unread_1ce09b73c_secondFlag(layer), fn_1ce09ce90)
    if let target = unread_1ce09b7f0_target(layer) {
        let newFlag = unread_1ce09b73c_flag(layer)
        let oldFlag = unread_1ce09b7f0_targetFlag(target)
        unread_1ce09b7f0_setTargetFlag(target, newFlag)
        if oldFlag != newFlag {
            unread_1ce09b7f0_setNeedsLayout(target)
        }
    }
}
// 0x1ce09b5ec
func fn_1ce09b5ec(_ layer: CALayer, _ keyPath: Any, _ flag: Bool, _ makeLayer: (Int) -> AnyClass) {
    if flag {
        if unread_1ce09b5ec_getAt(keyPath, layer) == nil {
            let created = unread_1ce09b5ec_create(makeLayer)
            unread_1ce09b5ec_setAt(keyPath, layer, created)
            layer.addSublayer(created)
            layer.setNeedsLayout()
        }
    } else if let sublayer = unread_1ce09b5ec_readAt(keyPath, layer) {
        sublayer.removeFromSuperlayer()
        unread_1ce09b5ec_clearAt(keyPath, layer)
    }
}
// UNREAD 0x1ce205930
func unread_1ce205930_keyPath() -> Any { fatalError("UNREAD 0x1ce205930") }
// UNREAD 0x1ce205950
func unread_1ce205950_keyPath() -> Any { fatalError("UNREAD 0x1ce205950") }
// 0x1ce09ce6c
func fn_1ce09ce6c(_ _: Int) -> AnyClass { unread_1ce09ce6c_class() }
// UNREAD 0x1ce09ce6c
func unread_1ce09ce6c_class() -> AnyClass { fatalError("UNREAD 0x1ce09ce6c") }
// 0x1ce09ce90
func fn_1ce09ce90(_ _: Int) -> AnyClass { unread_1ce09ce90_class() }
// UNREAD 0x1ce09ce90
func unread_1ce09ce90_class() -> AnyClass { fatalError("UNREAD 0x1ce09ce90") }
// UNREAD 0x1ce09b73c
func unread_1ce09b73c_firstFlag(_ layer: CALayer) -> Bool { fatalError("UNREAD 0x1ce09b73c") }
// UNREAD 0x1ce09b73c
func unread_1ce09b73c_secondFlag(_ layer: CALayer) -> Bool { fatalError("UNREAD 0x1ce09b73c") }
// UNREAD 0x1ce09b7f0
func unread_1ce09b7f0_target(_ layer: CALayer) -> AnyObject? { fatalError("UNREAD 0x1ce09b7f0") }
// UNREAD 0x1ce09b7f0
func unread_1ce09b7f0_targetFlag(_ target: AnyObject) -> UInt8 { fatalError("UNREAD 0x1ce09b7f0") }
// UNREAD 0x1ce09b7f0
func unread_1ce09b7f0_setTargetFlag(_ target: AnyObject, _ value: UInt8) { fatalError("UNREAD 0x1ce09b7f0") }
// UNREAD 0x1ce09b7f0
func unread_1ce09b7f0_setNeedsLayout(_ target: AnyObject) { fatalError("UNREAD 0x1ce09b7f0") }
// UNREAD 0x1ce09b5ec
func unread_1ce09b5ec_getAt(_ keyPath: Any, _ layer: CALayer) -> AnyObject? { fatalError("UNREAD 0x1ce09b5ec") }
// UNREAD 0x1ce09b5ec
func unread_1ce09b5ec_readAt(_ keyPath: Any, _ layer: CALayer) -> CALayer? { fatalError("UNREAD 0x1ce09b5ec") }
// UNREAD 0x1ce09b5ec
func unread_1ce09b5ec_create(_ makeLayer: (Int) -> AnyClass) -> CALayer { fatalError("UNREAD 0x1ce09b5ec") }
// UNREAD 0x1ce09b5ec
func unread_1ce09b5ec_setAt(_ keyPath: Any, _ layer: CALayer, _ value: CALayer) { fatalError("UNREAD 0x1ce09b5ec") }
// UNREAD 0x1ce09b5ec
func unread_1ce09b5ec_clearAt(_ keyPath: Any, _ layer: CALayer) { fatalError("UNREAD 0x1ce09b5ec") }
// UNREAD 0x1ce09b73c
func unread_1ce09b73c_setFirstFlag(_ layer: CALayer, _ value: Bool) { fatalError("UNREAD 0x1ce09b73c") }
// UNREAD 0x1ce09b73c
func unread_1ce09b73c_setSecondFlag(_ layer: CALayer, _ value: Bool) { fatalError("UNREAD 0x1ce09b73c") }
// UNREAD 0x1ce09b73c
func unread_1ce09b73c_flag(_ layer: CALayer) -> UInt8 { fatalError("UNREAD 0x1ce09b73c") }
// UNREAD 0x1ce09b73c
func unread_1ce09b73c_setFlag(_ layer: CALayer, _ value: UInt8) { fatalError("UNREAD 0x1ce09b73c") }
func fn_1ce1d6af8(_ image: UIImage?) {  // 0x1ce1d6af8
    unread_1ce1d6af8_store(image)  // 0x1e6369298
    fn_1ce1d6bd8(nil)  // 0x1ce1d6bd8
    if let image {
        let layer = CALayer()
        layer.isOpaque = true
        layer.drawsAsynchronously = true
        layer.contents = image.cgImage
        fn_1ce1d6bd8(layer)  // 0x1ce1d6bd8
    }
}
func unread_1ce1d6af8_store(_ image: UIImage?) { fatalError("UNREAD 0x1ce1d6af8 field store") }
func fn_1ce1d6bd8(_ layer: CALayer?) {  // 0x1ce1d6bd8
    unread_1ce1d6bd8_store(layer)  // 0x1e63692a0
    layer?.removeFromSuperlayer()
    if let layer { unread_1ce1d6bd8_owner().addSublayer(layer) }  // 0x1ce1d6c30
}
func unread_1ce1d6bd8_store(_ layer: CALayer?) { fatalError("UNREAD 0x1ce1d6bd8 field store") }
func unread_1ce1d6bd8_owner() -> CALayer { fatalError("UNREAD 0x1ce1d6bd8 owner") }
// 0x1cdece110

// 0x1ce243c00
// 0x1ce0a93e4
// 0x1cdee9044
// 0x1ce2439b8
// 0x1cded78ac, 0x1cdebce64
// 0x1cdebd144
// 0x1ce0a9b10
// 0x1ce0a9b10, 0x1cdebd2d0, 0x1ce0ae268
// 0x1cdebd454, 0x1ce0a9c40
// 0x1ce0a9e48
// 0x1ce0a9ed0
// 0x1e6378598, 0x1ce0a9144
// 0x1cdebd534, 0x1ce0a9fec
// 0x1ce0aa1f4, 0x1ce0aa2e4, 0x1ce0aa2f0
// 0x1ce0aa230
// 0x1ce0aa2cc
// 0x1ce0aa2dc, 0x1ce0aa2f8
//             cornerStyle = cornerStyle(for: old, layout: layout)          // 0x1ce0aa32c
// 0x1ce0aa54c
// 0x1ce0addf8, 0x1ce0aaae8
//             cornerStyle = cornerStyle(for: new, layout: layout)          // 0x1ce0aa5c8
// 0x1cdebd68c, 0x1ce0aa650
// 0x1ce0aa6ec, 0x1ce0aa80c
// 0x1ce0aa824
// 0x1ce0aa83c, 0x1ce0aa86c, 0x1ce0aa894
// 0x1e6378598
// 0x4024000000000000, 0x1e01083c0
// 0x1ce0aaae8
// 0x1ce1eb5c8
// 0x3c088889, 0x1cdfb49a8
// 0x00290002, 0x1ce0aadc4, 0x1ce0aadc8
// 0x1ce0aae14, 0x1ce0adfd8, 0x1ce0ab000
// 0x1e6378598
// 0x1ce0aae60, 0x1ce0aaecc
// 0x1ce0a9860
// 0x1ce0a98f4
// 0x1ce0a98f8, 0x1ce0a997c
// 0x1ce0a9984, 0x1ce0a998c
// 0x1ce0a9144
// 0x4024000000000000, 0x1e01083c0, 0x1ce0a9994
// 0x1ce0a907c
// 0x1ce0a9894
// 0x401a000000000000, 0x1e01083b0
// 0x1ce0a99ec
// 0x1ce23fdb8

#if MCUI_NEEDS_MCUI && MCUI_APPLE_INTERNAL
extension UITraitCollection {
    // UNREAD 0x1ce0a907c
    var displayCornerRadius: CGFloat { fatalError("UNREAD 0x1ce0a907c") }
}
extension MCUI {
    struct ArtworkCornerModifier: ViewModifier {
        let isVideo: Bool
        @Environment(\.mcuiActiveArtworkPlacement) var activeArtworkPlacement
        @Environment(\.mcuiDeviceMetrics.layout) var layout
        @Environment(NPVM.Artwork.DefaultArtwork.self) var defaultArtwork
        @Environment(NPVM.Presentation.self) var presentation
        @EnvironmentObject var lifecycle: NPVM.Lifecycle
        @LazyState var cornerStyle = ArtworkCornerStyle(radius: 0, style: .circular)     // 0x1ce0a9794

        func body(content: Content) -> some View {   // 0x1cded78ac, 0x1cdebce64
            content
                .environment(\.artworkCornerStyle, cornerStyle)   // 0x1cdebd144
                .onAppear { cornerStyle = cornerStyle(for: activeArtworkPlacement, layout: layout) }   // 0x1ce0a9b10
                .onChange(of: layout, initial: true) { cornerStyle = cornerStyle(for: activeArtworkPlacement, layout: layout) }   // 0x1cdebd2d0
                .onChange(of: lifecycle.transitionPhase, initial: false) {   // 0x1cdebd454, 0x1ce0a9c40
                    if activeArtworkPlacement == .background,   // 0x1ce0a9e48
                       Self.isMidTransition(lifecycle.transitionPhase) {   // 0x1ce0a9ed0
                        cornerStyle = ArtworkCornerStyle(radius: 0, style: .circular)   // 0x1e6378598
                    }
                }
                .onChange(of: activeArtworkPlacement, initial: false) { old, new in   // 0x1cdebd534, 0x1ce0a9fec
                    let deferred: Bool
                    if old == .miniPlayer || new == .miniPlayer {   // 0x1ce0aa1f4, 0x1ce0aa2e4
                        deferred = (layout == .compact || layout == .compactLandscape || layout == nil)   // 0x1ce0aa230
                                   && presentation.isMiniPlayerInstalled   // 0x1ce0aa2cc
                    } else {
                        deferred = old == .background || new == .background   // 0x1ce0aa2dc, 0x1ce0aa2f8
                    }
                    if deferred {
                        cornerStyle = cornerStyle(for: old, layout: layout)              // 0x1ce0aa32c
                        DispatchQueue.main.async { animateCornerStyle(to: new) }   // 0x1ce0aa54c, 0x1ce0addf8, 0x1ce0aaae8
                    } else {
                        cornerStyle = cornerStyle(for: new, layout: layout)              // 0x1ce0aa5c8
                    }
                }
                .onChange(of: defaultArtwork.isExpanded, initial: false) {   // 0x1cdebd68c, 0x1ce0aa650
                    guard isVideo, activeArtworkPlacement == .default,   // 0x1ce0aa6ec, 0x1ce0aa80c
                          layout == .compact || layout == .regular else { return }   // 0x1ce0aa824
                    withAnimation(.default) {   // 0x1ce0aa83c, 0x1ce0aa86c, 0x1ce0aa894
                        cornerStyle = defaultArtwork.isExpanded
                            ? ArtworkCornerStyle(radius: 0, style: .circular)   // 0x1e6378598
                            : ArtworkCornerStyle(radius: 10, style: .circular)   // 0x4024000000000000, 0x1e01083c0
                    }
                }
        }

        private static let cornerAnimationFrameInterval = Double(Float(bitPattern: 0x3c088889) / UIAnimationDragCoefficient())   // 0x1cdfb49a8

        func animateCornerStyle(to placement: ArtworkPlacement) {                        // 0x1ce0aaae8
            let parameters = _UIPresentationControllerDefaultVisualStyleProvider.sharedInstance().defaultSheetMetrics()
                .transitionSpringParametersHighSpeed(false)                              // 0x1ce0aac4c..0x1ce0aac84
            var transaction = Transaction(animation: .spring(response: parameters._response * 0.8,
                                                              dampingFraction: parameters._dampingRatio,
                                                              blendDuration: 0))         // 0x1ce0aac98..0x1ce0aacc8
            transaction.animationFrameInterval = Self.cornerAnimationFrameInterval        // 0x1ce0aadbc
            unread_1ce0aadc4(&transaction)   // UNREAD 0x1ce0aadc4
            transaction.addAnimationCompletion(criteria: .logicallyComplete) {   // 0x1ce0aae14, 0x1ce0ab000
                if placement == .background, Self.isMidTransition(lifecycle.transitionPhase) {
                    cornerStyle = ArtworkCornerStyle(radius: 0, style: .circular)
                }
            }
            withTransaction(transaction) {   // 0x1ce0aae60, 0x1ce0aaecc
                cornerStyle = cornerStyle(for: placement, layout: layout)
            }
        }

        static func isMidTransition(_ p: NPVM.LifecycleTransitionPhase) -> Bool {   // 0x1ce0a9ed0
            p == .expandingAfterCancelledDismissal || p == .expanded || p == .dismissingInteractively
        }

        // 0x1ce0a9860
        func cornerStyle(for placement: ArtworkPlacement, layout: DeviceMetricsLayout?) -> ArtworkCornerStyle {
            switch placement {
            case .default:   // 0x1ce0a98f4
                if isVideo, defaultArtwork.isExpanded,   // 0x1ce0a98f8, 0x1ce0a997c
                   layout == .compact || layout == .regular {   // 0x1ce0a9984, 0x1ce0a998c
                    return ArtworkCornerStyle(radius: 0, style: .circular)   // 0x1ce0a9144
                }
                return ArtworkCornerStyle(radius: 10, style: .circular)   // 0x4024000000000000, 0x1e01083c0, 0x1ce0a9994
            case .background:   // 0x1ce0a907c
                return ArtworkCornerStyle(radius: UITraitCollection.current.displayCornerRadius, style: .continuous)
            case .header, .metadata:   // 0x1ce0a9894
                return ArtworkCornerStyle(radius: 6.5, style: .continuous)   // 0x401a000000000000, 0x1e01083b0
            case .miniPlayer:   // 0x1ce0a99ec
                return ArtworkCornerStyle(radius: layout == .compact ? 5 : 7, style: .continuous)
            }
        }
    }
}
#endif

#if MCUI_NEEDS_MCUI && MCUI_APPLE_INTERNAL
extension MCUI {
    struct ArtworkStyleModifier: ViewModifier {
        @Environment(\.mcuiActiveArtworkPlacement) var activeArtworkPlacement
        @Environment(\.mcuiDeviceMetrics) var deviceMetrics
        @Environment(NPVM.Presentation.self) var presentation
        @Environment(NPVM.Artwork.MiniPlayerAppearance.self) var miniPlayerAppearance
        @Environment(\.pixelLength) var pixelLength
        @Environment(NPVM.Artwork.DefaultArtwork.self) var defaultArtwork

        func body(content: Content) -> some View {   // 0x1cdee2c54, 0x1cdeddf80
            content
                .modifier(AppliedArtworkStyle(
                    innerStrokeStyle: StrokeStyle(isArtworkFloating: isArtworkFloating,  // 0x1cdec03a4
                                                  playerStyle: presentation.playerStyle),   // 0x1cdede130
                    innerStrokeWidth: innerStrokeWidth,                                   // 0x1cdede154..0x1cdede180
                    shadow: shadow))                                                      // 0x1cdedf1e0
                .animation(.default, value: defaultArtwork.isExpanded)   // 0x1cdede2e0, 0x1cdede360
        }

        var innerStrokeWidth: CGFloat {
            switch activeArtworkPlacement {
            case .default: return pixelLength   // 0x1cdee2a98
            case .background, .metadata: return 0
            case .header, .miniPlayer: return 0.5
            }
        }

        // 0x1cdec03a4
        var isArtworkFloating: Bool {
            miniPlayerAppearance.isFloating && presentation.playerStyle == .mini && presentation.isEnabled
        }

        // 0x1cdedf1e0, 0x1e63784a8, 0x1e6378570
        var shadow: ArtworkShadow {
            switch activeArtworkPlacement {
            case .default:
                if deviceMetrics.sizeClass == .class1 {   // 0x1cdedf4c0
                    return defaultArtwork.isExpanded ? .defaultClass1Expanded : .defaultClass1
                } else {
                    return defaultArtwork.isExpanded ? .defaultOtherExpanded : .defaultOther
                }
            case .header: return .header
            case .miniPlayer: return isArtworkFloating ? .miniPlayerFloating : .none
            case .background, .metadata: return .none
            }
        }

        // 0x1ce243a04, 0x1ce0ac3a8, 0x1ce0abc20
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

        // 0x1ce243b60, 0x1ce0ac660, 0x1ce0ac3ac
        struct StrokeStyle: ShapeStyle {
            let isArtworkFloating: Bool   // 0x1ce0ac4c4
            let playerStyle: NPVM.PlayerStyle
            func resolve(in environment: EnvironmentValues) -> AnyShapeStyle {
                if isArtworkFloating {
                    return AnyShapeStyle(Color.white.opacity(0.2).blendMode(.plusLighter))   // 0x1ce1eccd8
                } else if environment.colorScheme == .dark && playerStyle == .mini {   // 0x1ce0ac5b4, 0x1ce0ac5ec
                    return AnyShapeStyle(Color.white.opacity(0.12))                       // 0x1ce1f8fa0
                } else {
                    return AnyShapeStyle(Color.black.opacity(0.08))                       // 0x1ce1f9190
                }
            }
        }
    }

    // 0x1ce23f72c, 0x1ce014dfc, 0x1ce014be0
    struct MiniPlayerArtworkOpacityAnimation: ViewModifier {
        let playerStyle: NPVM.PlayerStyle
        let presentationStyle: NPVM.PresentationStyle
        @Environment(\.mcuiDisplayedArtworkTreatment) var artworkTreatment

        func body(content: Content) -> some View {
            let parameters = _UIPresentationControllerDefaultVisualStyleProvider.sharedInstance().defaultSheetMetrics()
                .transitionSpringParametersHighSpeed(false)                              // 0x1ce014c60..0x1ce014c98
            let response = parameters._response
            let duration = response * 0.43   // 0x1ce014cc4, 0x1ce1fc0c8
            let delay: Double
            if let video = artworkTreatment as? NPVM.NowPlayingMPCVideoOutputArtworkTreatment,
               video.videoOffTreatment == nil {   // 0x1ce014d04, 0x1ce014d24, 0x1cdfcc72c
                delay = 0
            } else {
                delay = response - duration                                              // 0x1ce014d28
            }
            return content.animation(presentationStyle == .morphWithArtworkTranslation
                ? .easeInOut(duration: duration).delay(playerStyle == .mini ? delay : 0)
                : nil, value: playerStyle == .mini)                                       // 0x1ce014d2c..0x1ce014df8
        }
    }

    // 0x1ce185cf8, 0x1ce185b94
    struct NowPlayingExpansionGlyph: View {
        @Environment(NPVM.Presentation.self) var presentation
        var body: some View {
            Image(_internalSystemName: presentation.overrideIcon ?? "arrow.down.backward.and.arrow.up.forward") // 0x1ce185c38..0x1ce185c6c
                .animation(nil, value: presentation.overrideIcon ?? "arrow.down.backward.and.arrow.up.forward") // 0x1ce185cb4..0x1ce185cd4
        }
    }

    // 0x1ce243b44, 0x1ce0abae4
    struct ArtworkMacHoverEffect: ViewModifier {
        @Environment(NPVM.Artwork.MiniPlayerAppearance.self) var artworkAppearance
        @Environment(NPVM.Presentation.self) var presentation
        func body(content: Content) -> some View {
            content.animation(.interpolatingSpring(mass: 1, stiffness: 350, damping: 40)) { c in   // 0x1cdfb492c
                c.overlay(alignment: .center) {                                          // 0x1ce0ab75c
                    if artworkAppearance.showsExpansionIndicator   // 0x1ce0ab934
                        && presentation.playerStyle == .mini   // 0x1ce0ab9c8
                        && presentation.isEnabled {   // 0x1ce0aba0c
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

// 0x1ce23f68c, 0x1ce014b50, 0x1ce013160
// 0x1ce2258f9
// 0x1cdeea158
#if MCUI_NEEDS_MCUI
// UNREAD 0x1ce0143f0
func unread_1ce0143dc_log() { fatalError("UNREAD 0x1ce0143f0") }
// 0x1cdfff504
func fn_1cdfff504<Value>(_ value: Value, _ isInstalled: Bool) -> Value {
    MCUI.fn_1cdeb3038(value, isInstalled, "HostedContent")
}
// UNREAD 0x1ce014454
func unread_1ce014454_value() -> MCUI.NPVM.HostedContent { fatalError("UNREAD 0x1ce014454") }
// UNREAD 0x1ce014454
func unread_1ce014454_isInstalled() -> Bool { fatalError("UNREAD 0x1ce014454") }
extension MCUI {
    struct PrimaryArtworkView<A: NowPlayingController>: View {
        let artworkTreatment: any NPVM.NowPlayingArtworkTreatment   // 0x1cdece5d8
        let layout: DeviceMetricsLayout
        let playerStyle: NPVM.PlayerStyle
        let presentationStyle: NPVM.PresentationStyle
        @RootController<A> var controller   // 0x1cdebdf88
        @Environment(NPVM.HostedContent.self) var hostedContent

        var body: some View {                                                            // 0x1ce013160
            Color.clear                                                                  // 0x1ce013688
                .overlay(alignment: .center) {   // 0x1ce0136f0, 0x1ce0166b4, 0x1ce01399c
                    if let lookup = (artworkTreatment as? any NPVM.NowPlayingLookupArtworkTreatment)?.primaryArtwork,   // 0x1cdeed468..0x1ce013e6c
                       let view = controller.viewProvider.view(for: lookup) {   // UNREAD 0x1cded78c8, 0x1cdeebf70, 0x1cdeea158
                        view
                            .aspectRatio(MCUI.primaryArtworkAspectRatio(artworkTreatment), contentMode: .fit)   // 0x1ce013f7c
                            .modifier(ArtworkStyleModifier())   // 0x1cdec13f8
                            .onTapGesture(count: 1) {   // 0x1ce01408c, 0x1ce016714, 0x1ce01420c
                                guard layout != .regularExtended else { return }   // 0x1ce0142ac
                                if hostedContent.displayedContent != nil {   // 0x1ce1fd758, 0x1ce014344
                                    unread_1ce0143dc_log()                  // 0x1ce0143dc
                                    // 0x1ce014430
                                    fn_1cdfff504(unread_1ce014454_value(), unread_1ce014454_isInstalled()).select(content: nil, reason: NPVM.HostedContentSelectionReason.explicit, flag: true)   // 0x1ce014454, 0x1cdff8f38, 0x1ce01446c
                                }
                            }
                            .modifier(AutomationModifier(identifier: "artwork", attributes: []))   // 0x1cdee9428, 0x1ce0140e0
                            .modifier(ArtworkCornerModifier(isVideo: false))   // 0x1cdee9044, 0x1ce014168
                    }   // 0x1ce0141a0
                }
                .opacity(MCUI.miniPlayerStillArtwork(artworkTreatment) == nil ? 1 : (playerStyle == .mini ? 0 : 1))   // 0x1ce013708..0x1ce013824
                .overlay(alignment: .center) {   // 0x1ce0138e0, 0x1ce0166c0, 0x1ce0144b0
                    if let still = MCUI.miniPlayerStillArtwork(artworkTreatment),        // 0x1ce014814
                       let view = controller.viewProvider.view(for: still) {                   // 0x1cded78c8, 0x1cdeebf70
                        view
                            .aspectRatio(MCUI.miniPlayerStillAspectRatio(artworkTreatment), contentMode: .fit)   // 0x1ce014984
                            .modifier(ArtworkStyleModifier())                            // 0x1cdec13f8
                            .opacity(playerStyle == .mini ? 1 : 0)   // 0x1ce014a14, 0x1ce014a24
                            .modifier(ArtworkCornerModifier(isVideo: false))   // 0x1cdee9044, 0x1ce014aac
                    }   // 0x1ce014ae0
                }
                .modifier(MiniPlayerArtworkOpacityAnimation(playerStyle: playerStyle,
                                                           presentationStyle: presentationStyle))   // 0x1ce013954, 0x1ce011770
        }
    }
}
#endif

// 0x1ce23f68c, 0x1ce014b50, 0x1ce013160
// 0x1ce01023c
// 0x1cdece5d8
// 0x1cdebdf88
// 0x1ce013160, 0x1ce2258f9
//   Color.clear                                                          // 0x1ce013688
// 0x1ce0136f0, 0x1ce0166b4, 0x1ce01399c
// 0x1cdeed468, 0x1cdeed538
// 0x1ce013e6c
// 0x1cded78c8
// 0x1cdeebf70, 0x1cdeea158
// 0x1cdec22d0, 0x1cdee9a88
//               //   else <empty branch>                                   // 0x1cdeea1d0
// 0x1ce013f7c
// 0x1cdec13f8
// 0x1ce01408c, 0x1ce016714, 0x1ce01420c
// 0x1ce0142ac
// 0x1ce1fd758, 0x1ce014344
// 0x1ce0143dc
// 0x1cdff8f38, 0x1ce01446c
// 0x1cdee9428
// 0x006b726f77747261, 0x1ce0140e0
// 0x1cdee9044, 0x1ce014168
// 0x1ce0141a0
//     .opacity(miniPlayerStillArtwork(artworkTreatment) == nil ? 1 : (playerStyle == .mini ? 0 : 1))  // 0x1ce013708..0x1ce013824
// 0x1ce0138e0, 0x1ce0166c0, 0x1ce0144b0
// 0x1ce014814, 0x1ce01481c
// UNREAD 0x1cded78c8, 0x1cdeebf70
// 0x1ce014984
//               .modifier(ArtworkStyleModifier())                        // 0x1cdec13f8
// 0x1ce014a14, 0x1ce014a24
// 0x1cdee9044, 0x1ce014aac
// 0x1ce014ae0
// 0x1ce011770
// 0x1ce013904
// 0x1cdee96e0
// 0x1cdee97a4
// 0x1ce1f68b0
// 0x1ce012d8c
//   if let v = t as? NowPlayingMPCVideoOutputArtworkTreatment, v.videoOffTreatment == nil {   // 0x1ce012e54, 0x1cdfcc72c
// 0x1cdec2b70
//   guard let mini = (t as? any NowPlayingLookupArtworkTreatment)?.miniPlayerArtwork else { return nil }  // 0x1ce012ef0
// 0x1ce012f20, 0x1ce013104
// 0x1cdede3d8
// 0x1cdede4a0
// 0x1cdede4d0, 0x1cdede6b0
// 0x1ce23ced8
// 0x1cdfcc72c
// 0x1ce23ce70
// 0x1ee6a37d8
// 0x1cdeedaf0
// 0x1cdee9320
// 0x1cdfcc194
// 0x1cdfcc1f0
// 0x1cdeb03b8, 0x1cdeb05a8
// 0x1ce2439e8
// 0x1cdee2c54, 0x1cdeddf80
//         innerStrokeStyle: StrokeStyle(isArtworkFloating: isArtworkFloating,      // 0x1cdec03a4
// 0x1cdede130
//         innerStrokeWidth: { switch activeArtworkPlacement {                       // 0x1cdede154..0x1cdede180
// 0x1cdee2a98
//         shadow: shadow))                                                          // 0x1cdedf1e0
// 0x1cdede2e0, 0x1cdede360
// 0x1cdec03a4, 0x1cdec0444
// 0x1cdec04d0
// 0x1cdec053c
// 0x1cdedf1e0, 0x1ce243a40
// 0x1cdedf4c0
// 0x1e6378520, 0x1e63784f8
// 0x1e63784d0, 0x1e63784a8
//     case .header: (.black, 0.3, 8, 0, 2)                                         // 0x1e6378570
//     case .miniPlayer: isArtworkFloating ? (.black, 0.5, 4, 0, 4) : .none          // 0x1e6378548
// 0x1e79268a8
// 0x1ce205e40, 0x1ce205ee0
// 0x1ce243a04
// 0x1ce0ac3a8, 0x1ce0abc20
// 0x1ce243ad0
// 0x1ce0a8e64, 0x1ce0a8a74, 0x1ce0a8be8, 0x1ce0a8dc0
// 0x1ce0a8e08, 0x1ce0a8e18
// 0x1ce243b44
// 0x1ce0abae4
// 0x1cdfb492c
//       c.overlay(alignment: .center) {                                         // 0x1ce0ab75c
// 0x1ce0ab934
// 0x1ce0ab9c8
// 0x1ce0aba0c
//               Color.black.opacity(0.25)                                        // 0x1ce0aba24
// 0x1ce0aba44
// 0x1ce0aba50
//                   .foregroundStyle(.white)                                     // 0x1ce0aba7c
// 0x1ce243b60
// 0x1ce0ac660, 0x1ce0ac3ac
// 0x1ce0ac4c4
// 0x1ce1eccd8
// 0x1ce0ac5b4, 0x1ce0ac5ec
//         AnyShapeStyle(Color.white.opacity(0.12))                              // 0x1ce1f8fa0
//         AnyShapeStyle(Color.black.opacity(0.08))                              // 0x1ce1f9190
// 0x1ce243a88
// 0x1ce0ab624, 0x1ce0ab214
// 0x1ce0ab360, 0x1ce0ab3a0
// 0x1ce0ab488
// 0x1ce0ab4c0
//                         x: shadow.xOffset, y: shadow.yOffset)                     // 0x1ce0ab4d0..0x1ce0ab508
//                 .transition(AnyTransition(.identity))                             // 0x1ce0ab510, 0x1ce0ab574
// 0x1ce243b14
// 0x1ce0a91dc
// 0x1ce24a858
// 0x1ce17c700, 0x1ce17c5c4
// 0x1ce0ae700, 0x1ce0aeb40
// 0x1ce0ae860
// 0x1ce0aeb40

// 0x1cdebd834
@discardableResult
func fn_1cdebd834(_ owner: Any, _ result: Any, _ objectA: Any) -> Any {  // 0x1cdebd834
    // 0x1cdeb0b54
    let valueType = unread_1cdebd834_valueType(result, objectA)
    // 0x1cdebd878
    unread_1cdebd834_destroy(owner, valueType)
    return owner  // 0x1cdebd87c
}
func unread_1cdebd834_valueType(_ a: Any, _ b: Any) -> Any { fatalError("UNREAD 0x1cdeb0b54") }
func unread_1cdebd834_destroy(_ owner: Any, _ type_: Any) { fatalError("UNREAD 0x1cdebd878") }

#if MCUI_UNREAD
// 0x1cdece3d4
func fn_1cdece3d4(_ first: Any, _ second: Any, _ supply: (Int) -> Any) -> Any {
    let object = supply(0)
    unread_1cdece3d4(object, second, first)
    return second
}

// UNREAD 0x1cdece3d4
func unread_1cdece3d4(_ object: Any, _ second: Any, _ first: Any) { fatalError("UNREAD 0x1cdece3d4") }

// 0x1ce0a93e4
func fn_1ce0a93e4(_ owner: Any, _ result: Any) {
    // 0x1cdeb0b54
    let metaA = unread_1ce0a93e4_metaA()
    let bufferA = unread_1ce0a93e4_bufferA(metaA)
    // 0x1cdeb0b54
    let metaB = unread_1ce0a93e4_metaB()
    let bufferB = unread_1ce0a93e4_bufferB(metaB)
    // 0x1cdece110
    let metaX = fn_1cdece110(0)
    let bufferC = unread_1ce0a93e4_bufferC(metaX)
    // 0x1cdeb0b54
    let metaE = unread_1ce0a93e4_metaE()
    let bufferE = unread_1ce0a93e4_bufferE(metaE)
    // 0x1cdeb0b54
    let metaF = unread_1ce0a93e4_metaF()
    if unread_1ce0a93e4_enumTag(owner, 1, metaF) == 1 {
        unread_1ce0a93e4_lazyStateInit(result, metaX, fn_1ce0a9794)
    } else {
        // 0x1cdf257ac
        if unread_1ce0a93e4_enumTag(bufferE, 1, metaF) == 1 {
            fatalError()
        }
        // 0x1d014c0f0
        let stateValue = unread_1ce0a93e4_stateValue(metaF, bufferC)
        // 0x1cdebd834
        _ = fn_1cdece3d4(stateValue, bufferB, fn_1cdece110)
        let initial = unread_1ce0a93e4_initialWord()
        unread_1ce0a93e4_witnessInit(bufferB, initial, metaB)
        let fieldOffsetA = unread_1ce0a93e4_fieldOffset(metaA)
        unread_1ce0a93e4_takeInto(bufferA, bufferB, metaB)
        unread_1ce0a93e4_zeroField(bufferA, fieldOffsetA)
        // 0x1cdeb0b54
        let metaG = unread_1ce0a93e4_metaG()
        if unread_1ce0a93e4_sizeOf(metaA) != unread_1ce0a93e4_sizeOf(metaG) {
            fatalError()
        }
        // 0x1cdf257ac
        // 0x1cdebd834
        _ = fn_1cdee9838(stateValue, fn_1cdece110)
    }
    // 0x1cdebd834
}
// 0x1cdece110
func fn_1cdece110(_ index: Int) -> Any { ArtworkCornerStyle.self }
// 0x1ce0a9794
func fn_1ce0a9794(_ result: Any) {
    unread_1ce0a9794_clearFirstWord(result)
    let objectA = fn_1cdece110(0)
    let offset = unread_1ce0a9794_offset14(objectA)
    let initial = unread_1ce0a9794_initialValue()
    unread_1ce0a9794_witnessInit(result, offset, initial, RoundedCornerStyle.self)
}
func unread_1ce0a9794_clearFirstWord(_ result: Any) { fatalError("UNREAD 0x1ce0a9794") }
func unread_1ce0a9794_offset14(_ object: Any) -> Int { fatalError("UNREAD 0x1ce0a9794") }
func unread_1ce0a9794_initialValue() -> Int32 { fatalError("UNREAD 0x1ce0a9794") }
func unread_1ce0a9794_witnessInit(_ result: Any, _ offset: Int, _ initial: Int32, _ style: Any.Type) { fatalError("UNREAD 0x1ce0a9794") }
func unread_1ce0a93e4_metaA() -> Any { fatalError("UNREAD 0x1ce0a93e4") }
func unread_1ce0a93e4_metaB() -> Any { fatalError("UNREAD 0x1ce0a93e4") }
func unread_1ce0a93e4_metaE() -> Any { fatalError("UNREAD 0x1ce0a93e4") }
func unread_1ce0a93e4_metaF() -> Any { fatalError("UNREAD 0x1ce0a93e4") }
func unread_1ce0a93e4_metaG() -> Any { fatalError("UNREAD 0x1ce0a93e4") }
func unread_1ce0a93e4_bufferA(_ meta: Any) -> Any { fatalError("UNREAD 0x1ce0a93e4") }
func unread_1ce0a93e4_bufferB(_ meta: Any) -> Any { fatalError("UNREAD 0x1ce0a93e4") }
func unread_1ce0a93e4_bufferC(_ meta: Any) -> Any { fatalError("UNREAD 0x1ce0a93e4") }
func unread_1ce0a93e4_bufferE(_ meta: Any) -> Any { fatalError("UNREAD 0x1ce0a93e4") }
func unread_1ce0a93e4_enumTag(_ value: Any, _ emptyCases: Int, _ meta: Any) -> Int { fatalError("UNREAD 0x1ce0a93e4") }
func unread_1ce0a93e4_stateValue(_ meta: Any, _ buffer: Any) -> Any { fatalError("UNREAD 0x1d014c0f0") }
func unread_1ce0a93e4_initialWord() -> Int32 { fatalError("UNREAD 0x1ce0a93e4") }
func unread_1ce0a93e4_witnessInit(_ value: Any, _ initial: Int32, _ meta: Any) { fatalError("UNREAD 0x1ce0a93e4") }
func unread_1ce0a93e4_fieldOffset(_ meta: Any) -> Int { fatalError("UNREAD 0x1ce0a93e4") }
func unread_1ce0a93e4_takeInto(_ dest: Any, _ src: Any, _ meta: Any) { fatalError("UNREAD 0x1ce0a93e4") }
func unread_1ce0a93e4_zeroField(_ buffer: Any, _ offset: Int) { fatalError("UNREAD 0x1ce0a93e4") }
func unread_1ce0a93e4_sizeOf(_ meta: Any) -> Int { fatalError("UNREAD 0x1ce0a93e4") }
func unread_1ce0a93e4_lazyStateInit(_ out: Any, _ valueType: Any, _ thunk: (Any) -> Void) { fatalError("UNREAD 0x1ce0a93e4") }

// 0x1cdee9838
func fn_1cdee9838(_ first: Any, _ supply: (Int) -> Any) -> Any {
    let object = supply(0)
    unread_1cdee9838_slot(object, first)
    return first
}

// UNREAD 0x1cdee9838
func unread_1cdee9838_slot(_ object: Any, _ first: Any) { fatalError("UNREAD 0x1cdee9838") }

// 0x1cdeea448
func fn_1cdeea448<Value>(_ keyPaths: [AnyKeyPath]) {  // 0x1cdeea448
    for keyPath in keyPaths {
        let value: Value = unread_1cdeea448(keyPath)
        // 0x1cdeea610
        _ = unread_1d0145790(value)
        // 0x1cdebcad8
    }
}

// UNREAD 0x1cdeea448
func unread_1cdeea448<Value>(_ keyPath: AnyKeyPath) -> Value { fatalError("UNREAD 0x1cdeea448") }
// UNREAD 0x1d0145790
func unread_1d0145790<Key>(_ key: Key) -> Bool { fatalError("UNREAD 0x1d0145790") }
#endif

func unread_1ce0aadc4(_ transaction: inout Transaction) { fatalError("UNREAD 0x1ce0aadc4") }
