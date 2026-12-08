import CryptoKit
import Foundation

enum PreloadStore {
    static var folder: URL {
        URL.cachesDirectory.appendingPathComponent("PreloadSlots-\(RecordingPick.rulesVersion)", isDirectory: true)
    }

    private static var oldFolder: URL {
        URL.cachesDirectory.appendingPathComponent("PreloadSlots", isDirectory: true)
    }

    static func stableStem(_ id: String) -> String {
        SHA256.hash(data: Data(id.utf8)).hex
    }

    static func destination(for id: String, ext: String) -> URL {
        folder.appendingPathComponent("\(stableStem(id)).\(ext)")
    }

    private static func sizedFiles() -> [URL] {
        let files = (try? FileManager.default.contentsOfDirectory(
            at: folder, includingPropertiesForKeys: [.fileSizeKey])) ?? []
        return files.filter { ((try? $0.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0) > 0 }
    }

    static func fileURL(for id: String) -> URL? {
        let prefix = stableStem(id) + "."
        return sizedFiles().first { $0.lastPathComponent.hasPrefix(prefix) }
    }

    static func idsWithFiles(among ids: [String]) async -> Set<String> {
        await Work.background(.userInitiated) {
            let sized = sizedFiles()
            return Set(ids.filter { id in
                let prefix = stableStem(id) + "."
                return sized.contains { $0.lastPathComponent.hasPrefix(prefix) }
            })
        }
    }

    static func fileURLInBackground(for id: String) async -> URL? {
        await Work.background(.userInitiated) { fileURL(for: id) }
    }

    @discardableResult
    static func prune(keeping ids: Set<String>, protecting paths: Set<String>) -> Int {
        try? FileManager.default.removeItem(at: oldFolder)
        let keep = Set(ids.map(stableStem))
        let files = (try? FileManager.default.contentsOfDirectory(
            at: folder, includingPropertiesForKeys: nil)) ?? []
        var removed = 0
        for file in files where !paths.contains(file.path)
            && !keep.contains(file.deletingPathExtension().lastPathComponent) {
            if (try? FileManager.default.removeItem(at: file)) != nil { removed += 1 }
        }
        return removed
    }

    static func remove(_ url: URL) {
        try? FileManager.default.removeItem(at: url)
    }
}
