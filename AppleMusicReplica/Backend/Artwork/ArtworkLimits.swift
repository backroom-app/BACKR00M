import Foundation

enum ArtworkLimits {
    static let stillBytes = 20 * 1024 * 1024
    static let motionBytes = 100 * 1024 * 1024
    static let playlistBytes = 1024 * 1024
    static let mostPixels = 50_000_000
    static let longestSide = 12_000
    static let lockScreenPixels = 1560

    static func canDecode(width: Int?, height: Int?) -> Bool {
        guard let width, let height, width > 0, height > 0,
              width <= longestSide, height <= longestSide else { return false }
        return width * height <= mostPixels
    }

    static func isLockScreenCover(width: Int?, height: Int?) -> Bool {
        guard let width, let height, width > 0, height > 0 else { return false }
        return max(width, height) <= lockScreenPixels
    }

    static func isGoodAnswer(status: Int?) -> Bool {
        guard let status else { return false }
        return (200..<300).contains(status)
    }

    static func fits(expected: Int64, limit: Int) -> Bool {
        expected < 0 || expected <= Int64(limit)
    }

    static func isWebAddress(_ url: URL?) -> Bool {
        guard let url, let scheme = url.scheme?.lowercased(), scheme == "http" || scheme == "https",
              let host = url.host, !host.isEmpty else { return false }
        return true
    }

    static func playlistAddress(_ line: some StringProtocol, relativeTo playlist: URL) -> URL? {
        let entry = line.trimmingCharacters(in: .whitespaces)
        guard !entry.isEmpty, !entry.hasPrefix("#"), isWebAddress(playlist),
              let url = URL(string: entry, relativeTo: playlist)?.absoluteURL, isWebAddress(url) else { return nil }
        return url
    }

    static func collect<Bytes: AsyncSequence>(_ bytes: Bytes, limit: Int, expected: Int64) async throws -> Data?
    where Bytes.Element == UInt8 {
        guard limit >= 0, fits(expected: expected, limit: limit) else { return nil }
        var data = Data()
        if expected > 0 { data.reserveCapacity(Int(expected)) }
        for try await byte in bytes {
            guard data.count < limit else { return nil }
            data.append(byte)
        }
        return data
    }
}
