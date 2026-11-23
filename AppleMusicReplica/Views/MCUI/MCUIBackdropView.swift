// 0x1ce123b2c
// 0x1ce123a9c, 0x1ce122084, 0x1ce123c00
// 0x1ce247730, 0x1ce122084
// 0x1ce2479a8, 0x1ce1225
// 0x1ce123918, 0x1ce122920
// 0x1ce24b0b4
// 0x1ce18d730

import UIKit
import QuartzCore
import MetalKit
import SwiftUI
import os
#if MCUI_BACKDROP_PORT
import MediaCoreUI
#endif

extension MCUI {

    // 0x1ce24774c
    // UNREAD 0x1ce12388c, 0x1ce122e1c
    // 0x1ce122084, 0x1ce122090
    // 0x1ce122098, 0x1ce1220a0, 0x1ce12254c, 0x1ce122818, 0x1ce122920
    // 0x1ce122c38, 0x1ce122ecc, 0x1ce123038
    // 0x1ce12309c
    // 0x1ce1230cc, 0x1ce12312c, 0x1ce1231ac, 0x1ce12353c
    // 0x1ce1235a0, 0x1ce123914, 0x1ce123918, 0x1ce123a9c
    final class BackdropHostView: UIView {
        enum Error: Swift.Error { case noMetalContext }   // 0x1ce2479cc

#if MCUI_BACKDROP_PORT
        var renderer: MediaCoreUI.Backdrop.CompositeRenderer? = nil
#endif
        var contentView: MTKView? = nil
        var image: UIImage? = nil
        var isPaused: Bool = false
        var intensity: Float = Float(bitPattern: 0x3e4ccccd)
        var crossfadeDuration: Double = Double(bitPattern: 0x3fe999999999999a)
        var allowsDisplayCompositing: Bool

        // 0x1ce123918, 0x1ce12257c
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
            fatalError("init(coder:) has not been implemented")
        }

        // 0x1ce123038, 0x1ce123078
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
                backdropLogger.log("Error creating metal view: \(error, privacy: .public)")   // 0x1ce122a9c
                let old = contentView                                         // 0x1ce122b28
                contentView = nil
                replaceContentView(old)                                       // 0x1ce122b38
            }
        }

        // 0x1ce122c38
        private func makeContentView() throws {
            guard let context = MediaCoreUI.MetalContext.shared else {   // 0x1ce1703d0, 0x1e7914148, 0x1ce1701d0
                throw Error.noMetalContext                                    // 0x1ce122e64..0x1ce122e7c
            }
            // 0x1ce122ca4
            let renderer = MediaCoreUI.Backdrop.CompositeRenderer(context: context,
                                                                  configuration: MediaCoreUI.Backdrop.ViewConfiguration(useMask: false))   // 0x1ce122ce0, 0x1ce0c3544
            renderer.unread_1ce122d0c()   // UNREAD 0x1ce122d0c, 0x1ce122d14
            renderer.fn_1ce0c38dc()   // 0x1ce122d18
            renderer.setPlaceholderColor(UIColor.systemGray, animated: false)   // 0x1ce122d28, 0x1ce122d3c, 0x1ce0c5714
            renderer.colorPixelFormat = context.pixelFormat   // 0x1ce122d48, 0x1ce0c1fbc, 0x1e6365b30
            // 0x1ce122d54, 0x1ce122d74, 0x1ce0c2bd8
            // UNREAD 0x1ce0c2bd8, 0x1e6365b68
            let mtk = MTKView(frame: .zero, device: context.device)   // 0x1ce122d9c
            mtk.colorPixelFormat = renderer.colorPixelFormat   // 0x1ce122dd0, 0x1e6365b30
            mtk.delegate = renderer                                           // 0x1ce122ddc
            mtk.layer.setAllowsDisplayCompositing(allowsDisplayCompositing)   // 0x1ce122e08, 0x1ce122df4
            setRenderer(renderer)   // 0x1ce122e1c, 0x1ce12388c
            let old = contentView                                             // 0x1ce122e2c
            contentView = mtk
            replaceContentView(old)                                           // 0x1ce122e44
            updatePreferredFramesPerSecond()                                  // 0x1ce122e50
        }
#endif

        // 0x1ce122818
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
            self.renderer = renderer   // 0x1ce1238b0
            if let current = self.renderer {
                unread_1ce1238d0(current, intensity)   // 0x1ce1238d0, 0x1ce1238f8
            }
            updateImage()                                                     // 0x1ce1238fc
        }

        // UNREAD 0x1ce1238d0
        func unread_1ce1238d0(_ renderer: MediaCoreUI.Backdrop.CompositeRenderer, _ intensity: Float) {
            fatalError("UNREAD 0x1ce1238d0")
        }
#endif

        // 0x1ce12269c, 0x1cdeec028
        func updateImage() {
#if MCUI_BACKDROP_PORT
            guard let mtk = contentView, let renderer = renderer else { return }   // 0x1ce1226c8, 0x1ce1226d8
            let current = renderer.imageStorage   // 0x1ce1226e4, 0x1e6365b68
            if current == nil && image == nil { return }                      // 0x1ce122760
            if let current = current, let image = image, current == image { return }   // 0x1ce122740, 0x1ce122750
            renderer.fn_1ce0c2bd8(image, false, !isPaused, nil)   // 0x1ce1227a4, 0x1ce0c2bd8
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
                fps = renderer.isPaused ? 0x1e : 0xf   // 0x1ce122fc4, 0x1e6365b28
            }
            mtk.preferredFramesPerSecond = fps                                // 0x1ce122fe0
#endif
        }

        // 0x1ce1220a0
        func update(image: UIImage?, isPaused: Bool, intensity: Float, crossfadeDuration: Double, allowsDisplayCompositing: Bool) {
            self.image = image                                                    // 0x1ce1221c0
            updateImage()                                                         // 0x1ce1221d0
            self.isPaused = isPaused                                              // 0x1ce12224c
            if let cur = contentView { cur.isPaused = isPaused; cur.enableSetNeedsDisplay = self.isPaused } // 0x1ce122270
            let oldIntensity = self.intensity
            self.intensity = intensity                                            // 0x1ce1222d8
            if intensity != oldIntensity {
#if MCUI_BACKDROP_PORT
                // UNREAD 0x1ce12231c
                unread_1ce0c38dc()
#endif
            }
            self.crossfadeDuration = crossfadeDuration                            // 0x1ce122370
#if MCUI_BACKDROP_PORT
            renderer?.crossfadeDuration = Float(crossfadeDuration)   // 0x1ce1223a8, 0x1e6365b58
#endif
            self.allowsDisplayCompositing = allowsDisplayCompositing              // 0x1ce1223f8
            if let cur = contentView {
                cur.layer.setAllowsDisplayCompositing(allowsDisplayCompositing)   // 0x1ce122408, 0x1ce122420
            }
        }

        // UNREAD 0x1ce0c38dc
        func unread_1ce0c38dc() { fatalError("UNREAD 0x1ce0c38dc") }
    }

    // 0x1ce247730, 0x1ce122084
    struct BackdropView: View {
        let image: UIImage?
        init(image: UIImage?) { self.image = image }                       // 0x1ce122098
        init(image: UIImage?, useMask: Bool) { self.image = image }   // 0x1ce122090
        var body: some View { BackdropViewRepresentable(image: image) }
    }

    // 0x1ce2479a8
    struct BackdropViewRepresentable: UIViewRepresentable {
        let image: UIImage?
        // 0x1ce12254c
        func makeUIView(context: Context) -> BackdropHostView {
            BackdropHostView(image: image, allowsDisplayCompositing: true)
        }
        // 0x1ce1225a0, 0x1ce1220a0
        func updateUIView(_ uiView: BackdropHostView, context: Context) {
            uiView.update(image: image,
                          isPaused: context.environment[BackdropIsPausedKey.self],
                          intensity: context.environment[BackdropIntensityKey.self],
                          crossfadeDuration: context.environment[BackdropCrossfadeDurationKey.self],
                          allowsDisplayCompositing: context.environment[BackdropAllowsDisplayCompositingKey.self])
        }
    }

    // 0x1cdeef33c
    // 0x1ce12331c, 0x1ce123304, 0x1cdeef2a8
    struct BackdropAllowsDisplayCompositingKey: EnvironmentKey { static let defaultValue: Bool = true }
    struct BackdropCrossfadeDurationKey: EnvironmentKey { static let defaultValue: Double = 0.8 }
    struct BackdropIntensityKey: EnvironmentKey { static let defaultValue: Float = 1.0 }
    struct BackdropIsPausedKey: EnvironmentKey { static let defaultValue: Bool = false }
}

// 0x1ce12312c, 0x1e79140b8
// 0x1ce123168, 0x1ce123170, 0x1ce123188
private let backdropLogger = Logger(subsystem: "com.apple.amp.MediaCoreUI", category: "BackdropView")

// 0x1ce1231f0, 0x1ce20dcd8, 0x1ce1232f0
#if MCUI_BACKDROP_PORT
extension EnvironmentValues {
    var backdropIsPaused: Bool { get { self[MCUI.BackdropIsPausedKey.self] } set { self[MCUI.BackdropIsPausedKey.self] = newValue } }
    var backdropIntensity: Float { get { self[MCUI.BackdropIntensityKey.self] } set { self[MCUI.BackdropIntensityKey.self] = newValue } }
    var backdropCrossfadeDuration: Double { get { self[MCUI.BackdropCrossfadeDurationKey.self] } set { self[MCUI.BackdropCrossfadeDurationKey.self] = newValue } }
    var backdropAllowsDisplayCompositing: Bool { get { self[MCUI.BackdropAllowsDisplayCompositingKey.self] } set { self[MCUI.BackdropAllowsDisplayCompositingKey.self] = newValue } }
}

// 0x1ce1231ac
// 0x1ce12333c, 0x1ce123438
extension View {
    func backdropIsPaused(_ value: Bool) -> some View { environment(\.backdropIsPaused, value) }
    func backdropIntensity(_ value: Float) -> some View { environment(\.backdropIntensity, value) }
    func backdropCrossfadeDuration(_ value: Double) -> some View { environment(\.backdropCrossfadeDuration, value) }
    func backdropAllowsDisplayCompositing(_ value: Bool) -> some View { environment(\.backdropAllowsDisplayCompositing, value) }
}

extension MediaCoreUI.Backdrop.CompositeRenderer {
    // UNREAD 0x1ce122d0c
    func unread_1ce122d0c() {
        fatalError("UNREAD 0x1ce122d0c")
    }

    // 0x1ce0c38dc
    func fn_1ce0c38dc() {
        let range = unread_1ce0c38dc_range()
        let flag = range.1 < range.0
        let isOne = unread_1ce0c38dc_scale() == 1.0
        unread_1ce0c38dc_storeFlag(flag)
        unread_1ce0c38dc_storeLevels(isOne, flag)
        unread_1ce0c38dc_storeFlagOnLayer(flag)
        unread_1ce0c38dc_storeLevel()
    }

    // UNREAD 0x1ce0c38dc
    func unread_1ce0c38dc_range() -> (Double, Double) { fatalError("UNREAD 0x1ce0c38dc") }

    // UNREAD 0x1ce0c38dc
    func unread_1ce0c38dc_scale() -> Float { fatalError("UNREAD 0x1ce0c38dc") }

    // UNREAD 0x1ce0c38dc
    func unread_1ce0c38dc_storeFlag(_ flag: Bool) { fatalError("UNREAD 0x1ce0c38dc") }

    // UNREAD 0x1ce0c38dc
    func unread_1ce0c38dc_storeLevels(_ isOne: Bool, _ flag: Bool) { fatalError("UNREAD 0x1ce0c38dc") }

    // UNREAD 0x1ce0c38dc
    func unread_1ce0c38dc_storeFlagOnLayer(_ flag: Bool) { fatalError("UNREAD 0x1ce0c38dc") }

    // UNREAD 0x1ce0c38dc
    func unread_1ce0c38dc_storeLevel() { fatalError("UNREAD 0x1ce0c38dc") }

    // 0x1ce0c2bd8
    func fn_1ce0c2bd8(_ image: UIImage?, _ a: Bool, _ b: Bool, _ completion: (() -> Void)?) {
        // 0x1cdead640
        if let image, let stored = imageStorage, stored == image {
            completion?()
            return
        }
        imageStorage = image
        guard let image, let cgImage = image.cgImage else {
            fn_1ce0c2e10(b, completion)
            return
        }
        let size = unread_1ce0c2cc4()
        guard let context = cgImage.fn_1ce0c2ee0(Int(size.0), false, Int(size.1), false) else {
            fn_1ce0c2e10(b, completion)
            return
        }
        // 0x1cdef20bc
        cgImage.fn_1ce0c405c(context, a || b, self, completion, context, image, false, self, b)
    }

    // 0x1ce0c2e10
    private func fn_1ce0c2e10(_ b: Bool, _ completion: (() -> Void)?) {
        let texture = fn_1ce0c50ec(unread_1e6365b70)
        unread_1e6365ba0 = b ? 0 : 1
        unread_1ce0c2e54(texture)
        completion?()
    }

    // UNREAD 0x1e6365b60
    var unread_1e6365b60: MTLDevice {
        fatalError("UNREAD 0x1e6365b60")
    }

    // UNREAD 0x1e6365b70
    var unread_1e6365b70: UIColor {
        fatalError("UNREAD 0x1e6365b70")
    }

    // UNREAD 0x1e6365ba0
    var unread_1e6365ba0: Float {
        get { fatalError("UNREAD 0x1e6365ba0") }
        set { fatalError("UNREAD 0x1e6365ba0") }
    }

    // 0x1ce0c50ec
    func fn_1ce0c50ec(_ a: UIColor) -> MTLTexture? {
        let descriptor = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .bgra8Unorm, width: 1, height: 1, mipmapped: false)
        guard let texture = unread_1e6365b60.makeTexture(descriptor: descriptor) else {
            return nil
        }
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        a.getRed(&red, green: &green, blue: &blue, alpha: nil)
        let pixel: [UInt8] = [UInt8(blue * 255), UInt8(green * 255), UInt8(red * 255), 255]
        texture.replace(region: MTLRegion(origin: MTLOrigin(x: 0, y: 0, z: 0), size: MTLSize(width: 1, height: 1, depth: 1)), mipmapLevel: 0, withBytes: pixel, bytesPerRow: 4)
        return texture
    }

    // UNREAD 0x1ce0c2e54
    func unread_1ce0c2e54(_ a: MTLTexture?) {
        fatalError("UNREAD 0x1ce0c2e54")
    }

    // UNREAD 0x1e6365b38
    func unread_1e6365b38(_ a: MTLTexture?) {
        fatalError("UNREAD 0x1e6365b38")
    }

    // UNREAD 0x1ce0c2cc4
    func unread_1ce0c2cc4() -> (Double, Double) {
        fatalError("UNREAD 0x1ce0c2cc4")
    }
}

// UNREAD 0x1ce0cbb94
func unread_1ce0cbb94(_ a: AnyObject?, _ b: Int, _ c: Int, _ d: Int, _ e: CGColorSpace?, _ f: UInt32) -> CGContext? {
    fatalError("UNREAD 0x1ce0cbb94")
}

extension CGImage {
    // UNREAD 0x1e79135f0
    static var unread_1e79135f0: Logger {
        fatalError("UNREAD 0x1e79135f0")
    }

    // 0x1ce0c2ee0
    func fn_1ce0c2ee0(_ a: Int, _ b: Bool, _ c: Int, _ d: Bool) -> CGImage? {
        let imageWidth = width
        let w = min(imageWidth, b ? imageWidth : a)
        let imageHeight = height
        let h = min(imageHeight, d ? imageHeight : c)
        guard colorSpace?.model?.rawValue == 0 || alphaInfo.rawValue == 6 || alphaInfo.rawValue == 2 else {
            return self
        }
        let deviceRGB = CGColorSpaceCreateDeviceRGB()
        guard let bitmap = unread_1ce0cbb94(nil, w, h, 0, deviceRGB, 5) else {
            return self
        }
        CGImage.unread_1e79135f0.info("Redrawing incompatible image: \(String(describing: self))")
        bitmap.draw(self, in: CGRect(x: 0, y: 0, width: Double(w), height: Double(h)), byTiling: false)
        return bitmap.makeImage()
    }

    // 0x1ce0c405c
    func fn_1ce0c405c(_ a: CGImage, _ b: Bool, _ c: MediaCoreUI.Backdrop.CompositeRenderer, _ d: (() -> Void)?, _ e: CGImage, _ f: UIImage, _ g: Bool, _ h: MediaCoreUI.Backdrop.CompositeRenderer, _ i: Bool) {
        let logger = CGImage.unread_1e79135f0
        if os_log_type_enabled(logger.logObject, .default) {
            logger.log(level: .default, "beginning loading texture CGImage: \(unread_1ce0cbb4c(a)), async: \(b) using MTKTextureLoader")
        }
        // 0x1ce0c4408
        let options = unread_1ce0c4408()
        // 0x1ce0c4490
        let loader = unread_1ce0c4490(c)
        if b {
            // 0x1ce0c4510
            loader.newTexture(cgImage: a, options: options, completionHandler: { texture, error in
                unread_1ce0cba94(texture, error, a, d, e, f, g, h, i)
            })
            // 0x1ce0c4894
            return
        }
        // 0x1ce0c4604
        var texture: MTLTexture?
        do {
            texture = try loader.newTexture(cgImage: a, options: options)
        } catch {
            texture = nil
        }
        // 0x1ce0c4664
        if os_log_type_enabled(logger.logObject, .default) {
            logger.log(level: .default, "finished loading texture CGImage \(unread_1ce0c4760(texture)) using MTKTextureLoader")
        }
        // 0x1ce0c4828
        fn_1ce0c3d84(texture, d, e, f, g, h, i)
    }

    // UNREAD 0x1ce0cbb4c
    func unread_1ce0cbb4c(_ a: CGImage) -> String {
        fatalError("UNREAD 0x1ce0cbb4c")
    }

    // UNREAD 0x1ce0c4408
    func unread_1ce0c4408() -> [MTKTextureLoader.Option: Any] {
        fatalError("UNREAD 0x1ce0c4408")
    }

    // UNREAD 0x1ce0c4490
    func unread_1ce0c4490(_ c: MediaCoreUI.Backdrop.CompositeRenderer) -> MTKTextureLoader {
        fatalError("UNREAD 0x1ce0c4490")
    }

    // UNREAD 0x1ce0c4760
    func unread_1ce0c4760(_ texture: MTLTexture?) -> String {
        fatalError("UNREAD 0x1ce0c4760")
    }

    // UNREAD 0x1ce0cba94
    func unread_1ce0cba94(_ texture: MTLTexture?, _ error: Error?, _ a: CGImage, _ d: (() -> Void)?, _ e: CGImage, _ f: UIImage, _ g: Bool, _ h: MediaCoreUI.Backdrop.CompositeRenderer, _ i: Bool) {
        fatalError("UNREAD 0x1ce0cba94")
    }

    // 0x1ce0c3d84
    func fn_1ce0c3d84(_ texture: MTLTexture?, _ d: (() -> Void)?, _ e: CGImage, _ f: UIImage, _ g: Bool, _ h: MediaCoreUI.Backdrop.CompositeRenderer, _ i: Bool) {
        // 0x1ce0c3e40
        var keepTexture = g
        if !keepTexture, let stored = h.imageStorage, stored == f {
            keepTexture = true
        }
        if keepTexture {
            // 0x1ce0c3ea4
            h.unread_1e6365ba0 = i ? 0 : 1
            // 0x1ce0c3ec0
            h.unread_1e6365b38(texture)
            // 0x1ce0c4010
            d?()
            return
        }
        // 0x1ce0c3f00
        let logger = CGImage.unread_1e79135f0
        if os_log_type_enabled(logger.logObject, .default) {
            // 0x1ce0c3f50
            logger.log(level: .default, "Skipping texture because it was loaded from a stale image.")
        }
        // 0x1ce0c401c
        d?()
    }
}
#endif
