import CryptoKit
import Foundation

enum AppDataRegistry {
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

    private static var outsideFiles: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return base.appendingPathComponent("AppData", isDirectory: true)
    }
    private static var manifestURL: URL { outsideFiles.appendingPathComponent("manifest.json") }
    private static var backupFolder: URL { outsideFiles.appendingPathComponent("backup", isDirectory: true) }
    static func backupURL(_ name: String) -> URL {
        backupFolder.appendingPathComponent(name)
    }

    static func isTracked(_ url: URL) -> Bool {
        tracked.contains(url.lastPathComponent)
            && url.deletingLastPathComponent().standardizedFileURL.path == DatabaseStore.folder.standardizedFileURL.path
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

    private static func record(_ name: String, _ data: Data, in m: inout [String: Entry]) {
        m[name] = Entry(sha256: digest(data))
        try? FileManager.default.createDirectory(at: backupFolder, withIntermediateDirectories: true)
        try? data.write(to: backupURL(name), options: .atomic)
    }

    private static func manifest() -> [String: Entry] {
        guard let data = try? Data(contentsOf: manifestURL) else { return [:] }
        return (try? JSONDecoder().decode([String: Entry].self, from: data)) ?? [:]
    }

    private static func saveManifest(_ m: [String: Entry]) {
        try? FileManager.default.createDirectory(at: manifestURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        if let data = try? StableJSON.encoder().encode(m) { try? data.write(to: manifestURL, options: .atomic) }
    }

    static func changes() -> [Change] {
        manifest().compactMap { name, entry in
            guard let now = hash(fileURL(name)) else { return Change(name: name, kind: .deleted) }
            return now == entry.sha256 ? nil : Change(name: name, kind: .modified)
        }
    }

    static func snapshot() {
        lock.withLock { _ in
            var m: [String: Entry] = [:]
            for name in tracked {
                guard let data = try? Data(contentsOf: fileURL(name)) else { continue }
                record(name, data, in: &m)
            }
            saveManifest(m)
        }
    }

    static func write(_ data: Data, to url: URL) throws {
        try data.write(to: url, options: .atomic)
        guard isTracked(url) else { return }
        lock.withLock { _ in
            var m = manifest()
            record(url.lastPathComponent, data, in: &m)
            saveManifest(m)
        }
    }

    @discardableResult
    static func revert(_ name: String) -> Bool {
        let fm = FileManager.default
        guard fm.fileExists(atPath: backupURL(name).path) else { return false }
        try? fm.removeItem(at: fileURL(name))
        return (try? fm.copyItem(at: backupURL(name), to: fileURL(name))) != nil
    }
}
