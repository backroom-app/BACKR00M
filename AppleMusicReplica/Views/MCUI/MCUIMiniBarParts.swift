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
    // UNREAD 0x1ce248c80
    // UNREAD 0x1ce249388, 0x1ce249380
    // UNREAD 0x1cdf7837c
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
                    // UNREAD 0x1cdff67fc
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
                Rectangle().fill(fill).animation(spring) { unread_1ce1b2dec($0, configuration, self) } // 0x1ce1b28b4
                configuration.label.animation(spring) { unread_1ce1b2f38($0, configuration, self) } // 0x1ce1b296c
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center) // 0x1ce1b29fc
            .onChange(of: configuration.isPressed, initial: true) { unread_1ce1b3280() } // 0x1ce1b2b6c
        }
    }
    // UNREAD 0x1ce1b2dec
    // UNREAD 0x1ce1b2f38
    // UNREAD 0x1ce1b3280
    func unread_1ce1b2dec<Content: View>(_ content: Content, _ configuration: ButtonStyleConfiguration, _ style: NowPlayingMiniPlayerMacButtonStyle) -> some View { content }
    func unread_1ce1b2f38<Content: View>(_ content: Content, _ configuration: ButtonStyleConfiguration, _ style: NowPlayingMiniPlayerMacButtonStyle) -> some View { content }
    func unread_1ce1b3280() {}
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

// 0x1ce14e750, 0x1ce150f0c
func thunk_0x1ce14e750(x20: UnsafeRawPointer) -> UInt {
    // 0x1ce14e750, 0x1ce142000, 0x1ce1420c0
    var x16: UInt = 0x1ce1420c0
    // 0x1ce14e758
    let x17: UInt = 0xa497
    // 0x1ce14e75c
    // 0x1ce14e760
    let x0 = x16
    // 0x1ce14e764, 0x1ce150f0c
    return thunk_0x1ce150f0c(x0: x0, x20: x20)
}

// 0x1ce150f0c, 0x1ce14e750
// UNREAD 0x1ce1420c0
func thunk_0x1ce150f0c(x0: UInt, x20: UnsafeRawPointer) -> UInt {
    // 0x1ce150f0c
    let x5 = x0
    // 0x1ce150f10
    // 0x1ce150f14
    // 0x1ce150f18
    // 0x1ce150f1c
    let x16: UInt = 0xa497
    // 0x1ce150f20
    // 0x1ce150f24, 0x1ce143284
    _ = (x5, x16)
    return 0
}

@_silgen_name("swift_getGenericMetadata")
func swift_getGenericMetadata(_ request: Int, _ arguments: UnsafeRawPointer, _ description: UnsafeRawPointer) -> (UnsafeRawPointer, Int)

// 0x1ce14e768
func fn_1ce14e768(_ request: Int, _ arguments: UnsafeRawPointer) -> (UnsafeRawPointer, Int) {
    return swift_getGenericMetadata(request, arguments, UnsafeRawPointer(bitPattern: 0x1ce249314)!) // 0x1ce14e77c
}

// 0x1ce1ddd48
func fn_1ce1ddd48(_ request: Int, _ arguments: UnsafeRawPointer) -> (UnsafeRawPointer, Int) {
    return swift_getGenericMetadata(request, arguments, UnsafeRawPointer(bitPattern: 0x1ce24d6f4)!) // 0x1ce1ddd5c
}

// 0x1cdeb0b24
func fn_1cdeb0b24(_ request: Int, _ argument0: UnsafeRawPointer?, _ argument1: UnsafeRawPointer?, _ argument2: UnsafeRawPointer?, _ description: UnsafeRawPointer) -> (UnsafeRawPointer, Int) {
    var arguments = (argument0, argument1, argument2) // 0x1cdeb0b34
    return withUnsafePointer(to: &arguments) { // 0x1cdeb0b3c
        swift_getGenericMetadata(request, UnsafeRawPointer($0), description) // 0x1cdeb0b44
    }
}

// 0x1ce14e780
func fn_1ce14e780(_ request: Int, _ argument0: UnsafeRawPointer?, _ argument1: UnsafeRawPointer?, _ argument2: UnsafeRawPointer?) -> (UnsafeRawPointer, Int) {
    return fn_1cdeb0b24(request, argument0, argument1, argument2, UnsafeRawPointer(bitPattern: 0x1ce2492ac)!) // 0x1ce14e794
}

// 0x1ce14e738
func fn_1ce14e738(_ request: Int, _ argument0: UnsafeRawPointer?, _ argument1: UnsafeRawPointer?, _ argument2: UnsafeRawPointer?) -> (UnsafeRawPointer, Int) {
    return fn_1cdeb0b24(request, argument0, argument1, argument2, UnsafeRawPointer(bitPattern: 0x1ce248c80)!) // 0x1ce14e74c
}

// 0x1cdff6670
// 0x1cdff6930, 0x1cdff6670
import SwiftUI

extension TrailingView.ApplyAccessibilitySortPriority {

    // 0x1cdff6670
    func body(content: _ViewModifier_Content<Self>) -> some View {

        // 0x1cdff66a0, 0x1cdff66a8
        let envMetadata = EnvironmentValues.self

        // 0x1cdff66ac, 0x1cdff6718
        // UNREAD 0x1cdff6704, 0x1e8d38a30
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

            // 0x1cdff680c, 0x1cdff6824
            // 0x1cdff6858, 0x1cdff6890
            if _stringCompareWithSmolCheck(entry.name, "Center", expecting: /* UNREAD raw 0 */ 0) {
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


// UNREAD 0x1ce142178, 0x1ce142198, 0x1ce14e780
// 0x1cdeb0ba8, 0x1e790c4d0, 0x1ce210000
// 0x1ce1421a8
// 0x1ce1421bc
// 0x1ce1421c4, 0x1ce1421d4, 0x1cdeb0ba8, 0x1e790c488, 0x1ce1eb000
// 0x1ce1421e0
// 0x1ce1421f0, 0x1ce1421fc, 0x1e0104000


// 0x1ce142320, 0x1ce142340
// 0x1ce142348, 0x1ce1ddd48
// 0x1ce142354, 0x1ce14236c, 0x1d013e280
// 0x1ce142378, 0x1ce142380


// UNREAD 0x1ce142694, 0x1d014a7c0, 0x1ce142690, 0x1cdec7280
// UNREAD 0x1ce1426a8, 0x1ce14e738
// UNREAD 0x1ce1426c4, 0x1cdedae08, 0x1ce142718
// 0x1ce1426e4, 0x1ce142700, 0x1ce001be8
// 0x1ce140f20
// UNREAD 0x1ce142728, 0x1ce142748, 0x1ce001db4
// 0x1ce142770, 0x1ce1427b4, 0x1ce001fa8, 0x1ce14278c
// 0x1ce095de4
// 0x1ce1427b8, 0x1ce1427bc
// UNREAD 0x1ce1427c8, 0x1ce1427ec, 0x1d014ba00


// UNREAD 0x1ce142808, 0x1ce142818, 0x1ee6b5000
// UNREAD 0x1ce142824, 0x1ce142830, 0x1e0107000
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
@_silgen_name("swift_bridgeObjectRelease")
func swift_bridgeObjectRelease(_ object: UnsafeMutableRawPointer?)

func fn_1cded7c40(x1: UnsafeMutableRawPointer?) {
    swift_bridgeObjectRelease(x1)
}
// 0x1cded7c48, 0x1cded7c40
// 0x1ce210288
// 0x1cdec7280

@_silgen_name("swift_getKeyPath")
func swift_getKeyPath(_ pattern: UnsafeRawPointer, _ arguments: UnsafeRawPointer) -> UnsafeRawPointer // 0x1d013fd80

// 0x1cdec7280
func port_1cdec7280(
    _ source: UnsafeMutableRawPointer, _ type: UnsafeRawPointer, _ genericArguments: [UnsafeRawPointer?],
    _ destination: UnsafeMutableRawPointer
) {
    MCUI.fn_1cdec72b8(source, type, genericArguments, destination)
}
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

    // 0x1ce150f24
    static func fn_1ce150f24<Content>(_ content: Content, _ loggingContext: String) {
        unread_1ce143284(content, loggingContext) // 0x1ce150f2c
    }
    static func unread_1ce143284<Content>(_ content: Content, _ loggingContext: String) {}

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
        // UNREAD 0x1ce002060
        return EnvironmentValues()[keyPath: keyPath] // 0x1ce002120..0x1ce002134
    }
    static func unread_1ce003bb8<T>(_ keyPath: KeyPath<EnvironmentValues, T>, _ isInstalled: Bool) -> T {
        EnvironmentValues()[keyPath: keyPath]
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
    static func fn_1cdeb0ba8(_ cache: UnsafePointer<UInt>, _ mangledNameRecord: UnsafeRawPointer) -> UInt {
        let cached = cache.pointee // 0x1cdeb0ba8
        if cached != 0 {
            return cached & 0xfffffffffffffffe // 0x1cdeb0bb0
        }
        // UNREAD 0x1cdeb0bb8
        return 0
    }

    // 0x1cded7c48
    static func fn_1cded7c48() -> (UnsafeRawPointer, UInt) {
        return (UnsafeRawPointer(bitPattern: 0x1ee6b65c8)!, 0) // 0x1cded7c48..0x1cded7c54
    }

    // 0x1cdec03a0
    static func fn_1cdec03a0() {
    }

    // 0x1cdec023c
    static func fn_1cdec023c(_ sources: UnsafePointer<UnsafeMutableRawPointer>, _ count: Int, _ types: UnsafePointer<UInt>, _ destination: UnsafeMutableRawPointer) {
        if count == 0 { // 0x1cdec023c
            return fn_1cdec03a0()
        }
        let typeWords = UnsafePointer<UInt>(bitPattern: UInt(bitPattern: types) & 0xfffffffffffffffe)! // 0x1cdec0270
        for index in 0..<count { // 0x1cdec02bc
            let type = UnsafeRawPointer(bitPattern: typeWords[index])! // 0x1cdec02bc
            let source = sources[index] // 0x1cdec02c0
            var offset = 0 // 0x1cdec0280
            if count != 1 { // 0x1cdec02c4
                let tuple = swift_getTupleTypeMetadata(0, count, UnsafeRawPointer(typeWords).assumingMemoryBound(to: UnsafeRawPointer.self), nil, nil) // 0x1cdec0368
                offset = Int(tuple.0.load(fromByteOffset: 0x18 + index * 16 + 8, as: Int32.self)) // 0x1cdec0378
            }
            initializeWithTake(destination + offset, source, type) // 0x1cdec0284
        }
    }
}

#if MCUI_NEEDS_MCUI
extension MCUI.Marquee: View where Content: View {
    // 0x1ce141d4c
    var body: some View {
        ViewThatFits(in: .horizontal) { // 0x1ce14209c
            unread_1ce1420c0() // 0x1ce14e750
        }
    }

    func unread_1ce1420c0() -> some View {
        EmptyView()
    }
}
#endif

@_silgen_name("swift_getTupleTypeMetadata")
func swift_getTupleTypeMetadata(_ request: Int, _ numElements: Int, _ elements: UnsafePointer<UnsafeRawPointer>?, _ labels: UnsafePointer<CChar>?, _ proposedWitnesses: UnsafeRawPointer?) -> (UnsafeRawPointer, Int)

extension MCUI {
    // 0x1cdec028c
    static func initializeWithTake(_ destination: UnsafeMutableRawPointer, _ source: UnsafeMutableRawPointer, _ type: UnsafeRawPointer) {
        func take<T>(_ type: T.Type) {
            destination.assumingMemoryBound(to: T.self).moveInitialize(from: source.assumingMemoryBound(to: T.self), count: 1)
        }
        _openExistential(unsafeBitCast(type, to: Any.Type.self), do: take)
    }

    // 0x1cdec0244
    static func fn_1cdec0244(_ sources: UnsafePointer<UnsafeMutableRawPointer>, _ count: Int, _ typesWord: UInt, _ destination: UnsafeMutableRawPointer) {
        let types = UnsafePointer<UnsafeRawPointer>(bitPattern: typesWord & 0xfffffffffffffffe)! // 0x1cdec0270
        var index = 0 // 0x1cdec026c
        while index != count { // 0x1cdec02b4
            let type = types[index] // 0x1cdec02bc
            let source = sources[index] // 0x1cdec02c0
            var offset = 0 // 0x1cdec0280
            if count != 1 { // 0x1cdec02c4
                let tuple = swift_getTupleTypeMetadata(0, count, types, nil, nil) // 0x1cdec0368
                offset = Int(tuple.0.load(fromByteOffset: 0x18 + index * 16 + 8, as: Int32.self)) // 0x1cdec0378
            }
            initializeWithTake(destination + offset, source, type) // 0x1cdec0298
            index += 1 // 0x1cdec02b0
        }
    }

    // 0x1cdec72b8
    static func fn_1cdec72b8(_ source: UnsafeMutableRawPointer, _ type: UnsafeRawPointer, _ genericArguments: [UnsafeRawPointer?], _ destination: UnsafeMutableRawPointer) {
        initializeWithTake(destination, source, type) // 0x1cdec72d4
        let response = genericArguments.withUnsafeBufferPointer { fn_1ce14e768(0, UnsafeRawPointer($0.baseAddress!)) } // 0x1cdec72e8
        let offset = Int(response.0.load(fromByteOffset: 0x34, as: Int32.self)) // 0x1cdec72ec
        let field = destination + offset // 0x1cdec72f0
        let keyPath = swift_getKeyPath(UnsafeRawPointer(bitPattern: 0x1ce210288)!, UnsafeRawPointer(bitPattern: response.1)) // 0x1cdec72fc
        field.storeBytes(of: UInt(bitPattern: keyPath), toByteOffset: 0, as: UInt.self) // 0x1cdec7300
        field.storeBytes(of: 0, toByteOffset: 8, as: UInt.self)
        field.storeBytes(of: 0, toByteOffset: 0x10, as: UInt.self) // 0x1cdec7304
        field.storeBytes(of: 0, toByteOffset: 0x18, as: UInt.self)
        field.storeBytes(of: 0, toByteOffset: 0x20, as: UInt8.self) // 0x1cdec7308
    }

    // 0x1cdedae08
    static func fn_1cdedae08(_ keyPath: KeyPath<EnvironmentValues, Bool>, _ value: Bool, _ hasValue: Bool) -> Bool {
        if hasValue { // 0x1cdedaea8
            return value // 0x1cdedaf98
        }
        // UNREAD 0x1d014a720
        return EnvironmentValues()[keyPath: keyPath] // 0x1cdedaf68..0x1cdedaf78
    }

    // 0x1ce140f20
    static func fn_1ce140f20(_ edge: HorizontalEdge, _ edges: Set<HorizontalEdge>) -> Bool {
        if edges.isEmpty { // 0x1ce140f24
            return false // 0x1ce140fcc
        }
        return edges.contains(edge) // 0x1ce140f50..0x1ce140fa4
    }

    // 0x1ce095de4
    static func fn_1ce095de4(_ edge: HorizontalEdge, _ edges: Set<HorizontalEdge>) -> Bool {
        return edges.contains(edge) // 0x1ce095e0c..0x1ce095e34
    }

    // 0x1ce1ddda4
    static func fn_1ce1ddda4<First, Second>(_ first: () -> First, _ second: () -> Second) -> (First, Second) {
        let firstValue = first() // 0x1ce1ddde8
        let secondValue = second() // 0x1ce1dde14
        // UNREAD 0x1ce1dde48
        return (firstValue, secondValue)
    }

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
        // UNREAD 0x1d014a720
        return EnvironmentValues()[keyPath: keyPath] // 0x1ce001f48..0x1ce001f58
    }
}
#endif
