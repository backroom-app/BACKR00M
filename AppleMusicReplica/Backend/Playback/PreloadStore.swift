import CryptoKit
import Foundation

enum PreloadStore {
    private static var folder: URL {
        FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("PreloadSlots", isDirectory: true)
    }

    private static func stem(_ id: String) -> String {
        SHA256.hash(data: Data(id.utf8)).map { String(format: "%02x", $0) }.joined()
    }

    static func destination(for id: String, ext: String) -> URL {
        folder.appendingPathComponent("\(stem(id)).\(ext)")
    }

    static func fileURL(for id: String) -> URL? {
        let prefix = stem(id) + "."
        let files = (try? FileManager.default.contentsOfDirectory(
            at: folder, includingPropertiesForKeys: [.fileSizeKey])) ?? []
        return files.first {
            $0.lastPathComponent.hasPrefix(prefix)
                && ((try? $0.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0) > 0
        }
    }

    static func idsWithFiles(among ids: [String]) async -> Set<String> {
        await Work.background(.userInitiated) {
            let files = (try? FileManager.default.contentsOfDirectory(
                at: folder, includingPropertiesForKeys: [.fileSizeKey])) ?? []
            let sized = files.filter { ((try? $0.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0) > 0 }
            return Set(ids.filter { id in
                let prefix = stem(id) + "."
                return sized.contains { $0.lastPathComponent.hasPrefix(prefix) }
            })
        }
    }

    static func fileURLInBackground(for id: String) async -> URL? {
        await Work.background(.userInitiated) { fileURL(for: id) }
    }

    @discardableResult
    static func prune(keeping ids: Set<String>, protecting paths: Set<String>) -> Int {
        let keep = Set(ids.map { stem($0) + "." })
        let files = (try? FileManager.default.contentsOfDirectory(
            at: folder, includingPropertiesForKeys: nil)) ?? []
        var removed = 0
        for file in files where !paths.contains(file.path)
            && !keep.contains(where: { file.lastPathComponent.hasPrefix($0) }) {
            if (try? FileManager.default.removeItem(at: file)) != nil { removed += 1 }
        }
        return removed
    }

    static func remove(_ url: URL) {
        try? FileManager.default.removeItem(at: url)
    }
}
