import Foundation

protocol StoreKey: Hashable, Sendable {
    var fileName: String { get }
}

extension String: StoreKey {
    var fileName: String { String(map { $0.isLetter || $0.isNumber ? $0 : "_" }) }
}

struct StorePolicy<Value>: Sendable {
    var name: String
    var version: Int
    var memoryLimit: Int
    var isFresh: @Sendable (Value, TimeInterval) -> Bool
    var shouldSave: @Sendable (Value) -> Bool = { _ in true }
    var discardAfter: TimeInterval = 30 * 24 * 60 * 60
}

enum StoreLookup<Value> {
    case fresh(Value)
    case stale(Value)
    case notReady

    var value: Value? {
        switch self {
        case .fresh(let value), .stale(let value): value
        case .notReady: nil
        }
    }
}

@MainActor
final class StoreLoad<Value: Sendable> {
    private(set) var current: Value?
    fileprivate var listeners: [UUID: @MainActor (Value) -> Void] = [:]
    fileprivate var task: Task<Value, Error>?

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

    let policy: StorePolicy<Value>
    private var memory: LRUCache<Key, Entry>
    private var loads: [Key: StoreLoad<Value>] = [:]
    private let disk: StoreDisk<Key, Value>
    private var lastWrite: Task<Void, Never>?

    init(_ policy: StorePolicy<Value>, directory: URL? = nil) {
        self.policy = policy
        memory = LRUCache(limit: policy.memoryLimit)
        let base = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        disk = StoreDisk(directory: directory ?? base.appendingPathComponent(policy.name, isDirectory: true),
                         version: policy.version,
                         discardAfter: policy.discardAfter)
    }

    func cached(_ key: Key) -> StoreLookup<Value> {
        if let current = loads[key]?.current { return .stale(current) }
        guard let entry = memory.value(for: key) else { return .notReady }
        return isFresh(entry) ? .fresh(entry.value) : .stale(entry.value)
    }

    func isLoading(_ key: Key) -> Bool {
        loads[key] != nil
    }

    func value(_ key: Key,
               onUpdate: (@MainActor (Value) -> Void)? = nil,
               load: @escaping @MainActor (StoreLoad<Value>) async throws -> Value) async throws -> Value {
        if loads[key] == nil, case .fresh(let hit) = cached(key) { return hit }
        let running = loads[key] ?? start(key, load)
        let token = UUID()
        if let onUpdate {
            running.listeners[token] = onUpdate
            if let current = running.current { onUpdate(current) }
        }
        defer { running.listeners[token] = nil }
        guard let task = running.task else { throw CancellationError() }
        return try await task.value
    }

    func put(_ value: Value, for key: Key) {
        let now = Date()
        memory.set(Entry(value: value, stamped: now), for: key)
        guard policy.shouldSave(value) else { return }
        let disk = disk
        enqueueWrite { await disk.write(value, key: key, savedAt: now) }
    }

    func invalidate(_ key: Key) {
        memory.removeValue(forKey: key)
        let disk = disk
        enqueueWrite { await disk.remove(key) }
    }

    func flush() async {
        await lastWrite?.value
    }

    private func enqueueWrite(_ work: @escaping @Sendable () async -> Void) {
        let previous = lastWrite
        lastWrite = Task.detached(priority: .utility) {
            await previous?.value
            await work()
        }
    }

    private func isFresh(_ entry: Entry) -> Bool {
        policy.isFresh(entry.value, Date().timeIntervalSince(entry.stamped))
    }

    private func start(_ key: Key, _ loader: @escaping @MainActor (StoreLoad<Value>) async throws -> Value) -> StoreLoad<Value> {
        let run = StoreLoad<Value>()
        loads[key] = run
        run.task = Task { [weak self] in
            defer { if self?.loads[key] === run { self?.loads[key] = nil } }
            guard let self else { throw CancellationError() }
            return try await fill(key, run, loader)
        }
        return run
    }

    private func fill(_ key: Key,
                      _ run: StoreLoad<Value>,
                      _ loader: @MainActor (StoreLoad<Value>) async throws -> Value) async throws -> Value {
        if memory.peek(key) == nil, let saved = await disk.read(key), memory.peek(key) == nil {
            memory.set(Entry(value: saved.value, stamped: saved.savedAt), for: key)
        }
        if let entry = memory.value(for: key) {
            if isFresh(entry) { return entry.value }
            run.publish(entry.value)
        }
        let value = try await loader(run)
        put(value, for: key)
        return value
    }
}
