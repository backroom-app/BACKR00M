import Foundation

@MainActor
final class SavedMatches<Match: Codable & Sendable> {
    private let store: Store<String, Match>
    private let same: (Match, Match) -> Bool
    private var doubted: Set<String> = []

    init(_ store: Store<String, Match>, same: @escaping (Match, Match) -> Bool) {
        self.store = store
        self.same = same
    }

    func doubt(_ key: String) {
        doubted.insert(key)
    }

    func play<Output>(_ key: String,
                      search: @escaping @MainActor () async throws -> Match,
                      use: @MainActor (Match) async throws -> Output) async throws -> Output {
        var searched = false
        let match = try await store.value(key) { _ in
            searched = true
            return try await search()
        }
        if doubted.remove(key) != nil, !searched, let other = try await replacement(for: match, search) {
            return try await adopt(other, for: key, use)
        }
        do {
            return try await use(match)
        } catch where !searched && !error.isCancellation {
            guard let other = try await replacement(for: match, search) else { throw error }
            return try await adopt(other, for: key, use)
        }
    }

    private func replacement(for match: Match,
                             _ search: @MainActor () async throws -> Match) async throws -> Match? {
        let other = try? await search()
        try Task.checkCancellation()
        guard let other, !same(other, match) else { return nil }
        return other
    }

    private func adopt<Output>(_ match: Match, for key: String,
                               _ use: @MainActor (Match) async throws -> Output) async throws -> Output {
        let output = try await use(match)
        store.put(match, for: key)
        return output
    }
}
