import Foundation
import os

typealias SavedFolder<Value: Codable & Sendable> = SavedFolderFiles<Value>

enum SavedFolderRead<Value: Sendable>: Sendable {
    case missing
    case found(Value)
    case unreadable
    case unreachable
}

struct SavedFileFormat<Value>: Sendable {
    var encode: @Sendable (Value) throws -> Data
    var decode: @Sendable (Data) throws -> Value
}

extension SavedFileFormat where Value: Codable & Sendable {
    static var json: SavedFileFormat<Value> {
        SavedFileFormat(encode: { try StableJSON.encoder().encode($0) },
                        decode: { try StableJSON.decoder().decode(Value.self, from: $0) })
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
    static let log = Logger(subsystem: "backroom", category: "SavedFile")

    private static let reloadHooks = Locked<[SavedReloadHook]>([])

    static func onReload(of name: String, _ body: @escaping @Sendable () -> Void) {
        let hook = SavedReloadHook(body)
        reloadHooks.withLock { $0.append(hook) }
        AppDataRegistry.live.watch(hook, as: name)
    }

    static func report(_ short: String, _ detail: String) {
        log.error("\(detail, privacy: .private)")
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
        var isDamaged = false
        var isUnreachable = false
    }

    private enum Read {
        case found(Value?)
        case damaged(Value?)
        case unreachable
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
        if registered { registry.watch(self, as: url.lastPathComponent) }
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
                s.isDamaged = false
                s.isUnreachable = false
                try? FileManager.default.removeItem(at: url)
            }
        }
    }

    private func loaded(_ s: inout State) -> Value? {
        guard !s.isLoaded else { return s.memory }
        switch read() {
        case .found(let value):
            s.memory = value
            s.isLoaded = true
            s.isDamaged = false
            s.isUnreachable = false
        case .damaged(let value):
            s.memory = value
            s.isLoaded = true
            s.isDamaged = true
            s.isUnreachable = false
        case .unreachable:
            s.memory = nil
            s.isUnreachable = true
        }
        return s.memory
    }

    private func read() -> Read {
        let name = url.lastPathComponent
        let data: Data
        do {
            data = try Data(contentsOf: url)
        } catch CocoaError.fileReadNoSuchFile {
            return .found(nil)
        } catch {
            SavedFiles.report("saved cannot open \(name)", "\(name) could not be opened: \(error.localizedDescription)")
            return .unreachable
        }
        do {
            return .found(try format.decode(data))
        } catch {
            if let backup = try? Data(contentsOf: backupURL), let value = try? format.decode(backup) {
                SavedFiles.report("saved read backup \(name)", "\(name) is unreadable, loaded the backup copy: \(error.localizedDescription)")
                return .damaged(value)
            }
            SavedFiles.report("saved unreadable \(name)", "\(name) is unreadable and has no readable backup: \(error.localizedDescription)")
            return .damaged(nil)
        }
    }

    private func setDamagedFileAside() -> Bool {
        let fm = FileManager.default
        let aside = url.appendingPathExtension("unreadable")
        do {
            if fm.fileExists(atPath: aside.path) { try fm.removeItem(at: aside) }
            if fm.fileExists(atPath: url.path) { try fm.moveItem(at: url, to: aside) }
            return true
        } catch {
            SavedFiles.report("saved not set aside \(url.lastPathComponent)",
                              "\(url.lastPathComponent) is unreadable and could not be kept aside, so it was not saved: \(error.localizedDescription)")
            return false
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
            let (next, damaged, unreachable) = state.withLock { s -> (Value?, Bool, Bool) in
                let next = s.pending
                s.pending = nil
                s.isQueued = false
                if s.isUnreachable { s.isLoaded = false }
                return (next, s.isDamaged, s.isUnreachable)
            }
            guard let next else { return }
            guard !unreachable else {
                SavedFiles.report("saved skipped \(url.lastPathComponent)",
                                  "\(url.lastPathComponent) was not saved: it could not be opened, so saving would replace it")
                return
            }
            if damaged {
                guard setDamagedFileAside() else { return }
                state.withLock { $0.isDamaged = false }
            }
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

extension SavedFile: AppDataFile {
    func reloadFromDisk() {
        disk.withLock { _ in
            state.withLock { s in
                s.pending = nil
                s.memory = nil
                s.isLoaded = false
            }
        }
    }
}

private final class SavedReloadHook: AppDataFile {
    private let body: @Sendable () -> Void

    init(_ body: @escaping @Sendable () -> Void) {
        self.body = body
    }

    func reloadFromDisk() {
        body()
    }
}
