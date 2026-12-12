import CryptoKit
import Foundation

enum CredentialsFile {
    static let name = "Credentials.json"

    static func format(key: @escaping @Sendable () throws -> CryptoKit.SymmetricKey) -> SavedFileFormat<[String: String]> {
        sealedFormat(key: key, nonce: nil)
    }

    #if DEBUG
    static func format(key: @escaping @Sendable () throws -> CryptoKit.SymmetricKey,
                       nonce: CryptoKit.AES.GCM.Nonce) -> SavedFileFormat<[String: String]> {
        sealedFormat(key: key, nonce: nonce)
    }
    #endif

    private static func sealedFormat(key: @escaping @Sendable () throws -> CryptoKit.SymmetricKey,
                                     nonce: CryptoKit.AES.GCM.Nonce?) -> SavedFileFormat<[String: String]> {
        SavedFileFormat(
            encode: { dict in
                let plain = try StableJSON.encoder().encode(dict)
                guard let sealed = try CryptoKit.AES.GCM.seal(plain, using: try key(), nonce: nonce).combined else {
                    throw SavedFileUnreadable()
                }
                return try JSONSerialization.data(
                    withJSONObject: ["v": 1, "data": sealed.base64EncodedString()], options: [.prettyPrinted, .sortedKeys])
            },
            decode: { file in
                guard let wrap = try JSONSerialization.jsonObject(with: file) as? [String: Any],
                      let b64 = wrap["data"] as? String, let blob = Data(base64Encoded: b64)
                else { throw SavedFileUnreadable() }
                let plain = try CryptoKit.AES.GCM.open(try CryptoKit.AES.GCM.SealedBox(combined: blob), using: try key())
                return try JSONDecoder().decode([String: String].self, from: plain)
            })
    }
}
