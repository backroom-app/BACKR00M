import Darwin

enum PrivateSymbol: String, CaseIterable {
    case backdropViewConformance = "$s11MediaCoreUI12BackdropViewV05SwiftC00E0AAMc"
    case backdropViewInit = "$s11MediaCoreUI12BackdropViewV5image7useMaskACSo7UIImageCSg_SbtcfC"
    case backdropViewMetadata = "$s11MediaCoreUI12BackdropViewVMa"
    case backdropViewDescriptor = "$s11MediaCoreUI12BackdropViewVMn"
    case backdropIntensity = "$s7SwiftUI4ViewP09MediaCoreB0E17backdropIntensityyQrSfF"
    case backdropIntensityOpaqueType = "$s7SwiftUI4ViewP09MediaCoreB0E17backdropIntensityyQrSfFQOMQ"
    case linearGradientInit = "$s7SwiftUI14LinearGradientV8gradient10startPoint03endG0AcA0D0V_AA04UnitG0VAJtcfC"
    case gradientStopInit = "$s7SwiftUI8GradientV4StopV5color8locationAeA5ColorV_12CoreGraphics7CGFloatVtcfC"
    case gradientStopsInit = "$s7SwiftUI8GradientV5stopsACSayAC4StopVG_tcfC"
    case gradientColorsInit = "$s7SwiftUI8GradientV6colorsACSayAA5ColorVG_tcfC"
    case uiEnhancedLandscapeEnabled = "_UIEnhancedLandscapeEnabled"

    static let deviceOnly: Set<PrivateSymbol> = [.uiEnhancedLandscapeEnabled]

    var isPresent: Bool { address != nil }

    func resolved<Result>(_ use: (UnsafeMutableRawPointer) -> Result, absent: Result) -> Result {
        address.map(use) ?? absent
    }

    private var address: UnsafeMutableRawPointer? {
        dlsym(UnsafeMutableRawPointer(bitPattern: -2), rawValue)
    }
}
