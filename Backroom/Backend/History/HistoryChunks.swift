import Foundation

@MainActor
final class HistoryChunks<Entry: Codable & Sendable & Equatable> {
    nonisolated let folder: SavedFolder<[String: Entry]>
    private var cached: [String: [String: Entry]] = [:]
    private var pending: [String: [String: Entry?]] = [:]
    private var landing: [String: Task<Void, Never>] = [:]

    init(directory: URL) {
        folder = SavedFolder<[String: Entry]>(directory: directory)
    }

    func peek(_ file: String) -> [String: Entry]? {
        cached[file]
    }

    func load(_ file: String) async -> [String: Entry] {
        if let hit = cached[file] { return hit }
        if let running = landing[file] {
            await running.value
            return cached[file] ?? [:]
        }
        let folder = folder
        let task = Task { [weak self] in
            let read = await folder.loadRead(file)
            self?.land(file, read)
        }
        landing[file] = task
        await task.value
        return cached[file] ?? [:]
    }

    func load(_ files: Set<String>) async {
        let reads = files.filter { cached[$0] == nil }.map { file in
            Task { _ = await self.load(file) }
        }
        for read in reads { await read.value }
    }

    func update(_ file: String, _ changes: [String: Entry?]) {
        guard !changes.isEmpty else { return }
        guard var payload = cached[file] else {
            pending[file, default: [:]].merge(changes) { $1 }
            folder.revise(file) { saved in
                var next = saved ?? [:]
                _ = Self.apply(changes, to: &next)
                return next.isEmpty ? nil : next
            }
            Task { _ = await load(file) }
            return
        }
        guard Self.apply(changes, to: &payload) else { return }
        cached[file] = payload
        persist(file, payload)
    }

    func replace(_ file: String, with payload: [String: Entry]) {
        pending[file] = nil
        cached[file] = payload
        persist(file, payload)
    }

    func remove(_ file: String) {
        replace(file, with: [:])
    }

    private func land(_ file: String, _ read: SavedFolderRead<[String: Entry]>) {
        landing[file] = nil
        guard cached[file] == nil else { return }
        var payload: [String: Entry] = [:]
        switch read {
        case .found(let saved): payload = saved
        case .missing: break
        case .unreadable: folder.setAsideIfUnreadable(file)
        case .unreachable: return
        }
        let changed = Self.apply(pending.removeValue(forKey: file) ?? [:], to: &payload)
        cached[file] = payload
        if changed { persist(file, payload) }
    }

    nonisolated private static func apply(_ changes: [String: Entry?], to payload: inout [String: Entry]) -> Bool {
        var changed = false
        for (key, value) in changes where payload[key] != value {
            payload[key] = value
            changed = true
        }
        return changed
    }

    private func persist(_ file: String, _ payload: [String: Entry]) {
        if payload.isEmpty {
            folder.remove(file)
        } else {
            folder.save(payload, as: file)
        }
    }
}
