import Foundation

enum PictureAddress {
    static func same(_ url: URL) -> URL {
        guard sized(url) != nil else { return url }
        return url.deletingLastPathComponent().appendingPathComponent("picture")
    }

    static func identity(_ url: URL?) -> String {
        url.map { same($0).absoluteString } ?? ""
    }

    static func side(_ url: URL) -> Int? {
        sized(url).map { max($0.width, $0.height) }
    }

    static let appleLargest = 3000

    static func pixels(_ wanted: Int, for url: URL) -> Int {
        side(url) == nil ? wanted : min(wanted, appleLargest)
    }

    private static let appleSize = try? NSRegularExpression(pattern: "([0-9]{2,5})x([0-9]{2,5})([a-z]{2}\\.(?:jpg|jpeg|png|webp))$")
    private static let deezerSize = try? NSRegularExpression(pattern: "/([0-9]{2,5})x([0-9]{2,5})(-)")

    static func fetched(_ url: URL, pixels: Int) -> URL {
        guard let host = url.host?.lowercased() else { return url }
        let rounded = max(100, ((pixels + 99) / 100) * 100)
        var text = url.absoluteString
        let found: NSRegularExpression?
        let prefix: String
        let grows: Bool
        if host.hasSuffix("mzstatic.com") {
            found = appleSize
            prefix = ""
            grows = true
        } else if host.contains("dzcdn.net") {
            found = deezerSize
            prefix = "/"
            grows = false
        } else {
            return url
        }
        guard let regex = found,
              let match = regex.matches(in: text, range: NSRange(text.startIndex..., in: text)).last,
              let wRange = Range(match.range(at: 1), in: text),
              let current = Int(text[wRange]),
              let hRange = Range(match.range(at: 2), in: text), let height = Int(text[hRange]),
              let whole = Range(match.range, in: text),
              let tail = Range(match.range(at: 3), in: text) else { return url }
        let wanted = grows ? min(rounded, appleLargest) : rounded
        guard grows ? current != wanted : current > wanted else { return url }
        let scaledHeight = max(1, Int((Double(height) * Double(wanted) / Double(current)).rounded()))
        text.replaceSubrange(whole, with: "\(prefix)\(wanted)x\(scaledHeight)\(text[tail])")
        return URL(string: text) ?? url
    }

    private static func sized(_ url: URL) -> (width: Int, height: Int)? {
        guard url.host?.lowercased().hasSuffix("mzstatic.com") == true else { return nil }
        let name = url.lastPathComponent
        guard let match = name.wholeMatch(of: #/([0-9]{1,5})x([0-9]{1,5})[a-z]{2}(-[0-9]{1,3})?\.(jpg|jpeg|png|webp)/#),
              let width = Int(match.1), let height = Int(match.2) else { return nil }
        return (width, height)
    }
}
