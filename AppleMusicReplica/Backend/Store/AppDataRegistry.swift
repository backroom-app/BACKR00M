import CryptoKit
import Foundation

final class AppDataRegistry: Sendable {
    static let tracked: [String] = [
        "Library Database.json", "Tag Overrides.json",
        "Merge Groups.json", "Playlists.json", "Play History.json",
        "Artwork Registry.json", "Artwork Choices.json", "Scrobble Queue.json",
        "Modules.json", "settings.json", FavoritesFile.name,
        "Pending Downloads.json", "Retired Stream Rows.json",
        "Favorite Items.json", "Lyric Overrides.json",
    ]

    static let live = AppDataRegistry(
        folder: DatabaseStore.folder,
        outsideFiles: FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("AppData", isDirectory: true))

    enum Kind { case deleted, modified }
    struct Change { let name: String; let kind: Kind }

    private struct Entry: Codable { let sha256: String }

    let folder: URL
    let tracked: [String]
    private let outsideFiles: URL
    private let lock = Locked(())

    init(folder: URL, outsideFiles: URL, tracked: [String] = AppDataRegistry.tracked) {
        self.folder = folder
        self.outsideFiles = outsideFiles
        self.tracked = tracked
    }

    private var manifestURL: URL { outsideFiles.appendingPathComponent("manifest.json") }
    private var backupFolder: URL { outsideFiles.appendingPathComponent("backup", isDirectory: true) }
    func backupURL(_ name: String) -> URL {
        backupFolder.appendingPathComponent(name)
    }

    func isTracked(_ url: URL) -> Bool {
        tracked.contains(url.lastPathComponent)
            && url.deletingLastPathComponent().standardizedFileURL.path == folder.standardizedFileURL.path
    }
    func fileURL(_ name: String) -> URL { folder.appendingPathComponent(name) }

    var hasManifest: Bool { FileManager.default.fileExists(atPath: manifestURL.path) }

    private static func digest(_ data: Data) -> String {
        SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
    }

    private static func hash(_ url: URL) -> String? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        return digest(data)
    }

    private func record(_ name: String, _ data: Data, in m: inout [String: Entry]) {
        m[name] = Entry(sha256: Self.digest(data))
        try? FileManager.default.createDirectory(at: backupFolder, withIntermediateDirectories: true)
        try? data.write(to: backupURL(name), options: .atomic)
    }

    private func manifest() -> [String: Entry] {
        guard let data = try? Data(contentsOf: manifestURL) else { return [:] }
        return (try? JSONDecoder().decode([String: Entry].self, from: data)) ?? [:]
    }

    private func saveManifest(_ m: [String: Entry]) {
        try? FileManager.default.createDirectory(at: manifestURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        if let data = try? StableJSON.encoder().encode(m) { try? data.write(to: manifestURL, options: .atomic) }
    }

    func changes() -> [Change] {
        manifest().compactMap { name, entry in
            guard let now = Self.hash(fileURL(name)) else { return Change(name: name, kind: .deleted) }
            return now == entry.sha256 ? nil : Change(name: name, kind: .modified)
        }
    }

    func snapshot() {
        lock.withLock { _ in
            var m: [String: Entry] = [:]
            for name in tracked {
                guard let data = try? Data(contentsOf: fileURL(name)) else { continue }
                record(name, data, in: &m)
            }
            saveManifest(m)
        }
    }

    func write(_ data: Data, to url: URL) throws {
        try data.write(to: url, options: .atomic)
        guard isTracked(url) else { return }
        lock.withLock { _ in
            var m = manifest()
            record(url.lastPathComponent, data, in: &m)
            saveManifest(m)
        }
    }

    @MainActor
    func whenAnswered(_ body: @escaping @MainActor @Sendable () -> Void) {
        body()
    }

    @discardableResult
    func revert(_ name: String) -> Bool {
        let fm = FileManager.default
        guard fm.fileExists(atPath: backupURL(name).path) else { return false }
        try? fm.removeItem(at: fileURL(name))
        return (try? fm.copyItem(at: backupURL(name), to: fileURL(name))) != nil
    }

    static var hasManifest: Bool { live.hasManifest }
    static func backupURL(_ name: String) -> URL { live.backupURL(name) }
    static func isTracked(_ url: URL) -> Bool { live.isTracked(url) }
    static func changes() -> [Change] { live.changes() }
    static func snapshot() { live.snapshot() }
    static func write(_ data: Data, to url: URL) throws { try live.write(data, to: url) }
    @discardableResult
    static func revert(_ name: String) -> Bool { live.revert(name) }
}
