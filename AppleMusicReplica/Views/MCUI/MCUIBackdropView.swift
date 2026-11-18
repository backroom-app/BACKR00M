// SKIPPED (owner, Nov 16): the app's background already works (NativeBackdrop hosts Apple's real BackdropView). Reference only;
// the renderer parts are parked behind MCUI_BACKDROP_PORT (never set) because Apple's renderer internals are not exported.
// MCUIBackdropView.swift
// Literal port of Apple's MediaCoreUI/BackdropView.swift (iOS 27.0.1, dsc 24A446).
// File membership evidence: string "MediaCoreUI/BackdropView.swift" referenced at 0x1ce123b2c
// (init(coder:) fatalError, line 0xc2 = 194, in function 0x1ce123a9c). Code run ~0x1ce122084...0x1ce123c00.
// Types in that run (types.tsv / allconf): SwiftUI structs BackdropView (0x1ce247730, body 0x1ce122084),
// BackdropViewRepresentable (0x1ce2479a8, UIViewRepresentable; makeUIView 0x1ce1225..), and an unnamed-so-far
// UIView subclass (ObjC) whose designated init(frame:, Bool) is 0x1ce123918 and whose setup is 0x1ce122920
// (logs "Error creating metal view: %{public}@"). Confidence on membership: high for init(coder:) class.
// NowPlayingViewController.BackdropView / GradientView / VideoOverlayView (0x1ce24b0b4/1a0/21c) are NOT
// proven to be in this file (separate file "NowPlayingBackdropView.swift" exists at 0x1ce18d730).
// Names Apple doesn't record are ours.

import UIKit
import QuartzCore
import MetalKit
import SwiftUI
import os
#if MCUI_BACKDROP_PORT
import MediaCoreUI
#endif

extension MCUI {

    // BackdropHostView (descriptor 0x1ce24774c, name recorded by Apple). Stored properties per descriptor field list:
    // renderer: Backdrop.CompositeRenderer?, contentView: MTKView?, image: UIImage?, isPaused: Bool, intensity: Float,
    // crossfadeDuration: Double, allowsDisplayCompositing: Bool. Conforms to BackdropObserver (allconf: no witness entries; protocol declared in another file, not in this
    // project; setRenderer 0x1ce12388c is called only by makeContentView 0x1ce122e1c, so it is a plain method; conformance NOT declared here). Superclass UNREAD: self.addSubview/removeFromSuperview prove UIView subclass (UIView used).
    // FRAME (read): superclass ref at descriptor+0x14 -> mangled "So6UIViewC" = UIView (verified). Methods of this file's
    // code run, by address: BackdropView.body 0x1ce122084, init(image:useMask:) 0x1ce122090 (stores image only, useMask unused),
    // init(image:) 0x1ce122098, updateUIView 0x1ce1220a0, makeUIView 0x1ce12254c, replaceContentView 0x1ce122818, setup 0x1ce122920,
    // makeContentView 0x1ce122c38, updatePreferredFramesPerSecond 0x1ce122ecc, didMoveToWindow 0x1ce123038,
    // init(frame:) unimplemented-initializer trap 0x1ce12309c (compiler-synthesized for the UIView subclass; no source line),
    // deinit 0x1ce1230cc, Logger global accessor 0x1ce12312c, view modifiers 0x1ce1231ac..0x1ce12353c,
    // BackdropObserver witnesses 0x1ce1235a0..0x1ce123914, init(image:allowsDisplayCompositing:) 0x1ce123918, init(coder:) 0x1ce123a9c.
    final class BackdropHostView: UIView {
        enum Error: Swift.Error { case noMetalContext }   // descriptor 0x1ce2479cc; nesting parent unproven

        // slot 0x48
#if MCUI_BACKDROP_PORT
        var renderer: MediaCoreUI.Backdrop.CompositeRenderer? = nil
#endif
        var contentView: MTKView? = nil                              // slot 0x50
        var image: UIImage? = nil                                    // slot 0x58
        var isPaused: Bool = false                                   // slot 0x60
        var intensity: Float = Float(bitPattern: 0x3e4ccccd)         // slot 0x68 (0.2)
        var crossfadeDuration: Double = Double(bitPattern: 0x3fe999999999999a) // slot 0x70 (0.8)
        var allowsDisplayCompositing: Bool                           // slot 0x78

        // 0x1ce123918 (x0 = image, w1 = allowsDisplayCompositing); makeUIView passes true (0x1ce12257c).
        init(image: UIImage?, allowsDisplayCompositing: Bool) {
            self.image = image
            self.allowsDisplayCompositing = allowsDisplayCompositing
            super.init(frame: .zero)                                 // 0x1ce1239d0
#if MCUI_BACKDROP_PORT
            setup()                                                  // 0x1ce1239d8
#endif
        }

        // 0x1ce123a9c
        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")      // BackdropView.swift line 194
        }

        // 0x1ce123038 (override): super.didMoveToWindow() via objc_msgSendSuper2, then updatePreferredFramesPerSecond() (0x1ce123078).
        override func didMoveToWindow() {
            super.didMoveToWindow()
            updatePreferredFramesPerSecond()
        }

#if MCUI_BACKDROP_PORT
        // 0x1ce122920
        private func setup() {
            do {
                try makeContentView()                                         // 0x1ce1229c4
            } catch {
                backdropLogger.log("Error creating metal view: \(error, privacy: .public)")   // 0x1ce122a9c, OSLogType.default, %{public}@
                let old = contentView                                         // 0x1ce122b28
                contentView = nil
                replaceContentView(old)                                       // 0x1ce122b38
            }
        }

        // 0x1ce122c38 (throws)
        private func makeContentView() throws {
            guard let context = MediaCoreUI.MetalContext.shared else {        // getter 0x1ce1703d0 (global 0x1e7914148, once 0x1ce1701d0)
                throw Error.noMetalContext                                    // 0x1ce122e64..0x1ce122e7c
            }
            // Backdrop.ViewConfiguration has one stored Bool (useMask); the byte passed at sp+8 is strb wzr (0x1ce122ca4)
            let renderer = MediaCoreUI.Backdrop.CompositeRenderer(context: context,
                                                                  configuration: MediaCoreUI.Backdrop.ViewConfiguration(useMask: false)) // 0x1ce122ce0 -> 0x1ce0c3544
            // UNREAD 0x1ce122d0c..0x1ce122d14 renderer.<field 0x1e6365b48 (class ref)>.<Float @+0x40> = 1.0
            // UNREAD 0x1ce122d18 renderer.<internal 0x1ce0c38dc> ()   (unnamed, not exported: recomputes state from intensity/useMask)
            renderer.setPlaceholderColor(UIColor.systemGray, animated: false) // 0x1ce122d28, 0x1ce122d3c -> 0x1ce0c5714
            renderer.colorPixelFormat = context.pixelFormat                   // 0x1ce122d48 -> 0x1ce0c1fbc (setter of field 0x1e6365b30)
            // 0x1ce122d54..0x1ce122d74 -> 0x1ce0c2bd8(image, false, false, nil, nil): internal image setter, unnamed/not exported
            // UNREAD 0x1ce0c2bd8 name and argument labels (arg0 = self.image; compares with field 0x1e6365b68 imageStorage; arg3/arg4 = completion fn+ctx)
            let mtk = MTKView(frame: .zero, device: context.device)           // 0x1ce122d9c initWithFrame:device:
            mtk.colorPixelFormat = renderer.colorPixelFormat                  // 0x1ce122dd0 (field 0x1e6365b30)
            mtk.delegate = renderer                                           // 0x1ce122ddc
            mtk.layer.setAllowsDisplayCompositing(allowsDisplayCompositing)   // 0x1ce122e08 (layer nullable check 0x1ce122df4; private selector)
            setRenderer(renderer)                                             // 0x1ce122e1c -> 0x1ce12388c
            let old = contentView                                             // 0x1ce122e2c
            contentView = mtk
            replaceContentView(old)                                           // 0x1ce122e44
            updatePreferredFramesPerSecond()                                  // 0x1ce122e50
        }
#endif

        // 0x1ce122818(old)
        private func replaceContentView(_ old: MTKView?) {
            if let old = old, let cur = contentView, old === cur { return }   // 0x1ce12284c
            if let old = old { old.removeFromSuperview() }                    // 0x1ce122890
            if let cur = contentView {                                        // 0x1ce122894
                cur.isPaused = isPaused                                       // 0x1ce1228b4
                cur.enableSetNeedsDisplay = isPaused                          // 0x1ce1228c0
                updateImage()                                                 // 0x1ce12269c
                addSubview(cur)                                               // 0x1ce1228d4
            }
        }

#if MCUI_BACKDROP_PORT
        // 0x1ce12388c
        private func setRenderer(_ renderer: MediaCoreUI.Backdrop.CompositeRenderer) {
            self.renderer = renderer                                          // 0x1ce1238b0 (field 0x48; releases old)
            // UNREAD 0x1ce1238d0..0x1ce1238f8 renderer.<field 0x1e6365b48 (class ref)>.<Float @+0x40> = self.intensity
            updateImage()                                                     // 0x1ce1238fc
        }
#endif

        // 0x1ce12269c (internal: 0x1cdeec028 in another file calls it)
        func updateImage() {
#if MCUI_BACKDROP_PORT
            guard let mtk = contentView, let renderer = renderer else { return }   // 0x1ce1226c8, 0x1ce1226d8
            let current = renderer.imageStorage                               // 0x1ce1226e4 (field 0x1e6365b68)
            if current == nil && image == nil { return }                      // 0x1ce122760
            if let current = current, let image = image, current == image { return }   // 0x1ce122740 NSObject ==, 0x1ce122750
            // UNREAD 0x1ce0c2bd8 (internal, unnamed) called as (image, false, !isPaused, nil, nil)   // 0x1ce1227a4
            if isPaused { mtk.setNeedsDisplay() }                             // 0x1ce1227ac..0x1ce1227bc
#endif
        }

        // 0x1ce122ecc
        private func updatePreferredFramesPerSecond() {
#if MCUI_BACKDROP_PORT
            guard let mtk = contentView, let renderer = renderer else { return }   // 0x1ce122ef0, 0x1ce122f00
            guard let device = mtk.device else { return }                     // 0x1ce122f24
            var fps = mtk.window?.windowScene?.screen.maximumFramesPerSecond ?? 0x1e   // 0x1ce122f30..0x1ce122f88
            if !device.supportsFamily(MTLGPUFamily(rawValue: 0x3ed)!) {       // 0x1ce122f94
                fps = renderer.isPaused ? 0x1e : 0xf                          // 0x1ce122fc4 (Bool field 0x1e6365b28, csel eq -> 0x1e)
            }
            mtk.preferredFramesPerSecond = fps                                // 0x1ce122fe0
#endif
        }

        // 0x1ce1220a0 body (updateUIView), shared by the representable below.
        func update(image: UIImage?, isPaused: Bool, intensity: Float, crossfadeDuration: Double, allowsDisplayCompositing: Bool) {
            self.image = image                                                    // 0x1ce1221c0
            updateImage()                                                         // 0x1ce1221d0
            self.isPaused = isPaused                                              // 0x1ce12224c
            if let cur = contentView { cur.isPaused = isPaused; cur.enableSetNeedsDisplay = self.isPaused } // 0x1ce122270
            let oldIntensity = self.intensity
            self.intensity = intensity                                            // 0x1ce1222d8
            if intensity != oldIntensity {
#if MCUI_BACKDROP_PORT
                // UNREAD 0x1ce12231c renderer?.<field 0x1e6365b48>.<Float @+0x40> = intensity; renderer?.<internal 0x1ce0c38dc>()
#endif
            }
            self.crossfadeDuration = crossfadeDuration                            // 0x1ce122370
#if MCUI_BACKDROP_PORT
            renderer?.crossfadeDuration = Float(crossfadeDuration)            // 0x1ce1223a8 (Float field 0x1e6365b58)
#endif
            self.allowsDisplayCompositing = allowsDisplayCompositing              // 0x1ce1223f8
            if let cur = contentView {
                cur.layer.setAllowsDisplayCompositing(allowsDisplayCompositing)   // 0x1ce122408 layer, 0x1ce122420 (private, AMRPrivateUIKit.h)
            }
        }
    }

    // 0x1ce247730: struct BackdropView { image: UIImage? }; body (0x1ce122084) = BackdropViewRepresentable(image: image)
    struct BackdropView: View {
        let image: UIImage?
        init(image: UIImage?) { self.image = image }                       // 0x1ce122098
        init(image: UIImage?, useMask: Bool) { self.image = image }        // 0x1ce122090 (useMask is not stored)
        var body: some View { BackdropViewRepresentable(image: image) }
    }

    // 0x1ce2479a8
    struct BackdropViewRepresentable: UIViewRepresentable {
        let image: UIImage?
        // 0x1ce12254c
        func makeUIView(context: Context) -> BackdropHostView {
            BackdropHostView(image: image, allowsDisplayCompositing: true)
        }
        // 0x1ce1225a0 -> 0x1ce1220a0
        func updateUIView(_ uiView: BackdropHostView, context: Context) {
            uiView.update(image: image,
                          isPaused: context.environment[BackdropIsPausedKey.self],
                          intensity: context.environment[BackdropIntensityKey.self],
                          crossfadeDuration: context.environment[BackdropCrossfadeDurationKey.self],
                          allowsDisplayCompositing: context.environment[BackdropAllowsDisplayCompositingKey.self])
        }
    }

    // env keys: __Key_backdropAllowsDisplayCompositing (default true 0x1cdeef33c), __Key_backdropCrossfadeDuration
    // (0.8 0x1ce12331c), __Key_backdropIntensity (1.0 0x1ce123304), __Key_backdropIsPaused (false 0x1cdeef2a8).
    struct BackdropAllowsDisplayCompositingKey: EnvironmentKey { static let defaultValue: Bool = true }
    struct BackdropCrossfadeDurationKey: EnvironmentKey { static let defaultValue: Double = 0.8 }
    struct BackdropIntensityKey: EnvironmentKey { static let defaultValue: Float = 1.0 }
    struct BackdropIsPausedKey: EnvironmentKey { static let defaultValue: Bool = false }
}

// Global Logger (accessor 0x1ce12312c, once-token 0x1e79140b8): os.Logger(subsystem:category:), strings read at
// 0x1ce123168 ("com.apple.amp.MediaCoreUI") and 0x1ce123170..0x1ce123188 (packed "Ba"+"ckdrop", "Vi"+"ew").
private let backdropLogger = Logger(subsystem: "com.apple.amp.MediaCoreUI", category: "BackdropView")

// EnvironmentValues entries for the four keys (setter use proven at 0x1ce1231f0 keypath 0x1ce20dcd8 and 0x1ce1232f0).
#if MCUI_BACKDROP_PORT
extension EnvironmentValues {
    var backdropIsPaused: Bool { get { self[MCUI.BackdropIsPausedKey.self] } set { self[MCUI.BackdropIsPausedKey.self] = newValue } }
    var backdropIntensity: Float { get { self[MCUI.BackdropIntensityKey.self] } set { self[MCUI.BackdropIntensityKey.self] = newValue } }
    var backdropCrossfadeDuration: Double { get { self[MCUI.BackdropCrossfadeDurationKey.self] } set { self[MCUI.BackdropCrossfadeDurationKey.self] = newValue } }
    var backdropAllowsDisplayCompositing: Bool { get { self[MCUI.BackdropAllowsDisplayCompositingKey.self] } set { self[MCUI.BackdropAllowsDisplayCompositingKey.self] = newValue } }
}

// Apple: MCUINamespace<Base: View>.backdropX(_:) 0x1ce1231ac/1b8/230/2a8 (each = .environment(\.backdropX, v)), re-exposed on
// View through `mcui` (View.backdropIsPaused 0x1ce12333c, View.backdropIntensity 0x1ce123438). MCUINamespace is another
// file's type, so the View-level form is written directly.
extension View {
    func backdropIsPaused(_ value: Bool) -> some View { environment(\.backdropIsPaused, value) }
    func backdropIntensity(_ value: Float) -> some View { environment(\.backdropIntensity, value) }
    func backdropCrossfadeDuration(_ value: Double) -> some View { environment(\.backdropCrossfadeDuration, value) }
    func backdropAllowsDisplayCompositing(_ value: Bool) -> some View { environment(\.backdropAllowsDisplayCompositing, value) }
}
#endif
