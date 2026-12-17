import MetalKit
import ModelIO
import QuartzCore
import UIKit
import os

struct MusicNPAlchemyUniforms {
    var size: SIMD2<Float> = .zero
    var speed: Float = 25.0
    var seed: Float = 2.0
    var sharpness: Float = 0.0
    var intensity: Float = 0.0
}

enum MusicNPArtworkSmartTransitionStyle: UInt8, Hashable {
    case squareToSquare
    case squareToFullscreen
    case fullscreenToSquare
    case fullscreenToFullscreen
}

enum MusicNPArtworkSmartTransitionValues {
    static let logger = Logger(subsystem: "com.apple.Music", category: "ArtworkSmartTransition")

    // 0x10034dc50
    static let smartTransitionLogger = Logger(subsystem: "com.apple.Music", category: "SmartTransition")

    // 0x1009856fc
    nonisolated(unsafe) static let timingFunction = CAMediaTimingFunction(controlPoints: 0.62, 0.0, 0.8, 1.0)

    static func solve(_ function: CAMediaTimingFunction, forInput input: Float) -> Float {
        let selector = NSSelectorFromString("_solveForInput:")
        typealias Solve = @convention(c) (AnyObject, Selector, Float) -> Float
        let implementation = function.method(for: selector)
        return unsafeBitCast(implementation, to: Solve.self)(function, selector, input)
    }

    // 0x10034dcc0
    @MainActor
    static func addTransformAnimation(outgoing: Bool, to view: UIView) {
        let animation = CABasicAnimation(keyPath: "transform.scale")
        animation.duration = 3.0
        animation.speed = 1.0 / UIAnimationDragCoefficient()
        if outgoing {
            animation.fromValue = 1
            animation.toValue = 0.75
        } else {
            animation.fromValue = 1.2
            animation.toValue = 1
        }
        view.layer.add(animation, forKey: "smartTransitionTransformAnimation")
    }
}

@MainActor
final class MusicNPArtworkSmartTransitionMask {
    enum Style: String, Hashable {
        case fadeIn
        case fadeOut
    }

    var metalView: MTKView
    var renderer: MusicNPArtworkSmartTransitionRenderer
    var style: Style
    var completionHandler: (() -> Void)?

    // 0x1009850a4
    init?(style: Style, view: UIView) {
        completionHandler = nil
        guard let device = MTLCreateSystemDefaultDevice() else {
            MusicNPArtworkSmartTransitionValues.logger.error("| ❌ Device does not support Metal")
            return nil
        }
        MusicNPArtworkSmartTransitionValues.logger.debug("| Creating an ArtworkSmartTransition Mask with style=\(style.rawValue, privacy: .public)")
        self.style = style
        let metalView = MTKView(frame: .zero, device: device)
        metalView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        metalView.clearColor = MTLClearColor(red: 1.0, green: 0.0, blue: 0.0, alpha: 1.0)
        metalView.layer.isOpaque = false
        metalView.preferredFramesPerSecond = 30
        self.metalView = metalView
        guard let renderer = MusicNPArtworkSmartTransitionRenderer(device: device, style: style, view: view) else {
            return nil
        }
        metalView.delegate = renderer
        self.renderer = renderer
        view.mask = metalView
        renderer.completionHandler = { [weak self, view, metalView] in
            Self.rendererDidComplete(self, view: view, metalView: metalView)
        }
    }

    // 0x100985650
    private static func rendererDidComplete(_ mask: MusicNPArtworkSmartTransitionMask?, view: UIView, metalView: MTKView) {
        if let mask {
            mask.finish()
        }
        if let current = view.mask, current == metalView {
            view.mask = nil
        }
    }

    // 0x100984e34
    func finish() {
        let handler = completionHandler
        completionHandler = nil
        handler?()
        metalView.removeFromSuperview()
    }
}

@MainActor
final class MusicNPArtworkSmartTransitionRenderer: NSObject {
    enum RenderError: String, Error, Hashable {
        case missingCommandBuffer
        case missingRenderPassDescriptor
        case missingRenderEncoder
        case missingSubmesh
    }

    var completionHandler: (() -> Void)?
    var mesh: MTKMesh
    var commandQueue: MTLCommandQueue
    var pipelineState: MTLRenderPipelineState
    var style: MusicNPArtworkSmartTransitionMask.Style
    var randomSeed: Float
    var startTime: CFTimeInterval
    var transitionSharpness: Float
    var uniforms: MusicNPAlchemyUniforms

    // 0x10014b554
    init?(device: MTLDevice, style: MusicNPArtworkSmartTransitionMask.Style, view: UIView) {
        completionHandler = nil
        transitionSharpness = 0.6
        uniforms = MusicNPAlchemyUniforms()
        let allocator = MTKMeshBufferAllocator(device: device)
        let modelMesh = MDLMesh(planeWithExtent: SIMD3<Float>(2.0, 2.0, 0.0), segments: SIMD2<UInt32>(100, 100), geometryType: .triangles, allocator: allocator)
        let mesh: MTKMesh
        do {
            mesh = try MTKMesh(mesh: modelMesh, device: device)
        } catch {
            MusicNPArtworkSmartTransitionValues.logger.error("| ❌ [Renderer] Unable to make a mesh")
            return nil
        }
        self.mesh = mesh
        guard let commandQueue = device.makeCommandQueue() else {
            MusicNPArtworkSmartTransitionValues.logger.error("| ❌ [Renderer] Could not create a command queue")
            return nil
        }
        self.commandQueue = commandQueue
        guard let library = device.makeDefaultLibrary() else {
            MusicNPArtworkSmartTransitionValues.logger.error("| ❌ [Renderer] Unable to make default library")
            return nil
        }
        let vertexFunction = library.makeFunction(name: "vertex_alchemy")
        let fragmentFunction = library.makeFunction(name: "fragment_alchemy")
        let descriptor = MTLRenderPipelineDescriptor()
        descriptor.colorAttachments[0].pixelFormat = .bgra8Unorm
        descriptor.vertexFunction = vertexFunction
        descriptor.fragmentFunction = fragmentFunction
        descriptor.vertexDescriptor = MTKMetalVertexDescriptorFromModelIO(mesh.vertexDescriptor)
        do {
            pipelineState = try device.makeRenderPipelineState(descriptor: descriptor)
        } catch {
            MusicNPArtworkSmartTransitionValues.logger.error("| ❌ [Renderer] Unable to make a pipelineState")
            return nil
        }
        randomSeed = Float.random(in: 0.0...100.0)
        startTime = CACurrentMediaTime()
        self.style = style
        let width: CGFloat
        if let window = view.window {
            width = window.screen.bounds.width
        } else {
            width = view.bounds.width
        }
        uniforms.size = SIMD2<Float>(repeating: Float(width))
        super.init()
    }

    // 0x10014c3c8
    func encodeFrame(in view: MTKView) throws {
        guard let commandBuffer = commandQueue.makeCommandBuffer() else {
            throw RenderError.missingCommandBuffer
        }
        guard let renderPassDescriptor = view.currentRenderPassDescriptor else {
            throw RenderError.missingRenderPassDescriptor
        }
        guard let encoder = commandBuffer.makeRenderCommandEncoder(descriptor: renderPassDescriptor) else {
            throw RenderError.missingRenderEncoder
        }
        encoder.setRenderPipelineState(pipelineState)
        encoder.setVertexBuffer(mesh.vertexBuffers[0].buffer, offset: 0, index: 0)
        let elapsed = (CACurrentMediaTime() - startTime) / (Double(UIAnimationDragCoefficient()) * 3.0)
        var progress = elapsed
        if elapsed < 0.0 {
            progress = 0.0
        }
        if 1.0 <= elapsed {
            progress = 1.0
        }
        let curved = MusicNPArtworkSmartTransitionValues.solve(MusicNPArtworkSmartTransitionValues.timingFunction, forInput: Float(progress))
        let value = style == .fadeOut ? 1.0 - curved : curved
        let envelope = min(value * 4.8, (1.0 - value) * 4.8)
        uniforms.sharpness = min(envelope, 0.6)
        uniforms.speed = value + randomSeed
        uniforms.intensity = value * 1.3
        encoder.setFragmentBytes(&uniforms, length: 24, index: 0)
        guard let submesh = mesh.submeshes.first else {
            throw RenderError.missingSubmesh
        }
        encoder.drawIndexedPrimitives(type: .triangle, indexCount: submesh.indexCount, indexType: submesh.indexType, indexBuffer: submesh.indexBuffer.buffer, indexBufferOffset: 0)
        encoder.endEncoding()
        autoreleasepool {
            if let drawable = view.currentDrawable {
                commandBuffer.present(drawable)
            }
            commandBuffer.commit()
        }
        if 1.0 <= curved, let completionHandler {
            completionHandler()
        }
    }
}

extension MusicNPArtworkSmartTransitionRenderer: @preconcurrency MTKViewDelegate {
    // 0x10014c114
    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {
        MusicNPArtworkSmartTransitionValues.logger.debug("mtkView(_:drawableSizeWillChange:)")
    }

    // 0x10014c968
    func draw(in view: MTKView) {
        drawFrame(in: view)
    }

    // 0x10014c118
    func drawFrame(in view: MTKView) {
        do {
            try encodeFrame(in: view)
        } catch {
            MusicNPArtworkSmartTransitionValues.logger.error("| ❌ [Renderer] Error: \(SafeLog.error(error), privacy: .public)")
        }
    }
}

extension MusicNPMusicNowPlayingControlsViewController {
    // 0x1001ad4e4
    func artworkViewMaskDidSet(_ oldValue: MusicNPArtworkSmartTransitionMask?) {
        if let oldValue, oldValue !== artworkViewMask {
            oldValue.finish()
        }
    }

    // 0x1001ad5a4
    func outgoingArtworkDidChange(_ oldValue: UIView?) {
        if let oldValue {
            if oldValue === outgoingArtwork {
                return
            }
            frozenViews.remove(oldValue)
            oldValue.removeFromSuperview()
        }
        if let outgoingArtwork {
            frozenViews.insert(outgoingArtwork)
        }
    }

    // 0x1001c2808
    func squareArtworkSmartTransitionDidComplete() {
        let oldOutgoingArtwork = outgoingArtwork
        outgoingArtwork = nil
        outgoingArtworkDidChange(oldOutgoingArtwork)
        artworkViewMask = nil
    }

    // 0x1001c2608
    func squareToFullscreenTransitionDidComplete(splawe: MusicNPNowPlayingArtworkView) {
        let oldOutgoingArtwork = outgoingArtwork
        outgoingArtwork = nil
        outgoingArtworkDidChange(oldOutgoingArtwork)
        if let artworkView {
            artworkContainer.insertSubview(artworkView, belowSubview: splawe)
        }
        artworkViewMask = nil
        guard artworkViewMask == nil else { return }
        let showsSplawe = motionArtworkAllowsSquareMotion()
        UIView.performWithoutAnimation {
            showSplaweArtwork(showsSplawe)
        }
    }

    // 0x1001c2430
    func fullscreenToSquareTransitionDidComplete() {
        artworkContainer.insertSubview(splaweArtworkView, at: 0)
        artworkViewMask = nil
        guard artworkViewMask == nil else { return }
        let showsSplawe = motionArtworkAllowsSquareMotion()
        UIView.performWithoutAnimation {
            showSplaweArtwork(showsSplawe)
        }
    }

    // 0x10019864c
    func showSplaweArtwork(_ showsSplawe: Bool) {
        splaweArtworkView.alpha = showsSplawe ? 1 : 0
        guard let artworkView else { return }
        artworkView.alpha = showsSplawe ? 0 : 1
        self.artworkView?.isHidden = showsSplawe
    }

    // 0x1001c14c8
    func updateArtworkSmartTransition(styles: [MusicNPArtworkSmartTransitionStyle]) {
        guard shouldShowSmartTransition else { return }
        let data = artworkTransitionData
        guard data & 0xff00 != 0x200 else { return }
        guard let style = MusicNPArtworkSmartTransitionStyle(rawValue: UInt8(data & 0xff)), styles.contains(style) else { return }
        switch style {
        case .squareToSquare:
            guard shouldShowSmartTransition else { return }
            if artworkTransitionData & 0xff00 != 0x200, artworkTransitionData & 0x10100 != 0 {
                guard MusicNPMotionArtworkHooks.source?.isFeatureEnabled(0xd) == true else { return }
            }
            guard let previousArtworkView = artworkView else { return }
            MusicNPArtworkSmartTransitionValues.smartTransitionLogger.log("| 🫥😐 – Animating square artwork change")
            let incomingArtworkView = MusicNPNowPlayingContentView(frame: .zero)
            if let superview = previousArtworkView.superview {
                superview.insertSubview(incomingArtworkView, aboveSubview: previousArtworkView)
            }
            if let mask = MusicNPArtworkSmartTransitionMask(style: .fadeIn, view: incomingArtworkView) {
                mask.metalView.frame = CGRect(origin: .zero, size: previousArtworkView.frame.size)
                mask.completionHandler = { [weak self] in
                    self?.squareArtworkSmartTransitionDidComplete()
                }
                artworkViewMask = mask
                mask.metalView.isPaused = true
                mask.metalView.draw()
                mask.metalView.isPaused = false
            }
            let oldOutgoingArtwork = outgoingArtwork
            outgoingArtwork = previousArtworkView
            outgoingArtworkDidChange(oldOutgoingArtwork)
            artworkView = incomingArtworkView
        case .squareToFullscreen:
            guard MusicNPMotionArtworkHooks.source?.isFeatureEnabled(0xd) == true,
                  motionArtworkAllowsSquareMotion(),
                  let previousArtworkView = artworkView else { return }
            let splawe = splaweArtworkView
            MusicNPArtworkSmartTransitionValues.smartTransitionLogger.log("| 🫥😐 – Splawe: square → fullscreen")
            artworkContainer.insertSubview(splawe, at: 0)
            artworkContainer.insertSubview(previousArtworkView, belowSubview: splawe)
            splawe.alpha = 1
            splawe.availableMotionData = availableMotionData
            splawe.layoutIfNeeded()
            if let mask = MusicNPArtworkSmartTransitionMask(style: .fadeIn, view: splawe) {
                mask.metalView.frame = splawe.bounds
                mask.completionHandler = { [weak self] in
                    self?.squareToFullscreenTransitionDidComplete(splawe: splawe)
                }
                artworkViewMask = mask
                mask.metalView.isPaused = true
                mask.metalView.draw()
                mask.metalView.isPaused = false
            }
            splawe.animateArtworkScale(outgoing: false)
            MusicNPArtworkSmartTransitionValues.addTransformAnimation(outgoing: true, to: previousArtworkView)
            let oldOutgoingArtwork = outgoingArtwork
            outgoingArtwork = previousArtworkView
            outgoingArtworkDidChange(oldOutgoingArtwork)
        case .fullscreenToSquare:
            guard MusicNPMotionArtworkHooks.source?.isFeatureEnabled(0xd) == true,
                  let incomingArtworkView = artworkView else { return }
            let splawe = splaweArtworkView
            MusicNPArtworkSmartTransitionValues.smartTransitionLogger.log("| 🫥😐 – Splawe: fullscreen → square")
            incomingArtworkView.isHidden = false
            incomingArtworkView.alpha = 1
            artworkContainer.insertSubview(incomingArtworkView, belowSubview: splawe)
            splawe.animateArtworkScale(outgoing: true)
            MusicNPArtworkSmartTransitionValues.addTransformAnimation(outgoing: false, to: incomingArtworkView)
            if let mask = MusicNPArtworkSmartTransitionMask(style: .fadeOut, view: splawe) {
                mask.metalView.frame = splawe.bounds
                mask.completionHandler = { [weak self] in
                    self?.fullscreenToSquareTransitionDidComplete()
                }
                artworkViewMask = mask
                mask.metalView.isPaused = true
                mask.metalView.draw()
                mask.metalView.isPaused = false
            }
        case .fullscreenToFullscreen:
            guard MusicNPMotionArtworkHooks.source?.isFeatureEnabled(0xd) == true else { return }
            MusicNPArtworkSmartTransitionValues.smartTransitionLogger.log("| 🫥😐 – Splawe: fullscreen → fullscreen")
            let previousSplawe = splaweArtworkView
            let incomingSplawe = MusicNPNowPlayingArtworkView()
            incomingSplawe.frame = previousSplawe.frame
            incomingSplawe.autoresizingMask = previousSplawe.autoresizingMask
            incomingSplawe.state = previousSplawe.state
            let previousArtworkFrame = incomingSplawe.artworkFrame
            incomingSplawe.artworkFrame = previousSplawe.artworkFrame
            if !incomingSplawe.artworkFrame.equalTo(previousArtworkFrame) {
                incomingSplawe.setNeedsLayout()
            }
            let previousAvailableArea = incomingSplawe.artworkAvailableArea
            incomingSplawe.artworkAvailableArea = previousSplawe.artworkAvailableArea
            if !incomingSplawe.artworkAvailableArea.equalTo(previousAvailableArea) {
                incomingSplawe.effectsInvalidated = true
                incomingSplawe.setNeedsLayout()
            }
            incomingSplawe.availableMotionData = availableMotionData
            artworkContainer.insertSubview(incomingSplawe, aboveSubview: previousSplawe)
            if let mask = MusicNPArtworkSmartTransitionMask(style: .fadeIn, view: incomingSplawe) {
                mask.metalView.frame = CGRect(origin: .zero, size: incomingSplawe.frame.size)
                mask.completionHandler = { [weak self] in
                    self?.squareArtworkSmartTransitionDidComplete()
                }
                artworkViewMask = mask
                mask.metalView.isPaused = true
                mask.metalView.draw()
                mask.metalView.isPaused = false
            }
            incomingSplawe.animateArtworkScale(outgoing: false)
            previousSplawe.animateArtworkScale(outgoing: true)
            let oldOutgoingArtwork = outgoingArtwork
            outgoingArtwork = previousSplawe
            outgoingArtworkDidChange(oldOutgoingArtwork)
            splaweArtworkView = incomingSplawe
        }
    }
}
