import Foundation

@MainActor
enum TrackerLinks {
    struct Saved: Codable, Sendable {
        var resolved: [String: String]
        var failed: [String]

        var urls: [String: URL] { resolved.compactMapValues { URL(string: $0) } }
        var failedIDs: Set<String> { Set(failed) }
    }

    private static let links = Store<String, Saved>(StorePolicy(
        name: "TrackerLinks",
        version: 1,
        memoryLimit: 20,
        isFresh: { _, _ in true },
        discardAfter: .infinity
    ))
    private static var touched: Set<String> = []
    private static var adoption: Task<Void, Never>?

    static func saved(for artistID: String) async -> Saved {
        await adopted()
        return await links.restore(artistID) ?? Saved(resolved: [:], failed: [])
    }

    static func keep(resolved: [String: URL], failed: Set<String>, for artistID: String) {
        touched.insert(artistID)
        links.put(Saved(resolved: resolved.mapValues(\.absoluteString), failed: Array(failed)), for: artistID)
    }

    static func forget(_ artistID: String) {
        touched.insert(artistID)
        links.invalidate(artistID)
    }

    private static func adopted() async {
        let running = adoption ?? Task {
            await links.adoptSavedFile("Link Cache.json") { id, _ in !touched.contains(id) }
        }
        adoption = running
        await running.value
    }
}
