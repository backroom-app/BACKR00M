import SwiftUI
import QuartzCore
import Foundation
import os

// Literal port of MediaCoreUI/CAPackageView.swift (iOS 27.0.1, dyld cache 24A446).
// 0x1ce03a7a4
// 0x1ce0eb734
// 0x1ce0eb7e8
// 0x1ce0eb818

#if MCUI_APPLE_INTERNAL
extension MCUI {
    // swift_once initializer 0x1cdeb16c0; identifier is an address alias, not a recovered Apple source name.
    fileprivate static let bundle_0x1e7926bc8 = Bundle(identifier: "com.apple.MediaCoreUI") ?? Bundle.main

    // 0x1cdeb13fc
    fileprivate static func fn_0x1cdeb13fc() -> Logger {
        logger_0x1e7926788
    }
    // 0x1ce0ed66c
    fileprivate static let logger_0x1e7926788 = Logger(subsystem: "com.apple.amp.MediaCoreUI", category: "CAPackageView")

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

        // 0x1cded8884
        // 0x1cdee75c4
        // 0x1cdeef374
        // 0x1cdee4be4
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
                if let loggingContext = state.loggingContext {
                    MCUI.nowPlayingLogger.log("\(loggingContext, privacy: .public): \(packageName, privacy: .public) ViewState loaded package ") // 0x1cdee25b4
                }
            }
            return content
        }
    }

    // _CAPackageView: file-private struct 0x1ce245d0c.
    // Stored properties (field descriptor 0x1ce260878), declaration order:
    //   [0] let selectedState: String?
    //   [1] var _state: ObservedObject<ViewState>
    //   [2] var _colorScheme: Environment<ColorScheme>      (\.colorScheme)
    // 0x1cded8a58
    //   [4] var _scenePhase: Environment<ScenePhase>        (\.scenePhase)
    // 0x1cdecc560
    //   some(onChange)<some(onChange)<ModifiedContent<_CALayerView<CAPackageViewLayer>, _AppearanceActionModifier>, Optional<String>>, ScenePhase>
    fileprivate struct _CAPackageView: View {
        let selectedState: String?
        @ObservedObject var state: ViewState
        @Environment(\.colorScheme) var colorScheme: ColorScheme
        // 0x1ce20a048
        @Environment(\.mcui_0x1cded8a58) var foregroundColor: Color
        @Environment(\.scenePhase) var scenePhase: ScenePhase

        // bodytype: some(onChange)<some(onChange)<ModifiedContent<_CALayerView<CAPackageViewLayer>, _AppearanceActionModifier>, Optional<String>>, ScenePhase>
        // 0x1cdec7f38: _CALayerView(type: CAPackageViewLayer.self, onUpdate:), exported by SwiftUICore.
        // 0x1cdec7f7c: onAppear closure 0x1ce0eda00 -> 0x1ce0ec8e4.
        // 0x1cdec8024: onChange(of: selectedState, initial: false), old/new closure 0x1ce0eda18.
        // 0x1cdec8130: onChange(of: scenePhase, initial: false), zero-argument closure 0x1cded9120.
        // 0x1cdedc458..0x1cdedc4cc: fresh EnvironmentValues, colorScheme assigned, foregroundColor.resolve(in:).cgColor.
        var body: some View {
            let layerView = _CALayerView(type: CAPackageViewLayer.self) { layer in
                fn_1cdedbf4c(layer, state, colorScheme, foregroundColor)
            } // 0x1cdec7f38
            let appearedContent = ModifiedContent(content: layerView, modifier: _AppearanceActionModifier(appear: {
                fn_1ce0ec8e4(state, selectedState)
            }, disappear: nil)) // 0x1cdec7f7c
            let firstChanged = appearedContent.onChange(of: selectedState, initial: false) { oldValue, newValue in
                fn_1ce0ecd80(oldValue, newValue, state)
            } // 0x1cdec8024
            return firstChanged.onChange(of: scenePhase, initial: false) {
                fn_1cdeb6e6c(state, scenePhase, selectedState)
            } // 0x1cdec8130
        }
    }

    // 0x1cdedbf4c
    fileprivate static func fn_1cdedbf4c(_ layer: CAPackageViewLayer, _ state: ViewState, _ colorScheme: ColorScheme, _ foregroundColor: Color) {
        guard let package = state.package, let rootLayer = package.rootLayer else { return }
        if let loggingContext = state.loggingContext {
            let currentStateName = state.stateController?.stateOfLayer(rootLayer)?.name ?? "nil"
            fn_0x1cdeb13fc().log("\(loggingContext, privacy: .public): \(state.packageName ?? "nil", privacy: .public) CAPackageView _CALayerView update closure called with state \(currentStateName, privacy: .public)")
        }
        var environment = EnvironmentValues()
        environment.colorScheme = colorScheme
        layer.foregroundColor = foregroundColor.resolve(in: environment).cgColor
        layer.packageLayer = rootLayer
    }
    // 0x1ce0ec8e4
    fileprivate static func fn_1ce0ec8e4(_ state: ViewState, _ selectedState: String?) {
        if let loggingContext = state.loggingContext {
            MCUI.nowPlayingLogger.log("\(loggingContext, privacy: .public): \(state.packageName ?? "nil", privacy: .public) CAPackageView appeared, updating state to \(selectedState ?? "nil", privacy: .public)")
        }
    }
    // 0x1ce0ecd80
    fileprivate static func fn_1ce0ecd80(_ oldValue: String?, _ newValue: String?, _ state: ViewState) {
        // 0x1ce0ecebc
        if let loggingContext = state.loggingContext {
            // 0x1ce0ecf64
            MCUI.nowPlayingLogger.log("\(loggingContext, privacy: .public): \(state.packageName ?? "nil", privacy: .public) CAPackageView selected state changed from \(oldValue ?? "nil", privacy: .public) to \(newValue ?? "nil", privacy: .public)")
        }
    }
    // 0x1cdeb6e6c
    fileprivate static func fn_1cdeb6e6c(_ state: ViewState, _ scenePhase: ScenePhase, _ selectedState: String?) {
        if let loggingContext = state.loggingContext {
            MCUI.nowPlayingLogger.log("\(loggingContext, privacy: .public): \(state.packageName ?? "nil", privacy: .public) CAPackageView scene phase changed to \(String(describing: scenePhase), privacy: .public), updating state to \(selectedState ?? "nil", privacy: .public)")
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

        // 0x1cded7ea4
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
    // 0x1cdef1934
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
        // 0x1cdee2570
        func fn_1cdee2570(packageName: String, bundle: Bundle) {
            if let url = bundle.url(forResource: packageName, withExtension: "ca") {
                package = try? CAPackage.packageWithContentsOfURL(url, type: kCAPackageTypeCAMLBundle, options: nil)
            } else {
                package = nil
            }
            self.packageName = packageName
            if let loggingContext {
                MCUI.fn_0x1cdeb13fc().log("\(loggingContext, privacy: .public): \(packageName, privacy: .public) ViewState loaded package ")
            }
        }
    }

    // 0x1ce245bc4
    fileprivate class AnimatedViewState: ViewState {
        var animationTimer: Timer?
        var currentStateIndex: Int = 0 // 0x1ce0ebd18
    }

    // AnimatedCAPackageView: struct 0x1ce245d84, internal.
    // Stored properties (field descriptor 0x1ce2608c4), declaration order:
    //   [0] let packageName: String   [1] let isAnimating: Bool   [2] let selectedState: String?   [3] var _state: StateObject<AnimatedViewState>
    // 0x1ce0ec1b8
    struct AnimatedCAPackageView: View {
        let packageName: String
        let isAnimating: Bool
        let selectedState: String?
        @StateObject var state: AnimatedViewState

        var body: some View { // 0x1ce0ebd50
            let content = _CAPackageView(selectedState: selectedState, state: ObservedObject(wrappedValue: state.wrappedValue)) // 0x1ce0ebe4c..0x1ce0ebf40
            let appearedContent = ModifiedContent(content: content, modifier: _AppearanceActionModifier(appear: {
                // 0x1ce0ede1c
                MCUI.fn_1ce0ec0b4(isAnimating: isAnimating, state: state.wrappedValue)
            }, disappear: nil)) // 0x1ce0ebfa0..0x1ce0ebfb8
            return appearedContent.onChange(of: isAnimating, initial: false) { _, _ in // 0x1ce0ec054
                // 0x1ce0edd0c
                MCUI.fn_1ce0ec0b4(isAnimating: isAnimating, state: state.wrappedValue)
            }
        }
    }

    // 0x1ce0ec0b4
    fileprivate static func fn_1ce0ec0b4(isAnimating: Bool, state: AnimatedViewState) {
        if isAnimating {
            fn_1ce0ec610(state)
        } else {
            let oldTimer = state.animationTimer
            state.animationTimer = nil
            oldTimer?.invalidate()
        }
    }

    // 0x1ce0ec610
    fileprivate static func fn_1ce0ec610(_ state: AnimatedViewState) {
        let timer = Timer(timeInterval: 0.5, repeats: true) { [weak state] firedTimer in
            fn_1ce0ec770(firedTimer, state)
        }
        timer.fire()
        RunLoop.main.add(timer, forMode: .common) // 0x1ce0ec724
        let oldTimer = state.animationTimer
        state.animationTimer = timer
        oldTimer?.invalidate()
    }

    // 0x1ce0ec7e0
    fileprivate static func fn_1ce0ec7e0(_ state: AnimatedViewState?) -> Bool {
        guard let state else { return true }
        fn_1ce0ec1fc(state)
        return false
    }

    // 0x1ce0ec1fc
    fileprivate static func fn_1ce0ec1fc(_ state: ViewState) {
        guard let currentState = state.currentState else { return }
        guard let index = ((state.package?.rootLayer?.states as? [Any]).flatMap { fn_1ce0eba0c($0) } ?? [])
            .firstIndex(of: currentState) else { return }
        let count = ((state.package?.rootLayer?.states as? [Any]).flatMap { fn_1ce0eba0c($0) } ?? []).count
        let next = (index + 1) % count
        let nextState = ((state.package?.rootLayer?.states as? [Any]).flatMap { fn_1ce0eba0c($0) } ?? [])[next]
        fn_1ce0ebb24(state, nextState)
    }

    // 0x1ce0ebb24
    fileprivate static func fn_1ce0ebb24(_ state: ViewState, _ newValue: CAState?) {
        state.currentState = newValue
    }

    // 0x1ce0eba0c
    fileprivate static func fn_1ce0eba0c(_ values: [Any]) -> [CAState]? {
        var result: [CAState] = []
        result.reserveCapacity(values.count)
        for value in values {
            guard let element = value as? CAState else { return nil }
            result.append(element)
        }
        return result
    }

    // 0x1ce0ec770
    fileprivate static func fn_1ce0ec770(_ timer: Timer, _ state: AnimatedViewState?) {
        _ = MainActor.assumeIsolated({
            // 0x1ce0ed43c
            fn_1ce0ec7e0(state)
        }, file: "MediaCoreUI/CAPackageView.swift", line: 175) // 0x1ce0eb2a8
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
