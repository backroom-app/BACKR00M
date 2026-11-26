struct LRUCache<Key: Hashable, Value> {
    private var values: [Key: Value] = [:]
    /// Oldest first. Only ever holds keys present in `values`.
    private var order: [Key] = []
    private let limit: Int

    init(limit: Int) {
        self.limit = max(1, limit)
    }

    var count: Int { values.count }

    mutating func value(for key: Key) -> Value? {
        guard let value = values[key] else { return nil }
        touch(key)
        return value
    }

    func peek(_ key: Key) -> Value? {
        values[key]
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

    private mutating func touch(_ key: Key) {
        order.removeAll { $0 == key }
        order.append(key)
    }
}
