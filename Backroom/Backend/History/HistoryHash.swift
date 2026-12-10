import CryptoKit
import Foundation

enum HistoryHash {
    static func key(_ id: String) -> String {
        guard id.hasPrefix("local."), let documents = id.range(of: "/Documents/") else { return id }
        return "local:" + id[documents.upperBound...]
    }

    static func content(_ ids: [String]) -> String {
        digest("content/v1", ids.map(key).sorted())
    }

    static func sequence(_ ids: [String]) -> String {
        digest("sequence/v1", ids.map(key))
    }

    static func bucket(_ id: String, of count: Int) -> Int {
        let bytes = Array(SHA256.hash(data: Data(key(id).utf8)))
        return Int(bytes[0]) % count
    }

    private static func digest(_ kind: String, _ keys: [String]) -> String {
        var data = Data(kind.utf8)
        data.append(0x0A)
        data.append(Data("\(keys.count)".utf8))
        for key in keys {
            data.append(0x0A)
            data.append(Data("\(key.utf8.count):".utf8))
            data.append(Data(key.utf8))
        }
        return SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
    }
}
