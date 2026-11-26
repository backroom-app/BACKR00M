import Foundation
import os

@MainActor
final class AppleStoreLookup {
    static let shared = AppleStoreLookup()

    private static let batchSize = 50
    private nonisolated static let freshFor: TimeInterval = 7 * 24 * 60 * 60

    typealias Ask = @MainActor ([String]) async throws -> [[String: Any]]

    private let items: Store<String, MediaItem?>
    private let ask: Ask

    private struct Absent: Error {}
    private struct Unanswered: Error {}

    private struct Answer {
        var found: [String: MediaItem] = [:]
        var unanswered: Set<String> = []
    }

    @MainActor
    private final class Batch {
        var task: Task<Answer, Never>?
    }

    private convenience init() {
        self.init(items: Store(StorePolicy(
            name: "AppleStoreRows",
            version: 1,
            memoryLimit: 400,
            isFresh: { _, age in age < AppleStoreLookup.freshFor }
        ))) { ids in
            try await ITunesProvider.results(.lookup, ["id": ids.joined(separator: ",")], what: "store ids")
        }
    }

    init(items: Store<String, MediaItem?>, ask: @escaping Ask) {
        self.items = items
        self.ask = ask
    }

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
            do {
                rows[id] = try await items.value(id) { _ in
                    if batch.task == nil { batch.task = Task { await self.fetch(missing) } }
                    let answer = await batch.task?.value ?? Answer()
                    if let found = answer.found[id] { return Optional(found) }
                    throw answer.unanswered.contains(id) ? Unanswered() : Absent()
                }
            } catch is Unanswered {
                rows[id] = items.cached(id).value ?? nil
            } catch {
                continue
            }
        }
        return wanted.compactMap { rows[$0] }
    }

    private func fetch(_ ids: [String]) async -> Answer {
        var answer = Answer()
        for batch in stride(from: 0, to: ids.count, by: Self.batchSize).map({ Array(ids[$0..<min($0 + Self.batchSize, ids.count)]) }) {
            let results: [[String: Any]]
            do {
                results = try await ask(batch)
            } catch {
                os_log(.info, "[AppleLookup] lookup failed for %d id(s): %{public}@", batch.count, error.localizedDescription)
                answer.unanswered.formUnion(batch)
                continue
            }

            for entry in results {
                guard (entry["kind"] as? String) == "song",
                      let item = ITunesProvider.item(from: entry),
                      let storeID = item.appleStoreID else { continue }
                answer.found[storeID] = item
            }
        }
        if answer.found.isEmpty {
            os_log(.info, "[AppleLookup] no rows for %d id(s)", ids.count)
        }
        return answer
    }
}
