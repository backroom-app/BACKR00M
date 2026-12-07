import Foundation

#if !canImport(os)
enum OSLogType { case info, debug, error, fault }
func os_log(_ type: OSLogType, _ message: StaticString, _ args: Any...) {}
func CFAbsoluteTimeGetCurrent() -> Double { Date().timeIntervalSinceReferenceDate }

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

#if !canImport(CryptoKit)
enum SHA256 {
    static func hash(data: Data) -> [UInt8] { Array(data) }
}
#endif
