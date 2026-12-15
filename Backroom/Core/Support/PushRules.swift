import Foundation

enum PushRules {
    static let recapKind = "recap"

    static func hex(_ bytes: [UInt8]) -> String {
        bytes.map { byte in
            let digits = String(byte, radix: 16)
            return digits.count == 1 ? "0" + digits : digits
        }.joined()
    }

    static func opensRecap(_ info: [AnyHashable: Any]) -> Bool {
        if let kind = info["kind"] as? String { return kind == recapKind }
        if let data = info["data"] as? [AnyHashable: Any], let kind = data["kind"] as? String { return kind == recapKind }
        return false
    }

    static func sandbox(debug: Bool, receiptName: String?) -> Bool {
        debug || receiptName == "sandboxReceipt"
    }
}
