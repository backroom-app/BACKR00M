import Foundation
#if canImport(CryptoKit)
import CryptoKit
#else
import Crypto
#endif

struct SharedKey: Decodable {
    let test_seed_hex: String
}

struct Offline: Error {}

func encoded(_ data: Data) -> String {
    data.base64EncodedString()
        .replacingOccurrences(of: "+", with: "-")
        .replacingOccurrences(of: "/", with: "_")
        .replacingOccurrences(of: "=", with: "")
}

func bytes(hex: String) -> Data {
    var out = Data()
    var rest = Substring(hex)
    while rest.count >= 2, let byte = UInt8(rest.prefix(2), radix: 16) {
        out.append(byte)
        rest = rest.dropFirst(2)
    }
    return out
}

@MainActor
final class Gate {
    private var waiters: [CheckedContinuation<Void, Never>] = []
    private var isOpen = false

    func open() {
        isOpen = true
        waiters.forEach { $0.resume() }
        waiters = []
    }

    func wait() async {
        if isOpen { return }
        await withCheckedContinuation { waiters.append($0) }
    }
}

@MainActor
final class Phone {
    let signer: Curve25519.Signing.PrivateKey
    let user = "3f2b8c1e-7d4a-4e6b-9a1c-5b8e2d7f0a91"
    let otherUser = "9d1e0c2b-1111-4a2b-8c3d-4e5f6a7b8c9d"
    let now = Date().timeIntervalSince1970.rounded(.down)
    var failures: Int32 = 0

    init(signer: Curve25519.Signing.PrivateKey) {
        self.signer = signer
    }

    func expect(_ ok: Bool, _ what: String) {
        if !ok {
            print("FAIL [\(TestClock.mode)] \(what)")
            failures += 1
        }
    }

    func pass(for owner: String? = nil, device: String? = nil, iat: TimeInterval, life: TimeInterval = 6 * 86400,
              nonce: String? = nil) -> String {
        let dev = device ?? Lantern.device() ?? ""
        let body = Data(("{\"v\":1,\"sub\":\"\(owner ?? user)\",\"dev\":\"\(dev)\",\"f\":[\"x\"],"
            + "\"iat\":\(Int64(iat)),\"exp\":\(Int64(iat + life))" + (nonce.map { ",\"n\":\"\($0)\"" } ?? "") + "}").utf8)
        let signature = (try? signer.signature(for: body)) ?? Data()
        return encoded(body) + "." + encoded(signature)
    }

    func fresh(as account: String?) {
        TestClock.wallAt = nil
        TestClock.uptimeAt = nil
        let install = KeychainStore.items["lantern.c"]
        KeychainStore.items = [:]
        if let install { KeychainStore.items["lantern.c"] = install }
        KeychainStore.written()
        Lantern.forget()
        CreateService.shared.socialUserID = account
        CreateService.shared.passAnswer = { _ in nil }
        CreateService.shared.passAsked = 0
        CreateService.shared.claimAnswer = { _, _ in nil }
        CreateService.shared.claimAsked = []
        CreateService.shared.passNonces = []
        CreateService.shared.claimNonces = []
        Shop.reset()
    }

    var heldPass: String? { KeychainStore.rawRead(account: "lantern.a") }

    var markTime: TimeInterval {
        KeychainStore.rawRead(account: "lantern.b")?.split(separator: " ").first.flatMap { TimeInterval($0) } ?? 0
    }

    func setMark(_ time: TimeInterval) {
        KeychainStore.rawSave(String(Int64(time)), account: "lantern.b")
    }

    var allowed: Bool { Lantern.allows(.extras) }

    @discardableResult
    func served(for owner: String? = nil, iat: TimeInterval) -> String {
        let ask = Lantern.Ask()
        let token = pass(for: owner, iat: iat, nonce: ask.nonce)
        Lantern.keep(token, for: owner ?? user, asked: ask)
        return token
    }

    func replay() async {
        fresh(as: user)
        let first = served(iat: now - 7200)
        expect(allowed, "a fresh pass from the server is kept and allows the extras")

        let ahead = now + 30 * 86400
        setMark(ahead)
        expect(!allowed, "with the clock set back behind the last time seen, the pass is refused")
        Lantern.keep(pass(iat: now - 3 * 86400), for: user)
        expect(markTime >= ahead, "a replayed older pass leaves the last time seen where it was")
        expect(heldPass == first, "a replayed older pass does not replace the newer one")
        expect(!allowed, "a replayed older pass does not allow the extras with the clock set back")
        Lantern.keep(first, for: user)
        expect(markTime >= ahead, "a replay of the newest pass leaves the last time seen where it was")
        expect(!allowed, "a replay of the newest pass does not allow the extras with the clock set back")

        let newer = pass(iat: now - 60)
        Lantern.keep(newer, for: user)
        expect(heldPass == newer, "a newer pass is kept")
        expect(markTime >= ahead, "a newer pass never lowers the last time seen")
        expect(!allowed, "a newer pass does not undo a clock set back")

        Lantern.forget()
        CreateService.shared.passAnswer = { _ in first }
        await Lantern.refresh(force: true)
        expect(CreateService.shared.passAsked == 1, "with no pass held the server is asked")
        expect(markTime >= ahead, "an old pass handed back by the network leaves the last time seen where it was")
        expect(!allowed, "an old pass handed back by the network does not allow the extras")

        KeychainStore.forgetLeftovers(Lantern.leftoverAccounts)
        expect(markTime >= ahead, "a reinstall keeps the last time seen")
        Lantern.keep(first, for: user)
        expect(heldPass == nil, "after a reinstall, a replayed old pass is not kept")
        expect(!allowed, "after a reinstall, a replayed old pass does not allow the extras")
        Lantern.keep(newer, for: user)
        expect(heldPass == nil, "after a reinstall, a replay of the newest pass is not kept")
        Lantern.keep(pass(iat: now - 30), for: user)
        expect(markTime >= ahead, "a pass the app never saw, fetched while paying, cannot lower the last time seen")
        expect(!allowed, "a pass the app never saw does not undo a clock set back")
    }

    func honest() {
        fresh(as: user)
        served(iat: now - 3600)
        expect(allowed, "a fresh pass allows the extras")
        let renewed = pass(iat: now - 60)
        Lantern.keep(renewed, for: user)
        expect(heldPass == renewed && allowed, "a renewed pass is kept and allows the extras")
        Lantern.keep(pass(device: String(repeating: "0", count: 64), iat: now - 30), for: user)
        expect(heldPass == renewed, "a pass for another device is not kept")
        Lantern.keep(pass(for: otherUser, iat: now - 30), for: user)
        expect(heldPass == renewed, "a pass for another account is not kept")

        Lantern.forget()
        expect(heldPass == nil, "sign-out deletes the pass")
        CreateService.shared.socialUserID = otherUser
        Lantern.keep(pass(for: user, iat: now - 20), for: user)
        expect(heldPass == nil, "a pass that lands after the account changed is dropped")
        let theirs = served(for: otherUser, iat: now - 10)
        expect(heldPass == theirs && allowed, "the next account's fresh pass is kept and allows the extras")
    }

    func clock() {
        fresh(as: user)
        served(iat: now - 3600)
        expect(allowed, "a fresh pass allows the extras")
        let boot = Lantern.sinceBoot(), started = TestClock.boot
        KeychainStore.rawSave("\(Int64(now)) \(boot - 7200) \(started)\(idText(TestClock.bootID))", account: "lantern.b")
        expect(!allowed, "a clock that stood still while the phone kept running for 2 hours is refused")
        KeychainStore.rawSave("\(Int64(now)) \(boot - 120) \(started)\(idText(TestClock.bootID))", account: "lantern.b")
        expect(allowed, "2 minutes of running time, inside the 5-minute slack, is accepted")
        KeychainStore.rawSave("\(Int64(now)) \(boot + 86400) \(started)", account: "lantern.b")
        expect(!allowed, "after a restart a held pass waits for the server")
        served(iat: now - 1800)
        expect(allowed, "after a restart a pass from the server carrying the nonce just sent brings the extras back")
        let heard = (KeychainStore.rawRead(account: "lantern.g") ?? "").split(separator: " ").map(String.init)
        expect(TestClock.bootID.map { heard.count == 4 && heard[3] == $0 } ?? (heard.count == 3),
               "the note of the last server pass is saved with the boot id when it can be read")
        KeychainStore.rawSave("\(Int64(now + 7200)) \(boot + 86400) \(started)", account: "lantern.b")
        expect(!allowed, "after a restart a clock set back behind the last time seen is still refused")
        Lantern.keep(pass(iat: now - 900), for: user)
        KeychainStore.rawSave("\(Int64(now - 600)) \(boot - 60)", account: "lantern.b")
        expect(!allowed, "a last time seen saved without the boot time counts as another boot: the held pass waits for the server")
        let saved = KeychainStore.rawRead(account: "lantern.b")?.split(separator: " ").compactMap { TimeInterval($0) } ?? []
        expect(saved.count == 3 && abs(saved[1] - Lantern.sinceBoot()) < 60 && abs(saved[2] - TestClock.boot) < 1,
               "the last time seen is saved with the phone's running time and boot time")
        let parts = (KeychainStore.rawRead(account: "lantern.b") ?? "").split(separator: " ").map(String.init)
        expect(TestClock.bootID.map { parts.count == 4 && parts[3] == $0 } ?? (parts.count == 3),
               "the last time seen is saved with the boot id when it can be read, and without one when it cannot")
        expect(markTime >= now, "the last time seen moves up to the phone's clock")
    }

    let realPass: TimeInterval = 1_800_000_000
    let longRun: TimeInterval = 400_000

    func online() {
        CreateService.shared.passAnswer = { nonce in self.pass(iat: TestClock.wall, nonce: nonce) }
    }

    func offline() {
        CreateService.shared.passAnswer = { _ in throw Offline() }
    }

    func restartPaid() async {
        fresh(as: user)
        TestClock.set(wall: realPass, uptime: longRun)
        online()
        await Lantern.refresh()
        expect(CreateService.shared.passAsked == 1 && allowed, "a paying phone online gets a pass that allows the extras")
    }

    func restartAttack(day: Int, everyMinute: Bool) async {
        CreateService.shared.socialUserID = user
        offline()
        TestClock.restart(wall: realPass + 120, uptime: 90 + TimeInterval(day))
        await Lantern.refresh()
        var open = allowed
        for _ in 0..<(everyMinute ? 60 : 0) {
            TestClock.pass(60)
            open = allowed || open
        }
        let when = everyMinute ? "checked every minute" : "checked at launch"
        expect(CreateService.shared.passAsked == 1, "restart attack day \(day): the launch after a restart asks the server")
        expect(!open, "restart attack day \(day) (a feature \(when)): a restart and the clock set just after the last real pass give no extras")
    }

    func honestDay(_ day: Int, restart: Bool, online isOnline: Bool = true) async {
        CreateService.shared.socialUserID = user
        if isOnline { online() } else { offline() }
        let wall = realPass + TimeInterval(day) * 86400 + TimeInterval(day % 3) * 3600
        if restart {
            TestClock.restart(wall: wall, uptime: 90 + TimeInterval(day))
        } else {
            TestClock.set(wall: wall, uptime: longRun + wall - realPass)
        }
        await Lantern.refresh()
        var open = allowed
        for _ in 0..<30 {
            TestClock.pass(60)
            open = open && allowed
        }
        let how = restart ? "after a restart" : "with no restart"
        expect(open, "honest day \(day) \(how)\(isOnline ? "" : ", offline"): the extras are on at launch and all session")
        let asked = CreateService.shared.passAsked
        expect(restart ? asked == 1 : asked <= 1, "honest day \(day) \(how): at most one call to the server at launch")
    }

    func restartOffline() async {
        CreateService.shared.socialUserID = user
        offline()
        TestClock.restart(wall: realPass + 3600, uptime: 60)
        KeychainStore.rawSave("\(user) \(Int64(realPass + 3000))", account: "lantern.e")
        await Lantern.refresh()
        expect(CreateService.shared.passAsked == 1,
               "the launch after a restart asks, though the pass is an hour old and a quiet time is set")
        expect(!allowed, "after a restart with no network the extras wait for the server")
        TestClock.pass(60)
        expect(!allowed, "after a restart with no network the extras are still off a minute later")
        online()
        TestClock.pass(300)
        await Lantern.refresh()
        expect(CreateService.shared.passAsked == 2 && allowed, "back online, the next foreground brings the extras back")
    }

    var savedMark: [TimeInterval] {
        KeychainStore.rawRead(account: "lantern.b")?.split(separator: " ").compactMap { TimeInterval($0) } ?? []
    }

    func waitPaid() async {
        fresh(as: user)
        TestClock.restart(wall: realPass, uptime: 60)
        online()
        await Lantern.refresh()
        expect(CreateService.shared.passAsked == 1 && allowed,
               "a paying phone online a minute after a restart gets a pass carrying its nonce")
    }

    func waitPast(day: Int, everyMinute: Bool) async {
        CreateService.shared.socialUserID = user
        offline()
        let saved = savedMark
        TestClock.restart(wall: (saved.first ?? realPass) + 30, uptime: max(100, (saved.count > 1 ? saved[1] : 60) + 40))
        await Lantern.refresh()
        var open = allowed
        for _ in 0..<(everyMinute ? 60 : 0) {
            TestClock.pass(60)
            open = allowed || open
        }
        let when = everyMinute ? "checked every minute for an hour" : "checked at launch"
        expect(CreateService.shared.passAsked == 1, "wait-past attack day \(day): the launch after a restart asks the server")
        expect(!open, "wait-past attack day \(day) (a feature \(when)): a restart, a wait until the running clock "
               + "passes the saved one and the clock set 30 s past the last time seen give no extras")
    }

    func waitNone() async {
        CreateService.shared.socialUserID = user
        CreateService.shared.passAnswer = { _ in nil }
        TestClock.restart(wall: realPass + 30, uptime: 100)
        await Lantern.refresh()
        expect(CreateService.shared.passAsked == 1, "wait-past attack with the network on: the launch after a restart asks once")
        expect(!allowed, "wait-past attack with the network on: the server's no-pass answer leaves no extras")
    }

    func clockBack() async {
        CreateService.shared.socialUserID = user
        offline()
        TestClock.set(wall: realPass + 600 - 60, uptime: 60 + 600)
        await Lantern.refresh()
        if TestClock.readable {
            expect(CreateService.shared.passAsked == 0 && allowed,
                   "with the boot id, the clock set back a minute without a restart (inside the 5-minute slack) costs nothing: no call, the extras stay on")
            TestClock.set(wall: realPass, uptime: 60 + 660)
            await Lantern.refresh()
            expect(CreateService.shared.passAsked == 1 && !allowed,
                   "with the boot id, the clock set back more than 5 minutes is still refused by the running clock, and the next foreground asks")
        } else {
            expect(CreateService.shared.passAsked == 1, "the clock set back a minute without a restart: the next foreground asks the server")
            expect(!allowed, "the clock set back a minute without a restart (inside the 5-minute slack): the held pass waits for the server")
        }
        TestClock.pass(60)
        expect(!allowed, "the clock set back without a restart: still no extras a minute later while offline")
        online()
        await Lantern.refresh()
        expect(CreateService.shared.passAsked == 2 && allowed, "the clock set back without a restart: a fresh pass from the server brings the extras back")
    }

    func clockAhead() async {
        CreateService.shared.socialUserID = user
        offline()
        TestClock.set(wall: realPass + 600 + 3600, uptime: 60 + 600)
        await Lantern.refresh()
        if TestClock.readable {
            expect(CreateService.shared.passAsked == 0 && allowed,
                   "with the boot id, the clock set an hour ahead without a restart is not a restart: no call, the extras stay on")
        } else {
            expect(CreateService.shared.passAsked == 1 && !allowed,
                   "the clock set an hour ahead without a restart: the held pass waits for the server too")
        }
    }

    func bootDrift() async {
        CreateService.shared.socialUserID = user
        online()
        TestClock.set(wall: realPass + 3600 + 1.5, uptime: 60 + 3600)
        await Lantern.refresh()
        var open = allowed
        for _ in 0..<30 {
            TestClock.pass(60)
            open = open && allowed
        }
        expect(open && CreateService.shared.passAsked == 0,
               "network time moving the boot time by 1.5 s (inside the 2 s slack) keeps the pass, with no call")
        TestClock.set(wall: TestClock.wall + 2, uptime: TestClock.uptime)
        await Lantern.refresh()
        if TestClock.readable {
            expect(CreateService.shared.passAsked == 0 && allowed,
                   "with the boot id, network time moving the boot time by 3.5 s in all costs nothing: no call, the extras stay on")
        } else {
            expect(CreateService.shared.passAsked == 1 && allowed,
                   "network time moving the boot time by 3.5 s in all is one call to the server, and the extras stay on")
        }
    }

    func alignedPaid() async {
        fresh(as: user)
        TestClock.restart(wall: realPass, uptime: 900)
        online()
        await Lantern.refresh()
        expect(CreateService.shared.passAsked == 1 && allowed, "the last real pass comes 15 minutes after a restart")
        KeychainStore.backUp()
    }

    func aligned(day: Int, everyMinute: Bool, restore: Bool = false) async {
        CreateService.shared.socialUserID = user
        offline()
        if restore { KeychainStore.restoreBackup() }
        let saved = savedMark
        let uptime = (saved.count > 1 ? saved[1] : 900) + 5
        let booted = saved.count > 2 ? saved[2] : realPass - 900
        TestClock.restart(wall: booted + uptime, uptime: uptime)
        await Lantern.refresh()
        var open = allowed
        for _ in 0..<(everyMinute ? (restore ? 180 : 60) : 0) {
            TestClock.pass(60)
            open = allowed || open
        }
        let how = restore ? "a same-phone backup restored before a 3-hour session checked every minute"
            : everyMinute ? "a feature checked every minute for an hour" : "a feature checked at launch"
        if TestClock.readable {
            expect(CreateService.shared.passAsked == 1, "lined-up boot time day \(day): the launch after a restart asks the server")
            expect(!open, "lined-up boot time day \(day) (\(how)): a restart, the clock set so the boot time matches the saved one "
                   + "and a wait past the saved running clock give no extras: the boot id is new")
        } else {
            expect(open && CreateService.shared.passAsked == 0, "lined-up boot time day \(day) (\(how)), boot id unreadable: the "
                   + "fallback boot-time rule is beaten by lining the boot time up again, with no call (its known limit; "
                   + "TODO: a cap on cold launches if the phone cannot read the id)")
        }
    }

    func settle() async {
        for _ in 0..<20 { await Task.yield() }
    }

    func stepClock(notice: Bool) {
        TestClock.set(wall: TestClock.wall + 2.5, uptime: TestClock.uptime)
        if notice { NotificationCenter.default.post(name: .NSSystemClockDidChange, object: nil) }
    }

    func onFor(minutes count: Int) async -> Int {
        var minutes = 0
        for _ in 0..<count {
            TestClock.pass(60)
            if allowed { minutes += 1 }
            await settle()
        }
        return minutes
    }

    func steppedSession(online isOnline: Bool) async {
        CreateService.shared.socialUserID = user
        if isOnline { online() } else { offline() }
        TestClock.set(wall: realPass + 600, uptime: 660)
        Lantern.start()
        await settle()
        expect(allowed && CreateService.shared.passAsked == 0, "ten minutes into a session the extras are on, with no call at launch")
        stepClock(notice: true)
        await settle()
        #if DEBUG
        let logged = TouchLog.lines.filter { $0.hasPrefix("boot check ") }
        let said = "boot id " + (TestClock.readable ? "read" : "unreadable")
        expect(logged.count == 2 && logged[0].hasPrefix("boot check launch: kern.boottime ")
               && logged[1].hasPrefix("boot check clock changed: kern.boottime ")
               && logged.allSatisfy { $0.hasSuffix(said) && !$0.contains(TestClock.bootIDAt) },
               "Debug builds log a boot check at launch and at a clock change, saying whether the boot id was read, never the id: \(logged)")
        #endif
        let net = isOnline ? "online" : "offline"
        if TestClock.readable {
            let minutes = await onFor(minutes: 60)
            expect(minutes == 60 && CreateService.shared.passAsked == 0,
                   "with the boot id, network time stepping the clock 2.5 s mid-session (\(net)) costs nothing: on \(minutes)/60 minutes, no call")
            return
        }
        guard isOnline else {
            expect(CreateService.shared.passAsked == 1 && !allowed,
                   "boot id unreadable, offline: the clock-change notice tries the server once at once, and the extras stay off")
            let minutes = await onFor(minutes: 10)
            let tries = CreateService.shared.passAsked
            expect(minutes == 0 && tries <= 11, "offline, the extras stay off until online, with at most one try per check 30 s apart (\(tries) tries)")
            online()
            networkBack()
            TestClock.pass(60)
            expect(!allowed, "back online, a check still answers at once (off) and starts one ask")
            await settle()
            expect(CreateService.shared.passAsked == tries + 1 && allowed, "back online, that ask's fresh pass brings the extras back")
            return
        }
        expect(CreateService.shared.passAsked == 1 && allowed,
               "boot id unreadable: a 2.5 s step mid-session, online: the clock-change notice asks the server at once and its fresh pass brings the extras back")
        TestClock.pass(60)
        stepClock(notice: false)
        expect(!allowed, "boot id unreadable: a step seen first by a check answers at once (off)")
        await settle()
        expect(CreateService.shared.passAsked == 2 && allowed, "boot id unreadable: that check starts one ask, and its fresh pass brings the extras back")
        let minutes = await onFor(minutes: 60)
        expect(minutes == 60 && CreateService.shared.passAsked == 2,
               "the rest of the session stays on with no more calls (on \(minutes)/60 minutes, \(CreateService.shared.passAsked) calls)")
    }

    func backOnline() async {
        CreateService.shared.socialUserID = user
        offline()
        TestClock.restart(wall: realPass + 7200, uptime: 60)
        Lantern.start()
        await settle()
        expect(CreateService.shared.passAsked == 1 && !allowed, "a restart with no network: the launch asks and the extras wait")
        online()
        TestClock.pass(60)
        expect(!allowed, "the network back while the app stays open: a check answers at once and starts one ask")
        await settle()
        expect(CreateService.shared.passAsked == 2 && allowed, "the network back while the app stays open: the extras return without a new foreground")
        _ = await onFor(minutes: 5)
        expect(CreateService.shared.passAsked == 2, "once the server has answered, checks start no more asks")
    }

    func harvested(day: Int, nonce: Bool) async {
        CreateService.shared.socialUserID = user
        let issued = realPass + TimeInterval(day) * 3600
        let taken = pass(iat: issued, nonce: nonce ? Lantern.freshNonce() : nil)
        CreateService.shared.passAnswer = { _ in taken }
        TestClock.restart(wall: issued + 60, uptime: 100)
        await Lantern.refresh()
        var open = allowed
        for _ in 0..<60 {
            TestClock.pass(60)
            open = allowed || open
        }
        let kind = nonce ? "with another request's nonce" : "with no nonce"
        expect(CreateService.shared.passAsked == 1, "harvest day \(day): the launch after a restart asks the server")
        expect(heldPass == taken, "harvest day \(day): a harvested pass newer than any seen is kept, but only raises the last time seen")
        expect(!open, "harvest day \(day): a pass fetched while paying (\(kind)) and handed back after a restart gives no extras")
    }

    func lateReply() async {
        CreateService.shared.socialUserID = user
        let asked = realPass + 86400 + 120
        TestClock.set(wall: asked, uptime: 60 + 86400 + 120)
        var issued: TimeInterval = 0
        CreateService.shared.passAnswer = { nonce in
            issued = TestClock.wall
            let token = self.pass(iat: issued, nonce: nonce)
            TestClock.set(wall: TestClock.wall + 60, uptime: TestClock.uptime + 5 * 86400 + 60)
            return token
        }
        await Lantern.refresh()
        expect(CreateService.shared.passAsked == 1, "a pass a day old is renewed")
        expect(heldPass != nil && markTime >= issued + 4 * 86400,
               "a reply carrying the nonce but held back 5 days (the clock set back meanwhile) does not set the last time seen back")
        expect(!allowed, "a reply delivered 5 days of running time after its request is not fresh: no extras with the clock set back")
    }

    func slowReply() async {
        CreateService.shared.socialUserID = user
        TestClock.restart(wall: realPass + 7200, uptime: 100)
        CreateService.shared.passAnswer = { nonce in
            let token = self.pass(iat: TestClock.wall, nonce: nonce)
            TestClock.pass(50)
            return token
        }
        await Lantern.refresh()
        expect(CreateService.shared.passAsked == 1 && allowed, "after a restart, a reply carrying the nonce 50 s after its request is fresh")
    }

    func freeAhead() async {
        fresh(as: user)
        TestClock.set(wall: realPass + 365 * 86400, uptime: longRun)
        await Lantern.refresh()
        expect(CreateService.shared.passAsked == 1 && !allowed, "a free user with the clock a year ahead gets no pass")
        TestClock.set(wall: realPass + 60, uptime: longRun + 120)
        CreateService.shared.claimAnswer = { _, nonce in self.pass(iat: TestClock.wall, nonce: nonce) }
        let bought = (try? await Lantern.buy(Product(id: "backroom.lantern.month"))) ?? false
        expect(bought && allowed, "a free user who once had the clock a year ahead and fixed it gets the extras after buying")
        TestClock.pass(86400)
        online()
        await Lantern.refresh()
        expect(allowed, "and the next day too")
    }

    func isNonce(_ text: String) -> Bool {
        text.count == 22 && Lantern.unpadded(text)?.count == 16
    }

    func setAhead(thenFixAt wall: TimeInterval) {
        TestClock.set(wall: realPass + 365 * 86400, uptime: TestClock.uptime + 60)
        _ = allowed
        TestClock.set(wall: wall, uptime: TestClock.uptime + 60)
    }

    func heal() async {
        CreateService.shared.socialUserID = user
        online()
        TestClock.set(wall: realPass + 600, uptime: longRun + 600)
        expect(allowed, "a paying phone has the extras")
        setAhead(thenFixAt: realPass + 720)
        expect(!allowed, "with the clock a year ahead for a minute and then fixed, the extras are off")
        await Lantern.refresh()
        expect(CreateService.shared.passAsked == 1 && allowed,
               "the next refresh asks, and the server's pass carrying the app's nonce brings the extras back the same day")
        expect(markTime < realPass + 86400, "the fresh pass sets the last time seen back to its issue time")
        let healed = heldPass
        expect(healed.flatMap { Lantern.unpadded($0.split(separator: ".")[0]) }.map { String(decoding: $0, as: UTF8.self) }?
               .hasSuffix(",\"n\":\"\(CreateService.shared.passNonces.last ?? "-")\"}") == true,
               "the pass kept carries the nonce last, after exp, and still verifies")

        setAhead(thenFixAt: realPass + 840)
        CreateService.shared.passAnswer = { _ in healed }
        await Lantern.refresh()
        expect(CreateService.shared.passAsked == 2, "with the clock behind the last time seen the refresh asks")
        expect(markTime >= realPass + 365 * 86400 && !allowed, "a replayed pass with an old nonce does not lower the last time seen")
        CreateService.shared.passAnswer = { _ in self.pass(iat: TestClock.wall) }
        TestClock.pass(60)
        await Lantern.refresh()
        expect(markTime >= realPass + 365 * 86400 && !allowed,
               "a newer pass with no nonce (an older server) is kept but only raises the last time seen")
        online()
        TestClock.pass(60)
        await Lantern.refresh()
        expect(allowed, "the next fresh pass heals it again")

        let sent = CreateService.shared.passNonces
        expect(sent.count == 4 && sent.allSatisfy(isNonce), "every ask carries a nonce: 16 random bytes in 22 base64url characters")
        CreateService.shared.claimAnswer = { _, nonce in self.pass(iat: TestClock.wall, nonce: nonce) }
        setAhead(thenFixAt: realPass + 1200)
        let bought = (try? await Lantern.buy(Product(id: "backroom.lantern.year"))) ?? false
        expect(bought && allowed, "a claim answered with the claim's own nonce heals the last time seen too")
        let claimed = CreateService.shared.claimNonces
        expect(claimed.count == 1 && claimed.allSatisfy(isNonce) && Set(sent + claimed).count == sent.count + claimed.count,
               "every request has its own nonce")
    }

    func restartSameSecond() async {
        CreateService.shared.socialUserID = user
        TestClock.restart(wall: realPass + 30, uptime: 60)
        CreateService.shared.passAnswer = { nonce in self.pass(iat: self.realPass, nonce: nonce) }
        await Lantern.refresh()
        expect(allowed, "after a restart, a pass carrying the nonce the app just sent counts even when it is no newer")
    }

    func race(claimFirst: Bool) async {
        fresh(as: user)
        let claimSent = Gate(), claimBack = Gate(), passSent = Gate(), passBack = Gate()
        CreateService.shared.claimAnswer = { _, nonce in
            claimSent.open()
            await claimBack.wait()
            return self.pass(iat: TestClock.wall, nonce: nonce)
        }
        CreateService.shared.passAnswer = { _ in
            passSent.open()
            await passBack.wait()
            return nil
        }
        let buy = { Task { (try? await Lantern.buy(Product(id: "backroom.lantern.month"))) ?? false } }
        let ask = { Task { await Lantern.refresh() } }
        let buying = claimFirst ? buy() : nil
        if claimFirst { await claimSent.wait() }
        let refreshing = ask()
        await passSent.wait()
        let bought = buying ?? buy()
        await claimSent.wait()
        claimBack.open()
        let order = claimFirst ? "a claim in flight, then a refresh" : "a refresh in flight, then a claim"
        expect(await bought.value && allowed, "\(order): the claim's pass allows the extras")
        passBack.open()
        await refreshing.value
        expect(allowed && heldPass != nil, "\(order): the refresh's late no-pass answer leaves the claim's pass")
        expect(quietSaved == nil, "\(order): the refresh's late no-pass answer starts no quiet time")
    }

    func grantFree() async {
        fresh(as: user)
        await Lantern.refresh()
        expect(CreateService.shared.passAsked == 1 && quietSaved != nil, "a free user's no-pass answer starts the quiet time")
    }

    func grantRestore() async {
        CreateService.shared.socialUserID = user
        online()
        await Lantern.refresh()
        expect(CreateService.shared.passAsked == 0 && !allowed, "a plan granted on the server waits out the quiet time at launch")
        try? await Lantern.restore()
        expect(quietSaved == nil, "Restore ends the quiet time")
        expect(CreateService.shared.passAsked == 1 && allowed, "Restore with nothing to claim asks the server at once and gets the granted pass")
    }

    var quietSaved: String? { KeychainStore.rawRead(account: "lantern.e") }

    func quietFree() async {
        fresh(as: user)
        await Lantern.refresh()
        expect(CreateService.shared.passAsked == 1, "a free user with no pass is asked once")
        expect(quietSaved?.hasPrefix(user + " ") == true, "the no-pass answer starts a quiet time kept in the Keychain")
    }

    func quietBusy() async {
        fresh(as: user)
        CreateService.shared.passAnswer = { _ in throw CreateService.APIError(message: "too many devices", status: 409) }
        await Lantern.refresh()
        expect(CreateService.shared.passAsked == 1, "a user at the device limit is asked once")
        expect(quietSaved?.hasPrefix(user + " ") == true, "the too-many-devices answer starts the quiet time too")
    }

    func quietAgain() async {
        CreateService.shared.socialUserID = user
        CreateService.shared.passAnswer = { _ in nil }
        await Lantern.refresh()
        expect(CreateService.shared.passAsked == 0, "the quiet time holds across a relaunch: the server is not asked again")
    }

    func asks(quiet planted: String?, as account: String? = nil, force: Bool = false,
              before: () -> Void = {}) async -> Bool {
        Lantern.forget()
        CreateService.shared.socialUserID = account ?? user
        CreateService.shared.passAnswer = { _ in nil }
        CreateService.shared.passAsked = 0
        if let planted { KeychainStore.rawSave(planted, account: "lantern.e") }
        before()
        await Lantern.refresh(force: force)
        return CreateService.shared.passAsked > 0
    }

    func quietRules() async {
        fresh(as: user)
        let started = "\(user) \(Int64(now - 3600))"
        expect(await asks(quiet: started) == false, "an hour into the quiet time the server is not asked")
        expect(await asks(quiet: started, force: true), "a forced refresh asks during the quiet time")
        expect(await asks(quiet: started, as: otherUser), "another account is asked during someone else's quiet time")
        expect(await asks(quiet: "\(user) \(Int64(now - Lantern.quietAfterNone - 60))"), "after 6 hours the server is asked again")
        expect(await asks(quiet: "\(user) \(Int64(now + 3600))"), "a quiet time that starts later than now (clock set back) asks")
        expect(await asks(quiet: "\(user)"), "a broken quiet time asks")
        expect(await asks(quiet: started) { Lantern.forget() }, "sign-out ends the quiet time")
        expect(await asks(quiet: started) { KeychainStore.forgetLeftovers(Lantern.leftoverAccounts) },
               "a reinstall ends the quiet time")
        expect(await asks(quiet: started) { Lantern.keep(self.pass(iat: self.now - 120), for: self.user); KeychainStore.rawDelete(account: "lantern.a") },
               "a new pass ends the quiet time")
    }

    var claims: [String] { CreateService.shared.claimAsked }

    func failing(_ status: Int) -> @MainActor (String, String?) async throws -> String? {
        { _, _ in throw CreateService.APIError(message: "refused", status: status) }
    }

    func claimRetry() async {
        fresh(as: user)
        Lantern.keep(nil, for: user)
        expect(quietSaved != nil, "a free user starts in the quiet time")
        CreateService.shared.claimAnswer = failing(500)
        let bought = (try? await Lantern.buy(Product(id: "backroom.lantern.month"))) ?? true
        expect(!bought && !allowed, "a claim the server could not answer gives no pass")
        expect(claims.count == 1, "the purchase is claimed once")
        expect(Shop.saved.finished.isEmpty, "a purchase whose claim failed is left unfinished")
        expect(quietSaved == nil, "a purchase ends the quiet time")
        CreateService.shared.claimAnswer = { _, nonce in self.pass(iat: self.now - 30, nonce: nonce) }
        await Lantern.refresh()
        expect(claims.count == 2, "the next foreground claims the purchase again")
        expect(Shop.saved.finished.count == 1, "a purchase claimed at the next foreground is finished")
        expect(allowed, "the pass from the retried claim allows the extras at once")
        expect(CreateService.shared.passAsked == 0, "the retried claim's answer is the pass: no second call")
    }

    func claimSignedOut() async {
        fresh(as: nil)
        let year = Shop.add("backroom.lantern.year", token: UUID(uuidString: user))
        Lantern.listen()
        await Shop.untilDrained()
        expect(claims.isEmpty, "with nobody signed in nothing is claimed")
        expect(!Shop.isFinished(year), "a purchase handed over while signed out is left unfinished")
        CreateService.shared.socialUserID = user
        CreateService.shared.claimAnswer = { _, nonce in self.pass(iat: self.now - 20, nonce: nonce) }
        await Lantern.refresh()
        expect(claims == ["jws-\(year.id)"], "signing in claims the purchase handed over while signed out")
        expect(Shop.isFinished(year) && allowed, "that claim finishes the purchase and allows the extras")
    }

    func claimDown() async {
        fresh(as: user)
        CreateService.shared.claimAnswer = failing(503)
        _ = try? await Lantern.buy(Product(id: "backroom.lantern.keep"))
        expect(claims.count == 1 && Shop.saved.finished.isEmpty, "a claim that fails leaves the purchase for the next launch")
    }

    func claimLaunch() async {
        CreateService.shared.socialUserID = user
        CreateService.shared.claimAnswer = { _, nonce in self.pass(iat: self.now - 10, nonce: nonce) }
        Lantern.listen()
        await Shop.untilDrained()
        expect(claims.count == 1, "the next launch claims the unfinished purchase StoreKit hands over")
        expect(Shop.open.isEmpty && allowed, "that claim finishes it and allows the extras")
    }

    func launch() async {
        Lantern.listen()
        await Shop.untilDrained()
    }

    func refusedFirst() async {
        fresh(as: user)
        let tokenless = Shop.add("backroom.lantern.month", token: nil)
        CreateService.shared.claimAnswer = failing(403)
        await launch()
        expect(claims.count == 1, "a purchase with no account token is sent to the server once")
        expect(!Shop.isFinished(tokenless), "a purchase the server refused is left unfinished, so StoreKit keeps it")
        expect(!allowed, "a refused purchase gives no pass")
    }

    func refusedAgain() async {
        CreateService.shared.socialUserID = user
        CreateService.shared.claimAnswer = failing(403)
        await launch()
        expect(claims.isEmpty, "a purchase the server refused is not sent again at the next launch")
        try? await Lantern.restore()
        expect(claims.count == 1 && Shop.saved.synced == 1, "Restore sends a refused purchase again")
        expect(Shop.open.count == 1, "a purchase refused again on Restore is still left unfinished")
        CreateService.shared.claimAnswer = { _, nonce in self.pass(iat: self.now - 40, nonce: nonce) }
        try? await Lantern.restore()
        expect(claims.count == 2 && Shop.open.isEmpty && allowed, "once the server takes it, Restore finishes it")
    }

    func refusedLater() async {
        fresh(as: user)
        let tokenless = Shop.add("backroom.lantern.year", token: nil)
        KeychainStore.rawSave("\(user) \(tokenless.id):\(Int64(now - 8 * 86400))", account: "lantern.f")
        CreateService.shared.claimAnswer = failing(403)
        await launch()
        expect(claims.count == 1, "a week after it was refused, a purchase is sent once more")
        let saved = KeychainStore.rawRead(account: "lantern.f") ?? ""
        expect(saved.hasPrefix(user + " \(tokenless.id):") && !saved.contains(String(Int64(now - 8 * 86400))),
               "the new refusal is remembered from now")
        KeychainStore.forgetLeftovers(Lantern.leftoverAccounts)
        expect(KeychainStore.rawRead(account: "lantern.f") == nil, "a reinstall forgets the refusals")
    }

    func renewalsFirst() async {
        fresh(as: user)
        _ = Shop.add("backroom.lantern.month", token: nil)
        CreateService.shared.claimAnswer = failing(403)
        await launch()
        expect(claims.count == 1, "a purchase with no account token is sent once and refused")
    }

    func renewalsAgain() async {
        CreateService.shared.socialUserID = user
        CreateService.shared.claimAnswer = failing(403)
        guard let original = Shop.saved.bought.first else { return expect(false, "the refused purchase is still there") }
        for _ in 0..<30 { _ = Shop.add("backroom.lantern.month", token: nil, renewing: original) }
        await launch()
        expect(claims.isEmpty, "30 monthly renewals of a refused purchase cause no claim at launch within the 7 days")
        expect(Shop.open.count == 31, "the renewals stay unfinished, so StoreKit keeps them")
        let kept = (KeychainStore.rawRead(account: "lantern.f") ?? "").split(separator: " ")
        expect(kept.count == 2, "the refusal is remembered once, for the original purchase")
    }

    func renewalsWeekLater() async {
        CreateService.shared.socialUserID = user
        CreateService.shared.claimAnswer = failing(403)
        TestClock.wallAt = now + 8 * 86400
        await launch()
        expect(claims.count == 1, "a week later one renewal of the refused purchase is sent, not all of them")
    }

    func refusedOther() async {
        fresh(as: otherUser)
        let theirs = Shop.add("backroom.lantern.keep", token: UUID(uuidString: user))
        CreateService.shared.claimAnswer = failing(403)
        await launch()
        expect(claims.count == 1 && !Shop.isFinished(theirs), "another account's purchase is refused and left unfinished")
    }

    func refusedOwner() async {
        CreateService.shared.socialUserID = user
        CreateService.shared.claimAnswer = { _, nonce in self.pass(iat: self.now - 50, nonce: nonce) }
        await launch()
        expect(claims.count == 1 && Shop.open.isEmpty && allowed,
               "the purchase's own account claims it at its next launch on this phone")
    }

    func refusedTaken() async {
        fresh(as: user)
        let taken = Shop.add("backroom.lantern.month", token: UUID(uuidString: user))
        CreateService.shared.claimAnswer = failing(409)
        await launch()
        expect(claims.count == 1 && Shop.isFinished(taken), "a purchase tied to another account is finished")
    }

    func uncheckedFirst() async {
        fresh(as: user)
        let unchecked = Shop.add("backroom.lantern.month", token: UUID(uuidString: user))
        CreateService.shared.claimAnswer = failing(400)
        await launch()
        expect(claims.count == 1 && !Shop.isFinished(unchecked), "a purchase the server could not check is left unfinished")
        await Lantern.refresh()
        expect(claims.count == 1, "a purchase the server could not check is not sent again at every foreground")
    }

    func uncheckedAgain() async {
        CreateService.shared.socialUserID = user
        CreateService.shared.claimAnswer = failing(400)
        await launch()
        expect(claims.count == 1, "a purchase the server could not check is sent again at the next launch")
    }

    func idText(_ id: String?) -> String { id.map { " \($0)" } ?? "" }

    func zeroBootID() {
        fresh(as: user)
        let zero = "00000000-0000-0000-0000-000000000000"
        expect(Lantern.bootID(zero) == nil && Lantern.bootID("0000") == nil && Lantern.bootID("-0-") == nil,
               "an all-zero boot id counts as none")
        expect(Lantern.bootID(kernel: zero.utf8CString.map { $0 }) == nil, "an all-zero boot id from the kernel counts as none")
        expect(Lantern.bootID("0F00D000-0000-4000-8000-000000000001") != nil, "a boot id with zeros in it is still read")
        let boot = Lantern.sinceBoot(), started = TestClock.boot
        expect(Lantern.Mark(saved: "\(Int64(now)) \(boot) \(started) \(zero)") == nil,
               "a saved last time seen carrying an all-zero boot id is not read")
    }

    func oneSidedBootID() {
        fresh(as: user)
        served(iat: now - 3600)
        expect(allowed, "a fresh pass allows the extras")
        let boot = Lantern.sinceBoot(), started = TestClock.boot
        let other = TestClock.bootID == nil ? " 0F00D000-0000-4000-8000-00000000BEEF" : ""
        KeychainStore.rawSave("\(Int64(now)) \(boot - 120) \(started)\(other)", account: "lantern.b")
        expect(!allowed, TestClock.bootID == nil
               ? "a last time seen saved with a boot id, at a launch that cannot read one, counts as a restart"
               : "a last time seen saved without a boot id, at a launch that reads one, counts as a restart")
    }

    func networkBack() {
        NotificationCenter.default.post(name: .AMRNetworkPathChanged, object: nil)
    }

    func offlineBackoff() async {
        CreateService.shared.socialUserID = user
        offline()
        TestClock.restart(wall: realPass + 7200, uptime: 60)
        Lantern.start()
        await settle()
        expect(CreateService.shared.passAsked == 1 && !allowed, "a restart with no network: the launch asks once and the extras wait")
        let minutes = await onFor(minutes: 60)
        let tries = CreateService.shared.passAsked - 1
        expect(minutes == 0 && tries <= 10,
               "an hour offline with a screen checking every minute: the asks back off (\(tries) tries, at most 10)")
        online()
        networkBack()
        await settle()
        expect(CreateService.shared.passAsked == tries + 2 && allowed,
               "the network coming back asks at once, and its fresh pass brings the extras back")
        TestClock.pass(60)
        _ = allowed
        await settle()
        expect(CreateService.shared.passAsked == tries + 2, "once the server has answered, checks start no more asks")
    }

    func clockInGap() async {
        fresh(as: user)
        TestClock.set(wall: realPass, uptime: longRun)
        online()
        Lantern.start()
        await Lantern.refresh(force: true)
        expect(CreateService.shared.passAsked == 1 && allowed, "a paying phone online has the extras")
        TestClock.set(wall: realPass - 600 + 10, uptime: longRun + 10)
        NotificationCenter.default.post(name: .NSSystemClockDidChange, object: nil)
        await settle()
        expect(CreateService.shared.passAsked == 1, "a clock change 10 s after an ask waits out the 30 s between asks")
        expect(!allowed, "with the clock set back 10 minutes the held pass is refused")
        TestClock.pass(60)
        _ = allowed
        await settle()
        expect(CreateService.shared.passAsked == 2 && allowed,
               "a clock change that came within 30 s of the last ask is asked about at the next check after the gap, and its fresh pass heals it")
        #if DEBUG
        let logged = TouchLog.lines.filter { $0.hasPrefix("boot check ") }
        let match = TestClock.bootID == nil ? "no boot id saved" : "saved boot id same"
        expect(logged.count == 2 && logged[1].contains(", \(match), "),
               "Debug builds say whether the boot id matched the saved one (\(match)): \(logged)")
        #endif
    }

    func savedIDLaunch() async {
        CreateService.shared.socialUserID = user
        offline()
        TestClock.restart(wall: realPass + 7200, uptime: 60)
        Lantern.start()
        await settle()
        #if DEBUG
        let match = TestClock.bootID == nil ? "no boot id saved" : "saved boot id differs"
        let logged = TouchLog.lines.filter { $0.hasPrefix("boot check launch: ") }
        expect(logged.count == 1 && logged[0].contains(", \(match), ") && !logged[0].contains(TestClock.bootIDAt),
               "after a restart Debug builds say the boot id differs from the saved one, never the id (\(match)): \(logged)")
        #endif
    }
}

guard CommandLine.arguments.count >= 3,
      let raw = FileManager.default.contents(atPath: CommandLine.arguments[1]),
      let shared = try? JSONDecoder().decode(SharedKey.self, from: raw),
      let signer = try? Curve25519.Signing.PrivateKey(rawRepresentation: bytes(hex: shared.test_seed_hex)) else {
    print("FAIL the Lantern device test needs the shared test key and a step")
    exit(1)
}
let phone = Phone(signer: signer)
let day = CommandLine.arguments.dropFirst(3).first.flatMap { Int($0) } ?? 0
switch CommandLine.arguments[2] {
case "replay":
    await phone.replay()
    phone.honest()
case "clock":
    phone.clock()
case "restart-paid":
    await phone.restartPaid()
case "restart-launch":
    await phone.restartAttack(day: day, everyMinute: false)
case "restart-minutes":
    await phone.restartAttack(day: day, everyMinute: true)
case "restart-honest":
    await phone.honestDay(day, restart: true)
case "steady-honest":
    await phone.honestDay(day, restart: false, online: day != 4)
case "restart-offline":
    await phone.restartOffline()
case "wait-paid":
    await phone.waitPaid()
case "wait-launch":
    await phone.waitPast(day: day, everyMinute: false)
case "wait-minutes":
    await phone.waitPast(day: day, everyMinute: true)
case "wait-none":
    await phone.waitNone()
case "aligned-paid":
    await phone.alignedPaid()
case "aligned-launch":
    await phone.aligned(day: day, everyMinute: false)
case "aligned-minutes":
    await phone.aligned(day: day, everyMinute: true)
case "restore-day":
    await phone.aligned(day: day, everyMinute: true, restore: true)
case "step-online":
    await phone.steppedSession(online: true)
case "step-offline":
    await phone.steppedSession(online: false)
case "back-online":
    await phone.backOnline()
case "harvest-plain":
    await phone.harvested(day: day, nonce: false)
case "harvest-other":
    await phone.harvested(day: day, nonce: true)
case "late-reply":
    await phone.lateReply()
case "slow-reply":
    await phone.slowReply()
case "clock-back":
    await phone.clockBack()
case "clock-ahead":
    await phone.clockAhead()
case "boot-drift":
    await phone.bootDrift()
case "free-ahead":
    await phone.freeAhead()
case "heal":
    await phone.heal()
case "grant-free":
    await phone.grantFree()
case "grant-restore":
    await phone.grantRestore()
case "race":
    await phone.race(claimFirst: true)
    await phone.race(claimFirst: false)
case "restart-same-second":
    await phone.restartSameSecond()
case "quiet-free":
    await phone.quietFree()
case "quiet-busy":
    await phone.quietBusy()
case "quiet-again":
    await phone.quietAgain()
case "quiet-rules":
    await phone.quietRules()
case "claim-retry":
    await phone.claimRetry()
case "claim-signed-out":
    await phone.claimSignedOut()
case "claim-down":
    await phone.claimDown()
case "claim-launch":
    await phone.claimLaunch()
case "refused-first":
    await phone.refusedFirst()
case "refused-again":
    await phone.refusedAgain()
case "refused-later":
    await phone.refusedLater()
case "renewals-first":
    await phone.renewalsFirst()
case "renewals-again":
    await phone.renewalsAgain()
case "renewals-week-later":
    await phone.renewalsWeekLater()
case "refused-other":
    await phone.refusedOther()
case "refused-owner":
    await phone.refusedOwner()
case "refused-taken":
    await phone.refusedTaken()
case "unchecked-first":
    await phone.uncheckedFirst()
case "unchecked-again":
    await phone.uncheckedAgain()
case "zero-boot-id":
    phone.zeroBootID()
case "one-sided-boot-id":
    phone.oneSidedBootID()
case "offline-backoff":
    await phone.offlineBackoff()
case "clock-in-gap":
    await phone.clockInGap()
case "saved-id-launch":
    await phone.savedIDLaunch()
default:
    print("FAIL unknown Lantern device step \(CommandLine.arguments[2])")
    exit(1)
}
if phone.failures == 0 { print("lantern \(CommandLine.arguments[2]) [\(TestClock.mode)]: ok") }
exit(phone.failures == 0 ? 0 : 1)
