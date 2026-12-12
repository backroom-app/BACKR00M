import Foundation

final class Locked<Value>: @unchecked Sendable {
    private let lock = NSLock()
    private var value: Value

    init(_ value: Value) { self.value = value }

    func withLock<Result>(_ body: (inout Value) throws -> Result) rethrows -> Result {
        lock.lock()
        defer { lock.unlock() }
        return try body(&value)
    }

    var current: Value { withLock { $0 } }
    func set(_ newValue: Value) { withLock { $0 = newValue } }
}

let hashes = Locked(0)

enum Hashing {
    static func sha256Hex(_ data: Data) -> String {
        hashes.withLock { $0 += 1 }
        return digest(data).hex
    }

    static func digest(_ data: Data) -> [UInt8] {
        var h: UInt64 = 0xcbf2_9ce4_8422_2325
        for byte in data {
            h ^= UInt64(byte)
            h = h &* 0x0000_0100_0000_01b3
        }
        let count = UInt64(data.count)
        return (0..<8).map { UInt8(truncatingIfNeeded: h >> ($0 * 8)) } + (0..<8).map { UInt8(truncatingIfNeeded: count >> ($0 * 8)) }
    }
}

enum SavedFiles {
    static func report(_ short: String, _ detail: String) {}
}

enum FavoritesFile {
    static let name = "Favorites.json"
}

enum DatabaseStore {
    static var folder: URL { FileManager.default.temporaryDirectory }
}
