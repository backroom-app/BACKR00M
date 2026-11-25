import Foundation

enum Work {
    static func background<T: Sendable>(
        _ priority: TaskPriority = .userInitiated,
        _ body: @escaping @Sendable () async -> T
    ) async -> T {
        await Task.detached(priority: priority) { await body() }.value
    }

    static func background<T: Sendable>(
        _ priority: TaskPriority = .userInitiated,
        _ body: @escaping @Sendable () async throws -> T
    ) async throws -> T {
        try await Task.detached(priority: priority) { try await body() }.value
    }

    static func later(
        _ priority: TaskPriority = .utility,
        _ body: @escaping @Sendable () async -> Void
    ) {
        Task.detached(priority: priority) { await body() }
    }
}
