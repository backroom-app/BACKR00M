import Foundation
import os

@MainActor
final class AppleStoreLookup {
    static let shared = AppleStoreLookup()

    private static let batchSize = 50
    private nonisolated static let freshFor: TimeInterval = 7 * 24 * 60 * 60

    private let items = Store<String, MediaItem>(StorePolicy(
        name: "AppleStoreRows",
        version: 1,
        memoryLimit: 400,
        isFresh: { _, age in age < AppleStoreLookup.freshFor }
    ))

    private struct Absent: Error {}

    @MainActor
    private final class Batch {
        var task: Task<[String: MediaItem], Never>?
    }

    private init() {}

    func rows(for ids: [String]) async -> [MediaItem] {
        let wanted = ids.filter { !$0.isEmpty }
        let missing = wanted.filter { id in
            if case .fresh = items.cached(id) { return false }
            return !items.isLoading(id)
        }
        let batch = Batch()
        var rows: [String: MediaItem] = [:]
        for id in wanted {
            if case .fresh(let hit) = items.cached(id) { rows[id] = hit; continue }
            rows[id] = try? await items.value(id) { _ in
                if batch.task == nil { batch.task = Task { await self.fetch(missing) } }
                guard let found = await batch.task?.value[id] else { throw Absent() }
                return found
            }
        }
        return wanted.compactMap { rows[$0] }
    }

    private func fetch(_ ids: [String]) async -> [String: MediaItem] {
        var found: [String: MediaItem] = [:]
        for batch in stride(from: 0, to: ids.count, by: Self.batchSize).map({ Array(ids[$0..<min($0 + Self.batchSize, ids.count)]) }) {
            guard let results = try? await ITunesProvider.results(
                .lookup, ["id": batch.joined(separator: ",")], what: "store ids") else { continue }

            for entry in results {
                guard (entry["kind"] as? String) == "song",
                      let item = ITunesProvider.item(from: entry),
                      let storeID = item.appleStoreID else { continue }
                found[storeID] = item
            }
        }
        if found.isEmpty {
            os_log(.info, "[AppleLookup] no rows for %d id(s)", ids.count)
        }
        return found
    }
}
