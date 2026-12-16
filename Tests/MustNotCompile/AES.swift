import CryptoKit
import Foundation

func mustNotCompileSeal(_ data: Data) throws -> Data? { try AES.GCM.seal(data, using: .init(size: .bits256)).combined }
