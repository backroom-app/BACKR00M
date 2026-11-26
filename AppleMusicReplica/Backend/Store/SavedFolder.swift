import Foundation

final class SavedFolder<Value: Codable & Sendable>: Sendable {
    private enum Change {
        case save(Value)
        case remove
    }

    private let directory: URL
    private let format: SavedFileFormat<Value>
    private let pending = Locked<[String: Change]>([:])
    private let clearing = Locked(0)

    init(directory: URL, format: SavedFileFormat<Value> = .json) {
        self.directory = directory
        self.format = format
    }

    func url(_ name: String) -> URL {
        directory.appendingPathComponent(name)
    }

    func value(_ name: String) -> Value? {
        switch pending.withLock({ $0[name] }) {
        case .save(let value): return value
        case .remove: return nil
        case nil: break
        }
        if clearing.current > 0 { return nil }
        guard let data = try? Data(contentsOf: url(name)) else { return nil }
        do {
            return try format.decode(data)
        } catch {
            SavedFiles.log.error("\(name, privacy: .public) is unreadable: \(error.localizedDescription, privacy: .public)")
            #if DEBUG
            TouchLog.log("saved unreadable \(name)")
            #endif
            return nil
        }
    }

    func exists(_ name: String) -> Bool {
        switch pending.withLock({ $0[name] }) {
        case .save: return true
        case .remove: return false
        case nil: return clearing.current == 0 && FileManager.default.fileExists(atPath: url(name).path)
        }
    }

    func save(_ value: Value, as name: String) {
        stage(.save(value), for: name)
    }

    func remove(_ name: String) {
        stage(.remove, for: name)
    }

    func removeAll() {
        pending.withLock { staged in
            for name in staged.keys { staged[name] = .remove }
        }
        clearing.withLock { $0 += 1 }
        let directory = directory
        let clearing = clearing
        Work.io.write {
            try? FileManager.default.removeItem(at: directory)
            clearing.withLock { $0 -= 1 }
        }
    }

    private func stage(_ change: Change, for name: String) {
        pending.withLock { $0[name] = change }
        if Work.io.isCurrent {
            write(name)
        } else {
            Work.io.write { self.write(name) }
        }
    }

    private func write(_ name: String) {
        guard let change = pending.withLock({ $0.removeValue(forKey: name) }) else { return }
        let target = url(name)
        switch change {
        case .remove:
            try? FileManager.default.removeItem(at: target)
        case .save(let value):
            let token = Activity.begin(.saving, "", .text(name))
            defer { Activity.end(token) }
            do {
                let data = try format.encode(value)
                try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
                try data.write(to: target, options: .atomic)
            } catch {
                SavedFiles.log.error("\(target.lastPathComponent, privacy: .public) was not saved: \(error.localizedDescription, privacy: .public)")
                #if DEBUG
                TouchLog.log("saved write failed \(target.lastPathComponent)")
                #endif
            }
        }
    }
}
