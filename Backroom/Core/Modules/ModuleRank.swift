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

    static func listOrder(_ installed: [String], saved: [String], streaming: Set<String>) -> [String] {
        let kept = once(saved.filter(installed.contains))
        let fresh = installed.filter { !kept.contains($0) }
        let freshStreaming = ordered(fresh.filter(streaming.contains), saved: [], streaming: true)
        return kept + freshStreaming + fresh.filter { !streaming.contains($0) }
    }

    static func roleOrder(_ list: [String], members: Set<String>) -> [String] {
        list.filter(members.contains)
    }

    static func legacyList(roleOrders: [[String]]) -> [String] {
        once(Array(roleOrders.joined()))
    }

    private static func once(_ ids: [String]) -> [String] {
        var seen = Set<String>()
        return ids.filter { seen.insert($0).inserted }
    }

    static func moving(_ list: [String], from offsets: [Int], to destination: Int) -> [String] {
        let picked = Set(offsets.filter(list.indices.contains))
        guard !picked.isEmpty else { return list }
        let moved = list.indices.filter(picked.contains).map { list[$0] }
        let before = list.indices.filter { $0 < destination && !picked.contains($0) }.count
        var rest = list.indices.filter { !picked.contains($0) }.map { list[$0] }
        rest.insert(contentsOf: moved, at: min(before, rest.count))
        return rest
    }
}
