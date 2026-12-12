import Foundation

enum ModuleRank {
    static let preferredPlayback = ["youtube-music-direct", "youtube-music", "ytm-instant"]

    static func isYouTubeShaped(_ moduleID: String) -> Bool {
        let id = moduleID.lowercased()
        return id.contains("youtube") || id.contains("ytm")
    }

    static func ordered(_ installed: [String], saved: [String], streaming: Bool) -> [String] {
        let fresh = installed.enumerated().filter { !saved.contains($0.element) }
        func rank(_ item: (offset: Int, element: String)) -> Int {
            guard streaming else { return item.offset }
            if let i = preferredPlayback.firstIndex(of: item.element) { return i }
            return (isYouTubeShaped(item.element) ? preferredPlayback.count : preferredPlayback.count + installed.count) + item.offset
        }
        let freshOrder = fresh.sorted { rank($0) < rank($1) }.map(\.element)
        let kept = saved.filter(installed.contains).reduce(into: [String]()) { list, id in
            if !list.contains(id) { list.append(id) }
        }
        return kept + freshOrder
    }
}
