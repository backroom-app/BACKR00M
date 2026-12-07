import Foundation

enum AddressCheck {
    static func isWithin(_ host: String?, _ domain: String) -> Bool {
        guard let host = host?.lowercased(), !host.isEmpty else { return false }
        return host == domain || host.hasSuffix("." + domain)
    }

    static func isAppleArtwork(_ url: URL?) -> Bool {
        guard let url, url.scheme?.lowercased() == "https" else { return false }
        return isWithin(url.host, "mzstatic.com")
    }

    static func isAppleMusicPage(_ url: URL?) -> Bool {
        guard let url, url.scheme?.lowercased() == "https" else { return false }
        return url.host?.lowercased() == "music.apple.com"
    }

    static func isStoreID(_ id: String) -> Bool {
        guard let first = id.first, first.isASCII, first.isLetter || first.isNumber, id.count <= 64 else { return false }
        return id.allSatisfy { $0.isASCII && ($0.isLetter || $0.isNumber || "._-".contains($0)) }
    }
}
