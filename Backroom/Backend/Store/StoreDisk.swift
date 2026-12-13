import Foundation

final class StoreDisk<Key: StoreKey, Value: Codable & Sendable>: Sendable {
    private struct Saved: Codable {
        let version: Int
        let savedAt: Date
        let value: Value
    }

    private let directory: URL
    private let version: Int
    private let discardAfter: TimeInterval

    init(directory: URL, version: Int, discardAfter: TimeInterval) {
        self.directory = directory
        self.version = version
        self.discardAfter = discardAfter
    }

    func read(_ key: Key) -> (value: Value, savedAt: Date)? {
        let url = fileURL(key)
        guard let data = try? Data(contentsOf: url) else { return nil }
        guard let saved = try? JSONDecoder().decode(Saved.self, from: data),
              saved.version == version,
              Date().timeIntervalSince(saved.savedAt) < discardAfter else {
            try? FileManager.default.removeItem(at: url)
            return nil
        }
        return (saved.value, saved.savedAt)
    }

    @discardableResult
    func write(_ value: Value, key: Key, savedAt: Date) -> Bool {
        do {
            let data = try JSONEncoder().encode(Saved(version: version, savedAt: savedAt, value: value))
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            try data.write(to: fileURL(key), options: .atomic)
            return true
        } catch {
            SavedFiles.report("cache write failed \(directory.lastPathComponent)", "\(directory.lastPathComponent) cache was not saved: \(error.localizedDescription)")
            return false
        }
    }

    func prune() {
        let files = FileManager.default
        guard let names = try? files.contentsOfDirectory(at: directory, includingPropertiesForKeys: [.contentModificationDateKey])
        else { return }
        for url in names where url.pathExtension == "json" {
            guard let modified = try? url.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate,
                  Date().timeIntervalSince(modified) >= discardAfter else { continue }
            try? files.removeItem(at: url)
        }
    }

    func remove(_ key: Key) {
        try? FileManager.default.removeItem(at: fileURL(key))
    }

    func removeAll() {
        let files = FileManager.default
        guard let names = try? files.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil) else { return }
        for url in names where url.pathExtension == "json" {
            try? files.removeItem(at: url)
        }
    }

    private func fileURL(_ key: Key) -> URL {
        directory.appendingPathComponent(key.fileName + ".json")
    }
}
