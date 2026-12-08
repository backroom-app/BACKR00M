import Foundation

final class Locked<Value>: @unchecked Sendable {
    private let lock = NSLock()
    private var value: Value

    init(_ value: Value) { self.value = value }

    func withLock<Result>(_ body: (inout Value) throws -> Result) rethrows -> Result {
        lock.lock()
        defer { lock.unlock() }
        return try body(&value)
    }

    var current: Value { withLock { $0 } }
    func set(_ newValue: Value) { withLock { $0 = newValue } }
}

enum LogPrivacy { case `private`, `public` }

struct LogMessage: ExpressibleByStringInterpolation {
    struct StringInterpolation: StringInterpolationProtocol {
        init(literalCapacity: Int, interpolationCount: Int) {}
        mutating func appendLiteral(_ literal: String) {}
        mutating func appendInterpolation(_ value: String, privacy: LogPrivacy) {}
    }

    init(stringLiteral value: String) {}
    init(stringInterpolation: StringInterpolation) {}
}

struct Logger {
    init(subsystem: String, category: String) {}
    func error(_ message: LogMessage) {}
}

enum ActivityKind { case scan, cache, artwork, saving, library, lyrics }
enum ActivitySubject { case text(String), url(URL), artwork(String) }

enum Activity {
    static func begin(_ kind: ActivityKind, _ tag: String = "", _ subject: ActivitySubject) -> UInt64 { 0 }
    static func end(_ token: UInt64, detail: String? = nil) {}
}

protocol AppDataFile: AnyObject, Sendable {
    func reloadFromDisk()
}

final class AppDataRegistry: Sendable {
    static let live = AppDataRegistry()
    static let folder = FileManager.default.temporaryDirectory.appendingPathComponent("album-facts-file-untracked")

    func isTracked(_ url: URL) -> Bool { false }
    func backupURL(_ name: String) -> URL { Self.folder.appendingPathComponent(name) }
    func watch(_ file: any AppDataFile, as name: String) {}
    func write(_ data: Data, to url: URL) throws { try data.write(to: url, options: .atomic) }
    static func backupURL(_ name: String) -> URL { live.backupURL(name) }
}

enum DatabaseStore {
    static var folder: URL { AppDataRegistry.folder }
}

#if os(Linux)
func CFAbsoluteTimeGetCurrent() -> Double { Date().timeIntervalSinceReferenceDate }
#endif
