import Foundation

extension Work {
    @MainActor
    static func debounce(after quiet: Duration) -> Debounce {
        Debounce(after: quiet) { try await Task.sleep(for: $0) }
    }

    static func retry(
        waits: [Duration],
        isolation: isolated (any Actor)? = #isolation,
        _ body: () async -> Bool
    ) async -> Bool {
        await Retry.run(waits: waits, sleep: { try await Task.sleep(for: $0) }, body)
    }
}
