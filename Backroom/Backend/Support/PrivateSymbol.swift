import Darwin

enum PrivateSymbol: String, CaseIterable {
    case linearGradientInit = "$s7SwiftUI14LinearGradientV8gradient10startPoint03endG0AcA0D0V_AA04UnitG0VAJtcfC"
    case gradientStopInit = "$s7SwiftUI8GradientV4StopV5color8locationAeA5ColorV_12CoreGraphics7CGFloatVtcfC"
    case gradientStopsInit = "$s7SwiftUI8GradientV5stopsACSayAC4StopVG_tcfC"
    case gradientColorsInit = "$s7SwiftUI8GradientV6colorsACSayAA5ColorVG_tcfC"
    case uiEnhancedLandscapeEnabled = "_UIEnhancedLandscapeEnabled"
    case mobileGestaltCurrentDevice = "MobileGestalt_get_current_device"
    case mobileGestaltHasExtendedColorDisplay = "MobileGestalt_get_hasExtendedColorDisplay"
    case uiPresentationControllerDismissalTransitionDidEndCompletedKey = "UIPresentationControllerDismissalTransitionDidEndCompletedKey"
    case caPackageTypeArchive = "kCAPackageTypeArchive"
    case uiRoundToScale = "UIRoundToScale"
    case uiRectCenteredYInRectScale = "UIRectCenteredYInRectScale"
    case ctFontGetLanguageAwareOutsets = "CTFontGetLanguageAwareOutsets"
    case ctFontCopySystemUIFontExcessiveLineHeightCharacterSet = "CTFontCopySystemUIFontExcessiveLineHeightCharacterSet"

    static let deviceOnly: Set<PrivateSymbol> = [.uiEnhancedLandscapeEnabled]

    var isPresent: Bool { address != nil }

    func resolved<Result>(_ use: (UnsafeMutableRawPointer) -> Result, absent: Result) -> Result {
        address.map(use) ?? absent
    }

    private var address: UnsafeMutableRawPointer? {
        dlsym(UnsafeMutableRawPointer(bitPattern: -2), rawValue)
    }
}
