import Foundation

struct TrackerRecipeTestRun: Equatable, Sendable {
    var artists: Int?
    var firstArtist: String?
    var artistsFailure: String?
    var read: String?
    var trackerName: String?
    var eras = 0
    var songs = 0
    var songsWithLinks = 0
    var trackerFailure: String?
    var link: String?
    var playable: String?

    var worked: Bool {
        artistsFailure == nil && trackerFailure == nil && songs > 0 && (link == nil || playable != nil)
    }

    var text: String {
        var lines: [String] = []
        if let artistsFailure {
            lines.append("Artist list: failed. \(artistsFailure)")
        } else if let artists {
            lines.append("Artist list: \(artists) artists" + (firstArtist.map { ", first: \($0)" } ?? "") + ".")
        }
        if let read { lines.append("Read the tracker for: \(read)") }
        if let trackerFailure {
            lines.append("Tracker: failed. \(trackerFailure)")
        } else if read != nil {
            lines.append("Tracker: \(trackerName ?? "no name"), \(eras) eras, \(songs) songs, \(songsWithLinks) with links.")
            if songs == 0 { lines.append("No songs were found: check tracker.eras or tracker.tracks and the track fields.") }
        }
        if let link {
            lines.append(playable.map { "First link \(link) plays from \($0)." }
                ?? "First link \(link) didn't match any links rule, so it won't play.")
        }
        return lines.joined(separator: "\n")
    }
}
