import Foundation

enum TuneShelves {
    static let keepFor: TimeInterval = 2 * 60 * 60
    static let pages = Store<String, [String]>(StorePolicy(
        name: "TunePages",
        version: 1,
        memoryLimit: 40,
        isFresh: { _, age in age < TuneShelves.keepFor }
    ))
    static let covers = Shelf<String, Data>("TuneCovers", limit: 8, eviction: .oldestAdded)
    static var misses = CacheMisses.flat(60, after: 1)

    static func page(_ id: String) async throws -> [String] {
        try await pages.value(id) { _ in [] }
    }
}
