// 0x1ce248c80, 0x1ce249270, 0x1ce2384c0
// 0x1ce23e4c0, 0x1ce23e428, 0x1ce23e56c
// 0x1ce23c554
import SwiftUI
import QuartzCore   // 0x1ce237b00

extension MCUI {
    // 0x1ce249268
    // 0x1ce249270
    // 0x1cdf78354, 0x1cdf78380, 0x1ce140ff0
    struct MarqueeConfiguration: Equatable {
        let spacing: CGFloat
        let rate: CGFloat
        let delay: Double
        let isAnimating: Bool
        let preferredFrameRateRange: CAFrameRateRange?
        let loggingContext: String

        static func == (lhs: MarqueeConfiguration, rhs: MarqueeConfiguration) -> Bool {
            if lhs.spacing != rhs.spacing {  // 0x1ce14d11c
                return false  // 0x1ce14d15c
            }
            if lhs.rate != rhs.rate {  // 0x1ce14d12c
                return false  // 0x1ce14d15c
            }
            if lhs.delay != rhs.delay {  // 0x1ce14d13c
                return false  // 0x1ce14d15c
            }
            if lhs.isAnimating != rhs.isAnimating {  // 0x1ce14d14c
                return false  // 0x1ce14d15c
            }
            if lhs.preferredFrameRateRange != rhs.preferredFrameRateRange {  // 0x1ce14d164
                return false  // 0x1ce14d15c
            }
            return lhs.loggingContext == rhs.loggingContext  // 0x1ce14d1e8
        }
    }

    // 0x1ce248c80
    // 0x1ce249388
    // UNREAD 0x1ce249380
    // 0x1cdf7837c
    // 0x1ce141d4c, 0x1ce149b14
    struct Marquee<Content> {
        let content: Content
        var isActive: Bool
        let configuration: MarqueeConfiguration
        let legacyFeathering: CGFloat?
    }

    #if MCUI_NEEDS_MCUI
    // 0x1ce2384c0
    // 0x1cdf349a8, 0x1cdf349b8
    struct MiniPlayerNoticeView<A: NowPlayingController>: View {
        var lookupID: NowPlayingLookupID
        @Environment(NPVM.WindowProperties.self) var windowProperties
        @Environment(\.layout) var layout: DeviceMetricsLayout?
        // 0x1cdf34cd4, 0x1cdf34888
        // 0x1cdf349c4, 0x1cdf34a38, 0x1ce23e3e0
        // 0x1cdf34b18, 0x1cdf34b5c, 0x1ce23e0cc
        // 0x1ce1c7998, 0x1cdebdf88
        var body: some View {
            // 0x1cdf34928, 0x1cdf34988
            let specs = (layout == nil || layout == .compact || layout == .compactLandscape)
                ? NowPlayingMiniPlayerSpecs.compactSpecs : NowPlayingMiniPlayerSpecs.regularSpecs
            LookupView<A>(id: lookupID)                             // 0x1cdf349b8
                .padding(.leading, specs.padding.leading)           // 0x1cdf34a18
                .padding(.trailing, specs.padding.trailing)         // 0x1cdf34aa4
                .frame(width: windowProperties.miniPlayerContainerSize.width,
                       height: windowProperties.miniPlayerContainerSize.height,
                       alignment: .center)                        // 0x1cdf34bd4
        }
    }
    // 0x1ce24cd34
    // 0x1ce1c7998
    struct LookupView<A: NowPlayingController>: View {
        var id: NowPlayingLookupID
        @RootController<A> var controller
        var body: A.Lookup.Lookup? {
            let provider = controller.viewProvider                  // 0x1ce1c8478..0x1ce1c849c
            // 0x1cdeebf70, 0x1cdeea158
            guard let index = provider.ids.firstIndex(of: id) else { return nil }
            return provider.lookup.view(atIndex: index)             // 0x1cdeea200..0x1cdeea280
        }
    }

    // 0x1ce23e4c0, 0x1ce23e4a0
    struct LeadingView<A: NowPlayingController>: View {
        @RootController<A> var controller
        @Environment(\.layout) var layout: DeviceMetricsLayout?
        var body: some View {
            let specs = (layout == nil || layout == .compact || layout == .compactLandscape)
                ? NowPlayingMiniPlayerSpecs.compactSpecs : NowPlayingMiniPlayerSpecs.regularSpecs // 0x1cdff635c..0x1cdff63bc
            MiniPlayerAccessoryView<A, NowPlayingMiniPlayerAccessoryForegroundStyle.SecondaryMobile>(
                layout: controller.miniPlayerAccessoryLayout.large.leading, // 0x1cdff63d0..0x1cdff6400
                accessoryModifier: NowPlayingMiniPlayerAccessoryForegroundStyle.SecondaryMobile(),
                itemAlignment: .center, spacing: 0,
                defaultItemSize: specs.leadingAccessorySize,
                frameAlignment: .leading)                          // 0x1cdff6434..0x1cdff6484
                .font(specs.leadingAccessoryFont)                  // 0x1cdff64c8
                .accessibilitySortPriority(0)                      // 0x1cdff6554
        }
    }

    // 0x1ce23e428, 0x1ce23e408
    struct TrailingView<A: NowPlayingController>: View {
        @RootController<A> var controller
        @Environment(\.layout) var layout: DeviceMetricsLayout?
        var body: some View {
            let specs = (layout == nil || layout == .compact || layout == .compactLandscape)
                ? NowPlayingMiniPlayerSpecs.compactSpecs : NowPlayingMiniPlayerSpecs.regularSpecs // 0x1cdeb8e68..0x1cdeb8ed4
            // 0x1cdeb8ee8, 0x1cdeb8fd0
            let accessoryLayout = (layout == .compact || layout == .compactLandscape)
                ? controller.miniPlayerAccessoryLayout.standard.trailing
                : controller.miniPlayerAccessoryLayout.large.trailing
            let accessory = MiniPlayerAccessoryView<A, NowPlayingMiniPlayerAccessoryForegroundStyle.Primary>(
                layout: accessoryLayout,
                accessoryModifier: NowPlayingMiniPlayerAccessoryForegroundStyle.Primary(),
                itemAlignment: .center, spacing: specs.trailingAccessorySpacing,
                defaultItemSize: specs.trailingAccessorySize,
                frameAlignment: .trailing)                         // 0x1cdeb8fe0..0x1cdeb9044
                .font(specs.trailingAccessoryFont)                 // 0x1cdeb9074
                .imageScale(specs.trailingAccessoryScale)          // 0x1cdeb90c4
                .labelStyle(IconOnlyLabelStyle())                   // 0x1cdeb913c
            return accessory.modifier(ApplyAccessibilitySortPriority(layout: accessoryLayout)) // 0x1cdeb9198
        }

        // 0x1ce23e604
        struct ApplyAccessibilitySortPriority: ViewModifier {
            var layout: (EnvironmentValues) -> NowPlayingLayoutBuilder.Component<NowPlayingMiniPlayerAccessoryID>
            @Environment(\.self) var environment

            func body(content: Content) -> some View {
                let component = layout(fn_1cdee07b4(_environment)) // 0x1cdff6730
                let items = fn_1ce11a738(component.values) // 0x1cdff6768
                var priority: Double = 0
                for item in items {
                    // 0x1cdff67fc
                    guard case .standard(let name) = item.value else { continue }
                    if name == "Center" { // 0x1cdff6800
                        priority = 1
                        break // 0x1cdff6890
                    }
                }
                return content.accessibilitySortPriority(priority) // 0x1cdff6904
            }
        }
    }

    // 0x1ce23e56c, 0x1ce23e54c
    struct CenterAccessories<A: NowPlayingController>: View {
        @RootController<A> var controller
        @Environment(\.layout) var layout: DeviceMetricsLayout?
        var body: some View {
            let specs = (layout == nil || layout == .compact || layout == .compactLandscape)
                ? NowPlayingMiniPlayerSpecs.compactSpecs : NowPlayingMiniPlayerSpecs.regularSpecs // 0x1cdff5dd4..0x1cdff5e34
            let accessory = MiniPlayerAccessoryView<A, EmptyModifier>(
                layout: controller.miniPlayerAccessoryLayout.large.metadata.trailing, // 0x1cdff5e48..0x1cdff5e84
                accessoryModifier: EmptyModifier(), itemAlignment: .center, spacing: 0,
                defaultItemSize: specs.trailingAccessorySize,
                frameAlignment: .trailing)                         // 0x1cdff5eb8..0x1cdff5f00
                .font(specs.trailingAccessoryFont)                 // 0x1cdff5f34
            let styled = accessory.buttonStyle(NowPlayingMiniPlayerMacButtonStyle(isActive: true,
                                                              isPressed: .constant(false))) // 0x1cdff5f98..0x1cdff5fec
            return styled
                .frame(height: 1, alignment: .center)               // 0x1cdff609c
                .layoutPriority(-1)                                // 0x1cdff6108
        }
    }
    struct NowPlayingMiniPlayerMacButtonStyle: ButtonStyle { // 0x1ce24c1c8
        var isActive: Bool
        @Binding var isPressed: Bool
        @Environment(\.colorScheme) var colorScheme

        // 0x1ce1b2490
        func makeBody(configuration: Configuration) -> some View {
            let fill = (colorScheme == .light ? Color.white : Color.black).opacity(0.5) // 0x1ce1b27b8
            let spring = Animation.spring(response: 0.5, dampingFraction: 0.7, blendDuration: 0) // 0x1ce1b2804
            return ZStack(alignment: .center) {
                // 0x1ce1b2dec
                Rectangle().fill(fill).animation(spring) { MCUI.unread_1ce1b2ba0($0, configuration, self) } // 0x1ce1b28b4
                // 0x1ce1b2f38
                configuration.label.animation(spring) { MCUI.unread_1ce1b2cac($0, configuration, self) } // 0x1ce1b296c
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center) // 0x1ce1b29fc
            .onChange(of: configuration.isPressed, initial: true) { MCUI.fn_1ce1b3280() } // 0x1ce1b2b6c
        }
    }
    // UNREAD 0x1ce1b2ba0
    static func unread_1ce1b2ba0<Content: View>(_ content: Content, _ configuration: ButtonStyleConfiguration, _ style: NowPlayingMiniPlayerMacButtonStyle) -> Content { fatalError("UNREAD 0x1ce1b2ba0") }
    // UNREAD 0x1ce1b2cac
    static func unread_1ce1b2cac<Content: View>(_ content: Content, _ configuration: ButtonStyleConfiguration, _ style: NowPlayingMiniPlayerMacButtonStyle) -> Content { fatalError("UNREAD 0x1ce1b2cac") }
    // 0x1ce1b3280
    static func fn_1ce1b3280() {
        // 0x1ce1b2324
        fn_1ce1b2d8c(unread_1ce1b3280_first(), unread_1ce1b3280_second())
    }
    // UNREAD 0x1ce1b3280
    static func unread_1ce1b3280_first() -> ButtonStyleConfiguration { fatalError("UNREAD 0x1ce1b3280") }
    // UNREAD 0x1ce1b3280
    static func unread_1ce1b3280_second() -> Any { fatalError("UNREAD 0x1ce1b3280") }
    // 0x1ce1b2d8c
    static func fn_1ce1b2d8c(_ configuration: ButtonStyleConfiguration, _ second: Any) {
        // 0x1d014a270
        let pressed = configuration.isPressed
        // 0x1cdeb0b54, 0x1d014c380
        unread_1ce1b2d8c_setBinding(pressed, configuration)
    }
    // UNREAD 0x1ce1b2d8c
    static func unread_1ce1b2d8c_setBinding(_ pressed: Bool, _ configuration: ButtonStyleConfiguration) { fatalError("UNREAD 0x1ce1b2d8c") }
    // 0x1ce23e640
    enum NowPlayingMiniPlayerAccessoryForegroundStyle {
        // 0x1ce23e65c
        struct Primary: ViewModifier {
            func body(content: Content) -> some View {
                content.foregroundStyle(Color.primary)             // 0x1cdff6ec4..0x1cdff6f54
            }
        }
        // 0x1ce23e530
        struct SecondaryMobile: ViewModifier {
            func body(content: Content) -> some View {
                content.foregroundStyle(MiniPlayerVibrantStyle(opacityLight: 1, opacityDark: 1)
                    .opacity(0.35))   // 0x1cdff6f58, 0x1cdff6ff4, 0x3eb33333
            }
        }
    }
    // 0x1ce23dcec
    struct MiniPlayerVibrantStyle: ShapeStyle {
        var opacityLight: CGFloat
        var opacityDark: CGFloat
        // 0x1cdfe8254, 0x1cdfe8070, 0x1e0106870
        // 0x1e010b4d8, 0x1e010b4f8
        func resolve(in environment: EnvironmentValues) -> some ShapeStyle {
            let isLight = environment.colorScheme == .light        // 0x1cdfe8138..0x1cdfe8174
            return (isLight ? Color.black : Color.white)
                .opacity(isLight ? opacityLight : opacityDark)     // 0x1cdfe81a4..0x1cdfe81d8
                .blendMode(isLight ? .plusDarker : .plusLighter)    // 0x1cdfe81e4..0x1cdfe8230
        }
    }
    #endif
}

#if MCUI_UNREAD
// 0x1ce14e768, 0x1ce1ddd48, 0x1ce14e750, 0x1ce150f0c, 0x1ce1420c0

// 0x1ce14e750
// 0x1ce150f0c
// 0x1ce14e768
// 0x1ce1ddd48
// 0x1cdeb0b24
// 0x1ce14e780
// 0x1ce14e738

// 0x1cdff6670
// 0x1cdff6930, 0x1cdff6670
import SwiftUI

extension TrailingView.ApplyAccessibilitySortPriority {

    // 0x1cdff6670
    func body(content: _ViewModifier_Content<Self>) -> some View {

        // 0x1cdff66a0, 0x1cdff66a8
        let envMetadata = EnvironmentValues.self

        // 0x1cdff66ac, 0x1cdff6718
        // 0x1cdff6704, 0x1e8d38a30
        // 0x1cdff6720, 0x1cdff6744
        var envTemp = MCUI.fn_1cdee07b4(_environment) // 0x1cdee07b4

        // 0x1cdff6748, 0x1cdff6768
        // 0x1ce11a738
        let items: [TrailingEntry] = MCUI.fn_1ce11a738(layout(envTemp).values) // 0x1ce11a738

        // 0x1cdff677c
        var priority: Double = 0.0

        // 0x1cdff6778, 0x1cdff6780, 0x1cdff6898
        // 0x1cdff6788, 0x1cdff6798
        for entry in items {
            // 0x1cdff67f8, 0x1cdff6800
            // 0x1cdff67fc, 0x1cdff67a4, 0x1cdff67d4
            if entry.flag < 0 {
                continue
            }

            // 0x1cdff6800, 0x1cdff6808
            if entry.name == "Center" {
                // 0x1cdff6860, 0x1cdff6890, 0x1cdff6894
                priority = 1.0
                break
            }

        }

        // 0x1cdff689c
        // 0x1cdff68a0, 0x1cdff68b8
        // 0x1d0149f00, 0x1e0108000
        // 0x1cdff6900, 0x1cdff6904
        // 0x1cdff6904
        return content.accessibilitySortPriority(priority)
    }
}

// 0x1cdee07b4, 0x1ce11a738, 0x1cdeee444
// 0x1cdeef228, 0x1d013ed40
// 0x1d0178180, 0x1d013fab0, 0x1d013fe10
#endif

#if MCUI_UNREAD
// 0x1ce150ed0
// 0x1ce1420c0
// 0x1ce14278c, 0x1ce1427bc
// UNREAD 0x1ce14296c, 0x1ce1427c8, 0x1ce1427ac


// 0x1ce142120, 0x1ce142128, 0x1ce14e768
// 0x1ce142140, 0x1e0107000
// 0x1ce142160, 0x1e0109000


// UNREAD 0x1ce142178, 0x1ce142198
// 0x1ce1424ac..0x1ce142660
func fn_1ce142178_p2(_ p0: Any, _ p1: Any, _ p2: Any, _ p3: Any) -> (Any, Any) {
    unread_1ce14265c(p0, p3, p2)
    MCUI.unread_1cdec7280(p0, p2, p2, p1, p1)
    let edges = Edge.Set.trailing
    // 0x1ce14e738
    let field = unread_1ce1426bc(p3, p2, p1)
    if !fn_1cdedae08(field.0, field.1) {
        return unread_1ce142718(p3)
    }
    // 0x1ce1426cc..0x1ce1426e0
    let keyPathField = unread_1ce1426e4(p3, p2, p1)
    let edgeSet = MCUI.fn_1ce001be8(keyPathField.0, keyPathField.1)
    let trailingVisible = MCUI.fn_1ce140f20(.trailing, edgeSet)
    return unread_1ce142728(p3, edges, trailingVisible)
}

func unread_1ce14265c(_ a0: Any, _ a1: Any, _ a2: Any) { fatalError("UNREAD 0x1ce14265c") }
func unread_1ce1426bc(_ a0: Any, _ a1: Any, _ a2: Any) -> (AnyObject?, UInt8) { fatalError("UNREAD 0x1ce1426bc") }
func unread_1ce1426e4(_ a0: Any, _ a1: Any, _ a2: Any) -> (KeyPath<EnvironmentValues, Set<HorizontalEdge>>, Bool) { fatalError("UNREAD 0x1ce1426e4") }
func unread_1ce142718(_ a0: Any) -> (Any, Any) { fatalError("UNREAD 0x1ce142718") }
func unread_1ce142728(_ a0: Any, _ a1: Edge.Set, _ a2: Bool) -> (Any, Any) { fatalError("UNREAD 0x1ce142728") }
// 0x1ce1427e4
// 0x1ce1427e8
func fn_1ce142178_p3(_ a: Any, _ b: Any, _ c: Any, _ d: Any, _ e: Any, _ f: Any, _ g: Any, _ h: Any, _ i: Any, _ j: Any, _ k: Any, _ l: Any, _ m: Any, _ n: Any, _ o: Any, _ p: Any, _ q: Any, _ r: Any, _ s: Any, _ t: Any, _ u: Any, _ v: Any, _ w: Any, _ x: Any, _ y: Any, _ z: Any, _ aa: Any, _ bb: Any, _ cc: Any, flag: UInt8) {
    _ = unread_1ce1427ec_p3(c, d, e, f, a)
    // 0x1ce142804
    // 0x1ce142894
    _ = unread_1ce1428b8_p3(o, k, n)
    var w1: Int32 = 1
    if flag == 1 {
        _ = unread_1ce142954_p3(i, aa, j, bb)
        w1 = 0
    }
    _ = unread_1ce142998_p3(i, w1, 1, cc)
    _ = unread_1ce1429d4_p3(x, y, p, q)
    _ = unread_1ce142a08_p3(u, r, i, t)
    _ = unread_1ce142a28_p3(x, w, y, q)
    let derived = unread_1ce142a3c_p3(w, v)
    _ = unread_1ce142a5c_p3(u, derived, r, i)
    _ = unread_1ce142a88_p3(w, 2, z, s)
    _ = unread_1ce142aa0_p3(u, r, i)
    _ = unread_1ce142ab8_p3(x, y, q)
    _ = unread_1ce142ad0_p3(u, i, i)
    _ = unread_1ce142ae8_p3(x, p, q)
}
// UNREAD 0x1ce142a3c
func unread_1ce142a3c_p3(_ args: Any...) -> Any { fatalError("UNREAD 0x1ce142a3c") }
// UNREAD 0x1ce1427ec
func unread_1ce1427ec_p3(_ args: Any...) -> Any { fatalError("UNREAD 0x1ce1427ec") }
// UNREAD 0x1ce1428b8
func unread_1ce1428b8_p3(_ args: Any...) -> Any { fatalError("UNREAD 0x1ce1428b8") }
// UNREAD 0x1ce142954
func unread_1ce142954_p3(_ args: Any...) -> Any { fatalError("UNREAD 0x1ce142954") }
// UNREAD 0x1ce142998
func unread_1ce142998_p3(_ args: Any...) -> Any { fatalError("UNREAD 0x1ce142998") }
// UNREAD 0x1ce1429d4
func unread_1ce1429d4_p3(_ args: Any...) -> Any { fatalError("UNREAD 0x1ce1429d4") }
// UNREAD 0x1ce142a08
func unread_1ce142a08_p3(_ args: Any...) -> Any { fatalError("UNREAD 0x1ce142a08") }
// UNREAD 0x1ce142a28
func unread_1ce142a28_p3(_ args: Any...) -> Any { fatalError("UNREAD 0x1ce142a28") }
// UNREAD 0x1ce142a5c
func unread_1ce142a5c_p3(_ args: Any...) -> Any { fatalError("UNREAD 0x1ce142a5c") }
// UNREAD 0x1ce142a88
func unread_1ce142a88_p3(_ args: Any...) -> Any { fatalError("UNREAD 0x1ce142a88") }
// UNREAD 0x1ce142aa0
func unread_1ce142aa0_p3(_ args: Any...) -> Any { fatalError("UNREAD 0x1ce142aa0") }
// UNREAD 0x1ce142ab8
func unread_1ce142ab8_p3(_ args: Any...) -> Any { fatalError("UNREAD 0x1ce142ab8") }
// UNREAD 0x1ce142ad0
func unread_1ce142ad0_p3(_ args: Any...) -> Any { fatalError("UNREAD 0x1ce142ad0") }
// UNREAD 0x1ce142ae8
func unread_1ce142ae8_p3(_ args: Any...) -> Any { fatalError("UNREAD 0x1ce142ae8") }
// 0x1ce14e780
// 0x1cdeb0ba8, 0x1e790c4d0, 0x1ce210000
// 0x1ce1421a8
// 0x1ce1421bc
// 0x1ce1421c4, 0x1ce1421d4, 0x1cdeb0ba8, 0x1e790c488, 0x1ce1eb000
// 0x1ce1421e0
// 0x1ce1421f0, 0x1ce1421fc, 0x1e0104000
func fn_1ce142178_p1(_ a: Any.Type, _ b: Any.Type, _ c: Any.Type) {
    // 0x1ce142178
    // 0x1ce142198
    // 0x1ce1421a8
    // 0x1ce1421bc
    // 0x1ce1421d4
    // 0x1ce1421e4
    // 0x1ce1421fc
    // 0x1ce14221c
    // 0x1ce14224c
    // 0x1ce142274
    // 0x1ce142290
    // 0x1ce1422b0
    // 0x1ce1422dc
    // 0x1ce1422f8
    // 0x1cdf6b38c
    // 0x1ce14230c
    // 0x1ce142348
    // 0x1ce14235c
    // 0x1ce142380
    // 0x1ce1423b8
    // 0x1ce14242c
    // 0x1ce142460
}


// 0x1ce142320, 0x1ce142340
// 0x1ce142348, 0x1ce1ddd48
// 0x1ce142354, 0x1ce14236c, 0x1d013e280
// 0x1ce142378, 0x1ce142380


// UNREAD 0x1ce142694, 0x1d014a7c0, 0x1ce142690, 0x1cdec7280
// 0x1ce142694
func fn_1ce142694<Content: View>(_ marquee: MCUI.Marquee<Content>) -> some View {
    let edges: Edge.Set = .trailing
    let length = fn_1ce142694_length(marquee)
    return unread_1ce142694_body(marquee, edges, length)
}
// 0x1ce1426a8
// 0x1ce1426bc
// 0x1ce1426c4
func fn_1ce142694_length<Content: View>(_ marquee: MCUI.Marquee<Content>) -> CGFloat {
    let canExtendField = unread_1ce1426b0_canExtendField(marquee)
    if !fn_1cdedae08(canExtendField.0, canExtendField.1) {
        return 0
    }
    // 0x1ce1426cc
    let restrictedField = unread_1ce1426d4_restrictedField(marquee)
    if MCUI.fn_1ce140f20(.trailing, MCUI.fn_1ce001be8(restrictedField.0, restrictedField.1)) {
        return 0
    }
    // 0x1ce142728
    let badge = unread_1ce142728_badge(marquee)
    if badge.1 != nil && !badge.0 {
        return 0
    }
    // 0x1ce142770
    let lengthsField = unread_1ce142778_lengthsField(marquee)
    let lengths = MCUI.fn_1ce001fa8(lengthsField.0, lengthsField.1)
    var trailingLength: CGFloat = 8
    if !lengths.isEmpty {
        if let found = unread_1ce095de4_value(.trailing, lengths) {
            trailingLength = found
        }
    }
    return -trailingLength
}
// UNREAD 0x1ce1426b0
func unread_1ce1426b0_canExtendField<Content: View>(_ marquee: MCUI.Marquee<Content>) -> (KeyPath<EnvironmentValues, Bool>, UInt8) { fatalError("UNREAD 0x1ce1426b0") }
// UNREAD 0x1ce1426d4
func unread_1ce1426d4_restrictedField<Content: View>(_ marquee: MCUI.Marquee<Content>) -> (KeyPath<EnvironmentValues, Set<HorizontalEdge>>, Bool) { fatalError("UNREAD 0x1ce1426d4") }
// UNREAD 0x1ce142728
func unread_1ce142728_badge<Content: View>(_ marquee: MCUI.Marquee<Content>) -> (Bool, AnyObject?) { fatalError("UNREAD 0x1ce142728") }
// UNREAD 0x1ce142778
func unread_1ce142778_lengthsField<Content: View>(_ marquee: MCUI.Marquee<Content>) -> (KeyPath<EnvironmentValues, [HorizontalEdge: CGFloat]>, Bool) { fatalError("UNREAD 0x1ce142778") }
// UNREAD 0x1ce095de4
func unread_1ce095de4_value(_ edge: HorizontalEdge, _ lengths: [HorizontalEdge: CGFloat]) -> CGFloat? { fatalError("UNREAD 0x1ce095de4") }
// UNREAD 0x1ce142694
func unread_1ce142694_body<Content: View>(_ marquee: MCUI.Marquee<Content>, _ edges: Edge.Set, _ length: CGFloat) -> some View { fatalError("UNREAD 0x1ce142694") }
// UNREAD 0x1ce1426a8, 0x1ce14e738
// UNREAD 0x1ce1426c4, 0x1ce142718
// 0x1ce1426e4, 0x1ce142700, 0x1ce001be8
// 0x1ce140f20
// UNREAD 0x1ce142728, 0x1ce142748, 0x1ce001db4
// 0x1ce142770, 0x1ce1427b4, 0x1ce001fa8, 0x1ce14278c
// 0x1ce095de4
// 0x1ce1427b8, 0x1ce1427bc
// 0x1ce1427c8
func fn_1ce1427c8<Content: View>(_ content: Content, _ loggingContext: String) -> some View {
    MCUI.fn_1ce142888(unread_1ce1427ec(content), loggingContext) // 0x1ce142808
}
// UNREAD 0x1ce1427ec
func unread_1ce1427ec<Content: View>(_ content: Content) -> some View { fatalError("UNREAD 0x1ce1427ec") }


// UNREAD 0x1ce142808, 0x1ce142818, 0x1ee6b5000
// 0x1ce142824
func fn_1ce142824<V: View>(_ view: V, _ loggingContext: String, _ state: Any) {
    let appeared = view.onAppear { MCUI.fn_1ce150ed0(loggingContext) } // 0x1ce142894
    fn_1ce1428c8(view, loggingContext, state, appeared) // 0x1ce1428c8..0x1ce142b0c
}
// 0x1ce1428c8
func fn_1ce1428c8<V: View>(_ view: V, _ loggingContext: String, _ state: Any, _ appeared: Any) {
    let flag = unread_1ce1428c0_flag(state) // UNREAD 0x1ce1428c0
    let x140 = unread_1ce14292c() // UNREAD 0x1ce14292c
    if flag == 1 {
        unread_1ce1ddda4(unread_1ce150ef4(), unread_1ce142920(), unread_1ce150f24(), unread_1ce142924(), unread_1ce142938(), unread_1ce142940(), unread_1ce142948(), unread_1ce142950(), x140) // UNREAD 0x1ce1ddda4
    }
    let x188 = unread_1ce142970() // UNREAD 0x1ce142970
    unread_1ce142998(x188, x140, 1) // UNREAD 0x1ce142998
    let x198 = unread_1ce1429a0() // UNREAD 0x1ce1429a0
    let x1a8 = unread_1ce1429b0() // UNREAD 0x1ce1429b0
    let x128 = unread_1ce1429bc() // UNREAD 0x1ce1429bc
    let x130 = unread_1ce1429c4() // UNREAD 0x1ce1429c4
    unread_1ce1429d4(x198, x1a8, x128, x130) // UNREAD 0x1ce1429d4
    let x178 = unread_1ce1429dc() // UNREAD 0x1ce1429dc
    let x148 = unread_1ce1429ec() // UNREAD 0x1ce1429ec
    let x170 = unread_1ce1429f8() // UNREAD 0x1ce1429f8
    unread_1ce142a08(x178, x148, x140, x170) // UNREAD 0x1ce142a08
    let x190 = unread_1ce142a10() // UNREAD 0x1ce142a10
    unread_1ce142a28(x198, x190, x1a8, x130) // UNREAD 0x1ce142a28
    let field = unread_1ce142a3c(unread_1ce142a34(), x190) // UNREAD 0x1ce142a34, 0x1ce142a3c
    unread_1ce142a5c(x178, field, x148, x170) // UNREAD 0x1ce142a5c
    let x158 = unread_1ce142a80() // UNREAD 0x1ce142a80
    _ = MCUI.unread_1cdec023c([x190, field], 2, (x130, x170), x158) // 0x1cdec023c
    unread_1ce142aa0(x178, x148, x170) // UNREAD 0x1ce142aa0
    unread_1ce142ab8(x198, x1a8, x130) // UNREAD 0x1ce142ab8
    unread_1ce142ad0(x178, x140, x170) // UNREAD 0x1ce142ad0
    unread_1ce142ae8(x198, x128, x130) // UNREAD 0x1ce142ae8
}
func unread_1ce1428c0_flag(_ state: Any) -> UInt8 { fatalError("UNREAD 0x1ce1428c0") }
func unread_1ce14292c() -> Any { fatalError("UNREAD 0x1ce14292c") }
func unread_1ce150ef4() -> Any { fatalError("UNREAD 0x1ce150ef4") }
func unread_1ce142920() -> Any { fatalError("UNREAD 0x1ce142920") }
func unread_1ce150f24() -> Any { fatalError("UNREAD 0x1ce150f24") }
func unread_1ce142924() -> Any { fatalError("UNREAD 0x1ce142924") }
func unread_1ce142938() -> Any { fatalError("UNREAD 0x1ce142938") }
func unread_1ce142940() -> Any { fatalError("UNREAD 0x1ce142940") }
func unread_1ce142948() -> Any { fatalError("UNREAD 0x1ce142948") }
func unread_1ce142950() -> Any { fatalError("UNREAD 0x1ce142950") }
func unread_1ce1ddda4(_ a: Any, _ b: Any, _ c: Any, _ d: Any, _ e: Any, _ f: Any, _ g: Any, _ h: Any, _ i: Any) { fatalError("UNREAD 0x1ce1ddda4") }
func unread_1ce142970() -> Any { fatalError("UNREAD 0x1ce142970") }
func unread_1ce142998(_ a: Any, _ b: Any, _ c: Int32) { fatalError("UNREAD 0x1ce142998") }
func unread_1ce1429a0() -> Any { fatalError("UNREAD 0x1ce1429a0") }
func unread_1ce1429b0() -> Any { fatalError("UNREAD 0x1ce1429b0") }
func unread_1ce1429bc() -> Any { fatalError("UNREAD 0x1ce1429bc") }
func unread_1ce1429c4() -> Any { fatalError("UNREAD 0x1ce1429c4") }
func unread_1ce1429d4(_ a: Any, _ b: Any, _ c: Any, _ d: Any) { fatalError("UNREAD 0x1ce1429d4") }
func unread_1ce1429dc() -> Any { fatalError("UNREAD 0x1ce1429dc") }
func unread_1ce1429ec() -> Any { fatalError("UNREAD 0x1ce1429ec") }
func unread_1ce1429f8() -> Any { fatalError("UNREAD 0x1ce1429f8") }
func unread_1ce142a08(_ a: Any, _ b: Any, _ c: Any, _ d: Any) { fatalError("UNREAD 0x1ce142a08") }
func unread_1ce142a10() -> Any { fatalError("UNREAD 0x1ce142a10") }
func unread_1ce142a28(_ a: Any, _ b: Any, _ c: Any, _ d: Any) { fatalError("UNREAD 0x1ce142a28") }
func unread_1ce142a34() -> Any { fatalError("UNREAD 0x1ce142a34") }
func unread_1ce142a3c(_ a: Any, _ b: Any) -> Any { fatalError("UNREAD 0x1ce142a3c") }
func unread_1ce142a5c(_ a: Any, _ b: Any, _ c: Any, _ d: Any) { fatalError("UNREAD 0x1ce142a5c") }
func unread_1ce142a80() -> Any { fatalError("UNREAD 0x1ce142a80") }
func unread_1ce142aa0(_ a: Any, _ b: Any, _ c: Any) { fatalError("UNREAD 0x1ce142aa0") }
func unread_1ce142ab8(_ a: Any, _ b: Any, _ c: Any) { fatalError("UNREAD 0x1ce142ab8") }
func unread_1ce142ad0(_ a: Any, _ b: Any, _ c: Any) { fatalError("UNREAD 0x1ce142ad0") }
func unread_1ce142ae8(_ a: Any, _ b: Any, _ c: Any) { fatalError("UNREAD 0x1ce142ae8") }
// 0x1ce142830, 0x1e0107000
// UNREAD 0x1ce142888, 0x1ce142894, 0x1d014ba40, 0x1ce150ed0

// 0x1ce1428c8, 0x1ce142960
// UNREAD 0x1ce1428cc, 0x1ce142958, 0x1ce1ddda4, 0x1ce150ef4
// 0x1ce150f24
// 0x1ce142960, 0x1ce142968

// UNREAD 0x1ce14296c, 0x1ce142a28, 0x1ce1ddda4
// UNREAD 0x1ce142a34, 0x1ce142a64
// 0x1ce142a74, 0x1ce142a88, 0x1cdec023c
// UNREAD 0x1ce142a8c, 0x1ce142aa0
// UNREAD 0x1ce142aa4, 0x1ce142ab8
// UNREAD 0x1ce142abc, 0x1ce142ae8
// 0x1ce142aec, 0x1ce142b0c
#endif

#if MCUI_UNREAD
// 0x1cded7c40, 0x1cdec023c, 0x1ce150ed0, 0x1ce14305c

// 0x1cded7c40
// 0x1cded7c40
// UNREAD 0x1cdec7280
#endif

import os

extension MCUI {
    static let marqueeLogger = Logger(subsystem: "com.apple.amp.MediaCoreUI", category: "Marquee") // 0x1ce14c440
    static let marqueeLogObject = OSLog(subsystem: "com.apple.amp.MediaCoreUI", category: "Marquee") // 0x1ce14315c

    // UNREAD 0x1cdec7280
    static func unread_1cdec7280(_ a0: Any, _ a1: Any, _ a2: Any, _ a3: Any, _ a4: Any) {
        fatalError("UNREAD 0x1cdec7280")
    }

    // 0x1ce14305c
    static func fn_1ce14305c(_ context: String, _ format: StaticString) {
        os_log(.info, log: marqueeLogObject, format, context) // 0x1ce143154..0x1ce1431d4
    }

    // 0x1ce150ed0
    static func fn_1ce150ed0(_ loggingContext: String) {
        fn_1ce14305c(loggingContext, "[Context: %{public}s] Marquee did appear as RegularContent")
    }

    // 0x1ce150f24
    static func fn_1ce150f24<Content>(_ content: Content, _ loggingContext: String) {
        unread_1ce143284(content, loggingContext) // 0x1ce150f2c
    }
    // UNREAD 0x1ce143284
    static func unread_1ce143284<Content>(_ content: Content, _ loggingContext: String) { fatalError("UNREAD 0x1ce143284") }

    // 0x1ce001be8
    static func fn_1ce001be8(_ keyPath: KeyPath<EnvironmentValues, Set<HorizontalEdge>>, _ isInstalled: Bool) -> Set<HorizontalEdge> {
        if isInstalled {
            return unread_1ce003bb8(keyPath, true) // 0x1ce001c90
        }
        // UNREAD 0x1ce001ca0
        return EnvironmentValues()[keyPath: keyPath] // 0x1ce001d60..0x1ce001d74
    }

    // 0x1ce001fa8
    static func fn_1ce001fa8(_ keyPath: KeyPath<EnvironmentValues, [HorizontalEdge: CGFloat]>, _ isInstalled: Bool) -> [HorizontalEdge: CGFloat] {
        if isInstalled {
            return unread_1ce003bb8(keyPath, true) // 0x1ce002050
        }
        // 0x1ce002060
        return EnvironmentValues()[keyPath: keyPath] // 0x1ce002120..0x1ce002134
    }
    // 0x1ce003bb8
    static func unread_1ce003bb8<T>(_ keyPath: KeyPath<EnvironmentValues, T>, _ isInstalled: Bool) -> T {
        fatalError("UNREAD 0x1ce003bb8")
    }

    // 0x1cdee07b4
    static func fn_1cdee07b4(_ environment: Environment<EnvironmentValues>) -> EnvironmentValues {
        environment.wrappedValue // 0x1cdee0874..0x1cdee09b8
    }

    // 0x1ce11a738
    static func fn_1ce11a738(_ values: [NowPlayingLayoutBuilder.Component<NowPlayingMiniPlayerAccessoryID>.Value]) -> [NowPlayingMiniPlayerAccessoryID] {
        var result: [NowPlayingMiniPlayerAccessoryID] = [] // 0x1ce11a770
        for value in values { // 0x1ce11a7a4
            switch value {
            case .group(let group): // 0x1ce11a7c8
                result.append(contentsOf: group) // 0x1ce11a8a8
            case .single(let single): // 0x1ce11a7d4
                result.append(contentsOf: [single]) // 0x1ce11a8a8
            }
        }
        return result
    }

    // 0x1cdeb0ba8
    // 0x1cded7c48
    // 0x1cdec023c

    // 0x1cdec028c
    // 0x1cdec0244
    // UNREAD 0x1cdec72b8

    // 0x1ce140f20
    static func fn_1ce140f20(_ edge: HorizontalEdge, _ edges: Set<HorizontalEdge>) -> Bool {
        if edges.isEmpty { // 0x1ce140f24
            return false // 0x1ce140fcc
        }
        return edges.contains(edge) // 0x1ce140f50..0x1ce140fa4
    }

    // 0x1ce095de4
    static func fn_1ce095de4(_ edge: HorizontalEdge, _ edges: Set<HorizontalEdge>) -> Bool {
        return edges.contains(edge) // 0x1ce095e0c..0x1ce095e34, 0x1ce0968c8
    }

    // 0x1ce1ddda4
    static func fn_1ce1ddda4<First, Second>(_ first: () -> First, _ second: () -> Second) -> (First, Second) {
        let firstValue = first() // 0x1ce1ddde8
        let secondValue = second() // 0x1ce1dde14
        // 0x1ce1ddd48
        // UNREAD 0x1ce1dde48
        return (firstValue, secondValue)
    }

    // 0x1ce1dde48
    static func unread_1ce1dde48(_ flag: Bool, _ tag: Int) -> Never { fatalError("UNREAD 0x1ce1dde48") }

    // 0x1ce142888
    static func fn_1ce142888<Content: View>(_ content: Content, _ loggingContext: String) -> some View {
        content.onAppear { fn_1ce150ed0(loggingContext) } // 0x1ee6b5000
    }
}


#if MCUI_NEEDS_MCUI
extension MCUI {
    // 0x1ce001db4
    static func fn_1ce001db4(_ keyPath: KeyPath<EnvironmentValues, BadgeConfiguration?>, _ value: BadgeConfiguration?, _ hasValue: Bool) -> BadgeConfiguration? {
        if hasValue { // 0x1ce001e58
            return value // 0x1ce001f7c
        }
        // 0x1d014a720
        return EnvironmentValues()[keyPath: keyPath] // 0x1ce001f48..0x1ce001f58
    }
}
#endif
