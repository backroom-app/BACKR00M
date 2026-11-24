import CryptoKit
import Foundation

/// Disk copies of the previous / active / next STREAMED songs, so a relaunch
/// (or a skip) starts from a local file instead of re-resolving and streaming.
///
/// Lives in Caches, never Documents: Documents is the library folder the
/// scanner imports from, so a cached file there would turn into a library song.
/// Keyed by track id, not URL — resolved stream URLs expire, the song doesn't.
/// Local-file songs are never stored here (they already play instantly).
enum PreloadStore {
    private static var folder: URL {
        FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("PreloadSlots", isDirectory: true)
    }

    /// Filename stem for a track id (`hashValue` is seeded per launch).
    private static func stem(_ id: String) -> String {
        SHA256.hash(data: Data(id.utf8)).map { String(format: "%02x", $0) }.joined()
    }

    static func destination(for id: String, ext: String) -> URL {
        folder.appendingPathComponent("\(stem(id)).\(ext)")
    }

    /// The cached audio for this track, if a complete file is on disk.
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
        await Task.detached(priority: .userInitiated) {
            let files = (try? FileManager.default.contentsOfDirectory(
                at: folder, includingPropertiesForKeys: [.fileSizeKey])) ?? []
            let sized = files.filter { ((try? $0.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0) > 0 }
            return Set(ids.filter { id in
                let prefix = stem(id) + "."
                return sized.contains { $0.lastPathComponent.hasPrefix(prefix) }
            })
        }.value
    }

    static func fileURLInBackground(for id: String) async -> URL? {
        await Task.detached(priority: .userInitiated) { fileURL(for: id) }.value
    }

    /// Delete every cached file that is not for one of `ids` (and not a file
    /// the player has open). Only ever touches this folder. Returns the count.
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
