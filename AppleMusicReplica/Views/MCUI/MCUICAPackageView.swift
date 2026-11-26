import SwiftUI
import QuartzCore
import Foundation
import os

// 0x1ce03a7a4
// 0x1ce0eb734
// 0x1ce0eb7e8
// 0x1ce0eb818

#if MCUI_APPLE_INTERNAL
extension MCUI {
    // 0x1cdeb16c0
    fileprivate static let bundle_0x1e7926bc8 = Bundle(identifier: "com.apple.MediaCoreUI") ?? Bundle.main

    // 0x1cdeb13fc
    fileprivate static func fn_0x1cdeb13fc() -> Logger {
        logger_0x1e7926788
    }
    // 0x1ce0ed66c
    fileprivate static let logger_0x1e7926788 = Logger(subsystem: "com.apple.amp.MediaCoreUI", category: "CAPackageView")

    // 0x1ce245cc4
    // 0x1ce260834
    // 0x1cdedd868, 0x1cded8884
    struct CAPackageView: View {
        let packageName: String
        var selectedState: String?
        @StateObject fileprivate var state: ViewState

        // 0x1cdeef728
        // 0x1ce03a7a4, 0x1ce0eb5ec
        init(packageName: String, selectedState: String?, loggingContext: String) {
            self.packageName = packageName
            self.selectedState = selectedState
            _state = StateObject(wrappedValue: ViewState(loggingContext: loggingContext))
        }

        // 0x1cded8884
        // 0x1cdee75c4
        // 0x1cdeef374
        // 0x1cdee4be4
        var body: some View {
            let content = _CAPackageView(selectedState: selectedState, state: state) // 0x1cded88a4..0x1cded89e4
            // 0x1cded89e8, 0x1cded8a0c, 0x1cdee249c
            if state.package == nil {
                // 0x1cdee2570, 0x1ce0eb650, 0x1ce0ed458
                if let url = MCUI.bundle_0x1e7926bc8.url(forResource: packageName, withExtension: "ca") {
                    state.package = try? CAPackage(contentsOf: url, type: kCAPackageTypeCAMLBundle, options: nil)
                } else {
                    state.package = nil
                }
                state.packageName = packageName   // 0x1cdee259c, 0x1cdee25b0
                if let loggingContext = state.loggingContext {
                    MCUI.nowPlayingLogger.log("\(loggingContext, privacy: .public): \(packageName, privacy: .public) ViewState loaded package ") // 0x1cdee25b4
                }
            }
            return content
        }
    }

    // 0x1ce245d0c
    // 0x1ce260878
    // 0x1cded8a58
    // 0x1cdecc560
    fileprivate struct _CAPackageView: View {
        let selectedState: String?
        @ObservedObject var state: ViewState
        @Environment(\.colorScheme) var colorScheme: ColorScheme
        // 0x1ce20a048
        @Environment(\.mcui_0x1cded8a58) var foregroundColor: Color
        @Environment(\.scenePhase) var scenePhase: ScenePhase

        // 0x1cdec7f38
        // 0x1cdec7f7c, 0x1ce0eda00, 0x1ce0ec8e4
        // 0x1cdec8024, 0x1ce0eda18
        // 0x1cdec8130, 0x1cded9120
        // 0x1cdedc458, 0x1cdedc4cc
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
            let currentStateName = state.stateController?.state(of: rootLayer)?.name ?? "nil"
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
        if let selectedState { state.fn_1cdecd790(selectedState) }   // 0x1ce0ecd34, 0x1ce0ecd3c
    }
    // 0x1ce0ecd80
    fileprivate static func fn_1ce0ecd80(_ oldValue: String?, _ newValue: String?, _ state: ViewState) {
        // 0x1ce0ecebc
        if let loggingContext = state.loggingContext {
            // 0x1ce0ecf64
            MCUI.nowPlayingLogger.log("\(loggingContext, privacy: .public): \(state.packageName ?? "nil", privacy: .public) CAPackageView selected state changed from \(oldValue ?? "nil", privacy: .public) to \(newValue ?? "nil", privacy: .public)")
        }
        if let newValue { state.fn_1cdecd790(newValue) }   // 0x1ce0ed1c8
    }
    // 0x1cdeb6e6c
    fileprivate static func fn_1cdeb6e6c(_ state: ViewState, _ scenePhase: ScenePhase, _ selectedState: String?) {
        if let loggingContext = state.loggingContext {
            MCUI.nowPlayingLogger.log("\(loggingContext, privacy: .public): \(state.packageName ?? "nil", privacy: .public) CAPackageView scene phase changed to \(String(describing: scenePhase), privacy: .public), updating state to \(selectedState ?? "nil", privacy: .public)")
        }
        if let selectedState { state.fn_1cdecd790(selectedState) }   // 0x1cdeb742c, 0x1cdeb7434
    }

    // 0x1ce0ed20c, 0x1ce0ed268, 0x1ce0ed31c, 0x1cded2028, 0x1cded1e48
    // 0x1ce0ed3e8
    fileprivate class CAPackageViewLayer: CALayer {
        var packageLayer: CALayer? {
            didSet {
                // 0x1cdedc4f8, 0x1cdedc534, 0x1cdee597c
                oldValue?.removeFromSuperlayer()
                if let packageLayer { addSublayer(packageLayer) }
                // 0x1cdee597c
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
                // 0x1cdedc4d0, 0x1cdedc4f0, 0x1cdee597c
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

        // 0x1ce0ed20c
        override init() {
            super.init()
        }

        // 0x1cded7ea4
        override init(layer: Any) {
            super.init(layer: layer)
        }

        // 0x1ce0ed31c
        required init?(coder: NSCoder) {
            super.init(coder: coder)
        }

        // 0x1cded2028, 0x1cded1e48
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

    // 0x1ce245ce8, 0x1ce21a7b1
    // 0x1cdee4e80, 0x1ce0ed610
    // 0x1cdef1934
    fileprivate struct CAPackageViewForegroundColorKey: EnvironmentKey {
        static let defaultValue: Color = .primary
        #if MCUI_APPLE_INTERNAL
        static func _valuesEqual(_ lhs: Color, _ rhs: Color) -> Bool {
            lhs == rhs // 0x1cdef1994
        }
        #endif
    }

    // 0x1ce245ae0
    // 0x1ce03a7a4, 0x1ce0eb5ec
    class ViewState: ObservableObject {
        var packageName: String?
        var loggingContext: String?
        var stateController: CAStateController?
        var package: CAPackage? {
            didSet {
                // 0x1ce0eb870, 0x1ce0eba08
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
                // 0x1ce0ebb24, 0x1ce0ebc7c
                guard currentState != oldValue, let currentState else { return }
                let animationsEnabled = UIView.areAnimationsEnabled
                stateController?.setState(currentState, of: package?.rootLayer,
                                          transitionSpeed: animationsEnabled ? Float(1) : Float(0))
            }
        }

        init(loggingContext: String?) { // 0x1ce0eb5ec
            self.loggingContext = loggingContext
        }
        // 0x1cdecd790
        func fn_1cdecd790(_ name: String) {
            guard let stateController, let package else { return }   // 0x1cdecd854, 0x1cdecd85c
            guard let rootLayer = package.rootLayer else { return }   // 0x1cdecd870, 0x1cdecd87c
            guard let newState = rootLayer.state(withName: name) else { return }   // 0x1cdecd89c, 0x1cdecd8b4
            if let current = stateController.state(of: rootLayer), current == newState {   // 0x1cdecd8bc, 0x1cdecd908
                if let loggingContext {   // 0x1cdecd920
                    MCUI.fn_0x1cdeb13fc().log("\(loggingContext, privacy: .public): \(self.packageName ?? "nil", privacy: .public) ViewState ignoring update to \(name, privacy: .public): state already set")   // 0x1cdecddec
                }
                return
            }
            if let loggingContext {   // 0x1cdecda1c
                MCUI.fn_0x1cdeb13fc().log("\(loggingContext, privacy: .public): \(self.packageName ?? "nil", privacy: .public) ViewState updating stateController to \(name, privacy: .public)")   // 0x1cdecdc68
            }
            let animationsEnabled = UIView.areAnimationsEnabled   // 0x1cdecdcec
            stateController.setState(newState, of: package.rootLayer, transitionSpeed: animationsEnabled ? Float(1) : Float(0))   // 0x1cdecdd3c
        }
        // 0x1cdee249c
        func fn_1cdee249c(packageName: String, bundle: Bundle) {
            guard package == nil else { return } // 0x1cdee2548
            fn_1cdee2570(packageName: packageName, bundle: bundle)
        }
        // 0x1cdee2570
        func fn_1cdee2570(packageName: String, bundle: Bundle) {
            if let url = bundle.url(forResource: packageName, withExtension: "ca") {
                package = try? CAPackage(contentsOf: url, type: kCAPackageTypeCAMLBundle, options: nil)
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
    class AnimatedViewState: ViewState {
        var animationTimer: Timer?
        var currentStateIndex: Int = 0 // 0x1ce0ebd18
    }

    // 0x1ce245d84
    // 0x1ce2608c4
    // 0x1ce0ec1b8
    struct AnimatedCAPackageView: View {
        let packageName: String
        let isAnimating: Bool
        let selectedState: String?
        @StateObject var state: AnimatedViewState

        var body: some View { // 0x1ce0ebd50
            let content = _CAPackageView(selectedState: selectedState, state: state) // 0x1ce0ebe4c..0x1ce0ebf40
            state.fn_1cdee249c(packageName: packageName, bundle: MCUI.bundle_0x1e7926bc8) // 0x1ce0ebf48..0x1ce0ebf6c
            let appearedContent = ModifiedContent(content: content, modifier: _AppearanceActionModifier(appear: {
                // 0x1ce0ede1c
                MCUI.fn_1ce0ec0b4(isAnimating: isAnimating, state: state)
            }, disappear: nil)) // 0x1ce0ebfa0..0x1ce0ebfb8
            return appearedContent.onChange(of: isAnimating, initial: false) { _, _ in // 0x1ce0ec054
                // 0x1ce0edd0c
                MCUI.fn_1ce0ec0b4(isAnimating: isAnimating, state: state)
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
        nonisolated(unsafe) let capturedState = state
        _ = MainActor.assumeIsolated({
            // 0x1ce0ed43c
            fn_1ce0ec7e0(capturedState)
        }, file: "MediaCoreUI/CAPackageView.swift", line: 175) // 0x1ce0eb2a8
    }
}
#endif

// 0x1ce0eb7e8, 0x1e0102f18
// 0x1ce0ed458
#if MCUI_APPLE_INTERNAL
fileprivate extension EnvironmentValues {
    // 0x1cded8a58
    var mcui_0x1cded8a58: Color { self[MCUI.CAPackageViewForegroundColorKey.self] }
}
#endif
