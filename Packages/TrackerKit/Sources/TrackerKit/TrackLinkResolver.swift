import Foundation

public enum LinkAnswer: Sendable, Equatable {
    case found(URL)
    case none
    case failed

    public var url: URL? {
        if case .found(let url) = self { return url }
        return nil
    }
}

/// Resolves tracker `links[].url` values into playable / downloadable URLs.
///
/// Resolution lives entirely in a tracker module (`linkResolver`); this type only forwards.
public enum TrackLinkResolver {

    @MainActor public static var linkResolver: (@Sendable ([String]) async -> LinkAnswer)?

    public static func resolve(_ rawURL: String) async -> URL? {
        await answer(links: [rawURL]).url
    }

    public static func resolve(track: V3Track) async -> URL? {
        await answer(track: track).url
    }

    public static func answer(track: V3Track) async -> LinkAnswer {
        await answer(links: track.allLinks.map(\.url))
    }

    static func answer(links: [String]) async -> LinkAnswer {
        guard let resolver = await linkResolver else { return .failed }
        return await resolver(links)
    }
}
