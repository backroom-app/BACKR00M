import Foundation

enum Work {
    static let io = Lane("backroom.io")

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
            label: String? = nil,
            _ body: @escaping @Sendable () -> Void,
            file: StaticString = #fileID,
            function: StaticString = #function,
            line: UInt = #line
        ) {
            let recorder = WorkRecorder.shared
            recorder.queued()
            queue.async {
                let job = recorder.start(.disk, name: label, file: file, function: function, leavesQueue: true)
                #if DEBUG
                let started = CFAbsoluteTimeGetCurrent()
                body()
                let ms = Int((CFAbsoluteTimeGetCurrent() - started) * 1000)
                recorder.finish(job)
                if ms >= 50 { TouchLog.log("work io slow \(ms)ms from \(file):\(line)") }
                #else
                body()
                recorder.finish(job)
                #endif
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
        label: String? = nil,
        file: StaticString = #fileID,
        function: StaticString = #function,
        _ body: @escaping @Sendable () async -> T
    ) async -> T {
        await Task.detached(priority: priority) {
            let job = WorkRecorder.shared.start(.background, name: label, file: file, function: function)
            defer { WorkRecorder.shared.finish(job) }
            return await body()
        }.value
    }

    static func background<T: Sendable>(
        _ priority: TaskPriority = .userInitiated,
        label: String? = nil,
        file: StaticString = #fileID,
        function: StaticString = #function,
        _ body: @escaping @Sendable () async throws -> T
    ) async throws -> T {
        try await Task.detached(priority: priority) {
            let job = WorkRecorder.shared.start(.background, name: label, file: file, function: function)
            defer { WorkRecorder.shared.finish(job) }
            return try await body()
        }.value
    }

    static func watchMainThread(
        limit: TimeInterval,
        interval: TimeInterval,
        onStall: @escaping @Sendable (_ lagMilliseconds: Int) -> Void
    ) {
        Thread.detachNewThread {
            while true {
                let sent = CFAbsoluteTimeGetCurrent()
                let done = DispatchSemaphore(value: 0)
                DispatchQueue.main.async { done.signal() }
                done.wait()
                let lag = CFAbsoluteTimeGetCurrent() - sent
                if lag > limit { onStall(Int(lag * 1000)) }
                Thread.sleep(forTimeInterval: interval)
            }
        }
    }

    @discardableResult
    static func later(
        _ priority: TaskPriority = .utility,
        label: String? = nil,
        file: StaticString = #fileID,
        function: StaticString = #function,
        _ body: @escaping @Sendable () async -> Void
    ) -> Task<Void, Never> {
        Task.detached(priority: priority) {
            let job = WorkRecorder.shared.start(.later, name: label, file: file, function: function)
            await body()
            WorkRecorder.shared.finish(job)
        }
    }
}
