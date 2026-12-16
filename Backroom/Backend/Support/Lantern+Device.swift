import Foundation

extension Lantern {
    private enum Account {
        static let pass = "lantern.a"
        static let mark = "lantern.b"
        static let install = "lantern.c"
        static let newest = "lantern.d"
        static let quiet = "lantern.e"
        static let refused = "lantern.f"
        static let heard = "lantern.g"
    }

    static let leftoverAccounts = [Account.pass, Account.quiet, Account.refused, Account.heard]

    static let askGap: TimeInterval = 30
    static let longestAskGap: TimeInterval = 900
    static let quietAfterNone: TimeInterval = 6 * 3600
    static let renewAfter: TimeInterval = 86400
    static let renewBeforeEnd: TimeInterval = 2 * 86400
    static let refusedAgainAfter: TimeInterval = 7 * 86400
    static let refusedKept = 20
    static let freshWithin: TimeInterval = 60

    struct Ask {
        let nonce = Lantern.freshNonce()
        let sent = Lantern.sinceBoot()

        var answeredInTime: Bool {
            (0...Lantern.freshWithin).contains(Lantern.sinceBoot() - sent)
        }
    }

    @MainActor private static var deviceID: String?
    @MainActor private static var lastAsked: TimeInterval?
    @MainActor private static var kept = 0
    @MainActor private static var asking: Task<Void, Never>?
    @MainActor private static var clockWatch: (any NSObjectProtocol)?
    @MainActor private static var networkWatch: (any NSObjectProtocol)?
    @MainActor private static var failedAsks = 0
    @MainActor private static var clockChanged = false

    @MainActor
    static var gap: TimeInterval {
        min(askGap * pow(2, Double(min(failedAsks, 10))), longestAskGap)
    }

    @MainActor
    static func allows(_ feature: Feature) -> Bool {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-amrLanternAll") { return true }
        #endif
        guard let user = CreateService.shared.socialUserID, let device = device(), let key,
              let token = KeychainStore.rawRead(account: Account.pass) else { return false }
        let now = Date().timeIntervalSince1970, boot = sinceBoot(), booted = bootTime(), id = currentBootID()
        let mark = storedMark()
        let heard = heardThisBoot(mark: mark, boot: boot, booted: booted, id: id)
        let pass = verified(token: token, key: key, user: user, device: device, now: now, mark: mark.at(boot: boot))
        save(mark.raised(to: max(now, pass?.issued ?? now), boot: boot, booted: booted, id: id))
        guard heard, let pass else {
            if pass != nil || clockChanged { askSoon() }
            return false
        }
        return pass.features.contains(feature.rawValue)
    }

    @MainActor
    static func start() {
        listen()
        watchClock()
        logBoot("launch")
        Task { await refresh() }
        Task { await Plan.shared.refresh() }
    }

    private static func logBoot(_ moment: String) {
        #if DEBUG
        let current = currentBootID(), saved = storedMark().bootID
        let id = current == nil ? "unreadable" : "read"
        let match = switch (saved, current) {
        case (nil, _): "no boot id saved"
        case (_, nil): "boot id saved, none read"
        case let (saved?, current?): saved == current ? "saved boot id same" : "saved boot id differs"
        }
        TouchLog.log("boot check \(moment): kern.boottime \(String(format: "%.3f", bootTime())), "
            + "running \(Int(sinceBoot())) s, \(match), boot id \(id)")
        #endif
    }

    @MainActor
    private static func askSoon() {
        guard asking == nil else { return }
        if let lastAsked, ProcessInfo.processInfo.systemUptime - lastAsked < gap { return }
        asking = Task {
            await refresh()
            asking = nil
        }
    }

    @MainActor
    private static func watchClock() {
        guard clockWatch == nil else { return }
        clockWatch = NotificationCenter.default.addObserver(forName: .NSSystemClockDidChange, object: nil, queue: nil) { _ in
            logBoot("clock changed")
            Task { @MainActor in
                clockChanged = true
                askSoon()
            }
        }
        networkWatch = NotificationCenter.default.addObserver(forName: .AMRNetworkPathChanged, object: nil, queue: nil) { _ in
            Task { @MainActor in
                failedAsks = 0
                lastAsked = nil
                askSoon()
            }
        }
    }

    @MainActor
    static func refresh(force: Bool = false) async {
        guard let user = CreateService.shared.socialUserID, let device = device() else { return }
        let now = Date().timeIntervalSince1970
        let uptime = ProcessInfo.processInfo.systemUptime
        let mark = storedMark(), boot = sinceBoot(), booted = bootTime(), id = currentBootID()
        var heard = heardThisBoot(mark: mark, boot: boot, booted: booted, id: id)
        if KeychainStore.rawRead(account: Account.pass) != nil { save(mark.raised(to: now, boot: boot, booted: booted, id: id)) }
        if let lastAsked, uptime - lastAsked < gap { return }
        if claimsWaiting {
            lastAsked = uptime
            await claimWaiting()
            heard = heardThisBoot(mark: storedMark(), boot: sinceBoot(), booted: bootTime(), id: currentBootID())
        }
        let seen = storedMark().at(boot: sinceBoot())
        let held = KeychainStore.rawRead(account: Account.pass).flatMap { token in
            key.flatMap { verified(token: token, key: $0, user: user, device: device, now: now, mark: seen) }
        }
        let waits = held != nil && !heard
        let due = waits || held.map { now - $0.issued > renewAfter || $0.expires - now < renewBeforeEnd } ?? true
        guard force || due else {
            clockChanged = false
            return
        }
        if !force, !waits, quiet(for: user, now: now) { return }
        lastAsked = uptime
        clockChanged = false
        let ask = Ask()
        let before = (kept, claimsSent)
        do {
            let reply = try await CreateService.shared.lanternPass(device: device, nonce: ask.nonce)
            failedAsks = 0
            if reply == nil, (kept, claimsSent) != before || claimsOpen > 0 { return }
            keep(reply, for: user, asked: ask)
        } catch let refusal as CreateService.APIError where refusal.status == 409 {
            failedAsks = 0
            if (kept, claimsSent) == before, claimsOpen == 0 { startQuiet(for: user) }
        } catch {
            failedAsks += 1
        }
    }

    @MainActor
    static func keep(_ token: String?, for user: String, asked: Ask? = nil) {
        guard CreateService.shared.socialUserID == user else { return }
        guard let token else {
            KeychainStore.rawDelete(account: Account.pass)
            startQuiet(for: user)
            return
        }
        guard let key, let device = device(), let pass = signed(token, key: key), pass.user == user,
              pass.device == device else { return }
        let newest = newestIssued()
        let fresh = asked.map { pass.nonce == $0.nonce && $0.answeredInTime } ?? false
        guard fresh || pass.issued > newest else { return }
        kept += 1
        endQuiet()
        KeychainStore.rawSave(token, account: Account.pass)
        KeychainStore.rawSave(String(Int64(max(pass.issued, newest))), account: Account.newest)
        let boot = sinceBoot(), booted = bootTime(), id = currentBootID()
        guard fresh else {
            let mark = storedMark()
            _ = heardThisBoot(mark: mark, boot: boot, booted: booted, id: id)
            save(mark.raised(to: pass.issued, boot: boot, booted: booted, id: id))
            return
        }
        save(Mark(time: 0, boot: nil).raised(to: pass.issued, boot: boot, booted: booted, id: id))
        KeychainStore.rawSave(Mark(time: pass.issued, boot: boot, booted: booted, bootID: id).saved, account: Account.heard)
    }

    @MainActor
    static func forget() {
        KeychainStore.rawDelete(account: Account.pass)
        KeychainStore.rawDelete(account: Account.heard)
        lastAsked = nil
        endQuiet()
    }

    static func endQuiet() {
        KeychainStore.rawDelete(account: Account.quiet)
    }

    private static func startQuiet(for user: String) {
        KeychainStore.rawSave(user + " " + String(Int64(Date().timeIntervalSince1970)), account: Account.quiet)
    }

    static func refusedLately(_ id: UInt64, for user: String) -> Bool {
        let now = Date().timeIntervalSince1970
        return refusals(for: user)[id].map { (0..<refusedAgainAfter).contains(now - $0) } ?? false
    }

    static func remember(refused id: UInt64, for user: String) {
        var kept = refusals(for: user)
        kept[id] = Date().timeIntervalSince1970
        let newest = kept.sorted { $0.value > $1.value }.prefix(refusedKept).map { "\($0.key):\(Int64($0.value))" }
        KeychainStore.rawSave(([user] + newest).joined(separator: " "), account: Account.refused)
    }

    private static func refusals(for user: String) -> [UInt64: TimeInterval] {
        guard let saved = KeychainStore.rawRead(account: Account.refused)?.split(separator: " "),
              saved.first.map(String.init) == user else { return [:] }
        var found: [UInt64: TimeInterval] = [:]
        for entry in saved.dropFirst() {
            let parts = entry.split(separator: ":")
            guard parts.count == 2, let id = UInt64(parts[0]), let at = TimeInterval(parts[1]), abs(at) < 1e15 else { continue }
            found[id] = at
        }
        return found
    }

    private static func quiet(for user: String, now: TimeInterval) -> Bool {
        guard let saved = KeychainStore.rawRead(account: Account.quiet)?.split(separator: " "), saved.count == 2,
              saved[0] == user, let started = TimeInterval(saved[1]) else { return false }
        return (0..<quietAfterNone).contains(now - started)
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

    static func sinceBoot() -> TimeInterval {
        #if canImport(Darwin)
        TimeInterval(clock_gettime_nsec_np(CLOCK_MONOTONIC_RAW)) / 1_000_000_000
        #else
        ProcessInfo.processInfo.systemUptime
        #endif
    }

    static func bootTime() -> TimeInterval {
        #if canImport(Darwin)
        var mib: [Int32] = [CTL_KERN, KERN_BOOTTIME]
        var started = timeval()
        var size = MemoryLayout<timeval>.stride
        if sysctl(&mib, u_int(mib.count), &started, &size, nil, 0) == 0, started.tv_sec > 0 {
            return TimeInterval(started.tv_sec) + TimeInterval(started.tv_usec) / 1_000_000
        }
        #endif
        return Date().timeIntervalSince1970 - sinceBoot()
    }

    static func currentBootID() -> String? {
        #if canImport(Darwin)
        var size = 0
        guard sysctlbyname("kern.bootsessionuuid", nil, &size, nil, 0) == 0, (2...128).contains(size) else { return nil }
        var text = [CChar](repeating: 0, count: size)
        guard sysctlbyname("kern.bootsessionuuid", &text, &size, nil, 0) == 0 else { return nil }
        return bootID(kernel: text)
        #else
        return bootID(kernel: [])
        #endif
    }

    private static func heardThisBoot(mark: Mark, boot: TimeInterval, booted: TimeInterval, id: String?) -> Bool {
        let heard = KeychainStore.rawRead(account: Account.heard).flatMap(Mark.init(saved:))
        if let heard, heard.sameBoot(boot, booted: booted, id: id), mark.sameBoot(boot, booted: booted, id: id) { return true }
        KeychainStore.rawDelete(account: Account.heard)
        return false
    }

    private static func storedMark() -> Mark {
        KeychainStore.rawRead(account: Account.mark).flatMap(Mark.init(saved:)) ?? Mark(time: 0, boot: nil)
    }

    private static func save(_ mark: Mark?) {
        guard let mark else { return }
        KeychainStore.rawSave(mark.saved, account: Account.mark)
    }

    private static func newestIssued() -> TimeInterval {
        guard let newest = KeychainStore.rawRead(account: Account.newest).flatMap(TimeInterval.init),
              newest.isFinite else { return 0 }
        return newest
    }
}
