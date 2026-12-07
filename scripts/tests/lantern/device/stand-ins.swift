import Foundation

enum TestClock {
    nonisolated(unsafe) static var wallAt: TimeInterval?
    nonisolated(unsafe) static var uptimeAt: TimeInterval?
    nonisolated(unsafe) static var bootAt: TimeInterval?

    static var wall: TimeInterval { wallAt ?? Date().timeIntervalSince1970 }
    static var uptime: TimeInterval { uptimeAt ?? ProcessInfo.processInfo.systemUptime }
    static var boot: TimeInterval { bootAt ?? wall - uptime }

    static func set(wall: TimeInterval, uptime: TimeInterval) {
        wallAt = wall
        uptimeAt = uptime
    }

    static func pass(_ seconds: TimeInterval) {
        set(wall: wall + seconds, uptime: uptime + seconds)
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
