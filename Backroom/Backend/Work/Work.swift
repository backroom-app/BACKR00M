import Dispatch
import Foundation

typealias Newest = NewestAnswer
typealias NewestByKey<Key: Hashable & Sendable> = NewestAnswerByKey<Key>

enum Work {
    static let io = Lane("backroom.io")

    final class Latch: Sendable {
        private let semaphore = Dispatch.DispatchSemaphore(value: 0)

        func signal() {
            semaphore.signal()
        }

        func take() -> Bool {
            semaphore.wait(timeout: .now()) == .success
        }

        func wait(seconds: Double) -> Bool {
            semaphore.wait(timeout: .now() + seconds) == .success
        }
    }

    final class Lane: Sendable {
        let queue: DispatchQueue
        private nonisolated(unsafe) let key = DispatchSpecificKey<Void>()

        init(_ label: String) {
            queue = DispatchQueue(label: label, qos: .utility)
            queue.setSpecific(key: key, value: ())
        }

        var isCurrent: Bool {
            DispatchQueue.getSpecific(key: key) != nil
        }

        func write(
            _ body: @escaping @Sendable () -> Void,
            file: StaticString = #fileID,
            line: UInt = #line
        ) {
            queue.async {
                #if DEBUG
                let started = CFAbsoluteTimeGetCurrent()
                defer {
                    let ms = Int((CFAbsoluteTimeGetCurrent() - started) * 1000)
                    if ms >= 50 { TouchLog.log("work io slow \(ms)ms from \(file):\(line)") }
                }
                #endif
                body()
            }
        }

        func read<T: Sendable>(_ body: @escaping @Sendable () -> T) async -> T {
            await withCheckedContinuation { continuation in
                queue.async { continuation.resume(returning: body()) }
            }
        }

        func flush() async {
            await read {}
        }

        func flushBlocking() {
            if isCurrent { return }
            queue.sync {}
        }
    }

    static func background<T: Sendable>(
        _ priority: TaskPriority = .userInitiated,
        _ body: @escaping @Sendable () async -> T
    ) async -> T {
        await Task.detached(priority: priority) {
            await body()
        }.value
    }

    static func background<T: Sendable>(
        _ priority: TaskPriority = .userInitiated,
        _ body: @escaping @Sendable () async throws -> T
    ) async throws -> T {
        try await Task.detached(priority: priority) {
            try await body()
        }.value
    }

    static var main: DispatchQueue { .main }

    static func onMain(_ body: @escaping @MainActor @Sendable () -> Void) {
        DispatchQueue.main.async { MainActor.assumeIsolated(body) }
    }

    struct DeadlinePassed: Error {}

    static func deadline<T: Sendable>(
        _ limit: Duration,
        _ body: @escaping @Sendable () async throws -> T
    ) async throws -> T {
        try await withThrowingTaskGroup(of: T.self) { group in
            defer { group.cancelAll() }
            group.addTask { try await body() }
            group.addTask {
                try await Task.sleep(for: limit)
                throw DeadlinePassed()
            }
            guard let first = try await group.next() else { throw DeadlinePassed() }
            return first
        }
    }

    static func value<T: Sendable>(of task: Task<T, Never>, within limit: Duration) async -> T? {
        let pending = Locked<CheckedContinuation<T?, Never>?>(nil)
        return await withCheckedContinuation { continuation in
            pending.set(continuation)
            let finish: @Sendable (T?) -> Void = { value in
                pending.withLock { waiting in
                    waiting?.resume(returning: value)
                    waiting = nil
                }
            }
            let timer = Task {
                try? await Task.sleep(for: limit)
                finish(nil)
            }
            Task {
                finish(await task.value)
                timer.cancel()
            }
        }
    }

    static func watchMainThread(
        limit: TimeInterval,
        interval: TimeInterval,
        hangAfter: TimeInterval = 2,
        onHang: (@Sendable () -> Void)? = nil,
        onStall: @escaping @Sendable (_ lagMilliseconds: Int) -> Void
    ) {
        Thread.detachNewThread {
            while true {
                let sent = CFAbsoluteTimeGetCurrent()
                let done = Dispatch.DispatchSemaphore(value: 0)
                DispatchQueue.main.async { done.signal() }
                if let onHang {
                    if done.wait(timeout: .now() + hangAfter) == .timedOut {
                        onHang()
                        done.wait()
                    }
                } else {
                    done.wait()
                }
                let lag = CFAbsoluteTimeGetCurrent() - sent
                if lag > limit { onStall(Int(lag * 1000)) }
                Thread.sleep(forTimeInterval: interval)
            }
        }
    }

    static func pause(_ seconds: TimeInterval) async {
        guard seconds > 0, seconds.isFinite else { return }
        try? await Task.sleep(for: .seconds(seconds))
    }

    @discardableResult
    static func later(
        _ priority: TaskPriority = .utility,
        _ body: @escaping @Sendable () async -> Void
    ) -> Task<Void, Never> {
        Task.detached(priority: priority) {
            await body()
        }
    }
}

#if canImport(ObjectiveC)
@MainActor
class MainQueueFilePresenter: NSObject {
    @objc nonisolated var presentedItemOperationQueue: Foundation.OperationQueue { .main }
}
#endif
