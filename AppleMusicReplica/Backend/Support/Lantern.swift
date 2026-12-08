import Foundation
#if canImport(CryptoKit)
import CryptoKit
#else
import Crypto
#endif

enum Lantern {
    static let publicKey = "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA="

    enum Feature: String {
        case extras = "x"
    }

    struct Pass: Equatable {
        let user: String
        let device: String
        let features: Set<String>
        let issued: TimeInterval
        let expires: TimeInterval
    }

    static let clockSlack: TimeInterval = 300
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
    }

    static func pass(from payload: Data) -> Pass? {
        guard let body = try? JSONDecoder().decode(Body.self, from: payload), body.v == 1 else { return nil }
        let issued = TimeInterval(body.iat), expires = TimeInterval(body.exp)
        guard expires > issued, expires - issued <= longestLife else { return nil }
        return Pass(user: body.sub, device: body.dev, features: Set(body.f), issued: issued, expires: expires)
    }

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
