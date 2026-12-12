import Foundation

enum Retry {
    typealias Sleep = @Sendable (Duration) async throws -> Void

    static func run(
        waits: [Duration],
        isolation: isolated (any Actor)? = #isolation,
        sleep: Sleep,
        _ body: () async -> Bool
    ) async -> Bool {
        guard !Task.isCancelled else { return false }
        if await body() { return true }
        for wait in waits {
            do { try await sleep(wait) } catch { return false }
            guard !Task.isCancelled else { return false }
            if await body() { return true }
        }
        return false
    }
}
