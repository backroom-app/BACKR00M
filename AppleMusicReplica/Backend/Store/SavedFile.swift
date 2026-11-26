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

    static func report(_ short: String, _ detail: String) {
        log.error("\(detail, privacy: .public)")
        #if DEBUG
        TouchLog.log(short)
        #endif
    }
}

final class SavedFile<Value>: Sendable {
    private struct State {
        var memory: Value?
        var isLoaded = false
        var pending: Value?
        var isQueued = false
    }

    let url: URL
    let backupURL: URL
    private let format: SavedFileFormat<Value>
    private let registry: AppDataRegistry?
    private let state = Locked(State())
    private let disk = Locked(())

    convenience init(_ name: String, format: SavedFileFormat<Value>) {
        self.init(url: DatabaseStore.folder.appendingPathComponent(name),
                  backupURL: AppDataRegistry.backupURL(name), format: format)
    }

    init(url: URL, backupURL: URL, format: SavedFileFormat<Value>, registry: AppDataRegistry = .live) {
        self.url = url
        self.backupURL = backupURL
        self.format = format
        let registered = registry.isTracked(url) && backupURL == registry.backupURL(url.lastPathComponent)
        self.registry = registered ? registry : nil
    }

    var value: Value? {
        state.withLock { loaded(&$0) }
    }

    func save(_ value: Value) {
        let start = state.withLock { s in
            s.isLoaded = true
            s.memory = value
            return Self.stage(value, in: &s)
        }
        if start { startWrite() }
    }

    func update(default empty: @autoclosure () -> Value, _ body: (inout Value) -> Void) {
        let start = state.withLock { s in
            var current = loaded(&s) ?? empty()
            s.memory = nil
            body(&current)
            s.memory = current
            return Self.stage(current, in: &s)
        }
        if start { startWrite() }
    }

    func reload() {
        disk.withLock { _ in
            state.withLock { s in
                s.memory = s.pending
                s.isLoaded = s.pending != nil
            }
        }
    }

    func remove() {
        disk.withLock { _ in
            state.withLock { s in
                s.pending = nil
                s.memory = nil
                s.isLoaded = true
                try? FileManager.default.removeItem(at: url)
            }
        }
    }

    private func loaded(_ s: inout State) -> Value? {
        if !s.isLoaded {
            s.memory = read()
            s.isLoaded = true
        }
        return s.memory
    }

    private func read() -> Value? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        do {
            return try format.decode(data)
        } catch {
            let name = url.lastPathComponent
            if let backup = try? Data(contentsOf: backupURL), let value = try? format.decode(backup) {
                SavedFiles.report("saved read backup \(name)", "\(name) is unreadable, loaded the backup copy: \(error.localizedDescription)")
                return value
            }
            SavedFiles.report("saved unreadable \(name)", "\(name) is unreadable and has no readable backup: \(error.localizedDescription)")
            return nil
        }
    }

    private static func stage(_ value: Value, in s: inout State) -> Bool {
        s.pending = value
        guard !s.isQueued else { return false }
        s.isQueued = true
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
        disk.withLock { _ in
            let next = state.withLock { s -> Value? in
                let next = s.pending
                s.pending = nil
                s.isQueued = false
                return next
            }
            guard let next else { return }
            let token = Activity.begin(.saving, "", .url(url))
            defer { Activity.end(token) }
            do {
                let data = try format.encode(next)
                if let registry {
                    try registry.write(data, to: url)
                } else {
                    let fm = FileManager.default
                    try fm.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
                    try data.write(to: url, options: .atomic)
                    try fm.createDirectory(at: backupURL.deletingLastPathComponent(), withIntermediateDirectories: true)
                    try data.write(to: backupURL, options: .atomic)
                }
            } catch {
                SavedFiles.report("saved write failed \(url.lastPathComponent)", "\(url.lastPathComponent) was not saved: \(error.localizedDescription)")
            }
        }
    }
}
