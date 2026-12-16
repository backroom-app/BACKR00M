import Foundation

enum ListeningShare {
    static let key = "socialShareListening"
    static let onByDefault = false

    static func sends(sharing: Bool, ghost: Bool, signedIn: Bool, title: String, artist: String) -> Bool {
        sharing && !ghost && signedIn && !title.isEmpty && !artist.isEmpty
    }
}
