import Foundation

/// Resolves tracker `links[].url` values into playable / downloadable URLs.
///
/// Resolution lives entirely in a tracker module (`linkResolver`); this type only forwards.
public enum TrackLinkResolver {

    /// Turns a track's links into a playable URL. Set by the app from a tracker module;
    /// nil (no module) means nothing resolves.
    nonisolated(unsafe) public static var linkResolver: (@Sendable ([String]) async -> URL?)?

    /// Resolves a single link to a streamable/downloadable URL, or `nil` if it can't.
    public static func resolve(_ rawURL: String) async -> URL? {
        await linkResolver?([rawURL])
    }

    /// The first usable link of a track (the module orders and races the hosts).
    public static func resolve(track: V3Track) async -> URL? {
        await linkResolver?(track.allLinks.map(\.url))
    }
}
