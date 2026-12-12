import Foundation

enum ModuleRank {
    static let preferredPlayback = ["youtube-music-direct", "youtube-music", "ytm-instant"]

    static func isYouTubeShaped(_ moduleID: String) -> Bool {
        let id = moduleID.lowercased()
        return id.contains("youtube") || id.contains("ytm")
    }

    static func ordered(_ installed: [String], saved: [String], streaming: Bool) -> [String] {
        installed.enumerated().sorted { a, b in
            let ia = saved.firstIndex(of: a.element) ?? (saved.count + a.offset)
            let ib = saved.firstIndex(of: b.element) ?? (saved.count + b.offset)
            return ia < ib
        }.map(\.element)
    }
}
