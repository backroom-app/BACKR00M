import Foundation

enum PlayShare {
    struct Row: Equatable {
        let title: String
        let artist: String
        let seconds: Int
        let playedAt: Date
        let localHour: Int
    }

    static let longestText = 300
    static let longestSeconds = 86_400

    static func row(sharing: Bool, ghost: Bool, signedIn: Bool,
                    title: String, artist: String,
                    secondsListened: TimeInterval?, counted: Bool?,
                    playedAt: Date, calendar: Calendar) -> Row? {
        guard sharing, !ghost, signedIn, counted == true else { return nil }
        let title = String(title.trimmingCharacters(in: .whitespacesAndNewlines).prefix(longestText))
        let artist = String(artist.trimmingCharacters(in: .whitespacesAndNewlines).prefix(longestText))
        guard !title.isEmpty, !artist.isEmpty,
              let heard = secondsListened, heard.isFinite, heard >= 1 else { return nil }
        let seconds = min(Int(heard.rounded()), longestSeconds)
        return Row(title: title, artist: artist, seconds: seconds, playedAt: playedAt,
                   localHour: calendar.component(.hour, from: playedAt))
    }
}
