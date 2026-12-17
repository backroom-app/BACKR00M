import Darwin

enum PrivateSymbol: String, CaseIterable {
    case linearGradientInit = "$s7SwiftUI14LinearGradientV8gradient10startPoint03endG0AcA0D0V_AA04UnitG0VAJtcfC"
    case gradientStopInit = "$s7SwiftUI8GradientV4StopV5color8locationAeA5ColorV_12CoreGraphics7CGFloatVtcfC"
    case gradientStopsInit = "$s7SwiftUI8GradientV5stopsACSayAC4StopVG_tcfC"
    case gradientColorsInit = "$s7SwiftUI8GradientV6colorsACSayAA5ColorVG_tcfC"
    case uiEnhancedLandscapeEnabled = "_UIEnhancedLandscapeEnabled"
    case mobileGestaltCurrentDevice = "MobileGestalt_get_current_device"
    case mobileGestaltHasExtendedColorDisplay = "MobileGestalt_get_hasExtendedColorDisplay"
    case mobileGestaltProductType = "MGGetProductType"
    case metalContextMetadata = "$s11MediaCoreUI12MetalContextVMa"
    case metalContextShared = "$s11MediaCoreUI12MetalContextV6sharedACSgvgZ"
    case metalContextDevice = "$s11MediaCoreUI12MetalContextV6deviceSo9MTLDevice_pvg"
    case metalContextSupportsBGRA10 = "$s11MediaCoreUI12MetalContextV14supportsBGRA10Sbvg"
    case backdropViewConfigurationMetadata = "$s11MediaCoreUI8BackdropO17ViewConfigurationVMa"
    case backdropPerformanceConcessions = "$s11MediaCoreUI8BackdropO22PerformanceConcessionsSi24preferredFramesPerSecond_Si010transitionhiJ0Si14blurDownsampletvgZ"
    case compositeRendererMetadata = "$s11MediaCoreUI8BackdropO17CompositeRendererCMa"
    case compositeRendererInit = "$s11MediaCoreUI8BackdropO17CompositeRendererC7context13configurationAeA12MetalContextV_AC17ViewConfigurationVSgtcfc"
    case compositeRendererSetObserver = "$s11MediaCoreUI8BackdropO17CompositeRendererC8observerAA0D8Observer_pSgvsTj"
    case compositeRendererSetPlaceholderColor = "$s11MediaCoreUI8BackdropO17CompositeRendererC19setPlaceholderColor_8animatedySo7UIColorC_SbtF"
    case compositeRendererSetFramebufferPixelFormat = "$s11MediaCoreUI8BackdropO17CompositeRendererC22framebufferPixelFormatSo08MTLPixelI0VvsTj"
    case compositeRendererCrossfadeDuration = "$s11MediaCoreUI8BackdropO17CompositeRendererC17crossfadeDurationSfvgTj"
    case compositeRendererSetCrossfadeDuration = "$s11MediaCoreUI8BackdropO17CompositeRendererC17crossfadeDurationSfvsTj"
    case compositeRendererIsBehindLyrics = "$s11MediaCoreUI8BackdropO17CompositeRendererC14isBehindLyricsSbvgTj"
    case compositeRendererSetIsBehindLyrics = "$s11MediaCoreUI8BackdropO17CompositeRendererC14isBehindLyricsSbvsTj"
    case compositeRendererSpectrumAnalysis = "$s11MediaCoreUI8BackdropO17CompositeRendererC16spectrumAnalysisAA08SpectrumH0CvgTj"
    case compositeRendererPreferredFramesPerSecond = "$s11MediaCoreUI8BackdropO17CompositeRendererC24preferredFramesPerSecond3forSiSo9MTLDevice_p_tFTj"
    case compositeRendererContext = "$s11MediaCoreUI8BackdropO17CompositeRendererC7contextAA12MetalContextVvg"
    case compositeRendererSetImage = "$s11MediaCoreUI8BackdropO17CompositeRendererC8setImage_8animatedySo7UIImageCSg_SbtF"
    case spectrumAnalysisSetDelayCount = "$s11MediaCoreUI16SpectrumAnalysisC10delayCountSivsTj"
    case imageViewWitnessTable = "$s7SwiftUI5ImageVAA4ViewAAWP"
    case anyViewInit = "$s7SwiftUI7AnyViewVyACxcAA0D0RzlufC"
    case viewMCUI = "$s7SwiftUI4ViewP09MediaCoreB0E4mcuiAD13MCUINamespaceVyxGvg"
    case mcuiNamespaceMetadata = "$s11MediaCoreUI13MCUINamespaceVMa"
    case mcuiMotionCollection = "$s11MediaCoreUI13MCUINamespaceVAA05SwiftC04ViewRzlE16motionCollection6policyQrAA20MotionPlaybackPolicyO_tF"
    case mcuiMotionCollectionDescriptor = "$s11MediaCoreUI13MCUINamespaceVAA05SwiftC04ViewRzlE16motionCollection6policyQrAA20MotionPlaybackPolicyO_tFQOMQ"
    case motionPlaybackPolicyMetadata = "$s11MediaCoreUI20MotionPlaybackPolicyOMa"
    case motionPlaybackPolicyCustomCase = "$s11MediaCoreUI20MotionPlaybackPolicyO6customyACSb_tcACmFWC"
    case artworkBackgroundMetadata = "$s11MediaCoreUI27NowPlayingArtworkBackgroundVMa"
    case artworkBackgroundAspectRatioMetadata = "$s11MediaCoreUI27NowPlayingArtworkBackgroundV0F11AspectRatioVMa"
    case artworkBackgroundSquare = "$s11MediaCoreUI27NowPlayingArtworkBackgroundV0F11AspectRatioV6squareAEyx_GvgZ"
    case artworkBackgroundTall3x4 = "$s11MediaCoreUI27NowPlayingArtworkBackgroundV0F11AspectRatioV7tall3x4AEyx_GvgZ"
    case artworkBackgroundInit = "$s11MediaCoreUI27NowPlayingArtworkBackgroundV8videoURL16showsPlainMotion07maximumL4Size18artworkAspectRatio9staticArtACyxG10Foundation0I0VSg_SbSo6CGSizeVSgAC0fpQ0Vyx_GxyXEtcfC"
    case artworkBackgroundViewConformance = "$s11MediaCoreUI27NowPlayingArtworkBackgroundVyxG05SwiftC04ViewAAMc"
    case sizeDescription = "$sSo6CGSizeV11MediaCoreUIE11descriptionSSvg"
    case uiPresentationControllerDismissalTransitionDidEndCompletedKey = "UIPresentationControllerDismissalTransitionDidEndCompletedKey"
    case caPackageTypeArchive = "kCAPackageTypeArchive"
    case caContentsFormatA8 = "kCAContentsFormatA8"
    case uiRoundToScale = "UIRoundToScale"
    case uiRectCenteredYInRectScale = "UIRectCenteredYInRectScale"
    case ctFontGetLanguageAwareOutsets = "CTFontGetLanguageAwareOutsets"
    case ctFontCopySystemUIFontExcessiveLineHeightCharacterSet = "CTFontCopySystemUIFontExcessiveLineHeightCharacterSet"
    case ctRunGetFont = "CTRunGetFont"
    case layerMCUI = "$sSo7CALayerC11MediaCoreUIE4mcuiAC13MCUINamespaceVyABGvg"
    case layerSnapshotFunction = "$s11MediaCoreUI13MCUINamespaceVAASo7CALayerCRszlE8snapshotSo7UIImageCyYaKFTu"

    static let deviceOnly: Set<PrivateSymbol> = [.uiEnhancedLandscapeEnabled]

    var isPresent: Bool { address != nil }

    func resolved<Result>(_ use: (UnsafeMutableRawPointer) -> Result, absent: Result) -> Result {
        address.map(use) ?? absent
    }

    nonisolated(unsafe) private static let mediaCoreUI = dlopen("/System/Library/PrivateFrameworks/MediaCoreUI.framework/MediaCoreUI", RTLD_LAZY)

    private var address: UnsafeMutableRawPointer? {
        if rawValue.hasPrefix("$s11MediaCoreUI") && Self.mediaCoreUI == nil { return nil }
        return dlsym(UnsafeMutableRawPointer(bitPattern: -2), rawValue)
    }
}
