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

    static func saved(for artistID: String) async -> Saved {
        await adopted()
        return await links.restore(artistID) ?? Saved(resolved: [:], failed: [])
    }

    static func keep(resolved: [String: URL], failed: Set<String>, for artistID: String) async {
        await adopted()
        links.put(Saved(resolved: resolved.mapValues(\.absoluteString), failed: Array(failed)), for: artistID)
    }

    static func forget(_ artistID: String) async {
        await adopted()
        links.invalidate(artistID)
    }

    private static func adopted() async {
        await links.adoptSavedFile("Link Cache.json", as: [String: Saved].self) { $0 }
    }
}
