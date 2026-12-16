import Foundation

@MainActor
final class Debounce {
    typealias Sleep = @Sendable (Duration) async throws -> Void

    private let quiet: Duration
    private let sleep: Sleep
    private var pending: Task<Void, Never>?
    private var turn: UInt64 = 0

    init(after quiet: Duration, sleep: @escaping Sleep) {
        self.quiet = quiet
        self.sleep = sleep
    }

    func call(_ body: @escaping @MainActor () async -> Void) {
        pending?.cancel()
        turn &+= 1
        let mine = turn
        let quiet = quiet
        let sleep = sleep
        pending = Task { @MainActor [weak self] in
            do { try await sleep(quiet) } catch { return }
            guard !Task.isCancelled, self?.turn == mine else { return }
            await body()
            if self?.turn == mine { self?.pending = nil }
        }
    }

    func cancel() {
        pending?.cancel()
        pending = nil
        turn &+= 1
    }
}
