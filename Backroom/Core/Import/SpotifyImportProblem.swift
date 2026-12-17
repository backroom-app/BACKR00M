import Foundation

enum SpotifyImportProblem: Equatable, Sendable {
    case noAppKey
    case notReadable
    case limited(seconds: Int?)
    case unreachable
    case answered(status: Int)

    static let longestWait = ImportPace.longestBackoff
    static let refusalsInARow = 5

    static func of(status: Int, retryAfter: TimeInterval?) -> SpotifyImportProblem? {
        switch status {
        case 200...299: nil
        case 403, 404: .notReadable
        case 429: .limited(seconds: retryAfter.map { Int($0.rounded(.up)) })
        default: .answered(status: status)
        }
    }

    static func wait(retryAfter: TimeInterval?, refusals: Int) -> TimeInterval? {
        guard refusals < refusalsInARow else { return nil }
        let backoff = min(ImportPace.window * pow(2, Double(max(refusals, 1) - 1)), ImportPace.longestBackoff)
        let wait = retryAfter.map { max($0, 0) } ?? backoff
        return wait <= longestWait ? wait : nil
    }

    var notice: Notice {
        switch self {
        case .noAppKey:
            "Paste Playlist Link needs a Spotify app key (Client ID and Secret in Settings › Credentials). Without one, use Import from Spotify or Use Exportify."
        case .notReadable:
            "Spotify doesn't let apps read this playlist: it is private, or made by Spotify (like Discover Weekly or Today's Top Hits). Use Exportify instead."
        case .limited(let seconds?) where seconds > 0:
            "Spotify asked Backroom to wait \(seconds) s before reading more. Try again then, or use Exportify."
        case .limited:
            "Spotify asked Backroom to slow down. Try again in a few minutes, or use Exportify."
        case .unreachable:
            "Couldn't reach Spotify. Check the connection and try again."
        case .answered(let status):
            "Spotify sent back an error (HTTP \(status)). Use Exportify instead."
        }
    }
}

extension WebImportSite {
    var readFailed: Notice {
        switch self {
        case .spotify: "Couldn't read your Spotify library. Close this and tap Use Exportify instead."
        case .youtubeMusic: "Couldn't read your YouTube Music library. Close this and sign in again."
        case .tidal, .soundcloud, .deezer: "Couldn't read your library. Close this and tap Choose Export File instead."
        case .exportify, .tuneMyMusic: "Couldn't read that export. Close this and try again."
        }
    }
}

extension LibraryImportFile {
    static func spotifyLinkProblem(_ text: String?) -> Notice {
        let link = (text ?? "").trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if link.contains("spotify.link/") || link.contains("spotify.app.link/") {
            return "Backroom can't open short spotify.link links. Open the link in Safari and copy the open.spotify.com address it lands on, or use Exportify."
        }
        if link.contains("spotify.com"), link.contains("/album/") || link.contains("/track/") || link.contains("/artist/") {
            return "That's a Spotify album, song or artist link. Paste Playlist Link reads playlists only."
        }
        return "Copy a Spotify playlist link first (Share › Copy Link)."
    }
}
