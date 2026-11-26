import Foundation

struct LRUCache<Key: Hashable, Value> {
    private var values: [Key: Value] = [:]
    /// Oldest first. Only ever holds keys present in `values`.
    private var order: [Key] = []
    let limit: Int

    init(limit: Int) {
        self.limit = max(1, limit)
    }

    var count: Int { values.count }
    var isEmpty: Bool { values.isEmpty }

    mutating func value(for key: Key) -> Value? {
        guard let value = values[key] else { return nil }
        touch(key)
        return value
    }

    func peek(_ key: Key) -> Value? {
        values[key]
    }

    func contains(_ key: Key) -> Bool {
        values.index(forKey: key) != nil
    }

    mutating func set(_ value: Value, for key: Key) {
        if values[key] == nil {
            order.append(key)
            while order.count > limit, let oldest = order.first {
                order.removeFirst()
                values.removeValue(forKey: oldest)
            }
        } else {
            touch(key)
        }
        values[key] = value
    }

    mutating func removeValue(forKey key: Key) {
        values.removeValue(forKey: key)
        order.removeAll { $0 == key }
    }

    mutating func removeAll() {
        values.removeAll()
        order.removeAll()
    }

    private mutating func touch(_ key: Key) {
        order.removeAll { $0 == key }
        order.append(key)
    }
}
