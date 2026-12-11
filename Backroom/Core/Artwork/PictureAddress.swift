import Foundation

enum PictureAddress {
    static func same(_ url: URL) -> URL {
        guard sized(url) != nil else { return url }
        return url.deletingLastPathComponent().appendingPathComponent("picture")
    }

    static func side(_ url: URL) -> Int? {
        sized(url).map { max($0.width, $0.height) }
    }

    static func pixels(_ wanted: Int, for url: URL) -> Int {
        side(url).map { min(wanted, $0) } ?? wanted
    }

    private static func sized(_ url: URL) -> (width: Int, height: Int)? {
        guard url.host?.lowercased().hasSuffix("mzstatic.com") == true else { return nil }
        let name = url.lastPathComponent
        guard let match = name.wholeMatch(of: #/([0-9]{1,5})x([0-9]{1,5})[a-z]{2}(-[0-9]{1,3})?\.(jpg|jpeg|png|webp)/#),
              let width = Int(match.1), let height = Int(match.2) else { return nil }
        return (width, height)
    }
}
