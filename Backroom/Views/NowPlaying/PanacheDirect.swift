import Foundation
import Metal
import simd

// MARK: - Panache DIRECT (ROUND 40): run the original compiled shaders.
//
// Instead of transcribing Panache's math into our shaders (two transcription
// bugs already shipped: the inverted topFade, the corner-hue split), we load
// the REAL `Panache_Panache.bundle/default.metallib` bytes — copied verbatim
// from reverse/Music.app (sha dd065034…) — with `makeLibrary(data:)` and bind
// `gs4_vertex` / `gs4_fragment` unmodified. `gs4_fragment` is a pure
// pass-through into the fully-inlined `gridSphere4` composite (waveGradient →
// heroSphere → background → orbs), so EVERYTHING the shader does is the Music binary's
// own GPU code. The only thing we own is the 688-byte `FullSphereUniforms`
// buffer, whose field names and byte offsets come from the original metallib's own reflection
// metadata (!24 in re/panache-air.txt), reproduced verbatim below.
//
// ROUND 45: the DEFAULT VALUES are decoded — the seed config FUN_10087dac8
// writes into both TimelinesDrivers is now mapped field-by-field from the raw
// ctor instructions (see the fill sites in BackdropEngine.swift). Still not
// decoded: the per-track RUNTIME payload (cert-pinned, server-side) — our
// palette/bgcolor substitution stands in for it. Every value is labelled at
// the fill site.

enum PanacheField {
    // Reflected offsets from !24 (air.arg_name → byte offset). Keep in sync.
    static let time = 0
    static let background = 16
    static let resolution = 32
    static let color = 48
    static let color0 = 64
    static let color1 = 80
    static let color2 = 96
    static let color3 = 112
    static let color4 = 128
    static let grain = 144
    static let topFade = 148
    static let topFadeOffset = 152
    static let topFadePower = 156
    static let saturation = 160
    static let contrast = 164
    static let sphere = 168
    static let scale = 172
    static let offset = 176
    static let softness = 180
    static let rimLight = 184
    static let rimLightSigma = 188
    static let rimLightPower = 192
    static let rimLightWidthStart = 196
    static let rimLightWidthEnd = 200
    static let rimLightSpreadStart = 204
    static let rimLightSpreadEnd = 208
    static let colorDist0 = 212, colorSigma0 = 216, colorSpread0 = 220, colorPower0 = 224
    static let colorDist1 = 228, colorSigma1 = 232, colorSpread1 = 236, colorPower1 = 240
    static let colorDist2 = 244, colorSigma2 = 248, colorSpread2 = 252, colorPower2 = 256
    static let colorDist3 = 260, colorSigma3 = 264, colorSpread3 = 268, colorPower3 = 272
    static let colorDist4 = 276, colorSigma4 = 280, colorSpread4 = 284, colorPower4 = 288
    static let colorDist5 = 292, colorSigma5 = 296, colorSpread5 = 300, colorPower5 = 304
    static let amplitude = 308
    static let frequency = 312
    static let waveOffset = 316
    static let speed = 320
    static let spread = 324
    static let power = 328
    static let bgcolor0 = 336
    static let bgcolor1 = 352
    static let bgcolor2 = 368
    static let bgcolor3 = 384
    static let bgamplitude = 400
    static let bgfrequency = 404
    static let bgoffset = 408
    static let bgspeed = 412
    static let bghighlight = 416
    static let bghighlightPower = 420
    static let refinementColor = 432
    static let progress = 448
    static let startSigma = 452
    static let startPower = 456
    static let endSigma = 460
    static let endPower = 464
    static let fadePower = 468
    static let palette0 = 480
    static let palette1 = 496
    static let palette2 = 512
    static let palette3 = 528
    static let palette4 = 544
    static let palette5 = 560
    static let backgroundStart = 576
    static let backgroundEnd = 592
    static let backgroundBottom = 608
    static let heroSphere = 624
    static let heroScale = 628
    static let heroOffset = 632
    static let heroRimLight = 636
    static let heroRimPower = 640
    static let heroHalo = 644
    static let heroSigma = 648
    static let heroPower = 652
    static let blendWave = 656
    static let blendOrb = 660
    static let blendHero = 664
    static let blendBackground = 668
    static let blendFadedBackground = 672
    static let blendRefinement = 676
}

/// Builds the exact 688-byte `FullSphereUniforms` block at the reflected
/// offsets. Byte-level writes: no Swift struct-layout assumptions anywhere.
struct PanacheUniformBuffer {
    private(set) var bytes = [UInt8](repeating: 0, count: 688)

    static let size = 688

    mutating func set(_ v: Float, _ offset: Int) {
        precondition(offset >= 0 && offset + 4 <= Self.size, "offset \(offset) out of block")
        var bits = v.bitPattern.littleEndian
        withUnsafeBytes(of: &bits) { src in
            bytes.withUnsafeMutableBytes { dst in
                _ = memcpy(dst.baseAddress! + offset, src.baseAddress!, 4)
            }
        }
    }

    mutating func set(_ v: SIMD4<Float>, _ offset: Int) {
        for c in 0..<4 { set(v[c], offset + c * 4) }
    }

    func withBlockBytes<R>(_ body: (UnsafeRawBufferPointer) -> R) -> R {
        bytes.withUnsafeBytes(body)
    }
}

enum PanacheDirect {
    /// The metallib OVERLOADS `gs4_fragment`. The full composite -- the one that
    /// calls backgroundLayer / waveGradientLayer / heroSphereLayer / orbLayer /
    /// sphereColor / Arc / oklab_mix -- carries this mangled name; the
    /// unsuffixed `gs4_fragment` is the sphere-only overload. Metal matches
    /// `makeFunction(name:)` against the real (mangled) name, so asking for a
    /// bare "gs4_fragment" may silently bind the sphere and never draw a
    /// backdrop. Prefer the mangled name, fall back, and log which one won so
    /// this is settled by measurement instead of assumption.
    static let compositeFragmentName =
        "gs4_fragment_Z11gridSphere410QuadVertex12MainUniforms11AppUniforms18HeroSphereUniforms"
        + "12WaveUniforms18BackgroundUniforms11OrbUniforms18RefinementUniforms13BlendUniforms"

    /// Loads the original metallib from the app bundle and returns the gs4 pipeline
    /// functions, or nil (with a log) if anything refuses to load.
    static func functions(device: MTLDevice) -> (vertex: MTLFunction, fragment: MTLFunction)? {
        guard let url = Bundle.main.url(forResource: "Panache", withExtension: "metallib"),
              let data = try? Data(contentsOf: url) else {
            print("[BD-PANACHE-DIRECT] Panache.metallib NOT FOUND in bundle — direct path unavailable")
            return nil
        }
        let lib: MTLLibrary
        do {
            // `makeLibrary(data:)` takes DispatchData. Swift will not bridge `Data`
            // to it — not implicitly, not with `as`, and DispatchData has no
            // append-from-Data. Note the Swift signature is
            // `init(bytes: UnsafeRawBufferPointer)` with NO `count` argument
            // (see Dispatch.swiftmodule's .swiftinterface); passing `count:` is
            // what made this fail to compile in five successive builds.
            let bytes = [UInt8](data)
            let dd = bytes.withUnsafeBufferPointer { buf -> DispatchData in
                DispatchData(bytes: UnsafeRawBufferPointer(buf))
            }
            lib = try device.makeLibrary(data: dd)
        } catch {
            print("[BD-PANACHE-DIRECT] makeLibrary FAILED (bytes \(data.count)): \(error)")
            return nil
        }

        let overloads = Set(lib.functionNames.filter { $0.contains("gs4_fragment") }).sorted()
        print("[BD-PANACHE-DIRECT] gs4_fragment overloads present: \(overloads.count)")
        for n in overloads { print("[BD-PANACHE-DIRECT]   overload: \(n)") }

        guard let vert = lib.makeFunction(name: "gs4_vertex") else {
            print("[BD-PANACHE-DIRECT] gs4_vertex missing (bytes \(data.count)) — direct path unavailable")
            return nil
        }
        guard let frag = lib.makeFunction(name: compositeFragmentName)
                ?? lib.makeFunction(name: "gs4_fragment") else {
            print("[BD-PANACHE-DIRECT] no usable gs4_fragment (bytes \(data.count)) — direct path unavailable")
            return nil
        }
        let which = (frag.name == compositeFragmentName) ? "COMPOSITE (mangled overload)" : "sphere-only / unresolved"
        print("[BD-PANACHE-DIRECT] bound '\(frag.name)' -> \(which)")
        return (vert, frag)
    }
}
