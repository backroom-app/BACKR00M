import Foundation

// The system's MediaCoreUI artwork colour LUT, extracted verbatim from the live backdrop engine.
//
// Source: MediaCoreUI.framework/Assets.car, image "BackdropLUT"
// (RenditionName "ArtworkLUT.png"), 32x1024, RGB8, deepmap2-compressed.
//
// It is a 32x32x32 3D colour cube flattened to a 2D image, and MediaCoreUI uploads it
// as an MTLTextureType.texture3D. Decoded from MediaCoreUI:
//
//   FUN_1c5ada50c  loads it:  CGImageGetWidth == 0x20, CGImageGetHeight == 0x400
//                  ("Incorrect dimension for LUT image. Provided: LxH.
//                   Expected: Nx(NxN)" -> 32x(32x32)), then uploads
//                  32 chunks of 4096 bytes with bytesPerRow 0x80 (= 32 px * 4).
//   FUN_1c5addb3c  builds the MTLTexture ("Couldn't build LUT texture",
//                  "Invalid LUT data").
//
// rotation_fragment's AIR metadata then shows it is consumed in-shader:
//   texture2d<half, sample> texture
//   texture3d<half, sample> lutTexture
//   bool useLUT
// with ops air.sample_texture_3d -> air.convert.f.v3f32.f.v3f16 -> air.mix.v3f16.
// pinch_fragment carries the same pair.
//
// Flattening (verified empirically): image column = red, image row = blue*32+green,
// i.e. texture3d coordinates (x, y, z) = (red, green, blue). A least-squares
// best-fit over all six axis permutations scored this layout 6.32 mean |dev|
// against identity; every alternative scored 54-83.
//
// Stored zlib-compressed RGBA8 (131072 raw bytes) so the pixels are
// byte-exact with no asset-catalog repacking or colour management in the way.
/// Inflate a compressed blob that may be either zlib-wrapped or raw DEFLATE.
///
/// This exists because of a silent failure that cost several rounds: Foundation's
/// `NSData.decompressed(using: .zlib)` takes a **raw DEFLATE** stream (RFC 1951)
/// and rejects a **zlib-wrapped** one (RFC 1950, the `78 da` header). Python's
/// `zlib.compress` — which generated every blob in this project — emits the
/// *wrapped* form. So decompression always failed, each loader returned nil, and
/// both the colour LUT and the masked blur fell back to stubs on device while
/// looking fully implemented in source. Neither the build nor the UI showed any
/// sign of it; only the device console line "blob unusable" did.
///
/// The wrapper is detected from the header rather than assumed, so a blob stored
/// either way round loads.
enum BackdropBlob {
    /// True when `data` begins with a valid zlib (RFC 1950) header: a DEFLATE
    /// compression method (low nibble 8) and a header checksum divisible by 31.
    private static func isZlibWrapped(_ data: Data) -> Bool {
        guard data.count >= 6 else { return false }
        let b0 = Int(data[data.startIndex])
        let b1 = Int(data[data.startIndex + 1])
        return (b0 & 0x0f) == 8 && ((b0 << 8) | b1) % 31 == 0
    }

    /// Compressed bytes -> decompressed bytes, or nil if the blob is malformed.
    static func inflate(_ data: Data) -> Data? {
        let payload: Data
        if isZlibWrapped(data) {
            // Strip the 2-byte zlib header and the 4-byte Adler-32 trailer,
            // leaving the raw DEFLATE stream NSData wants.
            payload = Data(data.dropFirst(2).dropLast(4))
        } else {
            payload = data
        }
        return (try? (payload as NSData).decompressed(using: .zlib)) as Data?
    }
}

enum BackdropLUT {
    /// Cube edge length (32 -> 32x32x32 entries).
    static let size = 32

    /// The cube is sampled in the image's own numeric domain, so the texture is
    /// `.rgba8Unorm`, NOT `_srgb`: the identity check on neutrals holds in the
    /// numeric (sRGB-encoded) values, matching what a non-sRGB texture returns.
    static let pixelFormatIsSRGB = false

    /// Raw RGBA8 cube, row-major — 32*32*32 entries of 4 bytes.
    /// Backing bytes live in Resources/BackdropLUT.zlib (NOT inline base64:
    /// a 1000-line literal made every Swift compile re-parse it).
    static var rawRGBA: Data? {
        guard let url = Bundle.main.url(forResource: "BackdropLUT", withExtension: "zlib"),
              let compressed = try? Data(contentsOf: url)
        else { return nil }
        return BackdropBlob.inflate(compressed)
    }
}
