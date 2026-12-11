#if DEBUG
import UIKit

enum DebugSnapshot {
    @MainActor
    static func image(scale: CGFloat = 3, afterScreenUpdates: Bool) -> UIImage? {
        guard let window = UIApplication.shared.appKeyWindow else { return nil }
        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        format.opaque = true
        return UIGraphicsImageRenderer(bounds: window.bounds, format: format).image { _ in
            window.drawHierarchy(in: window.bounds, afterScreenUpdates: afterScreenUpdates)
        }
    }

    @MainActor
    static func save(tag: String = "album") {
        guard let png = image(afterScreenUpdates: true)?.pngData() else { return }
        let dir = DatabaseStore.folder.appendingPathComponent("snapshots", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let url = dir.appendingPathComponent("\(tag)-latest.png")
        try? png.write(to: url, options: .atomic)
    }
}
#endif
