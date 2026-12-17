import CryptoKit

func mustNotCompileKey() -> Int { SymmetricKey(size: .bits256).bitCount }
