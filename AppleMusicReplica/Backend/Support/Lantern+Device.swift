import Foundation

extension Lantern {
    private enum Account {
        static let pass = "lantern.a"
        static let mark = "lantern.b"
        static let install = "lantern.c"
        static let newest = "lantern.d"
    }

    static let leftoverAccounts = [Account.pass]

    static let askGap: TimeInterval = 30
    static let quietAfterNone: TimeInterval = 6 * 3600
    static let renewAfter: TimeInterval = 86400
    static let renewBeforeEnd: TimeInterval = 2 * 86400
    static let markStep: TimeInterval = 60

    @MainActor private static var deviceID: String?
    @MainActor private static var lastAsked: TimeInterval?
    @MainActor private static var noneFor: (user: String, at: TimeInterval)?

    @MainActor
    static func allows(_ feature: Feature) -> Bool {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-amrLanternAll") { return true }
        #endif
        guard let user = CreateService.shared.socialUserID, let device = device(), let key,
              let token = KeychainStore.rawRead(account: Account.pass) else { return false }
        let now = Date().timeIntervalSince1970
        let mark = storedMark()
        let pass = verified(token: token, key: key, user: user, device: device, now: now, mark: mark)
        raiseMark(from: mark, to: max(now, pass?.issued ?? now))
        return pass?.features.contains(feature.rawValue) ?? false
    }

    @MainActor
    static func start() {
        listen()
        Task { await refresh() }
    }

    @MainActor
    static func refresh(force: Bool = false) async {
        guard let user = CreateService.shared.socialUserID, let device = device() else { return }
        let now = Date().timeIntervalSince1970
        let uptime = ProcessInfo.processInfo.systemUptime
        raiseMark(from: storedMark(), to: now)
        let held = KeychainStore.rawRead(account: Account.pass).flatMap { token in
            key.flatMap { verified(token: token, key: $0, user: user, device: device, now: now, mark: 0) }
        }
        let due = held.map { now - $0.issued > renewAfter || $0.expires - now < renewBeforeEnd } ?? true
        guard force || due else { return }
        if let lastAsked, uptime - lastAsked < askGap { return }
        if !force, held == nil, let noneFor, noneFor.user == user, uptime - noneFor.at < quietAfterNone { return }
        lastAsked = uptime
        do {
            let reply = try await CreateService.shared.lanternPass(device: device)
            keep(reply, for: user)
        } catch {
            return
        }
    }

    @MainActor
    static func keep(_ token: String?, for user: String) {
        guard CreateService.shared.socialUserID == user else { return }
        guard let token else {
            KeychainStore.rawDelete(account: Account.pass)
            noneFor = (user, ProcessInfo.processInfo.systemUptime)
            return
        }
        guard let key, let device = device(), let pass = signed(token, key: key), pass.user == user,
              pass.device == device, pass.issued > newestIssued() else { return }
        noneFor = nil
        KeychainStore.rawSave(token, account: Account.pass)
        KeychainStore.rawSave(String(Int64(pass.issued)), account: Account.newest)
        raiseMark(from: storedMark(), to: pass.issued)
    }

    @MainActor
    static func forget() {
        KeychainStore.rawDelete(account: Account.pass)
        lastAsked = nil
        noneFor = nil
    }

    @MainActor
    static func device() -> String? {
        if let deviceID { return deviceID }
        let saved = { KeychainStore.rawRead(account: Account.install).flatMap { Data(base64Encoded: $0) } }
        if saved()?.count != 32 {
            var random = SystemRandomNumberGenerator()
            let fresh = Data((0..<32).map { _ in UInt8.random(in: .min ... .max, using: &random) })
            KeychainStore.rawSave(fresh.base64EncodedString(), account: Account.install)
        }
        guard let install = saved(), install.count == 32 else { return nil }
        deviceID = deviceHash(install)
        return deviceID
    }

    private static func storedMark() -> TimeInterval {
        guard let mark = KeychainStore.rawRead(account: Account.mark).flatMap(TimeInterval.init), mark.isFinite else { return 0 }
        return mark
    }

    private static func newestIssued() -> TimeInterval {
        guard let newest = KeychainStore.rawRead(account: Account.newest).flatMap(TimeInterval.init),
              newest.isFinite else { return 0 }
        return newest
    }

    private static func raiseMark(from mark: TimeInterval, to time: TimeInterval) {
        guard time.isFinite, time - mark >= markStep, time < 1e15 else { return }
        KeychainStore.rawSave(String(Int64(time)), account: Account.mark)
    }
}
