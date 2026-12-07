import Foundation
#if canImport(CryptoKit)
import CryptoKit
#else
import Crypto
#endif

struct SharedPass: Decodable {
    let test_seed_hex: String
    let public_key: String
    let user: String
    let device: String
    let iat: Double
    let exp: Double
    let payload_json: String
    let token: String
}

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

func run(sharedPath: String?) -> Int32 {
    var failures: Int32 = 0
    func expect(_ ok: Bool, _ what: String) {
        if !ok {
            print("FAIL \(what)")
            failures += 1
        }
    }

    let user = "3f2b8c1e-7d4a-4e6b-9a1c-5b8e2d7f0a91"
    let otherUser = "9d1e0c2b-1111-4a2b-8c3d-4e5f6a7b8c9d"
    let device = Lantern.deviceHash(Data(repeating: 7, count: 32))
    let otherDevice = Lantern.deviceHash(Data(repeating: 8, count: 32))
    let iat: TimeInterval = 1_800_000_000
    let exp = iat + 7 * 86400
    let now = iat + 3600
    let signer = Curve25519.Signing.PrivateKey()
    let key = signer.publicKey.rawRepresentation

    func payload(v: String = "1", sub: String = user, dev: String = device, f: String = "[\"x\"]",
                 iat: TimeInterval = iat, exp: TimeInterval = exp) -> Data {
        Data("{\"v\":\(v),\"sub\":\"\(sub)\",\"dev\":\"\(dev)\",\"f\":\(f),\"iat\":\(Int64(iat)),\"exp\":\(Int64(exp))}".utf8)
    }
    func token(_ body: Data, by key: Curve25519.Signing.PrivateKey = signer) -> String {
        guard let signature = try? key.signature(for: body) else { return "" }
        return encoded(body) + "." + encoded(signature)
    }
    func check(_ token: String, key: Data = key, user: String = user, device: String = device,
               now: TimeInterval = now, mark: TimeInterval = 0) -> Set<String>? {
        Lantern.check(token: token, key: key, user: user, device: device, now: now, mark: mark)
    }

    let good = token(payload())
    expect(check(good) == ["x"], "a good pass gives its features")
    expect(check(good, now: iat - 300) == ["x"], "a pass issued up to 5 minutes ahead of the phone's clock is accepted")
    expect(check(good, now: exp - 1) == ["x"], "a pass works until its last second")
    expect(check(good, mark: now + 300) == ["x"], "a clock up to 5 minutes behind the last time seen is accepted")
    expect(check(token(payload(f: "[]"))) == [], "a pass with no features gives none")

    let parts = good.split(separator: ".").map(String.init)
    if parts.count == 2, let body = Lantern.unpadded(parts[0]), let signature = Lantern.unpadded(parts[1]) {
        var flippedBody = body
        flippedBody[20] ^= 0x01
        expect(check(encoded(flippedBody) + "." + parts[1]) == nil, "a flipped payload byte is refused")
        var flippedSignature = signature
        flippedSignature[10] ^= 0x01
        expect(check(parts[0] + "." + encoded(flippedSignature)) == nil, "a flipped signature byte is refused")
        flippedSignature = signature
        flippedSignature[63] ^= 0x80
        expect(check(parts[0] + "." + encoded(flippedSignature)) == nil, "a flipped last signature bit is refused")
    } else {
        expect(false, "the test pass decodes")
    }

    expect(check(good, user: otherUser) == nil, "a pass for another user is refused")
    expect(check(good, user: user.uppercased()) == nil, "a pass whose user differs only in case is refused")
    expect(check(token(payload(sub: otherUser))) == nil, "a pass made out to another user is refused")
    expect(check(good, device: otherDevice) == nil, "a pass for another device is refused")
    expect(check(token(payload(dev: otherDevice))) == nil, "a pass made out to another device is refused")
    expect(check(good, now: exp) == nil, "an expired pass is refused")
    expect(check(good, now: exp + 86400) == nil, "a long expired pass is refused")
    expect(check(good, now: iat - 301) == nil, "a pass issued more than 5 minutes in the future is refused")
    expect(check(token(payload(iat: now + 3600, exp: now + 86400))) == nil, "a pass issued an hour ahead is refused")
    expect(check(good, mark: now + 301) == nil, "a clock moved back is refused")
    expect(check(good, now: iat + 10, mark: exp + 86400) == nil, "a clock moved back before expiry is refused")
    expect(check(token(payload(v: "2"))) == nil, "a pass of another version is refused")
    expect(check(token(payload(v: "\"1\""))) == nil, "a pass whose version is text is refused")
    expect(check(token(payload(exp: iat + 8 * 86400))) == nil, "a pass longer than 7 days is refused")
    expect(check(token(payload(exp: iat))) == nil, "a pass that ends when it starts is refused")
    expect(check(token(payload(), by: Curve25519.Signing.PrivateKey())) == nil, "a pass signed by another key is refused")
    expect(check(good, now: .nan) == nil, "a clock that is not a number is refused")
    expect(check(good, mark: .infinity) == nil, "a mark that is not a number is refused")

    let nonce = "AAECAwQFBgcICQoLDA0ODw"
    let withNonce = Data("{\"v\":1,\"sub\":\"\(user)\",\"dev\":\"\(device)\",\"f\":[\"x\"],\"iat\":\(Int64(iat)),\"exp\":\(Int64(exp)),\"n\":\"\(nonce)\"}".utf8)
    expect(check(token(withNonce)) == ["x"], "a pass carrying the app's nonce last (the server's order) verifies")
    let nonceFirst = Data("{\"n\":\"\(nonce)\",\"v\":1,\"sub\":\"\(user)\",\"dev\":\"\(device)\",\"f\":[\"x\"],\"iat\":\(Int64(iat)),\"exp\":\(Int64(exp))}".utf8)
    expect(check(token(nonceFirst)) == ["x"], "the order of the pass fields does not matter")
    let nonceNumber = Data("{\"v\":1,\"sub\":\"\(user)\",\"dev\":\"\(device)\",\"f\":[\"x\"],\"iat\":\(Int64(iat)),\"exp\":\(Int64(exp)),\"n\":7}".utf8)
    expect(check(token(nonceNumber)) == nil, "a pass whose nonce is not text is refused")
    let nonceNull = Data("{\"v\":1,\"sub\":\"\(user)\",\"dev\":\"\(device)\",\"f\":[\"x\"],\"iat\":\(Int64(iat)),\"exp\":\(Int64(exp)),\"n\":null}".utf8)
    expect(check(token(nonceNull)) == ["x"], "a pass with an empty nonce reads as one with none")

    let placeholder = Data(base64Encoded: "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=") ?? Data([1])
    expect(placeholder == Data(count: 32), "the placeholder key is 32 zero bytes")
    expect(check(good, key: placeholder) == nil, "the placeholder key refuses every pass")
    let forged = "eyJ2IjoxLCJzdWIiOiIzZjJiOGMxZS03ZDRhLTRlNmItOWExYy01YjhlMmQ3ZjBhOTEiLCJkZXYiOiJhYWFhYWFhYWFhYWFhYWFhYWFh"
        + "YWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhIiwiZiI6WyJ4Il0sImlhdCI6MTgwMDAwMDAwMCwiZXhwIjoxODAwMDg2NDAwfQ."
        + "AQ" + String(repeating: "A", count: 84)
    expect(check(forged, key: placeholder, device: String(repeating: "a", count: 64), now: iat + 60) == nil,
           "a pass forged for the placeholder key (a weak point every signature fits) is refused")
    expect(Lantern.key.map { appKey in check(good, key: appKey) == nil } ?? true, "the app's key refuses a pass it did not sign")
    expect(check(good, key: Data(key.prefix(31))) == nil, "a short key is refused")
    expect(check(good, key: Data()) == nil, "an empty key is refused")

    let standard = good.contains("-") || good.contains("_")
        ? good.replacingOccurrences(of: "-", with: "+").replacingOccurrences(of: "_", with: "/")
        : "+" + good
    let garbage = ["", ".", "..", "a", "a.b", "a.b.c", good + ".", "." + good, good + "=", good + "==",
                   parts[0] + "=." + parts[1], standard, " " + good, good + "\n", parts[0],
                   String(repeating: "A", count: 10_000) + "." + parts[1],
                   encoded(Data("not json".utf8)) + "." + parts[1], token(Data("not json".utf8)),
                   token(Data("{}".utf8)), token(Data("[1]".utf8)), token(Data()),
                   token(Data("{\"v\":1,\"sub\":\"\(user)\",\"dev\":\"\(device)\",\"f\":[\"x\"],\"iat\":\(Int64(iat))}".utf8))]
    for (index, text) in garbage.enumerated() {
        expect(check(text) == nil, "garbage input \(index) is refused")
    }

    let started = 1_700_000_000.5
    let saved = Lantern.Mark(time: now, boot: 1000, booted: started)
    expect(saved.at(boot: 1000) == now, "the last time seen counts as saved at the same running time")
    expect(abs(saved.at(boot: 1060) - (now + 60 * (1 - Lantern.clockDrift))) < 1e-6,
           "the last time seen moves up by the running time since it was saved, less the allowed drift")
    expect(Lantern.clockDrift > 0 && Lantern.clockDrift <= 0.001, "the allowed drift of the running clock is at most 0.1%")
    let month = 30.0 * 86400
    expect(check(good, now: now, mark: Lantern.Mark(time: now - month, boot: 1000).at(boot: 1000 + month * 1.0005)) == ["x"],
           "a running clock 0.05% fast for a month in one boot does not lock out an honest phone")
    expect(saved.at(boot: 999) == now, "after a restart the last time seen counts as saved")
    expect(Lantern.Mark(time: now, boot: nil).at(boot: 5000) == now, "a last time seen with no running time counts as saved")
    expect(check(good, now: now, mark: saved.at(boot: 1000 + 7200)) == nil,
           "a clock that stood still for 2 hours of running time is refused")
    expect(check(good, now: now, mark: saved.at(boot: 1000 + 240)) == ["x"],
           "a clock 4 minutes behind the running time, inside the slack, is accepted")
    expect(check(good, now: now, mark: Lantern.Mark(time: now, boot: 9000).at(boot: 30)) == ["x"],
           "after a restart the clock is held only to the last time seen")
    expect(check(good, now: now, mark: Lantern.Mark(time: now + 3600, boot: 9000).at(boot: 30)) == nil,
           "after a restart a clock set back behind the last time seen is still refused")

    expect(saved.sameBoot(1000, booted: started, id: nil) && saved.sameBoot(90000, booted: started, id: nil),
           "the same boot: the running clock has not gone down and the boot time is the one saved")
    expect(saved.sameBoot(1100, booted: started + Lantern.bootSlack, id: nil) && saved.sameBoot(1100, booted: started - 1.5, id: nil),
           "a boot time within the 2 s slack (network time nudging the clock) is the same boot")
    expect(!saved.sameBoot(999, booted: started, id: nil), "a running clock below the saved one is a restart")
    expect(!saved.sameBoot(5000, booted: started + 10, id: nil), "a boot time 10 s off is a restart, even with the running clock past the saved one")
    expect(!saved.sameBoot(5000, booted: started - 3600, id: nil), "a clock set back an hour moves the boot time, and counts as a restart")
    expect(!saved.sameBoot(5000, booted: started + Lantern.bootSlack + 0.5, id: nil), "a boot time just past the slack is a restart")
    expect(!Lantern.Mark(time: now, boot: 1000).sameBoot(5000, booted: started, id: nil), "a last time seen with no boot time counts as another boot")
    expect(!Lantern.Mark(time: now, boot: nil, booted: started).sameBoot(5000, booted: started, id: nil),
           "a last time seen with no running time counts as another boot")
    expect(!saved.sameBoot(.nan, booted: started, id: nil) && !saved.sameBoot(5000, booted: .nan, id: nil),
           "a running time or boot time that is not a number is never the same boot")
    expect(Lantern.bootSlack > 0 && Lantern.bootSlack <= 2, "the boot time slack is at most 2 s")

    expect(saved.raised(to: now + 30, boot: 1000, booted: started, id: nil) == nil, "a step under a minute is not saved")
    expect(saved.raised(to: now + 30, boot: 1000, booted: started + 1, id: nil) == nil,
           "a step under a minute with the boot time inside the slack is not saved")
    expect(saved.raised(to: now + 30, boot: 1000, booted: started + 5, id: nil) == Lantern.Mark(time: now + 30, boot: 1000, booted: started + 5),
           "a boot time past the slack is saved at once, even for a small step")
    expect(saved.raised(to: now + 120, boot: 1000, booted: started, id: nil) == Lantern.Mark(time: now + 120, boot: 1000, booted: started),
           "the phone's clock raises the last time seen")
    expect(saved.raised(to: now - 5000, boot: 1100, booted: started, id: nil).map { $0.time >= saved.at(boot: 1100) } ?? true,
           "a clock behind the last time seen never lowers it")
    expect(saved.raised(to: now + 5000, boot: 1100, booted: started, id: nil) == Lantern.Mark(time: now + 5000, boot: 1100, booted: started),
           "a clock ahead of the running time raises the last time seen to the clock")
    expect(saved.raised(to: now - 5000, boot: 10, booted: started + 9000, id: nil) == Lantern.Mark(time: now, boot: 10, booted: started + 9000),
           "after a restart the last time seen is saved again with the new running time and boot time, never lower")
    expect(Lantern.Mark(time: now, boot: nil).raised(to: now, boot: 10, booted: started, id: nil) == Lantern.Mark(time: now, boot: 10, booted: started),
           "a last time seen with no running time is saved again with it")
    expect(Lantern.Mark(time: now, boot: 1000).raised(to: now, boot: 1010, booted: started, id: nil)
           == Lantern.Mark(time: now + 10 * (1 - Lantern.clockDrift), boot: 1010, booted: started),
           "a last time seen with no boot time is saved again with it")
    expect(saved.raised(to: 1e16, boot: 1000, booted: started, id: nil) == nil, "an absurd time is not saved")
    expect(saved.raised(to: .nan, boot: 1100, booted: started, id: nil).map { $0.time.isFinite && $0.time >= saved.at(boot: 1100) } ?? true,
           "a time that is not a number never lowers the last time seen")
    expect(saved.raised(to: .infinity, boot: 1100, booted: started, id: nil) == nil, "an endless time is not saved")
    expect(saved.raised(to: now + 120, boot: .infinity, booted: started, id: nil) == nil, "a running time that is not a number is not saved")
    expect(saved.raised(to: now + 120, boot: 1100, booted: .nan, id: nil) == nil, "a boot time that is not a number is not saved")

    let id = "5D3C7E3A-0B1C-4D2E-8F3A-112233445566"
    let other = "0A1B2C3D-4E5F-4061-8273-8495A6B7C8D9"
    let marked = Lantern.Mark(time: now, boot: 1000, booted: started, bootID: id)
    expect(marked.sameBoot(1000, booted: started, id: id) && marked.sameBoot(90000, booted: started, id: id),
           "with a boot id: the same id and the running clock not lower is the same boot")
    expect(marked.sameBoot(5000, booted: started - 3600, id: id) && marked.sameBoot(5000, booted: started + 2.5, id: id),
           "with a boot id, the boot time is not compared: a clock change or a network-time step is not a restart")
    expect(!marked.sameBoot(5000, booted: started, id: other),
           "another boot id is a restart, even with the boot time lined up to the second and the running clock past the saved one")
    expect(!marked.sameBoot(999, booted: started, id: id), "with the same boot id, a running clock below the saved one is still a restart")
    expect(!marked.sameBoot(.nan, booted: started, id: id), "a running time that is not a number is never the same boot")
    expect(marked.sameBoot(5000, booted: started + 1, id: nil) && !marked.sameBoot(5000, booted: started + 10, id: nil),
           "with no boot id now (the read failed), the boot-time rule with the 2 s slack decides")
    expect(saved.sameBoot(5000, booted: started + 1, id: id) && !saved.sameBoot(5000, booted: started + 10, id: id),
           "a saved last time seen with no boot id (an older form) is judged by the boot-time rule")
    expect(marked.raised(to: now + 30, boot: 1000, booted: started - 3600, id: id) == nil,
           "with the same boot id, a clock change alone saves nothing new within the minute")
    expect(marked.raised(to: now + 30, boot: 1000, booted: started, id: other)
           == Lantern.Mark(time: now + 30, boot: 1000, booted: started, bootID: other),
           "a new boot id is saved at once")
    expect(saved.raised(to: now + 30, boot: 1000, booted: started, id: id)
           == Lantern.Mark(time: now + 30, boot: 1000, booted: started, bootID: id),
           "a boot id read for the first time is saved at once")
    expect(marked.raised(to: now + 30, boot: 1000, booted: started, id: nil)
           == Lantern.Mark(time: now + 30, boot: 1000, booted: started),
           "when the id cannot be read, the last time seen is saved without it")
    expect(marked.raised(to: now - 5000, boot: 10, booted: started, id: other).map { $0.time >= now } ?? false,
           "a new boot never lowers the last time seen")
    expect(Lantern.Mark(time: now, boot: 1000, booted: started, bootID: "not an id").bootID == nil,
           "a boot id that is not letters, digits and dashes is dropped")
    expect(Lantern.Mark(time: now, boot: 1000, bootID: id).bootID == nil, "a boot id with no boot time is dropped (it could not be saved)")
    expect(Lantern.bootID(kernel: Array(id.utf8CString)) == id, "the kernel's boot id reads up to its end mark")
    expect(Lantern.bootID(kernel: Array((id + "\0junk").utf8CString)) == id, "the kernel's boot id stops at the first end mark")
    expect(Lantern.bootID(kernel: []) == nil && Lantern.bootID(kernel: [0]) == nil, "an empty boot id is no boot id")
    expect(Lantern.bootID(kernel: Array("a b".utf8CString)) == nil && Lantern.bootID(kernel: Array("é".utf8CString)) == nil,
           "a boot id with a space or a letter outside A-Z is no boot id")
    expect(Lantern.bootID(String(repeating: "A", count: 64)) != nil && Lantern.bootID(String(repeating: "A", count: 65)) == nil,
           "a boot id is at most 64 characters")

    var session = saved
    var saves = 0
    var tooSoon = 0
    for check in 1...600 {
        let boot = 1000 + Double(check) * 6
        if let next = session.raised(to: now + Double(check) * 6, boot: boot, booted: started, id: nil) {
            if boot - (session.boot ?? 0) < Lantern.markStep { tooSoon += 1 }
            session = next
            saves += 1
        }
    }
    expect(session.time >= now + 3600 - Lantern.markStep && session.boot ?? 0 >= 1000 + 3600 - Lantern.markStep,
           "an hour in one boot, checked every 6 s, saves the last time seen to within a minute of the end")
    expect((59...61).contains(saves), "600 checks 6 s apart over an hour save the last time seen about 60 times, once a minute (saved \(saves) times)")
    expect(tooSoon == 0, "no save comes less than a minute of running time after the last one (\(tooSoon) did)")
    var held = saved
    for minute in 1...60 {
        let boot = 1000 + Double(minute) * 60
        held = held.raised(to: now + 120, boot: boot, booted: started, id: nil) ?? held
    }
    expect(held.time >= now + 3600 * (1 - Lantern.clockDrift) - Lantern.markStep,
           "with the clock held still, the saved time still follows the running time")
    expect(held.at(boot: 10) >= now + 3600 * (1 - Lantern.clockDrift) - Lantern.markStep,
           "after a restart the last time seen is where the running time had taken it, not where the session began")

    expect(Lantern.Mark(saved: "1800000000") == Lantern.Mark(time: 1_800_000_000, boot: nil),
           "a last time seen saved without the running time still reads")
    expect(Lantern.Mark(saved: "1800000000 12.5") == Lantern.Mark(time: 1_800_000_000, boot: 12.5),
           "a last time seen with the running time reads")
    expect(Lantern.Mark(saved: "1800000000 12.5 1700000000.25") == Lantern.Mark(time: 1_800_000_000, boot: 12.5, booted: 1_700_000_000.25),
           "a last time seen with the running time and boot time reads")
    let written = Lantern.Mark(time: 1_800_000_000, boot: 1234.5, booted: 1_700_000_123.456789)
    expect(Lantern.Mark(saved: written.saved) == written, "the saved last time seen reads back, boot time to the microsecond")
    let older = Lantern.Mark(time: 1_800_000_000, boot: 1234.5)
    expect(Lantern.Mark(saved: older.saved) == older, "a last time seen with no boot time reads back")
    let withID = Lantern.Mark(time: 1_800_000_000, boot: 1234.5, booted: 1_700_000_123.456789, bootID: id)
    expect(withID.saved == "1800000000 1234.5 1700000123.456789 \(id)" && Lantern.Mark(saved: withID.saved) == withID,
           "a last time seen with the boot id is saved as a fourth part and reads back")
    expect(Lantern.Mark(saved: "1800000000 12.5 1700000000.25")?.bootID == nil, "a last time seen saved before the boot id reads as no id")
    for text in ["", " ", "x", "1  2", "1 ", " 1", "nan", "inf", "1 nan", "1 inf", "1 x", "1 2 nan", "1 2 x", "1 2 ", "1 2 inf",
                 "1 2 3 ", "1 2 3 a b", "1 2 3 a.b", "1 2 3 a_b", "1 2 x \(id)", "1 2 \(id)", "1 2 3 " + String(repeating: "A", count: 65)] {
        expect(Lantern.Mark(saved: text) == nil, "a broken last time seen '\(text)' does not read")
    }

    expect(Lantern.deviceHash(Data(count: 32)) == "66687aadf862bd776c8fc18b8e9f8e20089714856ee233b3902a591d0d5f2925",
           "the device id is the lowercase SHA-256 of the install id")
    expect(device.count == 64 && device == device.lowercased(), "the device id is 64 lowercase hex characters")

    if let sharedPath, let raw = FileManager.default.contents(atPath: sharedPath),
       let shared = try? JSONDecoder().decode(SharedPass.self, from: raw),
       let publicKey = Data(base64Encoded: shared.public_key) {
        let middle = (shared.iat + shared.exp) / 2
        expect(Lantern.check(token: shared.token, key: publicKey, user: shared.user, device: shared.device,
                             now: middle, mark: 0) == ["x"], "the server's test pass is accepted")
        expect(Lantern.check(token: shared.token, key: publicKey, user: shared.user, device: shared.device,
                             now: shared.exp, mark: 0) == nil, "the server's test pass ends at its exp")
        expect(Lantern.unpadded(shared.token.split(separator: ".")[0]) == Data(shared.payload_json.utf8),
               "the server's test pass carries exactly its payload bytes")
        if let testKey = try? Curve25519.Signing.PrivateKey(rawRepresentation: bytes(hex: shared.test_seed_hex)) {
            expect(testKey.publicKey.rawRepresentation == publicKey, "the server's test seed makes its public key")
            let body = Data(shared.payload_json.utf8)
            let mine = (try? testKey.signature(for: body)).map { encoded(body) + "." + encoded($0) } ?? ""
            expect(Lantern.check(token: mine, key: publicKey, user: shared.user, device: shared.device,
                                 now: middle, mark: 0) == ["x"], "a pass signed here with the server's test seed is accepted")
        } else {
            expect(false, "the server's test seed is a key")
        }
    } else {
        expect(false, "the server's test pass file is readable")
    }

    if failures == 0 { print("lantern: ok") }
    return failures == 0 ? 0 : 1
}

exit(run(sharedPath: CommandLine.arguments.dropFirst().first))
