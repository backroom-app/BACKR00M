// 0x1ce248c80, 0x1ce249270, 0x1ce2384c0
// 0x1ce23e4c0, 0x1ce23e428, 0x1ce23e56c
// 0x1ce23c554
import SwiftUI
import QuartzCore   // 0x1ce237b00
#if MCUI_APPLE_INTERNAL
import SwiftUIPrivate
#endif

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
    // 0x1ce249380
    // 0x1cdf7837c
    // 0x1ce141d4c, 0x1ce149b14
    struct Marquee<Content> {
        let content: Content
        var isActive: Bool
        let configuration: MarqueeConfiguration
        #if MCUI_APPLE_INTERNAL
        @LazyState var animationDuration: Double = 0   // 0x1ce1418e4, 0x1cdee21d0
        #endif
        @Environment(\.marqueeBoundsRestrictedEdges) var boundsRestrictedEdges: Set<HorizontalEdge>
        @Environment(\.badge) var badge: MCUI.BadgeConfiguration?
        @Environment(\.marqueeCanExtendContentBeyondFrame) var canExtendContentPastFrame: Bool
        @Environment(\.marqueeFeathering) var feathering: [HorizontalEdge: CGFloat]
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
                Rectangle().fill(fill).animation(spring) { MCUI.fn_1ce1b2ba0($0, configuration, self) } // 0x1ce1b28b4
                // 0x1ce1b2f38
                configuration.label.animation(spring) { MCUI.fn_1ce1b2cac($0, configuration, self) } // 0x1ce1b296c
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center) // 0x1ce1b29fc
            .onChange(of: configuration.isPressed, initial: true) { MCUI.fn_1ce1b3280() } // 0x1ce1b2b6c
        }
    }
    // 0x1ce1b2ba0
    static func fn_1ce1b2ba0<Content: View>(_ content: Content, _ configuration: ButtonStyleConfiguration, _ style: NowPlayingMiniPlayerMacButtonStyle) -> some View {
        let shown = configuration.isPressed && style.isActive
        return content.opacity(shown ? 1 : 0).scaleEffect(shown ? 1.1 : 1, anchor: .center)
    }
    // 0x1ce1b2cac
    static func fn_1ce1b2cac<Content: View>(_ content: Content, _ configuration: ButtonStyleConfiguration, _ style: NowPlayingMiniPlayerMacButtonStyle) -> some View {
        let shown = configuration.isPressed && style.isActive
        return content.scaleEffect(shown ? 0.9 : 1, anchor: .center)
    }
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



import os

extension MCUI {
    static let marqueeLogger = Logger(subsystem: "com.apple.amp.MediaCoreUI", category: "Marquee") // 0x1ce14c440
    static let marqueeLogObject = OSLog(subsystem: "com.apple.amp.MediaCoreUI", category: "Marquee") // 0x1ce14315c

    // 0x1ce14305c
    static func fn_1ce14305c(_ context: String, _ format: StaticString) {
        os_log(.info, log: marqueeLogObject, format, context) // 0x1ce143154..0x1ce1431d4
    }

    // 0x1ce150ed0
    static func fn_1ce150ed0(_ loggingContext: String) {
        fn_1ce14305c(loggingContext, "[Context: %{public}s] Marquee did appear as RegularContent")
    }

    // 0x1ce150f30
    static func fn_1ce150f30(_ loggingContext: String) {
        fn_1ce14305c(loggingContext, "[Context: %{public}s] Marquee did appear as MarqueeingContent")
    }

    // 0x1ce150f24
    @MainActor static func fn_1ce150f24<C: View>(_ marquee: Marquee<C>) -> some View {
        fn_1ce143284(marquee) // 0x1ce150f2c
    }
    // 0x1ce143284
    @MainActor static func fn_1ce143284<C: View>(_ marquee: Marquee<C>) -> some View {
        ContentWithBadge<C, C>(content: marquee.content) // 0x1ce143448, 0x1cdec7280
            .lineLimit(1) // 0x1ce14349c
            .hidden() // 0x1ce14351c
    }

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

    #if MCUI_APPLE_INTERNAL
    // 0x1ce1dde48
    static func fn_1ce1dde48(_ state: State<Bool>?) -> LazyState<Bool> {
        guard let state else {   // 0x1ce1ddf50
            return LazyState(wrappedValue: false)   // 0x1cdeef2a8
        }
        return unread_1ce1ddfac(state.wrappedValue)   // 0x1d014c0f0
    }
    // UNREAD 0x1ce1ddfac
    static func unread_1ce1ddfac(_ value: Bool) -> LazyState<Bool> { fatalError("UNREAD 0x1ce1ddfac") }
    #endif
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
