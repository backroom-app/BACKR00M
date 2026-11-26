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

    func write(_ value: Value, key: Key, savedAt: Date) {
        do {
            let data = try JSONEncoder().encode(Saved(version: version, savedAt: savedAt, value: value))
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            try data.write(to: fileURL(key), options: .atomic)
        } catch {
            SavedFiles.log.error("\(self.directory.lastPathComponent, privacy: .public) cache was not saved: \(error.localizedDescription, privacy: .public)")
            #if DEBUG
            TouchLog.log("cache write failed \(directory.lastPathComponent)")
            #endif
        }
    }

    func remove(_ key: Key) {
        try? FileManager.default.removeItem(at: fileURL(key))
    }

    private func fileURL(_ key: Key) -> URL {
        directory.appendingPathComponent(key.fileName + ".json")
    }
}
