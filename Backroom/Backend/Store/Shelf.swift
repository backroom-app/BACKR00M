import Foundation

final class Shelf<Key: Hashable & Sendable, Value: Sendable>: Sendable {
    private struct Held {
        var memory: LRUCache<Key, Value>
        var hits = 0
        var misses = 0
    }

    let name: String
    private let held: Locked<Held>

    init(_ name: String, limit: Int, costLimit: Int? = nil, eviction: LRUCache<Key, Value>.Eviction = .leastRecent) {
        self.name = name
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
        held.withLock { $0.memory.set(value, for: key, cost: cost) }
    }

    func value(_ key: Key, orMake make: () -> Value?) -> Value? {
        if let found = value(key) { return found }
        guard let made = make() else { return nil }
        put(made, for: key)
        return made
    }

    func remove(_ key: Key) {
        held.withLock { $0.memory.removeValue(forKey: key) }
    }

    func removeAll() {
        held.withLock { $0.memory.removeAll() }
    }

    func removeAll(where shouldRemove: (Key, Value) -> Bool) {
        held.withLock { $0.memory.removeAll(where: shouldRemove) }
    }

    var count: Int {
        held.withLock { $0.memory.count }
    }

    private var row: CacheRow {
        held.withLock { CacheRow(name: name, entries: $0.memory.count, hits: $0.hits, misses: $0.misses) }
    }
}
