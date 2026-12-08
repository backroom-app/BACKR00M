#if DEBUG
import UIKit

enum DebugSnapshot {
    static func save(tag: String = "album") {
        guard let window = UIApplication.shared.appKeyWindow else { return }
        let format = UIGraphicsImageRendererFormat()
        format.scale = 3
        format.opaque = true
        let image = UIGraphicsImageRenderer(bounds: window.bounds, format: format).image { _ in
            window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
        }
        guard let png = image.pngData() else { return }
        let dir = DatabaseStore.folder.appendingPathComponent("snapshots", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let url = dir.appendingPathComponent("\(tag)-latest.png")
        try? png.write(to: url, options: .atomic)
    }
}
#endif
