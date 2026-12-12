import TrackerKit
import Foundation

extension TrackerRules {
    private static func isRecording(_ track: V3Track) -> Bool {
        let markings = [track.trackLength, track.type, track.notes, track.quality].compactMap { $0 }
        if markings.contains(where: isDeadMarking) { return false }
        return isLongEnough(track.trackLength)
    }

    static func keeps(_ track: V3Track) -> Bool {
        !isLowQuality(track.quality) && isRecording(track)
    }

    static func displayTokens(_ track: V3Track) -> [String] {
        [track.quality, track.trackLength].compactMap { $0 }.filter { !isDeadMarking($0) }
    }

    static func subtitle(_ track: V3Track) -> String {
        displayTokens(track).joined(separator: " · ")
    }

    static func eraArtworkURL(_ era: V3Era) -> URL? {
        guard let cover = era.coverArt, !cover.isEmpty else { return nil }
        if let url = URL(string: cover), url.scheme != nil {
            return url.absoluteString.hasPrefix("http") ? url : nil
        }
        guard let base = TrackerAPI.shared.configuration.trackerBaseURL,
              let resolved = URL(string: cover, relativeTo: base) else { return nil }
        return resolved.absoluteURL.absoluteString.hasPrefix("http") ? resolved : nil
    }

    static func trackArtistName(_ track: V3Track, trackerArtist: String) -> String {
        let raw = TagText.capped(track.name.title).trimmingCharacters(in: .whitespacesAndNewlines)
        let artist = splitArtistPrefix(raw).artist ?? trackerArtist
        if let feat = featuredArtists(in: raw, credits: track.notes.map { [$0] } ?? []),
           !artist.localizedCaseInsensitiveContains(feat) {
            return "\(artist) feat. \(feat)"
        }
        return artist
    }

    static func cleanTrackTitle(_ title: String) -> String {
        OfflineDownloadManager.sanitizedDownloadTitle(splitArtistPrefix(TagText.capped(title)).title)
    }

    static func trackYear(_ track: V3Track) -> Int? {
        let d = trackerDate(track.leakDate) ?? trackerDate(track.fileDate)
        guard let d else { return nil }
        return Calendar(identifier: .gregorian).component(.year, from: d)
    }
}
