import CryptoKit
import Foundation

func mustNotCompileChaCha(_ data: Data) throws -> Data { try ChaChaPoly.seal(data, using: .init(size: .bits256)).combined }
