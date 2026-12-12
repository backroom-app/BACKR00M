import Foundation
#if canImport(CryptoKit)
import CryptoKit
#else
import Crypto
#endif

enum Hashing {
    static func sha256(_ data: Data) -> [UInt8] {
        Array(SHA256.hash(data: data))
    }

    static func sha256Hex(_ data: Data) -> String {
        sha256(data).hex
    }

    static func sha256Hex(_ text: String) -> String {
        sha256Hex(Data(text.utf8))
    }

    static func md5Hex(_ text: String) -> String {
        Array(Insecure.MD5.hash(data: Data(text.utf8))).hex
    }
}

#if canImport(CryptoKit)
private typealias MAC<H: HashFunction> = CryptoKit.HMAC<H>
#else
private typealias MAC<H: HashFunction> = HMAC<H>
#endif

enum ModuleHash: String {
    case sha1 = "SHA1", sha256 = "SHA256", sha384 = "SHA384", sha512 = "SHA512", md5 = "MD5"

    init?(name: String) {
        self.init(rawValue: name.uppercased().replacingOccurrences(of: "-", with: ""))
    }

    func digest(_ data: Data) -> Data {
        switch self {
        case .sha1: Data(Insecure.SHA1.hash(data: data))
        case .sha256: Data(SHA256.hash(data: data))
        case .sha384: Data(SHA384.hash(data: data))
        case .sha512: Data(SHA512.hash(data: data))
        case .md5: Data(Insecure.MD5.hash(data: data))
        }
    }

    func hmac(_ data: Data, key: Data) -> Data? {
        #if canImport(CryptoKit)
        let key = CryptoKit.SymmetricKey(data: key)
        #else
        let key = SymmetricKey(data: key)
        #endif
        return switch self {
        case .sha1: Data(MAC<Insecure.SHA1>.authenticationCode(for: data, using: key))
        case .sha256: Data(MAC<SHA256>.authenticationCode(for: data, using: key))
        case .sha384: Data(MAC<SHA384>.authenticationCode(for: data, using: key))
        case .sha512: Data(MAC<SHA512>.authenticationCode(for: data, using: key))
        case .md5: nil
        }
    }
}
