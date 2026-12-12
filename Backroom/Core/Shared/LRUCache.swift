struct LRUCache<Key: Hashable, Value> {
    enum Eviction: Sendable {
        case leastRecent
        case oldestAdded
        case everything
    }

    private typealias Entry = LRUEntry<Value>

    private var entries: [Key: Entry] = [:]
    private var clock: UInt64 = 0
    private let limit: Int
    private let costLimit: Int?
    private let eviction: Eviction
    private(set) var totalCost = 0

    init(limit: Int, costLimit: Int? = nil, eviction: Eviction = .leastRecent) {
        self.limit = max(1, limit)
        self.costLimit = costLimit.map { max(1, $0) }
        self.eviction = eviction
    }

    var count: Int { entries.count }

    var keys: [Key] { Array(entries.keys) }

    mutating func value(for key: Key) -> Value? {
        guard let index = entries.index(forKey: key) else { return nil }
        clock += 1
        entries.values[index].used = clock
        return entries.values[index].value
    }

    func peek(_ key: Key) -> Value? {
        entries[key]?.value
    }

    mutating func set(_ value: Value, for key: Key, cost: Int = 0) {
        clock += 1
        let cost = max(0, cost)
        let added = entries[key]?.added ?? clock
        totalCost += cost - (entries[key]?.cost ?? 0)
        entries[key] = Entry(value: value, used: clock, added: added, cost: cost)
        trim(keeping: key)
    }

    mutating func removeValue(forKey key: Key) {
        guard let gone = entries.removeValue(forKey: key) else { return }
        totalCost -= gone.cost
    }

    mutating func removeAll() {
        entries = [:]
        totalCost = 0
    }

    mutating func removeAll(where shouldRemove: (Key, Value) -> Bool) {
        for (key, entry) in entries where shouldRemove(key, entry.value) {
            removeValue(forKey: key)
        }
    }

    private var isOver: Bool {
        entries.count > limit || costLimit.map { totalCost > $0 } == true
    }

    private mutating func trim(keeping newest: Key) {
        guard isOver else { return }
        if eviction == .everything {
            let kept = entries[newest]
            removeAll()
            if let kept, costLimit.map({ kept.cost <= $0 }) != false {
                entries[newest] = kept
                totalCost = kept.cost
            }
            return
        }
        while isOver, entries.count > 1 {
            let order: (Entry) -> UInt64 = eviction == .leastRecent ? { $0.used } : { $0.added }
            guard let victim = entries.lazy.filter({ $0.key != newest }).min(by: { order($0.value) < order($1.value) })?.key
            else { break }
            removeValue(forKey: victim)
        }
        if isOver { removeValue(forKey: newest) }
    }
}

extension LRUCache: Sendable where Key: Sendable, Value: Sendable {}

private struct LRUEntry<Value> {
    var value: Value
    var used: UInt64
    let added: UInt64
    let cost: Int
}

extension LRUEntry: Sendable where Value: Sendable {}
