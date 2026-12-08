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

    private struct Unanswered: Error {}

    private struct Answer {
        var found: [String: MediaItem] = [:]
        var unanswered: Set<String> = []
    }

    @MainActor
    private final class Asking {
        var tasks: [String: Task<Answer, Never>] = [:]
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
        let asking = Asking()
        var rows: [String: MediaItem] = [:]
        for id in wanted {
            if case .fresh(let hit) = items.cached(id) { rows[id] = hit; continue }
            do {
                rows[id] = try await items.value(id) { _ in
                    let answer = await self.asked(id, with: wanted, asking)
                    if answer.unanswered.contains(id) { throw Unanswered() }
                    return answer.found[id]
                }
            } catch is Unanswered {
                rows[id] = items.cached(id).value ?? nil
            } catch {
                continue
            }
        }
        return wanted.compactMap { rows[$0] }
    }

    private func asked(_ id: String, with wanted: [String], _ asking: Asking) async -> Answer {
        if let running = asking.tasks[id] { return await running.value }
        let ids = [id] + wanted.filter { other in
            if other == id || asking.tasks[other] != nil || items.isLoading(other) { return false }
            if case .fresh = items.peek(other) { return false }
            return true
        }
        let task = Task { await self.fetch(ids) }
        for each in ids { asking.tasks[each] = task }
        let answer = await task.value
        for other in ids where other != id {
            if let item = answer.found[other] { items.put(item, for: other) }
        }
        return answer
    }

    private func fetch(_ ids: [String]) async -> Answer {
        var answer = Answer()
        for batch in stride(from: 0, to: ids.count, by: Self.batchSize).map({ Array(ids[$0..<min($0 + Self.batchSize, ids.count)]) }) {
            let results: [[String: Any]]
            do {
                results = try await ask(batch)
            } catch {
                os_log(.info, "[AppleLookup] lookup failed for %d id(s): %{public}@ %{private}@", batch.count, SafeLog.error(error), error.localizedDescription)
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
