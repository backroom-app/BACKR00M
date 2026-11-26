import CryptoKit
import Foundation

/// The one list of app-data files that live in the Files folder, plus the
/// check that notices when the user changed one while the app was closed.
/// A new data file joins the check by adding its name to `tracked`.
/// The manifest and the backup copies live OUTSIDE Documents (Application
/// Support), so deleting everything in Files can't delete the evidence.
enum AppDataRegistry {
    /// Names in `DatabaseStore.folder`. Audio, artwork images and lyrics are
    /// left out on purpose (big, rebuildable).
    static let tracked: [String] = [
        "Library Database.json", "Tag Overrides.json",
        "Merge Groups.json", "Playlists.json", "Play History.json",
        "Artwork Registry.json", "Artwork Choices.json", "Scrobble Queue.json",
        "Modules.json", "settings.json", FavoritesFile.name,
        "Pending Downloads.json", "Retired Stream Rows.json",
        "Favorite Items.json", "Lyric Overrides.json",
    ]

    enum Kind { case deleted, modified }
    struct Change { let name: String; let kind: Kind }

    private struct Entry: Codable { let sha256: String }

    private static let lock = Locked(())

    private static var support: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return base.appendingPathComponent("AppData", isDirectory: true)
    }
    private static var manifestURL: URL { support.appendingPathComponent("manifest.json") }
    static func backupURL(_ name: String) -> URL {
        support.appendingPathComponent("backup", isDirectory: true).appendingPathComponent(name)
    }
    private static func fileURL(_ name: String) -> URL { DatabaseStore.folder.appendingPathComponent(name) }

    static var hasManifest: Bool { FileManager.default.fileExists(atPath: manifestURL.path) }

    private static func digest(_ data: Data) -> String {
        SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
    }

    private static func hash(_ url: URL) -> String? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        return digest(data)
    }

    private static func manifest() -> [String: Entry] {
        guard let data = try? Data(contentsOf: manifestURL) else { return [:] }
        return (try? JSONDecoder().decode([String: Entry].self, from: data)) ?? [:]
    }

    private static func saveManifest(_ m: [String: Entry]) {
        try? FileManager.default.createDirectory(at: manifestURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        if let data = try? StableJSON.encoder().encode(m) { try? data.write(to: manifestURL, options: .atomic) }
    }

    /// Files that differ from the last `snapshot()`. Empty on first launch.
    static func changes() -> [Change] {
        manifest().compactMap { name, entry in
            guard let now = hash(fileURL(name)) else { return Change(name: name, kind: .deleted) }
            return now == entry.sha256 ? nil : Change(name: name, kind: .modified)
        }
    }

    /// Record the current files as the accepted state and copy them to backup.
    /// Call after the user accepts the changes (or on a quiet launch).
    static func snapshot() {
        lock.withLock { _ in
            var m: [String: Entry] = [:]
            let fm = FileManager.default
            try? fm.createDirectory(at: backupURL("x").deletingLastPathComponent(), withIntermediateDirectories: true)
            for name in tracked {
                guard let h = hash(fileURL(name)) else { continue }
                m[name] = Entry(sha256: h)
                try? fm.removeItem(at: backupURL(name))
                try? fm.copyItem(at: fileURL(name), to: backupURL(name))
            }
            saveManifest(m)
        }
    }

    static func write(_ data: Data, to url: URL) throws {
        try data.write(to: url, options: .atomic)
        let name = url.lastPathComponent
        guard tracked.contains(name),
              url.deletingLastPathComponent().standardizedFileURL.path == DatabaseStore.folder.standardizedFileURL.path
        else { return }
        lock.withLock { _ in
            var m = manifest()
            m[name] = Entry(sha256: digest(data))
            saveManifest(m)
            try? FileManager.default.createDirectory(at: backupURL(name).deletingLastPathComponent(), withIntermediateDirectories: true)
            try? data.write(to: backupURL(name), options: .atomic)
        }
    }

    /// Put the backed-up copy back. Returns false when there is no backup.
    @discardableResult
    static func revert(_ name: String) -> Bool {
        let fm = FileManager.default
        guard fm.fileExists(atPath: backupURL(name).path) else { return false }
        try? fm.removeItem(at: fileURL(name))
        return (try? fm.copyItem(at: backupURL(name), to: fileURL(name))) != nil
    }
}
