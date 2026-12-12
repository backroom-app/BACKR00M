import Foundation

#if !canImport(os)
final class Locked<Value>: @unchecked Sendable {
    private let lock = NSLock()
    private var value: Value

    init(_ value: Value) {
        self.value = value
    }

    func withLock<Result>(_ body: (inout Value) throws -> Result) rethrows -> Result {
        lock.lock()
        defer { lock.unlock() }
        return try body(&value)
    }

    var current: Value {
        withLock { $0 }
    }

    func set(_ newValue: Value) {
        withLock { $0 = newValue }
    }
}
#endif

struct NWPath: Sendable {
    enum Status: Sendable { case satisfied, unsatisfied, requiresConnection }
    var isExpensive = false
    var isConstrained = false
    var status = Status.satisfied
}

final class NWPathMonitor: @unchecked Sendable {
    var pathUpdateHandler: (@Sendable (NWPath) -> Void)?
    func start(queue: DispatchQueue) {}
}

enum PlaybackRules {
    static func mayPreload(wifiOnly: Bool, metered: Bool?, lowData: Bool?) -> Bool {
        lowData != true && !(wifiOnly && (metered ?? true))
    }
}

enum Work {
    final class Lane: Sendable {
        let queue: DispatchQueue

        init(_ label: String) {
            queue = DispatchQueue(label: label)
        }
    }

    static func onMain(_ body: @escaping @MainActor @Sendable () -> Void) {
        DispatchQueue.main.async { MainActor.assumeIsolated(body) }
    }
}
