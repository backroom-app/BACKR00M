import Foundation

protocol StoreKey: Hashable, Sendable {
    var fileName: String { get }
}

extension String: StoreKey {
    var fileName: String { Hashing.sha256Hex(self) }
}

struct StorePolicy<Value>: Sendable {
    var name: String
    var version: Int
    var memoryLimit: Int
    var isFresh: @Sendable (Value, TimeInterval) -> Bool
    var shouldSave: @Sendable (Value) -> Bool = { _ in true }
    var discardAfter: TimeInterval = 30 * 24 * 60 * 60
    var persistence: StorePersistence = .disk
}

enum StoreOrigin: Sendable, Equatable {
    case memory
    case disk
    case loaded
}

enum StorePersistence: Sendable {
    case disk
    case memory
}

enum StoreRestore<Value: Sendable>: Sendable {
    case found(Value)
    case notSaved
    case dropped

    var value: Value? {
        if case .found(let value) = self { return value }
        return nil
    }
}

@MainActor
final class StoreLoad<Value: Sendable> {
    private(set) var current: Value?
    fileprivate var listeners: [UUID: @MainActor (Value) -> Void] = [:]
    fileprivate var fromDisk = false
    fileprivate var failed = false

    func publish(_ value: Value) {
        current = value
        for listener in listeners.values { listener(value) }
    }
}

@MainActor
final class Store<Key: StoreKey, Value: Codable & Sendable> {
    private struct Entry {
        let value: Value
        let stamped: Date
    }

    private struct Running {
        let load: StoreLoad<Value>
        let task: Task<Value, Error>
    }

    private let policy: StorePolicy<Value>
    private var memory: LRUCache<Key, Entry>
    private var loads: [Key: Running] = [:]
    private var asks = NewestByKey<Key>()
    private var notSaved: Set<Key> = []
    private var restores = NewestByKey<Key>()
    private var adoptions: [URL: Task<Void, Never>] = [:]
    private let disk: StoreDisk<Key, Value>
    private var hits = 0
    private var misses = 0
    private var clears = 0

    init(_ policy: StorePolicy<Value>, directory: URL? = nil) {
        self.policy = policy
        memory = LRUCache(limit: policy.memoryLimit)
        let base = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        disk = StoreDisk(directory: directory ?? base.appendingPathComponent(policy.name, isDirectory: true),
                         version: policy.version,
                         discardAfter: policy.discardAfter)
        if policy.persistence == .disk, policy.discardAfter.isFinite {
            let disk = disk
            Work.io.write { disk.prune() }
        }
        CacheBook.add(self) { [unowned self] in
            CacheRow(name: self.policy.name, entries: self.memory.count, hits: self.hits, misses: self.misses)
        }
    }

    func cached(_ key: Key) -> StoreLookup<Value> {
        let found = lookup(key)
        if found.value != nil { hits += 1 }
        return found
    }

    func peek(_ key: Key) -> StoreLookup<Value> {
        lookup(key)
    }

    private func lookup(_ key: Key) -> StoreLookup<Value> {
        if let current = loads[key]?.load.current { return .stale(current) }
        guard let entry = memory.value(for: key) else { return .notReady }
        return isFresh(entry) ? .fresh(entry.value) : .stale(entry.value)
    }

    func isLoading(_ key: Key) -> Bool {
        loads[key] != nil
    }

    func value(_ key: Key,
               subject: String? = nil,
               onUpdate: (@MainActor (Value) -> Void)? = nil,
               load: @escaping @MainActor (StoreLoad<Value>) async throws -> Value) async throws -> Value {
        try await answer(key, subject: subject, onUpdate: onUpdate, load: load).value
    }

    func answer(_ key: Key,
                subject: String? = nil,
                onUpdate: (@MainActor (Value) -> Void)? = nil,
                load: @escaping @MainActor (StoreLoad<Value>) async throws -> Value) async throws -> (value: Value, origin: StoreOrigin) {
        if loads[key] == nil, case .fresh(let hit) = lookup(key) {
            hits += 1
            return (hit, .memory)
        }
        let running = loads[key] ?? start(key, subject, load)
        let token = UUID()
        if let onUpdate {
            running.load.listeners[token] = onUpdate
            if let current = running.load.current { onUpdate(current) }
        }
        defer { running.load.listeners[token] = nil }
        let value = try await running.task.value
        return (value, running.load.fromDisk ? .disk : .loaded)
    }

    @discardableResult
    func restore(_ key: Key) async -> Value? {
        await restoring(key).value
    }

    func restoring(_ key: Key) async -> StoreRestore<Value> {
        let ticket = restores.next(key)
        var read = false
        if policy.persistence == .disk, memory.peek(key) == nil, !notSaved.contains(key) {
            let disk = disk
            let before = clears
            let saved = await Work.io.read({ disk.read(key) })
            read = saved != nil
            if let saved, before == clears, memory.peek(key) == nil {
                memory.set(Entry(value: saved.value, stamped: saved.savedAt), for: key)
            }
        }
        if let value = memory.peek(key)?.value { return .found(value) }
        if !read, policy.persistence == .disk, restores.holds(ticket) { notSaved.insert(key) }
        return read ? .dropped : .notSaved
    }

    func put(_ value: Value, for key: Key) {
        loads[key] = nil
        asks.forget(key)
        keep(value, for: key)
    }

    private func keep(_ value: Value, for key: Key) {
        restores.forget(key)
        notSaved.remove(key)
        let now = Date()
        memory.set(Entry(value: value, stamped: now), for: key)
        guard policy.persistence == .disk, policy.shouldSave(value) else { return }
        let disk = disk
        Work.io.write { disk.write(value, key: key, savedAt: now) }
    }

    func invalidate(_ key: Key) {
        clears += 1
        restores.forget(key)
        notSaved.remove(key)
        loads[key] = nil
        asks.forget(key)
        memory.removeValue(forKey: key)
        guard policy.persistence == .disk else { return }
        let disk = disk
        Work.io.write { disk.remove(key) }
    }

    func invalidateAll() {
        clears += 1
        restores = NewestByKey<Key>()
        notSaved = []
        loads = [:]
        asks = NewestByKey<Key>()
        memory = LRUCache(limit: policy.memoryLimit)
        guard policy.persistence == .disk else { return }
        let disk = disk
        Work.io.write { disk.removeAll() }
    }

    func adopt<Old: Decodable & Sendable>(_ file: URL,
                                          backup: URL,
                                          as _: Old.Type,
                                          entries: @escaping @Sendable (Old) -> [Key: Value]) async {
        let running = adoptions[file] ?? Task { await moveIn(file, backup, entries) }
        adoptions[file] = running
        await running.value
    }

    private func moveIn<Old: Decodable & Sendable>(_ file: URL,
                                                   _ backup: URL,
                                                   _ entries: @escaping @Sendable (Old) -> [Key: Value]) async {
        let found = await Work.io.read { () -> [Key: Value] in
            guard let data = try? Data(contentsOf: file),
                  let old = try? JSONDecoder().decode(Old.self, from: data) else { return [:] }
            return entries(old)
        }
        let now = Date()
        var saving: [Key: Value] = [:]
        for (key, value) in found where memory.peek(key) == nil {
            restores.forget(key)
            notSaved.remove(key)
            memory.set(Entry(value: value, stamped: now), for: key)
            if policy.persistence == .disk, policy.shouldSave(value) { saving[key] = value }
        }
        let disk = disk
        let held = saving
        Work.io.write {
            let failed = held.filter { !disk.write($0.value, key: $0.key, savedAt: now) }
            guard failed.isEmpty else { return }
            try? FileManager.default.removeItem(at: file)
            try? FileManager.default.removeItem(at: backup)
        }
    }

    private func isFresh(_ entry: Entry) -> Bool {
        policy.isFresh(entry.value, Date().timeIntervalSince(entry.stamped))
    }

    private func start(_ key: Key,
                       _ subject: String?,
                       _ loader: @escaping @MainActor (StoreLoad<Value>) async throws -> Value) -> Running {
        let run = StoreLoad<Value>()
        let ticket = asks.next(key)
        let shown = subject ?? (key as? String) ?? String(describing: key)
        let token = Activity.begin(.cache, policy.name, .text(shown))
        let task = Task {
            defer {
                Activity.end(token, detail: run.failed ? "No result" : run.fromDisk ? "From disk" : nil)
                if asks.holds(ticket) {
                    loads[key] = nil
                    asks.forget(key)
                }
            }
            do {
                return try await fill(key, run, ticket, loader)
            } catch {
                run.failed = true
                throw error
            }
        }
        let running = Running(load: run, task: task)
        loads[key] = running
        return running
    }

    private func fill(_ key: Key,
                      _ run: StoreLoad<Value>,
                      _ ticket: NewestByKey<Key>.Ticket,
                      _ loader: @MainActor (StoreLoad<Value>) async throws -> Value) async throws -> Value {
        let disk = disk
        if policy.persistence == .disk, memory.peek(key) == nil, let saved = await Work.io.read({ disk.read(key) }),
           asks.holds(ticket), memory.peek(key) == nil {
            memory.set(Entry(value: saved.value, stamped: saved.savedAt), for: key)
        }
        if let entry = memory.value(for: key) {
            if isFresh(entry) {
                run.fromDisk = true
                hits += 1
                return entry.value
            }
            run.publish(entry.value)
        }
        misses += 1
        let hadOlder = run.current != nil
        let value: Value
        do {
            value = try await loader(run)
        } catch {
            guard hadOlder, !(error is StoreGone), asks.holds(ticket), let shown = run.current else { throw error }
            run.failed = true
            return shown
        }
        guard asks.holds(ticket) else { return memory.peek(key)?.value ?? value }
        keep(value, for: key)
        return value
    }
}

struct StoreGone: Error {}


final class Shelf<Key: Hashable & Sendable, Value: Sendable>: Sendable {
    private struct Held {
        var memory: LRUCache<Key, Value>
        var hits = 0
        var misses = 0
    }

    let name: String
    private let held: Locked<Held>
    private let dropped: (@Sendable (Key) -> Void)?

    init(_ name: String,
         limit: Int,
         costLimit: Int? = nil,
         eviction: LRUCache<Key, Value>.Eviction = .leastRecent,
         dropped: (@Sendable (Key) -> Void)? = nil) {
        self.name = name
        self.dropped = dropped
        held = Locked(Held(memory: LRUCache(limit: limit, costLimit: costLimit, eviction: eviction)))
        Task { @MainActor [weak self] in
            guard let self else { return }
            CacheBook.add(self) { [weak self] in
                self?.row ?? CacheRow(name: name, entries: 0, hits: 0, misses: 0)
            }
        }
    }

    func value(_ key: Key) -> Value? {
        held.withLock { held in
            let found = held.memory.value(for: key)
            if found == nil { held.misses += 1 } else { held.hits += 1 }
            return found
        }
    }

    func peek(_ key: Key) -> Value? {
        held.withLock { $0.memory.peek(key) }
    }

    func put(_ value: Value, for key: Key, cost: Int = 0) {
        tell(held.withLock { $0.memory.set(value, for: key, cost: cost) })
    }

    func update(_ key: Key, cost: Int = 0, _ change: (Value?) -> Value) {
        tell(held.withLock { $0.memory.set(change($0.memory.peek(key)), for: key, cost: cost) })
    }

    func value(_ key: Key, orMake make: () -> Value?) -> Value? {
        if let found = value(key) { return found }
        guard let made = make() else { return nil }
        put(made, for: key)
        return made
    }

    func remove(_ key: Key) {
        let left = held.withLock { $0.memory.removeValue(forKey: key) }
        if left { tell([key]) }
    }

    func removeAll() {
        tell(held.withLock { held in
            let gone = dropped == nil ? [] : held.memory.keys
            held.memory.removeAll()
            return gone
        })
    }

    func removeAll(where shouldRemove: (Key, Value) -> Bool) {
        tell(held.withLock { $0.memory.removeAll(where: shouldRemove) })
    }

    var count: Int {
        held.withLock { $0.memory.count }
    }

    private func tell(_ gone: [Key]) {
        guard let dropped else { return }
        for key in gone { dropped(key) }
    }

    private var row: CacheRow {
        held.withLock { CacheRow(name: name, entries: $0.memory.count, hits: $0.hits, misses: $0.misses) }
    }
}
