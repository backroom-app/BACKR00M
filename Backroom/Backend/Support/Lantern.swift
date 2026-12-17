import Foundation
#if canImport(CryptoKit)
import CryptoKit
#else
import Crypto
#endif

enum Lantern {
    static let publicKey = "GBUAJ5Kupdpnau6yFKhZYyvB0nte7moH3/48luG7QDs="

    enum Feature: String {
        case extras = "x"
    }

    struct Pass: Equatable {
        let user: String
        let device: String
        let features: Set<String>
        let issued: TimeInterval
        let expires: TimeInterval
        let nonce: String?
    }

    struct Mark: Equatable {
        let time: TimeInterval
        let boot: TimeInterval?
        let booted: TimeInterval?
        let bootID: String?

        init(time: TimeInterval, boot: TimeInterval?, booted: TimeInterval? = nil, bootID: String? = nil) {
            self.time = time
            self.boot = boot
            self.booted = booted
            self.bootID = booted == nil ? nil : bootID.flatMap(Lantern.bootID)
        }

        init?(saved: String) {
            let parts = saved.split(separator: " ", omittingEmptySubsequences: false)
            guard (1...4).contains(parts.count), let time = TimeInterval(parts[0]), time.isFinite else { return nil }
            let numbers = parts.dropFirst().prefix(2)
            let rest = numbers.compactMap { TimeInterval($0) }.filter(\.isFinite)
            let id = parts.count == 4 ? Lantern.bootID(String(parts[3])) : nil
            guard rest.count == numbers.count, parts.count < 4 || id != nil else { return nil }
            self.init(time: time, boot: rest.first, booted: rest.count == 2 ? rest[1] : nil, bootID: id)
        }

        var saved: String {
            guard let boot else { return String(Int64(time)) }
            guard let booted else { return "\(Int64(time)) \(boot)" }
            return bootID.map { "\(Int64(time)) \(boot) \(booted) \($0)" } ?? "\(Int64(time)) \(boot) \(booted)"
        }

        func at(boot now: TimeInterval) -> TimeInterval {
            guard let boot, boot <= now else { return time }
            return time + (now - boot) * (1 - clockDrift)
        }

        func sameBoot(_ now: TimeInterval, booted started: TimeInterval, id: String?) -> Bool {
            guard let boot, let booted, boot <= now else { return false }
            if bootID != nil || id != nil { return bootID == id }
            return abs(booted - started) <= bootSlack
        }

        func raised(to seen: TimeInterval, boot now: TimeInterval, booted started: TimeInterval, id: String?) -> Mark? {
            guard seen.isFinite, now.isFinite, started.isFinite else { return nil }
            let top = max(at(boot: now), seen)
            let next = Mark(time: top, boot: now, booted: started, bootID: id)
            let same = sameBoot(now, booted: started, id: next.bootID) && bootID == next.bootID
            guard top.isFinite, abs(top) < 1e15, !same || top - time >= markStep else { return nil }
            return next
        }
    }

    static let clockSlack: TimeInterval = 300
    static let bootSlack: TimeInterval = 2
    static let markStep: TimeInterval = 60
    static let clockDrift = 0.001
    static let longestLife: TimeInterval = 7 * 86400
    static let longestToken = 4096

    static var key: Data? {
        Data(base64Encoded: publicKey)
    }

    static func check(token: String, key: Data, user: String, device: String,
                      now: TimeInterval, mark: TimeInterval) -> Set<String>? {
        verified(token: token, key: key, user: user, device: device, now: now, mark: mark)?.features
    }

    static func verified(token: String, key: Data, user: String, device: String,
                         now: TimeInterval, mark: TimeInterval) -> Pass? {
        guard now.isFinite, mark.isFinite, let pass = signed(token, key: key),
              pass.user == user, pass.device == device,
              pass.issued - clockSlack <= now, now < pass.expires,
              now >= mark - clockSlack else { return nil }
        return pass
    }

    static func signed(_ token: String, key: Data) -> Pass? {
        guard token.utf8.count <= longestToken, key.count == 32, key.contains(where: { $0 != 0 }),
              let signer = try? Curve25519.Signing.PublicKey(rawRepresentation: key) else { return nil }
        let parts = token.split(separator: ".", omittingEmptySubsequences: false)
        guard parts.count == 2, let payload = unpadded(parts[0]), let signature = unpadded(parts[1]),
              signature.count == 64, signer.isValidSignature(signature, for: payload) else { return nil }
        return pass(from: payload)
    }

    private struct Body: Decodable {
        let v: Int
        let sub: String
        let dev: String
        let f: [String]
        let iat: Int64
        let exp: Int64
        let n: String?
    }

    static func pass(from payload: Data) -> Pass? {
        guard let body = try? JSONDecoder().decode(Body.self, from: payload), body.v == 1 else { return nil }
        let issued = TimeInterval(body.iat), expires = TimeInterval(body.exp)
        guard expires > issued, expires - issued <= longestLife else { return nil }
        return Pass(user: body.sub, device: body.dev, features: Set(body.f), issued: issued, expires: expires, nonce: body.n)
    }

    static func freshNonce() -> String {
        var random = SystemRandomNumberGenerator()
        return padless(Data((0..<16).map { _ in UInt8.random(in: .min ... .max, using: &random) }))
    }

    static func padless(_ data: Data) -> String {
        data.base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }

    static func bootID(_ text: String) -> String? {
        guard (1...64).contains(text.utf8.count), text.utf8.allSatisfy({ bootIDLetters.contains($0) }),
              text.utf8.contains(where: { $0 != UInt8(ascii: "0") && $0 != UInt8(ascii: "-") }) else { return nil }
        return text
    }

    static func bootID(kernel text: [CChar]) -> String? {
        bootID(String(decoding: text.prefix { $0 != 0 }.map { UInt8(truncatingIfNeeded: $0) }, as: UTF8.self))
    }

    private static let bootIDLetters = Set("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-".utf8)

    static func deviceHash(_ installID: Data) -> String {
        SHA256.hash(data: installID).map { String(format: "%02x", $0) }.joined()
    }

    private static let urlSafe = Set("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_".utf8)

    static func unpadded<Text: StringProtocol>(_ text: Text) -> Data? {
        guard !text.isEmpty, text.utf8.allSatisfy({ urlSafe.contains($0) }) else { return nil }
        var base = text.replacingOccurrences(of: "-", with: "+").replacingOccurrences(of: "_", with: "/")
        base += String(repeating: "=", count: (4 - base.count % 4) % 4)
        return Data(base64Encoded: base)
    }
}
