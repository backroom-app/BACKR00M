import Foundation

// The system's MediaCoreUI variable-blur mask, extracted verbatim from the live backdrop engine.
//
// Source: MediaCoreUI.framework/Assets.car, image "variable-blur-mask"
// (RenditionName "blur-input-mask.png"), 196x241, Monochrome, gray gamma 2.2.
// The usable data is in the ALPHA channel: the RGB channel is all zeros. It is
// declared non-opaque, which is why the mask survives in alpha rather than as
// luminance.
//
// Why this exists: the live engine's Swift reflection table (__swift5_reflstr,
// 32806 bytes) names the blur state as
//     blur  blurLayer  blurRadius  blurredTexture  isBlurEnabled
//     topBlurLayer / topBlurMask      bottomBlurLayer / bottomBlurMask
//     firstBlurLayer / firstBlurMask  secondBlurLayer / secondBlurMask
// so the blur is a *masked* (variable) blur composited through named masks --
// not a single uniform radius. The 13 ivars of the old fallback-side
// `Calculator` (lfoBlur, goalBlurRadius, goalSaturationAmount, ...) are absent
// from this framework entirely, so this is the live mechanism, not that one.
// It is applied via the private
//     effectWithVariableBlurRadius:imageMask:scale:
// (the string is present in MediaCoreUI; also `effectWithBlurRadius:`,
// `blurRadius`, `_isTopGradientMaskVisible`, `showGradientMasks`).
//
// Measured mask shape: alpha 0 across the top, rising smoothly to 255 by
// y ~= 165/241; iso-lines are shallow arcs (the 128-crossing sits at y=81 at the
// left/right edges but y=104 at the centre) and it is left-right symmetric.
//
// Polarity: `imageMask` supplies the blur *radius* multiplier, so alpha is taken
// as the blur amount -- 0 = sharp at the top, 255 = full radius at the bottom.
// BackdropTuning.blurMaskInverted flips it if that reads wrong on device.
//
// Stored zlib-compressed as 8-bit (196*241 bytes) so the values are byte-exact.
enum BackdropBlurMask {
    static let width = 196
    static let height = 241

    /// Row-major 8-bit mask, width * height bytes.
    /// Backing bytes live in Resources/BackdropBlurMask.zlib (NOT inline base64).
    static var bytes: Data? {
        guard let url = Bundle.main.url(forResource: "BackdropBlurMask", withExtension: "zlib"),
              let compressed = try? Data(contentsOf: url)
        else { return nil }
        // See BackdropBlob: these blobs are zlib-wrapped, which NSData rejects.
        return BackdropBlob.inflate(compressed)
    }
}
