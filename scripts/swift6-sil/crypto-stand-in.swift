import Foundation

public struct Digest: Sequence, Sendable {
    let bytes: [UInt8]
    public func makeIterator() -> IndexingIterator<[UInt8]> { bytes.makeIterator() }
}

public protocol HashFunction {
    static func hash(data: Data) -> Digest
}

public enum SHA256: HashFunction { public static func hash(data: Data) -> Digest { Digest(bytes: []) } }
public enum SHA384: HashFunction { public static func hash(data: Data) -> Digest { Digest(bytes: []) } }
public enum SHA512: HashFunction { public static func hash(data: Data) -> Digest { Digest(bytes: []) } }

public enum Insecure {
    public enum MD5: HashFunction { public static func hash(data: Data) -> Digest { Digest(bytes: []) } }
    public enum SHA1: HashFunction { public static func hash(data: Data) -> Digest { Digest(bytes: []) } }
}

public struct SymmetricKey: Sendable {
    public init(data: Data) {}
}

public enum HMAC<H: HashFunction> {
    public static func authenticationCode(for data: Data, using key: SymmetricKey) -> Digest { Digest(bytes: []) }
}
