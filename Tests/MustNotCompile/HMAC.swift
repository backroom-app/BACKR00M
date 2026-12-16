import CryptoKit
import Foundation

func mustNotCompileMAC(_ data: Data) -> Data { Data(HMAC<SHA256>.authenticationCode(for: data, using: SymmetricKey(size: .bits256))) }
