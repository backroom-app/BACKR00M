import SwiftUI
import MetalKit
import MetalPerformanceShaders
import QuartzCore

extension BackdropRenderer {
    // MARK: MTKViewDelegate

    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {
        if size.width > 0, size.height > 0 {
            lock.withLock { _ in
                viewAspect = Float(size.width / size.height)
                // MEASURED raster: SQUARE (whole cover — no side-crop keeps the
                // field warm like the reference 448pt quad), /8 (~148px) + edge-clamp.
                // Decoded raster: (w+3)>>2, (h+3)>>2 — full-screen aspect at /4
                // (no square squeeze) so the blurred cover keeps its own colour
                // layout (top band stays top band) instead of being re-shaped.
                drawableW = max(48, Int((size.width + 3) / 4))
                drawableH = max(48, Int((size.height + 3) / 4))
            }
        }
    }

    func draw(in view: MTKView) {
        // The panel stays in the view hierarchy while the popup is closed (and
        // the window survives backgrounding): running the two full-screen
        // pass-1 renders for a hidden view is pure waste. The engine clocks
        // still advance (so the field phase and any in-flight artwork
        // crossfade progress exactly as they did when every frame rendered),
        // but ALL GPU work is skipped until the view is actually on screen —
        // LNPopupController unhides the content view the moment a drag/open
        // starts, so the backdrop is live for the reveal and idle the rest of
        // the time. MTKView's display link drives draw on the main run loop;
        // tell the compiler so the UIKit visibility walk is a checked access.
        let visible = MainActor.assumeIsolated { Self.isVisible(view) }
        guard let frame = lock.withLock({ _ in drawLocked(in: view, visible: visible) }) else { return }
        let u = frame.u
        let pbuf = frame.pbuf
        let instrumenting = frame.instrumenting
        let ovrSig = frame.ovrSig
        let dom = frame.dom
        let coverSat = frame.coverSat
        let new = frame.new
        let old = frame.old

        guard let commandBuffer = queue.makeCommandBuffer() else { return }
        var uniforms = u

        // ---- PANACHE DIRECT PATH (ROUND 40): the original gs4 shaders, verbatim
        // metallib, 688-byte uniform block at reflected offsets. One fullscreen
        // draw straight to the drawable; no artwork texture anywhere in the path.
        if BackdropTuning.panacheEnabled, !(instrumenting && LaunchHooks.flag("AMR-nopanache")), let direct = panacheDirectPipeline {
            if let drawable = view.currentDrawable {
                let rp = MTLRenderPassDescriptor()
                rp.colorAttachments[0].texture = drawable.texture
                rp.colorAttachments[0].loadAction = .dontCare
                rp.colorAttachments[0].storeAction = .store
                rp.colorAttachments[0].clearColor = MTLClearColorMake(0, 0, 0, 1)
                if let enc = commandBuffer.makeRenderCommandEncoder(descriptor: rp) {
                    enc.setRenderPipelineState(direct)
                    // gs4_vertex expects buffer(0) = float2[4] quad corners in
                    // CLIP SPACE (it emits position = v verbatim, uv = v*0.5+0.5
                    // with y flipped — all per the AIR). Strip winding:
                    // BL, BR, TL, TR.
                    var corners = [SIMD2<Float>(-1, -1), SIMD2<Float>(1, -1),
                                   SIMD2<Float>(-1, 1), SIMD2<Float>(1, 1)]
                    enc.setVertexBytes(&corners, length: 32, index: 0)
                    pbuf.withBlockBytes { raw in
                        if let base = raw.baseAddress {
                            // Fragment buffer(0) = the 688-byte FullSphereUniforms.
                            enc.setFragmentBytes(base, length: PanacheUniformBuffer.size, index: 0)
                        }
                    }
                    enc.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)
                    if u.pinchMix > 0.001, let pinchPipeline, let art = new.first {
                        enc.setRenderPipelineState(pinchPipeline)
                        enc.setFragmentBytes(&uniforms, length: MemoryLayout<BackdropUniforms>.stride, index: 0)
                        enc.setFragmentTexture(art, index: 0)
                        enc.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)
                    }
                    enc.endEncoding()
                }
                // ---- ROUND 42F PROBE: measure this pass instead of trusting eyes.
                // Renders the SAME pipeline + SAME uniform block into a 64x64
                // offscreen target once, then reads it back on the CPU. meanRGB
                // ~0 with nonBlackFrac 0 => the original shader really outputs black
                // for this block (a value problem); a non-zero probe while the
                // screen looks black => the black is NOT this pass (compositing
                // / a second view), and the search moves there.
                panacheProbeFrames += 1
                // ROUND 42R: the probe no longer needs `-AMR-instrument` to run. A
                // handful of measurements per launch (every ~600 frames, capped) is
                // cheap — one 64x64 offscreen draw + readback — and it means the
                // device can be measured WITHOUT a console launch, which is what
                // previously killed the app and black-screen'd the phone. Lines go
                // to Documents/amr-probe.log and are pulled with
                // `devicectl device copy from`. Still off in release builds.
                #if DEBUG
                if panacheProbeFrames % 600 == 20, probeLinesWritten < 20 {
                    let pd = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .bgra8Unorm, width: 64, height: 64, mipmapped: false)
                    pd.usage = [.renderTarget, .shaderRead]
                    pd.storageMode = .shared
                    if let probe = device.makeTexture(descriptor: pd), let pc = queue.makeCommandBuffer() {
                        let prp = MTLRenderPassDescriptor()
                        prp.colorAttachments[0].texture = probe
                        prp.colorAttachments[0].loadAction = .clear
                        prp.colorAttachments[0].clearColor = MTLClearColorMake(0, 0, 0, 1)
                        prp.colorAttachments[0].storeAction = .store
                        if let penc = pc.makeRenderCommandEncoder(descriptor: prp) {
                            penc.setRenderPipelineState(direct)
                            var pcorners = [SIMD2<Float>(-1, -1), SIMD2<Float>(1, -1), SIMD2<Float>(-1, 1), SIMD2<Float>(1, 1)]
                            penc.setVertexBytes(&pcorners, length: 32, index: 0)
                            pbuf.withBlockBytes { raw in
                                if let base = raw.baseAddress { penc.setFragmentBytes(base, length: PanacheUniformBuffer.size, index: 0) }
                            }
                            penc.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)
                            penc.endEncoding()
                        }
                        pc.addCompletedHandler { _ in
                            Self.reportProbe(probe: probe, ovrSig: ovrSig, dom: dom, coverSat: coverSat, flip: false)
                        }
                        probeLinesWritten += 1
                        pc.commit()
                    }
                }
                #endif
                commandBuffer.present(drawable)
                commandBuffer.commit()
                return
            }
        }

        // ---- PASS 1: the rotation stage, as real geometry ----------------------
        // One unit quad, instanced 3x, opaque, depth ordered. Rendered TWICE: once
        // with the outgoing artwork and once with the incoming one, so the crossfade
        // is `mix(pass1(old), pass1(new), transition)` -- the decoded blended_fragment
        // shape -- instead of mixing raw artwork samples.
        let dw = max(1, Int(view.drawableSize.width))
        let dh = max(1, Int(view.drawableSize.height))
        ensureRenderTargets(w: dw, h: dh)
        guard let oldRT = rtOld, let newRT = rtNew, let depthRT = rtDepth,
              let layerPipeline else { return }

        if !Self.didLogFirstGeometryDraw {
            Self.didLogFirstGeometryDraw = true
            print("[BD-GEO] pass1 real geometry: 3 instances of ONE texture (AIR: single texture2d arg), opaque, depth \(layerDepthState == nil ? "NOT ORDERED (no depth state)" : "ordered (.less, write)") -> iid/3=0 so all share one plane, first-writer-wins \(dw)x\(dh)")
        }

        func passOne(into target: MTLTexture, textures: [MTLTexture]) {
            let rp = MTLRenderPassDescriptor()
            rp.colorAttachments[0].texture = target
            rp.colorAttachments[0].loadAction = .clear
            // Clear COLOUR is an open decode gap (see re/SHADER_DECODED.md ROUND 24);
            // black is the neutral value, and this is exactly the region that shows
            // wherever no rotated quad covers a pixel.
            rp.colorAttachments[0].clearColor = MTLClearColorMake(0, 0, 0, 1)
            rp.colorAttachments[0].storeAction = .store
            rp.depthAttachment.texture = depthRT
            rp.depthAttachment.loadAction = .clear
            rp.depthAttachment.clearDepth = 1.0
            rp.depthAttachment.storeAction = .dontCare
            guard let enc = commandBuffer.makeRenderCommandEncoder(descriptor: rp) else { return }
            enc.setRenderPipelineState(layerPipeline)
            enc.setDepthStencilState(layerDepthState)
            enc.setVertexBytes(&uniforms, length: MemoryLayout<BackdropUniforms>.stride, index: 0)
            enc.setFragmentBytes(&uniforms, length: MemoryLayout<BackdropUniforms>.stride, index: 0)
            // ROUND 37: ONE texture for all instances — rotation_fragment's AIR
            // declares a single texture2d; the per-instance picking (textures[iid])
            // was the chromatic-blob bug. The array carrier (3x identical) stays so
            // the cache/swap plumbing is unchanged.
            enc.setFragmentTexture(textures[0], index: 0)
            enc.setFragmentSamplerState(sampler, index: 0)
            enc.drawPrimitives(type: .triangleStrip, vertexStart: 0,
                               vertexCount: 4, instanceCount: 3)
            enc.endEncoding()
        }

        passOne(into: oldRT, textures: old)
        passOne(into: newRT, textures: new)

        // ---- LIVE-PATH PROBE ---------------------------------------------------
        // ROUND 46. The visible backdrop is THIS pass (the one below, the same
        // `backdropFragment` + the same two pass-1 targets + the same uniform
        // block). Reading it back is the only way to compare our render against
        // the three real reference recordings numerically, because:
        //   - this Xcode's `devicectl` has no `screenshot` subcommand, and
        //   - a screenshot would drag the status bar, the red screen-recording
        //     pill and the Now Playing UI into the measurement. That is not
        //     hypothetical: an early measurement did exactly that and invented a
        //     +0.046 R-G warm cast on a provably neutral album.
        // So probe the GPU directly. Target is 64x138, the device's 1170:2532
        // aspect, so the uv-dependent axial scrim sees the same geometry the
        // screen does. Row 0 is the top, matching Metal and matching the reference
        // measurement's band order.
        // Bands are the SAME five fractions as reverse/measure_apple_backdrop.py
        // BANDS — keep the two in step or the comparison is meaningless.
        #if DEBUG
        liveProbeFrames += 1
        if liveProbeFrames % 90 == 30, liveProbeLines < 60 {
            liveProbeLines += 1
            let pw = 64, ph = 138
            if liveProbeTex == nil {
                let d = MTLTextureDescriptor.texture2DDescriptor(
                    pixelFormat: .bgra8Unorm, width: pw, height: ph, mipmapped: false)
                d.usage = [.renderTarget, .shaderRead]
                d.storageMode = .shared
                liveProbeTex = device.makeTexture(descriptor: d)
            }
            if let pt = liveProbeTex {
                let pd = MTLRenderPassDescriptor()
                pd.colorAttachments[0].texture = pt
                pd.colorAttachments[0].loadAction = .clear
                pd.colorAttachments[0].clearColor = MTLClearColorMake(0, 0, 0, 1)
                pd.colorAttachments[0].storeAction = .store
                if let penc = commandBuffer.makeRenderCommandEncoder(descriptor: pd) {
                    penc.setRenderPipelineState(pipeline)
                    penc.setFragmentTexture(oldRT, index: 0)
                    penc.setFragmentTexture(newRT, index: 1)
                    penc.setFragmentSamplerState(sampler, index: 0)
                    penc.setFragmentBytes(&uniforms,
                                          length: MemoryLayout<BackdropUniforms>.stride,
                                          index: 0)
                    penc.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)
                    penc.endEncoding()
                }
                commandBuffer.addCompletedHandler { _ in
                    Self.reportLiveProbe(texture: pt, width: pw, height: ph)
                }
            }
        }
        #endif

        // ---- PASS 1 -> SCREEN: crossfade, treatment, scrims -------------------
        guard let pass = view.currentRenderPassDescriptor,
              let encoder = commandBuffer.makeRenderCommandEncoder(descriptor: pass)
        else {
            commandBuffer.commit()
            return
        }
        encoder.setRenderPipelineState(pipeline)
        encoder.setFragmentTexture(oldRT, index: 0)
        encoder.setFragmentTexture(newRT, index: 1)
        encoder.setFragmentSamplerState(sampler, index: 0)
        encoder.setFragmentBytes(&uniforms,
                                 length: MemoryLayout<BackdropUniforms>.stride,
                                 index: 0)
        encoder.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)

        // Decoded pinch pass (skipped at rest — PinchRenderer draws only while
        // pinching; the lobed mask otherwise would show at pinchMix 0).
        if u.pinchMix > 0.001, let pinchPipeline,
           let art = new.first {
            encoder.setRenderPipelineState(pinchPipeline)
            encoder.setFragmentTexture(art, index: 0)
            encoder.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)
        }
        encoder.endEncoding()
        if let drawable = view.currentDrawable {
            commandBuffer.present(drawable)
        }
        commandBuffer.commit()
    }
}
