import Foundation

enum TrackOrder {
    nonisolated static func sorted(_ tracks: [MediaItem]) -> [MediaItem] {
        tracks.sorted(by: inOrder)
    }

    nonisolated static func inOrder(_ lhs: MediaItem, _ rhs: MediaItem) -> Bool {
        let lDisc = max(lhs.discNumber ?? 1, 1)
        let rDisc = max(rhs.discNumber ?? 1, 1)
        if lDisc != rDisc { return lDisc < rDisc }
        switch (lhs.trackNumber, rhs.trackNumber) {
        case let (l?, r?) where l != r:
            return l < r
        case (nil, _?):
            return false
        case (_?, nil):
            return true
        default:
            let byTitle = lhs.title.localizedStandardCompare(rhs.title)
            if byTitle != .orderedSame { return byTitle == .orderedAscending }
            return lhs.id < rhs.id
        }
    }
}
