import Foundation

struct ListPlayOrigin: Equatable, Sendable {
    let list: String
    let songIDs: Set<String>
}

enum ListBackdrop {
    static func showsPlaying(list: String, listIDs: [String], origin: ListPlayOrigin?, playingID: String?) -> Bool {
        false
    }
}
