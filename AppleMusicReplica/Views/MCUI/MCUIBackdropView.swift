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

extension MCUI {

    // BackdropHostView (descriptor 0x1ce24774c, name recorded by Apple). Stored properties per descriptor field list:
    // renderer: Backdrop.CompositeRenderer?, contentView: MTKView?, image: UIImage?, isPaused: Bool, intensity: Float,
    // crossfadeDuration: Double, allowsDisplayCompositing: Bool. Conforms to BackdropObserver (protocol in other file;
    // witnesses UNREAD). Superclass UNREAD: self.addSubview/removeFromSuperview prove UIView subclass (UIView used).
    final class BackdropHostView: UIView {
        enum Error: Swift.Error { case noMetalContext }   // descriptor 0x1ce2479cc; nesting parent unproven

        // slot 0x48
        // var renderer: Backdrop.CompositeRenderer? = nil   // needs Backdrop.CompositeRenderer (other file; not read)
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
            // setup()                                               // 0x1ce122920: needs makeContentView -> Backdrop.CompositeRenderer (other file, unported)
        }

        // 0x1ce123a9c
        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")      // BackdropView.swift line 194
        }

        // 0x1ce122920: do { try makeContentView() } catch { log "Error creating metal view: %{public}@" (os.Logger,
        // OSLogType.default); let old = contentView; contentView = nil; replaceContentView(old) }
        // private func setup() {
        // // logger category/subsystem UNREAD (global once 0x1e79140b8)
        // // do { try makeContentView() } catch {
        // //     logger.log("Error creating metal view: \(error, privacy: .public)")
        // //     let old = contentView; contentView = nil; replaceContentView(old)
        // // }
        // // makeContentView needs Backdrop.CompositeRenderer + MetalContext (other file): see the literal order below.
        // }

        // 0x1ce122c38 (throws), literal order:
        //   guard let context = <global MetalContext@0x1e7914148> else { throw Error.noMetalContext }  // 0x1ce122e64 allocError(Error)
        //   renderer = Backdrop.CompositeRenderer(context: context, configuration: nil)   // 0x1ce0c3544 (cfg words @0x1e7914150: 5 words + Bool +0x20)
        //   renderer.<field 0x1e6365b48>.<+0x40 Float> = 1.0                               // 0x1ce122d14
        //   renderer.0x1ce0c38dc()                                                         // UNREAD
        //   renderer.setPlaceholderColor(UIColor.systemGray, animated: false)              // 0x1ce0c5714
        //   renderer.0x1ce0c1fbc(cfg.word4)                                                // UNREAD
        //   renderer.0x1ce0c2bd8(image, false, false, nil, nil)                            // UNREAD fn, args as read
        //   let mtk = MTKView(frame: .zero, device: context.device)                        // 0x1ce122d9c
        //   mtk.colorPixelFormat = renderer.<field 0x1e6365b30>
        //   mtk.delegate = renderer
        //   mtk.layer.allowsDisplayCompositing = allowsDisplayCompositing   (see setLayerAllowsDisplayCompositing)
        //   setRenderer(renderer)                                           // 0x1ce12388c
        //   let old = contentView; contentView = mtk; replaceContentView(old)
        //   updatePreferredFramesPerSecond()                                // 0x1ce122ecc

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

        // 0x1ce12388c(renderer): self.renderer = renderer; renderer.<field 0x1e6365b48>.<+0x40 Float> = intensity; updateImage()
        // (needs Backdrop.CompositeRenderer)

        // 0x1ce12269c
        private func updateImage() {
            // guard contentView != nil, renderer != nil
            // if renderer.<field 0x1e6365b68> (current image) != image (NSObject ==) or either nil:
            //     renderer.0x1ce0c2bd8(image, false, !isPaused, nil, nil)        // UNREAD fn
            //     if isPaused { contentView?.setNeedsDisplay() }                  // 0x1ce1227bc (reads isPaused again)
            if isPaused { contentView?.setNeedsDisplay() }
        }

        // 0x1ce122ecc (guards renderer != nil && contentView != nil)
        private func updatePreferredFramesPerSecond() {
            guard let mtk = contentView, let device = mtk.device else { return }   // 0x1ce122f18
            let fps = mtk.window?.windowScene?.screen.maximumFramesPerSecond ?? 0x1e // 0x1ce122f30..0x1ce122f88
            if !device.supportsFamily(MTLGPUFamily(rawValue: 0x3ed)!) { // body unported           // 0x1ce122f94
                // fps = renderer.<Bool @ field 0x1e6365b28> ? 0x1e : 0xf   // needs Backdrop.CompositeRenderer (make fps var then)
            }
            mtk.preferredFramesPerSecond = fps                                    // 0x1ce122fe0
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
                // renderer?.<field 0x1e6365b48>.<+0x40> = intensity; renderer.0x1ce0c38dc()   // 0x1ce12231c
            }
            self.crossfadeDuration = crossfadeDuration                            // 0x1ce122370
            // renderer?.<Float @ field 0x1e6365b58> = Float(crossfadeDuration)  // 0x1ce1223a8
            self.allowsDisplayCompositing = allowsDisplayCompositing              // 0x1ce1223f8
            if let cur = contentView {
                cur.layer.setAllowsDisplayCompositing(allowsDisplayCompositing)   // 0x1ce122408 layer, 0x1ce122420 (private, AMRPrivateUIKit.h)
            }
        }
    }

    // 0x1ce247730: struct BackdropView { image: UIImage? }; body (0x1ce122084) = BackdropViewRepresentable(image: image)
    struct BackdropView: View {
        let image: UIImage?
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

    // Apple names: __Key_backdropAllowsDisplayCompositing (default true 0x1cdeef33c), __Key_backdropCrossfadeDuration
    // (0.8 0x1ce12331c), __Key_backdropIntensity (1.0 0x1ce123304), __Key_backdropIsPaused (false 0x1cdeef2a8).
    struct BackdropAllowsDisplayCompositingKey: EnvironmentKey { static let defaultValue: Bool = true }
    struct BackdropCrossfadeDurationKey: EnvironmentKey { static let defaultValue: Double = 0.8 }
    struct BackdropIntensityKey: EnvironmentKey { static let defaultValue: Float = 1.0 }
    struct BackdropIsPausedKey: EnvironmentKey { static let defaultValue: Bool = false }
}
