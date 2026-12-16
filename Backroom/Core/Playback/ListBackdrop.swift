import Foundation

struct ListPlayOrigin: Equatable, Sendable {
    let list: String
    let songIDs: Set<String>
}

enum ListBackdrop {
    static func showsPlaying(list: String, listIDs: [String], origin: ListPlayOrigin?, playingID: String?) -> Bool {
        guard let origin, origin.list == list, let playingID else { return false }
        return origin.songIDs.contains(playingID) && listIDs.contains(playingID)
    }
}
