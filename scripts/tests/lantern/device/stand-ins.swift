import Foundation

#if !canImport(Darwin)
extension Notification.Name {
    static let NSSystemClockDidChange = Notification.Name("NSSystemClockDidChangeNotification")
}
#endif

extension Notification.Name {
    static let AMRNetworkPathChanged = Notification.Name("AMRNetworkPathChanged")
}

enum TestClock {
    nonisolated(unsafe) static var wallAt: TimeInterval?
    nonisolated(unsafe) static var uptimeAt: TimeInterval?
    nonisolated(unsafe) static var bootAt: TimeInterval?
    nonisolated(unsafe) static var bootIDAt = kernel.flatMap { FileManager.default.contents(atPath: $0) }
        .map { String(decoding: $0, as: UTF8.self) } ?? "0F00D000-0000-4000-8000-000000000001"

    static var wall: TimeInterval { wallAt ?? Date().timeIntervalSince1970 }
    static var uptime: TimeInterval { uptimeAt ?? ProcessInfo.processInfo.systemUptime }
    static var boot: TimeInterval { bootAt ?? wall - uptime }

    static var kernel: String? {
        ProcessInfo.processInfo.environment["LANTERN_KEYCHAIN"].map { $0 + ".boot" }
    }

    static var readable: Bool {
        ProcessInfo.processInfo.environment["LANTERN_BOOT_ID"] != "unreadable"
    }

    static var bootID: String? { readable ? bootIDAt : nil }

    static var mode: String { readable ? "boot id read" : "boot id unreadable" }

    static func set(wall: TimeInterval, uptime: TimeInterval) {
        wallAt = wall
        uptimeAt = uptime
    }

    static func restart(wall: TimeInterval, uptime: TimeInterval) {
        bootIDAt = UUID().uuidString
        if let kernel { FileManager.default.createFile(atPath: kernel, contents: Data(bootIDAt.utf8)) }
        set(wall: wall, uptime: uptime)
    }

    static func pass(_ seconds: TimeInterval) {
        set(wall: wall + seconds, uptime: uptime + seconds)
    }
}

enum TouchLog {
    nonisolated(unsafe) static var lines: [String] = []

    static func log(_ line: String) {
        lines.append(line)
    }
}

enum KeychainStore {
    nonisolated(unsafe) static var items: [String: String] = loaded()

    static var file: String? {
        ProcessInfo.processInfo.environment["LANTERN_KEYCHAIN"]
    }

    static func loaded() -> [String: String] {
        guard let file, let data = FileManager.default.contents(atPath: file) else { return [:] }
        return (try? JSONDecoder().decode([String: String].self, from: data)) ?? [:]
    }

    static func written() {
        guard let file, let data = try? JSONEncoder().encode(items) else { return }
        FileManager.default.createFile(atPath: file, contents: data)
    }

    static func rawRead(account: String) -> String? {
        items[account].flatMap { $0.isEmpty ? nil : $0 }
    }

    @discardableResult
    static func rawSave(_ value: String, account: String) -> Int32 {
        items[account] = value.isEmpty ? nil : value
        written()
        return 0
    }

    static func rawDelete(account: String) {
        items[account] = nil
        written()
    }

    static func forgetLeftovers(_ accounts: [String]) {
        accounts.forEach { rawDelete(account: $0) }
    }

    static var backup: String? {
        file.map { $0 + ".backup" }
    }

    static func backUp() {
        guard let backup, let data = try? JSONEncoder().encode(items) else { return }
        FileManager.default.createFile(atPath: backup, contents: data)
    }

    static func restoreBackup() {
        guard let backup, let data = FileManager.default.contents(atPath: backup),
              let saved = try? JSONDecoder().decode([String: String].self, from: data) else { return }
        items = saved
        written()
    }
}

@MainActor
final class CreateService {
    static let shared = CreateService()

    struct APIError: Error {
        let message: String
        var status: Int?

        static let signInFirst = APIError(message: "Sign in first.")
    }

    var socialUserID: String?
    var passAnswer: @MainActor (String?) async throws -> String? = { _ in nil }
    var claimAnswer: @MainActor (String, String?) async throws -> String? = { _, _ in nil }
    var passAsked = 0
    var claimAsked: [String] = []
    var passNonces: [String] = []
    var claimNonces: [String] = []

    var calls: String? {
        ProcessInfo.processInfo.environment["LANTERN_CALLS"]
    }

    func logged(_ line: String) {
        guard let calls else { return }
        let old = FileManager.default.contents(atPath: calls).map { String(decoding: $0, as: UTF8.self) } ?? ""
        FileManager.default.createFile(atPath: calls, contents: Data((old + line + "\n").utf8))
    }

    func lanternPass(device: String, nonce: String? = nil) async throws -> String? {
        passAsked += 1
        if let nonce { passNonces.append(nonce) }
        logged("lantern")
        return try await passAnswer(nonce)
    }

    func lanternClaim(jws: String, device: String, nonce: String? = nil) async throws -> String? {
        claimAsked.append(jws)
        if let nonce { claimNonces.append(nonce) }
        logged("lantern-claim")
        return try await claimAnswer(jws, nonce)
    }
}

extension Lantern {
    @MainActor
    final class Plan {
        static let shared = Plan()
        private(set) var refreshes = 0

        func refresh() async {
            refreshes += 1
        }
    }
}
