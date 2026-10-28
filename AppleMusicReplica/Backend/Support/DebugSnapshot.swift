#if DEBUG
import SwiftUI
import UIKit

/// Non-traditional device capture (no cable, no simulator): triple-tap the
/// album art and the current window is rendered at 3x into
/// Documents/snapshots/. Pull to the Mac over WiFi with:
///   xcrun devicectl device copy from --device FF21BA15-09C3-540F-83CC-702FA21B0F90 \
///     --domain-type appDataContainer --domain-identifier <bundle-id> \
///     --source Documents/snapshots/<file>.png --destination <dir>
/// Debug-only: compiles out of Release entirely, zero layout impact.
enum DebugSnapshot {
    static func save(tag: String = "album") {
        // Synchronous direct capture: proven working (the fade-the-chrome
        // experiments blanked the screen, so chrome stays in the shot and
        // is masked out during analysis instead).
        guard let window = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .flatMap({ $0.windows })
            .first(where: { $0.isKeyWindow }) else { return }
        let format = UIGraphicsImageRendererFormat()
        format.scale = 3
        format.opaque = true
        let image = UIGraphicsImageRenderer(bounds: window.bounds, format: format).image { _ in
            window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
        }
        guard let png = image.pngData() else { return }
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("snapshots", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        // Fixed name: the pull path never changes, each shot overwrites.
        let url = dir.appendingPathComponent("\(tag)-latest.png")
        try? png.write(to: url, options: .atomic)
    }
}
#endif
