import SwiftUI
import QuartzCore
import Foundation

// Literal port of MediaCoreUI/CAPackageView.swift (iOS 27.0.1, dyld cache 24A446).
// Private QuartzCore/SwiftUI symbols live only inside #if MCUI_APPLE_INTERNAL.
// UNREAD markers mark every body or symbol that is not yet read.
// 0x1ce03a7a4 -> 0x1ce0eb5ec is the StateObject creation thunk, capturing loggingContext.
// 0x1ce0eb734..0x1ce0eb818 finds <packageName>.ca via Bundle.URLForResource:withExtension:,
// then loads with CAPackage.packageWithContentsOfURL:type:options:error: (options nil; type constant UNREAD).

#if MCUI_APPLE_INTERNAL
extension MCUI {
    // swift_once initializer 0x1cdeb16c0; identifier is an address alias, not a recovered Apple source name.
    fileprivate static let bundle_0x1e7926bc8 = Bundle(identifier: "com.apple.MediaCoreUI") ?? Bundle.main

    // CAPackageView: struct 0x1ce245cc4, internal.
    // Stored properties (field descriptor 0x1ce260834), declaration order:
    //   [0] let packageName: String
    //   [1] var selectedState: String?
    //   [2] _state: StateObject<ViewState>   (17 bytes: autoclosure thunk 16 + Bool 1; access level not in metadata)
    // body: witness 0x1cdedd868 is `b 0x1cded8884`; real body 0x1cded8884.
    struct CAPackageView: View {
        let packageName: String
        var selectedState: String?
        @StateObject fileprivate var state: ViewState

        // 0x1cdeef728: packageName, selectedState, StateObject autoclosure in that order.
        // The thunk 0x1ce03a7a4 calls 0x1ce0eb5ec with captured loggingContext.
        // These initializer labels are explicit local port API; stripped source labels cannot be recovered.
        init(packageName: String, selectedState: String?, loggingContext: String) {
            self.packageName = packageName
            self.selectedState = selectedState
            _state = StateObject(wrappedValue: ViewState(loggingContext: loggingContext))
        }

        // body 0x1cded8884: reads self._state.wrappedValue (helpers 0x1cdee75c4, 0x1cdeef374, 0x1cdee4be4 UNREAD),
        // then builds _CAPackageView(selectedState:, state: ObservedObject(wrappedValue:)).
        // bodytype: _CAPackageView
        var body: some View {
            let content = _CAPackageView(selectedState: selectedState, state: state) // 0x1cded88a4..0x1cded89e4
            // 0x1cded89e8..0x1cded8a0c -> 0x1cdee249c; retry while package is nil, not on packageName changes.
            if state.package == nil {
                // 0x1cdee2570 -> 0x1ce0eb650; Bundle lookup then throwing CAPackage bridge 0x1ce0ed458.
                if let url = MCUI.bundle_0x1e7926bc8.url(forResource: packageName, withExtension: "ca") {
                    state.package = try? CAPackage.packageWithContentsOfURL(url, type: kCAPackageTypeCAMLBundle, options: nil)
                } else {
                    state.package = nil
                }
                state.packageName = packageName // 0x1cdee259c..0x1cdee25b0, after package's observer initializes controller/state.
                // UNREAD 0x1cdee25b4..0x1cdee2780 diagnostic logger; rendering mutations above are read.
            }
            return content
        }
    }

    // _CAPackageView: file-private struct 0x1ce245d0c.
    // Stored properties (field descriptor 0x1ce260878), declaration order:
    //   [0] let selectedState: String?
    //   [1] var _state: ObservedObject<ViewState>
    //   [2] var _colorScheme: Environment<ColorScheme>      (\.colorScheme)
    //   [3] var _foregroundColor: Environment<Color>        (UNREAD: key path, see CAPackageViewForegroundColorKey)
    //   [4] var _scenePhase: Environment<ScenePhase>        (\.scenePhase)
    // body: witness 0x1cdecc560 is `b 0x1cdec7cd8` (UNREAD). bodytype:
    //   some(onChange)<some(onChange)<ModifiedContent<_CALayerView<CAPackageViewLayer>, _AppearanceActionModifier>, Optional<String>>, ScenePhase>
    fileprivate struct _CAPackageView: View {
        let selectedState: String?
        @ObservedObject var state: ViewState
        @Environment(\.colorScheme) var colorScheme: ColorScheme
        // 0x1ce20a048's getter resolves to 0x1cded8a58 and indexes CAPackageViewForegroundColorKey.
        @Environment(\.mcui_0x1cded8a58) var foregroundColor: Color
        @Environment(\.scenePhase) var scenePhase: ScenePhase

        // bodytype: some(onChange)<some(onChange)<ModifiedContent<_CALayerView<CAPackageViewLayer>, _AppearanceActionModifier>, Optional<String>>, ScenePhase>
        // 0x1cdec7f38: _CALayerView(type: CAPackageViewLayer.self, onUpdate:), exported by SwiftUICore.
        // 0x1cdec7f7c: onAppear closure 0x1ce0eda00 -> 0x1ce0ec8e4.
        // 0x1cdec8024: onChange(of: selectedState, initial: false), old/new closure 0x1ce0eda18.
        // 0x1cdec8130: onChange(of: scenePhase, initial: false), zero-argument closure 0x1cded9120.
        // 0x1cdedc458..0x1cdedc4cc: fresh EnvironmentValues, colorScheme assigned, foregroundColor.resolve(in:).cgColor.
        var body: some View {
            let layerView = _CALayerView(type: CAPackageViewLayer.self) { _ in
                // UNREAD 0x1cdec0838
            } // 0x1cdec7f38
            let appearedContent = ModifiedContent(content: layerView, modifier: _AppearanceActionModifier(appear: {
                // UNREAD 0x1ce0eda00
            }, disappear: nil)) // 0x1cdec7f7c
            let firstChanged = appearedContent.onChange(of: selectedState, initial: false) { _, _ in
                // UNREAD 0x1ce0eda18
            } // 0x1cdec8024
            return firstChanged.onChange(of: scenePhase, initial: false) {
                // UNREAD 0x1cded9120
            } // 0x1cdec8130
        }
    }

    // CAPackageViewLayer: file-private ObjC class, superclass CALayer (So7CALayerC).
    // ObjC name _TtC11MediaCoreUIP33_F4C8615D44A19A30266CA641FD3263FC18CAPackageViewLayer.
    // Ivars (ObjC order): packageLayer (CALayer?, So7CALayerCSg), foregroundColor (CGColor?, Optional<CGColor>).
    // Methods: init 0x1ce0ed20c, initWithLayer: 0x1ce0ed268, initWithCoder: 0x1ce0ed31c, layoutSublayers 0x1cded2028 -> 0x1cded1e48.
    // .cxx_destruct 0x1ce0ed3e8 is compiler-generated ivar release, not ported.
    fileprivate class CAPackageViewLayer: CALayer {
        var packageLayer: CALayer? {
            didSet {
                // 0x1cdedc4f8..0x1cdedc534: setter removes old, adds new, then calls 0x1cdee597c.
                oldValue?.removeFromSuperlayer()
                if let packageLayer { addSublayer(packageLayer) }
                // 0x1cdee597c, inlined to avoid inventing a source helper name.
                CATransaction.begin()
                CATransaction.setDisableActions(true)
                if let foregroundColor {
                    let filter = CAFilter(type: kCAFilterColorMonochrome)
                    filter.setValue(0, forKey: kCAFilterInputBias)
                    filter.setValue(1, forKey: kCAFilterInputAmount)
                    filter.setValue(foregroundColor, forKey: kCAFilterInputColor)
                    self.packageLayer?.filters = [filter]
                } else {
                    self.packageLayer?.filters = []
                }
                CATransaction.commit()
            }
        }
        var foregroundColor: CGColor? {
            didSet {
                // 0x1cdedc4d0..0x1cdedc4f0 -> 0x1cdee597c; all constants exported by QuartzCore.
                CATransaction.begin()
                CATransaction.setDisableActions(true)
                if let foregroundColor {
                    let filter = CAFilter(type: kCAFilterColorMonochrome)
                    filter.setValue(0, forKey: kCAFilterInputBias)
                    filter.setValue(1, forKey: kCAFilterInputAmount)
                    filter.setValue(foregroundColor, forKey: kCAFilterInputColor)
                    packageLayer?.filters = [filter]
                } else {
                    packageLayer?.filters = []
                }
                CATransaction.commit()
            }
        }

        // 0x1ce0ed20c: packageLayer = nil; foregroundColor = nil; [super init]
        override init() {
            super.init()
        }

        // 0x1ce0ed268 (-initWithLayer:). Bridging helpers 0x1cded7ea4 (Any unboxing) UNREAD, not ported.
        override init(layer: Any) {
            super.init(layer: layer)
        }

        // 0x1ce0ed31c (-initWithCoder:): packageLayer = nil; foregroundColor = nil; [super initWithCoder:]
        required init?(coder: NSCoder) {
            super.init(coder: coder)
        }

        // 0x1cded2028 -> 0x1cded1e48. [super layoutSublayers]; if packageLayer != nil, fit it to self:
        // aspect(self) = w/h, aspect(pkg) = w/h; scale = (aspect(self) >= aspect(pkg)) ? selfH/pkgH : selfW/pkgW;
        // packageLayer.transform = CATransform3DMakeAffineTransform(CGAffineTransformMakeScale(scale, scale));
        // packageLayer.position = (CGRectGetMidX(bounds), CGRectGetMidY(bounds)).
        override func layoutSublayers() {
            super.layoutSublayers()
            if let packageLayer {
                let selfBounds = bounds
                let pkgBounds = packageLayer.bounds
                let scale: CGFloat
                if CGRectGetWidth(selfBounds) / CGRectGetHeight(selfBounds) >= CGRectGetWidth(pkgBounds) / CGRectGetHeight(pkgBounds) {
                    scale = CGRectGetHeight(selfBounds) / CGRectGetHeight(pkgBounds)
                } else {
                    scale = CGRectGetWidth(selfBounds) / CGRectGetWidth(pkgBounds)
                }
                packageLayer.transform = CATransform3DMakeAffineTransform(CGAffineTransformMakeScale(scale, scale))
                packageLayer.position = CGPoint(x: CGRectGetMidX(bounds), y: CGRectGetMidY(bounds))
            }
        }
    }

    // CAPackageViewForegroundColorKey: file-private struct 0x1ce245ce8, EnvironmentKey, Value = Color (witness 0x1ce21a7b1).
    // defaultValue getter 0x1cdee4e80 -> once initializer 0x1ce0ed610: Color.primary.
    // _valuesEqual 0x1cdef1934 remains UNREAD.
    fileprivate struct CAPackageViewForegroundColorKey: EnvironmentKey {
        static let defaultValue: Color = .primary
        #if MCUI_APPLE_INTERNAL
        static func _valuesEqual(_ lhs: Color, _ rhs: Color) -> Bool {
            lhs == rhs // 0x1cdef1994
        }
        #endif
    }

    // ViewState support class 0x1ce245ae0; fields in descriptor order (0x10..0x40).
    // StateObject thunk 0x1ce03a7a4 -> initializer 0x1ce0eb5ec: all fields nil, then loggingContext assigned.
    // Source initializer labels are stripped; loggingContext is the local port's explicit API label.
    fileprivate class ViewState: ObservableObject {
        var packageName: String?
        var loggingContext: String?
        var stateController: CAStateController?
        var package: CAPackage? {
            didSet {
                // 0x1ce0eb870..0x1ce0eba08: initialize controller; cast the entire states array, then select first.
                guard let rootLayer = package?.rootLayer else {
                    stateController = nil
                    return
                }
                stateController = CAStateController(layer: rootLayer)
                currentState = (package?.rootLayer?.states as? [CAState] ?? []).first
            }
        }
        var currentState: CAState? {
            didSet {
                // 0x1ce0ebb24..0x1ce0ebc7c: NSObject equality (not identity); nil never applies a state.
                guard currentState != oldValue, let currentState else { return }
                let animationsEnabled = UIView.areAnimationsEnabled
                stateController?.setState(currentState, ofLayer: package?.rootLayer,
                                          transitionSpeed: animationsEnabled ? Float(1) : Float(0))
            }
        }

        init(loggingContext: String?) { // 0x1ce0eb5ec
            self.loggingContext = loggingContext
        }
        // UNREAD 0x1ce0eb650 package lookup's caller/bundle and package didSet state initialization.
    }

    // AnimatedCAPackageView: struct 0x1ce245d84, internal.
    // Stored properties (field descriptor 0x1ce2608c4), declaration order:
    //   [0] let packageName: String   [1] let isAnimating: Bool   [2] let selectedState: String?   [3] var _state: StateObject<AnimatedViewState>
    // body 0x1ce0ec1b8 (UNREAD). bodytype: some(onChange)<ModifiedContent<_CAPackageView, _AppearanceActionModifier>, Bool>
    struct AnimatedCAPackageView: View {
        let packageName: String
        let isAnimating: Bool
        let selectedState: String?
        @StateObject var state: AnimatedViewState

        var body: Never {
            fatalError("UNREAD 0x1ce0ec1b8")
        }
    }
}
#endif

// 0x1ce0eb7e8: type is QuartzCore's exported kCAPackageTypeCAMLBundle (GOT 0x1e0102f18).
// 0x1ce0ed458 is the compiler's throwing bridge for +[CAPackage packageWithContentsOfURL:type:options:error:].
// No standalone loading helper is added: the observed caller passes options nil.
#if MCUI_APPLE_INTERNAL
fileprivate extension EnvironmentValues {
    // Address alias for stripped source property name; exact getter 0x1cded8a58.
    var mcui_0x1cded8a58: Color { self[MCUI.CAPackageViewForegroundColorKey.self] }
}
#endif

#if MCUI_UNREAD
extension CAPackageView {  // 0x1cdec7cd8
    var body: some View {  // 0x1cdec7cd8
        let stateCopy = selfStateField  // 0x1cdec7ee0
        let layerType = layerTypeMetadata  // 0x1cdec7ed0
        // UNREAD 0x1cdec0838
        let layerView = _CALayerView(type: layerType, onUpdate: layerUpdateAction(captured: stateCopy))  // 0x1cdec7f38
        let appearAction = appearActionCaptured  // 0x1cdec7f8c
        // UNREAD 0x1ce0eda00
        let appearModifier = _AppearanceActionModifier(appear: appearAction, disappear: nil)  // 0x1cdec7f8c
        let appearedContent = ModifiedContent(content: layerView, modifier: appearModifier)  // 0x1cdec7f8c
        let firstChangeValue = stateCopy  // 0x1cdec8008
        let firstChanged = appearedContent.onChange(of: firstChangeValue, initial: false) { oldValue, newValue in  // 0x1cdec8024
            // UNREAD 0x1ce0eda18
        }  // 0x1cdec8024
        let secondChangeValue = stateCopy  // 0x1cdec8130
        let secondChanged = firstChanged.onChange(of: secondChangeValue, initial: false) {  // 0x1cdec8130
            // UNREAD 0x1cded9120
        }  // 0x1cdec8130
        return secondChanged  // 0x1cdec8170
    }  // 0x1cdec8170
}  // 0x1cdec7cd8

extension CAPackageView {  // 0x1ce0ec1b8
    var innerBody: some View {  // 0x1ce0ec1b8
        let bodyInput = selfCopyForInnerBody  // 0x1ce0ec1cc
        // UNREAD 0x1ce0ebd50
        return innerBodyOfPackage(bodyInput)  // 0x1ce0ec1e8
    }  // 0x1ce0ec1f8
}  // 0x1ce0ec1b8
extension CAPackageViewForegroundColorKey { // 0x1cdef1934
    static func _valuesEqual(lhsWord0: UInt, lhsWord1: UInt, rhsWord0: UInt, rhsWord1: UInt) -> Bool { // 0x1cdef1934
        let savedRhsWord1 = rhsWord1 // 0x1cdef194c
        let savedRhsWord0 = rhsWord0 // 0x1cdef1950
        let savedLhsWord1 = lhsWord1 // 0x1cdef1954
        let savedLhsWord0 = lhsWord0 // 0x1cdef1958
        let valueTypeMetadataResult = valueTypeMetadataAccessor() // 0x1cdef195c
        let valueTypeMetadata = valueTypeMetadataResult // 0x1cdef1960
        let argumentWord0 = savedLhsWord0 // 0x1cdef1964
        let argumentWord1 = savedLhsWord1 // 0x1cdef1968
        let argumentWord2 = savedRhsWord0 // 0x1cdef196c
        let argumentWord3 = savedRhsWord1 // 0x1cdef1970
        return swiftUIEnvironmentKeyValuesEqualDefault(argumentWord0, argumentWord1, argumentWord2, argumentWord3, valueTypeMetadata) // 0x1cdef1994
    } // 0x1cdef1994
} // 0x1cdef1994
extension Bundle { // 0x1ce0eb650
    func loadNamedCAPackage(packageNameWord0: UInt, packageNameWord1: UInt) -> CAPackage? { // 0x1ce0eb650
        let bundleReceiver = self // 0x1ce0eb670
        let packageNameWordInX25 = packageNameWord1 // 0x1ce0eb674
        let packageNameWordInX26 = packageNameWord0 // 0x1ce0eb678
        let metadataRequestZero: UInt = 0 // 0x1ce0eb67c
        let urlType = urlTypeMetadataAccessor(metadataRequestZero) // 0x1ce0eb680
        let urlTypeInX19 = urlType // 0x1ce0eb684
        var metadataPointerInX9 = urlType // 0x1ce0eb688
        metadataPointerInX9 = metadataPointerInX9 - 8 // 0x1ce0eb68c
        let valueWitnessTableSlot = load(metadataPointerInX9) // 0x1ce0eb68c
        let urlValueWitnessTable = valueWitnessTableSlot // 0x1ce0eb6b4
        let urlSize = urlValueWitnessTable.size // 0x1ce0eb6c8
        var stackProbeInX9 = urlSize // 0x1ce0eb6cc
        unidentifiedStackProbeThroughGOTSlot(stackProbeInX9) // 0x1ce0eb6dc
        let stackPointerForFirstBuffer = stackPointer // 0x1ce0eb6e0
        let roundingSumInX10 = urlSize + 0xf // 0x1ce0eb6e4
        let alignedSizeInX12 = roundingSumInX10 & ~0xf // 0x1ce0eb6e8
        let urlCopyForCall = stackPointerForFirstBuffer - alignedSizeInX12 // 0x1ce0eb6ec
        stackPointer = urlCopyForCall // 0x1ce0eb6f0
        stackProbeInX9 = urlSize // 0x1ce0eb6f4
        unidentifiedStackProbeThroughGOTSlot(stackProbeInX9) // 0x1ce0eb704
        let stackPointerForSecondBuffer = stackPointer // 0x1ce0eb708
        let urlFromBundle = stackPointerForSecondBuffer - alignedSizeInX12 // 0x1ce0eb70c
        stackPointer = urlFromBundle // 0x1ce0eb710
        stackProbeInX9 = urlSize // 0x1ce0eb714
        unidentifiedStackProbeThroughGOTSlot(stackProbeInX9) // 0x1ce0eb724
        let stackPointerForThirdBuffer = stackPointer // 0x1ce0eb728
        let urlTakenFromBundle = stackPointerForThirdBuffer - alignedSizeInX12 // 0x1ce0eb72c
        stackPointer = urlTakenFromBundle // 0x1ce0eb730
        let nameArgument0 = packageNameWordInX26 // 0x1ce0eb734
        let nameArgument1 = packageNameWordInX25 // 0x1ce0eb738
        let nsPackageNameResult = bridgeSwiftStringToNSString(nameArgument0, nameArgument1) // 0x1ce0eb73c
        let nsPackageName = nsPackageNameResult // 0x1ce0eb740
        let extensionWord0: UInt = 0x6163 // 0x1ce0eb744
        let extensionWord1: UInt = 0xE200000000000000 // 0x1ce0eb748
        let nsExtensionResult = bridgeSwiftStringToNSString(extensionWord0, extensionWord1) // 0x1ce0eb74c
        let nsExtension = nsExtensionResult // 0x1ce0eb750
        let nsURLFromBundleResult = objcMsgSendURLForResourceWithExtension(bundleReceiver, nsPackageName, nsExtension) // 0x1ce0eb760
        var nsURLInX24 = nsURLFromBundleResult // 0x1ce0eb76c
        if nsURLInX24 == nil { return nil } // 0x1ce0eb778
        let indirectReturnSlotForURL = urlFromBundle // 0x1ce0eb77c
        urlFromBundle = bridgeNSURLToSwiftURL(nsURLInX24) // 0x1ce0eb784
        let urlValueWitnessTableAgain = urlValueWitnessTable // 0x1ce0eb78c
        let initializeWithTakeSlot = urlValueWitnessTableAgain.initializeWithTake // 0x1ce0eb790
        initializeWithTakeSlot(urlTakenFromBundle, urlFromBundle, urlTypeInX19) // 0x1ce0eb7a8
        let classLookupArgument0: UInt = 0 // 0x1ce0eb7bc
        let classLookupArgument1: UInt = 0x1e790c028 // 0x1ce0eb7b0
        let classLookupArgument2: UInt = 0x1e0102380 // 0x1ce0eb7b8
        let caPackageClassObject = unidentifiedClassLookup(classLookupArgument0, classLookupArgument1, classLookupArgument2) // 0x1ce0eb7c0
        let caPackageClassObjectInX21 = caPackageClassObject // 0x1ce0eb7c4
        let initializeWithCopySlot = urlValueWitnessTableAgain.initializeWithCopy // 0x1ce0eb7cc
        initializeWithCopySlot(urlCopyForCall, urlTakenFromBundle, urlTypeInX19) // 0x1ce0eb7e4
        let typeConstantPageBase: UInt = 0x1e0102000 // 0x1ce0eb7e8
        let typeConstantPointerSlot = load(0x1e0102f18) // 0x1ce0eb7ec
        let typeConstantNSString = load(typeConstantPointerSlot) // 0x1ce0eb7f0
        let (typeWord0, typeWord1) = bridgeNSStringToSwiftString(typeConstantNSString) // 0x1ce0eb7f4
        let stringArgument2 = typeWord0 // 0x1ce0eb7f8
        let stringArgument3 = typeWord1 // 0x1ce0eb7fc
        let packageLoadURL = urlCopyForCall // 0x1ce0eb800
        let packageLoadTypeWord0 = stringArgument2 // 0x1ce0eb804
        let packageLoadTypeWord1 = stringArgument3 // 0x1ce0eb808
        let packageLoadOptions: UInt = 0 // 0x1ce0eb80c
        let packageLoadSwiftSelf = caPackageClassObjectInX21 // 0x1ce0eb810
        var packageLoadErrorInX21: Error? = nil // 0x1ce0eb814
        let packageLoadResult = caPackageClassLoadWithContentsOfURL(packageLoadURL, packageLoadTypeWord0, packageLoadTypeWord1, packageLoadOptions, packageLoadSwiftSelf, &packageLoadErrorInX21) // 0x1ce0eb818
        let resultInX20 = packageLoadResult // 0x1ce0eb81c
        let destroySlot = urlValueWitnessTableAgain.destroy // 0x1ce0eb820
        destroySlot(urlTakenFromBundle, urlTypeInX19) // 0x1ce0eb834
        if packageLoadErrorInX21 == nil { return resultInX20 } // 0x1ce0eb838
        swiftErrorRelease(packageLoadErrorInX21) // 0x1ce0eb840
        return nil // 0x1ce0eb844
    } // 0x1ce0eb844
} // 0x1ce0eb844
#endif
