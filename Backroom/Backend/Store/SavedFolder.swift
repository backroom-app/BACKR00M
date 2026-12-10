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

    enum Read: Sendable {
        case missing
        case found(Value)
        case unreadable
        case unreachable
    }

    func value(_ name: String) -> Value? {
        if case .found(let value) = read(name) { return value }
        return nil
    }

    func read(_ name: String) -> Read {
        let (staged, clearing) = state.withLock { ($0.pending[name]?.change, $0.clearing) }
        switch staged {
        case .save(let value): return .found(value)
        case .remove: return .missing
        case nil: break
        }
        if clearing > 0 { return .missing }
        let target = url(name)
        let data: Data
        do {
            data = try Data(contentsOf: target)
        } catch {
            guard FileManager.default.fileExists(atPath: target.path) else { return .missing }
            SavedFiles.report("saved cannot open \(name)", "\(name) could not be opened: \(error.localizedDescription)")
            return .unreachable
        }
        do {
            return .found(try format.decode(data))
        } catch {
            SavedFiles.report("saved unreadable \(name)", "\(name) is unreadable: \(error.localizedDescription)")
            return .unreadable
        }
    }

    func load(_ name: String) async -> Value? {
        await Work.background(.userInitiated) { self.value(name) }
    }

    func loadRead(_ name: String) async -> Read {
        await Work.background(.userInitiated) { self.read(name) }
    }

    func revise(_ name: String, _ change: @escaping @Sendable (Value?) -> Value?) {
        onDiskLane {
            let current: Value?
            switch self.read(name) {
            case .found(let value): current = value
            case .missing: current = nil
            case .unreadable:
                guard self.setAside(name) else { return }
                current = nil
            case .unreachable:
                SavedFiles.report("saved skipped \(name)", "\(name) was not saved: it could not be opened, so saving would replace it")
                return
            }
            self.stage(change(current).map(Change.save) ?? .remove, for: name)
        }
    }

    func setAsideIfUnreadable(_ name: String) {
        onDiskLane {
            if case .unreadable = self.read(name) { _ = self.setAside(name) }
        }
    }

    private func onDiskLane(_ body: @escaping @Sendable () -> Void) {
        if Work.io.isCurrent { body() } else { Work.io.write(body) }
    }

    private func setAside(_ name: String) -> Bool {
        let fm = FileManager.default
        let aside = fm.unusedURL(for: directory.appendingPathComponent("\(name).unreadable"))
        do {
            try fm.moveItem(at: url(name), to: aside)
            SavedFiles.report("saved set aside \(name)", "\(name) is unreadable and was kept as \(aside.lastPathComponent)")
            return true
        } catch {
            SavedFiles.report("saved not set aside \(name)",
                              "\(name) is unreadable and could not be kept aside, so it was not saved: \(error.localizedDescription)")
            return false
        }
    }

    func names() -> [String] {
        let (staged, clearing) = state.withLock { state in
            (state.pending.mapValues { staged -> Bool in
                if case .save = staged.change { return true }
                return false
            }, state.clearing)
        }
        var found: Set<String> = []
        if clearing == 0 {
            found = Set((try? FileManager.default.contentsOfDirectory(atPath: directory.path)) ?? [])
        }
        for (name, saved) in staged {
            if saved { found.insert(name) } else { found.remove(name) }
        }
        return found.sorted()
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
