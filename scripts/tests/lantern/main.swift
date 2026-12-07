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
