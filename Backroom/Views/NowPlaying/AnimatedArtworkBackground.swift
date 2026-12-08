import SwiftUI

// internal so QueueListView (the Frame 3 sheet) can reuse the same backdrop
//
// The reference app's REAL animated backdrop, reverse-engineered from the actual
// ShaderFallbackKit engine in the iOS 26.1 Music binary (metallib + driver
// constants decoded — see re/SHADER_DECODED.md): three rotating layers of the
// pre-blurred artwork (periods 152/180/288s), the reference wash recipe (black scrim
// -> contrast -> BT.709 saturation), vertical TexturePan drift, linear
// crossfade on track change, audio-reactive scale hook. Rendered in Metal
// (BackdropShaders.metal + BackdropEngine.swift); the pre-blur happens once
// per cover exactly like the reference downsample-4x pipeline, so per-frame cost is
// a single tiny fullscreen pass.
struct AnimatedArtworkBackground: View {
    /// Real cover art; nil falls back to `fallbackName` (bundled asset).
    let artworkURL: URL?
    var fallbackName: String = ""
    /// Local audio file of the playing track (decoded audio pulse source).
    var audioFileURL: URL? = nil
    var isPlaying: Bool = true
    /// False while the surface is off screen: the Metal renderer is only
    /// built once this turns true (see AppleBackdropView.isActive) — the
    /// popup content is mounted at launch, so building eagerly cost seconds
    /// of shader compilation before the Library was usable.
    var isActive: Bool = true
    var isShown: Bool = true

    var body: some View {
        Group {
            if NativeBackdrop.available {
                // Built only while the popup is open (same launch-cost rule as isActive).
                if isActive { NativeBackdropView(artworkURL: artworkURL, fallbackName: fallbackName) }
            } else {
                AppleBackdropView(
                    artworkURL: artworkURL,
                    fallbackName: fallbackName,
                    audioFileURL: audioFileURL,
                    isPlaying: isPlaying,
                    isActive: isActive,
                    isShown: isShown
                )
            }
        }
        .ignoresSafeArea()
    }
}
