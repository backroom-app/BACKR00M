import Foundation
import os

struct SavedFileFormat<Value>: Sendable {
    var encode: @Sendable (Value) throws -> Data
    var decode: @Sendable (Data) throws -> Value
}

enum StableJSON {
    static func encoder() -> JSONEncoder {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        return encoder
    }
}

extension SavedFileFormat where Value: Codable & Sendable {
    static var json: SavedFileFormat<Value> {
        SavedFileFormat(encode: { try StableJSON.encoder().encode($0) },
                        decode: { try JSONDecoder().decode(Value.self, from: $0) })
    }
}

extension SavedFileFormat {
    static func json<Stored: Codable & Sendable>(
        as stored: Stored.Type,
        save: @escaping @Sendable (Value) -> Stored,
        load: @escaping @Sendable (Stored) -> Value
    ) -> SavedFileFormat<Value> {
        let inner = SavedFileFormat<Stored>.json
        return SavedFileFormat(encode: { try inner.encode(save($0)) },
                               decode: { load(try inner.decode($0)) })
    }
}

struct SavedFileUnreadable: Error {}

#if DEBUG
enum SavedMoveLog {
    private static let seen = Locked<Set<String>>([])

    static func log(_ old: String, _ file: String, ok: Bool) {
        let line = "saved moved \(old) -> \(file) \(ok ? "ok" : "empty")"
        guard seen.withLock({ $0.insert(line).inserted }) else { return }
        TouchLog.log(line)
    }
}
#endif

enum SavedFiles {
    static let log = Logger(subsystem: "AppleMusicReplica", category: "SavedFile")
}

final class SavedFile<Value>: @unchecked Sendable {
    let url: URL
    let backupURL: URL
    private let format: SavedFileFormat<Value>
    private let registered: Bool
    private let lock = NSLock()
    private let diskLock = NSLock()
    private var memory: Value?
    private var isLoaded = false
    private var pending: Value?
    private var isQueued = false

    convenience init(_ name: String, format: SavedFileFormat<Value>) {
        self.init(url: DatabaseStore.folder.appendingPathComponent(name),
                  backupURL: AppDataRegistry.backupURL(name), format: format)
    }

    init(url: URL, backupURL: URL, format: SavedFileFormat<Value>) {
        self.url = url
        self.backupURL = backupURL
        self.format = format
        registered = AppDataRegistry.tracked.contains(url.lastPathComponent)
            && url.deletingLastPathComponent().standardizedFileURL.path == DatabaseStore.folder.standardizedFileURL.path
            && backupURL == AppDataRegistry.backupURL(url.lastPathComponent)
    }

    var value: Value? {
        lock.lock(); defer { lock.unlock() }
        return loaded()
    }

    func preload() {
        DispatchQueue.global(qos: .userInitiated).async { _ = self.value }
    }

    func save(_ value: Value) {
        lock.lock()
        isLoaded = true
        memory = value
        let start = stage(value)
        lock.unlock()
        if start { startWrite() }
    }

    @discardableResult
    func update<Result>(default empty: @autoclosure () -> Value, _ body: (inout Value) throws -> Result) rethrows -> Result {
        lock.lock()
        var current = loaded() ?? empty()
        memory = nil
        let result: Result
        do {
            result = try body(&current)
        } catch {
            memory = current
            lock.unlock()
            throw error
        }
        memory = current
        let start = stage(current)
        lock.unlock()
        if start { startWrite() }
        return result
    }

    func flush() { Work.io.flushBlocking() }

    func reload() {
        diskLock.lock(); defer { diskLock.unlock() }
        lock.lock(); defer { lock.unlock() }
        memory = pending
        isLoaded = pending != nil
    }

    func remove() {
        diskLock.lock(); defer { diskLock.unlock() }
        lock.lock(); defer { lock.unlock() }
        pending = nil
        memory = nil
        isLoaded = true
        try? FileManager.default.removeItem(at: url)
    }

    private func loaded() -> Value? {
        if !isLoaded {
            memory = read()
            isLoaded = true
        }
        return memory
    }

    private func read() -> Value? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        do {
            return try format.decode(data)
        } catch {
            let name = url.lastPathComponent
            guard let backup = try? Data(contentsOf: backupURL), let value = try? format.decode(backup) else {
                SavedFiles.log.error("\(name, privacy: .public) is unreadable and has no readable backup: \(error.localizedDescription, privacy: .public)")
                #if DEBUG
                TouchLog.log("saved unreadable \(name)")
                #endif
                return nil
            }
            SavedFiles.log.error("\(name, privacy: .public) is unreadable, loaded the backup copy: \(error.localizedDescription, privacy: .public)")
            #if DEBUG
            TouchLog.log("saved read backup \(name)")
            #endif
            return value
        }
    }

    private func stage(_ value: Value) -> Bool {
        pending = value
        guard !isQueued else { return false }
        isQueued = true
        return true
    }

    private func startWrite() {
        if Work.io.isCurrent {
            writePending()
        } else {
            Work.io.write { self.writePending() }
        }
    }

    private func writePending() {
        #if DEBUG
        let started = CFAbsoluteTimeGetCurrent()
        defer {
            let ms = Int((CFAbsoluteTimeGetCurrent() - started) * 1000)
            if ms >= 50 { TouchLog.log("saved slow \(url.lastPathComponent) \(ms)ms") }
        }
        #endif
        diskLock.lock(); defer { diskLock.unlock() }
        lock.lock()
        let next = pending
        pending = nil
        isQueued = false
        lock.unlock()
        guard let next else { return }
        let token = Activity.begin(.saving, "", .url(url))
        defer { Activity.end(token) }
        do {
            let data = try format.encode(next)
            if registered {
                try AppDataRegistry.write(data, to: url)
            } else {
                let fm = FileManager.default
                try fm.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
                try data.write(to: url, options: .atomic)
                try fm.createDirectory(at: backupURL.deletingLastPathComponent(), withIntermediateDirectories: true)
                try data.write(to: backupURL, options: .atomic)
            }
        } catch {
            SavedFiles.log.error("\(self.url.lastPathComponent, privacy: .public) was not saved: \(error.localizedDescription, privacy: .public)")
            #if DEBUG
            TouchLog.log("saved write failed \(self.url.lastPathComponent)")
            #endif
        }
    }
}
