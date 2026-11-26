import Foundation

enum HTMLText {
    private static let named: [String: String] = [
        "amp": "&", "quot": "\"", "apos": "'", "lt": "<", "gt": ">", "nbsp": " ",
    ]

    static func plain(_ fragment: String) -> String {
        decodingEntities(strippingTags(fragment)).trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func strippingTags(_ fragment: String) -> String {
        var out = fragment
        while let open = out.firstIndex(of: "<"), let close = out[open...].firstIndex(of: ">") {
            out.removeSubrange(open...close)
        }
        return out
    }

    static func decodingEntities(_ text: String) -> String {
        guard text.contains("&") else { return text }
        var out = ""
        var rest = text[...]
        while let amp = rest.firstIndex(of: "&") {
            out += rest[..<amp]
            let after = rest[rest.index(after: amp)...]
            if let semi = after.prefix(10).firstIndex(of: ";"),
               let decoded = decode(String(after[..<semi])) {
                out += decoded
                rest = after[after.index(after: semi)...]
            } else {
                out += "&"
                rest = after
            }
        }
        out += rest
        return out
    }

    private static func decode(_ name: String) -> String? {
        if let plain = named[name] { return plain }
        guard name.hasPrefix("#") else { return nil }
        let digits = name.dropFirst()
        let code = digits.first == "x" || digits.first == "X"
            ? UInt32(digits.dropFirst(), radix: 16)
            : UInt32(digits, radix: 10)
        return code.flatMap(Unicode.Scalar.init).map { String(Character($0)) }
    }
}
