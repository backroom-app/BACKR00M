import Foundation

/// The file host behind a tracker link.
public enum TrackSource: String, Sendable, CaseIterable {
    case pillows
    case pixeldrain
    case imgur
    case soundcloud
    case youtube
    case googledrive
    case exoshare
    case juicewrldapi
    case unknown
}

/// Resolves tracker `links[].url` values into playable / downloadable URLs.
///
/// Resolution itself lives in a tracker module (`linkResolver`); this type only
/// detects hosts and forwards.
public enum TrackLinkResolver {

    /// Turns a track's links into a playable URL. Set by the app from a tracker module;
    /// nil (no module) means nothing resolves.
    nonisolated(unsafe) public static var linkResolver: (@Sendable ([String]) async -> URL?)?

    public static func normalize(_ url: String) -> String {
        url.replacingOccurrences(of: "pillowcase.su", with: "pillows.su")
    }

    /// Detects which host a link points at.
    public static func source(for rawURL: String) -> TrackSource {
        let url = normalize(rawURL)
        if matches(url, #"https?://pillows\.su/f/"#) { return .pillows }
        if matches(url, #"https?://(?:www\.|music\.)?youtube\.com/|https?://youtu\.be/"#) { return .youtube }
        if matches(url, #"https?://pixeldrain\.com/[du]/"#) { return .pixeldrain }
        if matches(url, #"https?://juicewrldapi\.com/juicewrld"#) { return .juicewrldapi }
        if matches(url, #"https?://.*imgur\.gg"#) { return .imgur }
        if matches(url, #"https?://(www\.)?soundcloud\.com/"#) { return .soundcloud }
        if matches(url, #"https?://drive\.google\.com/file/d/"#) { return .googledrive }
        if matches(url, #"https?://(?:www\.)?exoshare\.org/share/"#) { return .exoshare }
        return .unknown
    }

    /// Resolves a single link to a streamable/downloadable URL, or `nil` if it can't.
    public static func resolve(_ rawURL: String) async -> URL? {
        await linkResolver?([rawURL])
    }

    /// The first usable link of a track (the module orders and races the hosts).
    public static func resolve(track: V3Track) async -> URL? {
        await linkResolver?(track.allLinks.map(\.url))
    }

    private static func matches(_ string: String, _ pattern: String) -> Bool {
        string.range(of: pattern, options: .regularExpression) != nil
    }
}
