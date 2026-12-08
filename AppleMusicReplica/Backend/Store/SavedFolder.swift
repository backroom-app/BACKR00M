import Foundation

final class SavedFolder<Value: Codable & Sendable>: Sendable {
    private enum Change {
        case save(Value)
        case remove
    }

    private struct Staged {
        let change: Change
        let ticket: Int
    }

    private struct State {
        var pending: [String: Staged] = [:]
        var clearing = 0
        var tickets = 0
    }

    private let directory: URL
    private let format: SavedFileFormat<Value>
    private let state = Locked(State())

    init(directory: URL, format: SavedFileFormat<Value> = .json) {
        self.directory = directory
        self.format = format
    }

    func url(_ name: String) -> URL {
        directory.appendingPathComponent(name)
    }

    func value(_ name: String) -> Value? {
        let (staged, clearing) = state.withLock { ($0.pending[name]?.change, $0.clearing) }
        switch staged {
        case .save(let value): return value
        case .remove: return nil
        case nil: break
        }
        if clearing > 0 { return nil }
        guard let data = try? Data(contentsOf: url(name)) else { return nil }
        do {
            return try format.decode(data)
        } catch {
            SavedFiles.report("saved unreadable \(name)", "\(name) is unreadable: \(error.localizedDescription)")
            return nil
        }
    }

    func load(_ name: String) async -> Value? {
        await Work.background(.userInitiated) { self.value(name) }
    }

    func exists(_ name: String) -> Bool {
        let (staged, clearing) = state.withLock { ($0.pending[name]?.change, $0.clearing) }
        switch staged {
        case .save: return true
        case .remove: return false
        case nil: return clearing == 0 && FileManager.default.fileExists(atPath: url(name).path)
        }
    }

    func save(_ value: Value, as name: String) {
        stage(.save(value), for: name)
    }

    func remove(_ name: String) {
        stage(.remove, for: name)
    }

    func removeAll() {
        state.withLock { state in
            for (name, staged) in state.pending { state.pending[name] = Staged(change: .remove, ticket: staged.ticket) }
            state.clearing += 1
        }
        let directory = directory
        let state = state
        Work.io.write {
            try? FileManager.default.removeItem(at: directory)
            state.withLock { $0.clearing -= 1 }
        }
    }

    private func stage(_ change: Change, for name: String) {
        let (ticket, clearing) = state.withLock { state in
            state.tickets += 1
            state.pending[name] = Staged(change: change, ticket: state.tickets)
            return (state.tickets, state.clearing)
        }
        if Work.io.isCurrent && clearing == 0 {
            write(name, ticket)
        } else {
            Work.io.write { self.write(name, ticket) }
        }
    }

    private func write(_ name: String, _ ticket: Int) {
        guard let staged = state.withLock({ $0.pending[name] }), staged.ticket == ticket else { return }
        defer {
            state.withLock { if $0.pending[name]?.ticket == ticket { $0.pending[name] = nil } }
        }
        let target = url(name)
        switch staged.change {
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
                SavedFiles.report("saved write failed \(target.lastPathComponent)", "\(target.lastPathComponent) was not saved: \(error.localizedDescription)")
            }
        }
    }
}
