import Foundation

// MARK: - Errors

public enum ArtistGridError: Error, LocalizedError, Sendable {
    case invalidURL(String)
    case invalidResponse
    case httpStatus(Int)
    case decoding(String)
    case noTrackerId(String)
    case unavailable

    public var errorDescription: String? {
        switch self {
        case .invalidURL(let value): "Invalid URL: \(value)"
        case .unavailable: "No tracker module is added."
        case .invalidResponse: "The server returned an invalid response."
        case .httpStatus(let code): "The server returned HTTP \(code)."
        case .decoding(let message): "Failed to decode response: \(message)"
        case .noTrackerId(let value): "Could not extract a tracker id from: \(value)"
        }
    }
}

// MARK: - Flexible primitives

/// A JSON value that may be either a single string or an array of strings.
public enum StringOrArray: Codable, Sendable, Hashable {
    case one(String)
    case many([String])

    public init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let value = try? container.decode(String.self) {
            self = .one(value)
        } else if let value = try? container.decode([String].self) {
            self = .many(value)
        } else {
            self = .many([])
        }
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .one(let value): try container.encode(value)
        case .many(let value): try container.encode(value)
        }
    }

    public var values: [String] {
        switch self {
        case .one(let value): [value]
        case .many(let value): value
        }
    }

    public var first: String? { values.first }
}

// MARK: - Tracker (V3) models

/// The track name can be either an object (`{raw,title,credits}`) or a bare string.
public struct V3TrackName: Codable, Sendable, Hashable {
    public let raw: String?
    public let title: String
    public let credits: [String]

    public init(raw: String?, title: String, credits: [String]) {
        self.raw = raw
        self.title = title
        self.credits = credits
    }

    private enum CodingKeys: String, CodingKey {
        case raw, title, credits
    }

    public init(from decoder: any Decoder) throws {
        if let value = try? decoder.singleValueContainer().decode(String.self) {
            self.raw = value
            self.title = value
            self.credits = []
            return
        }
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let raw = try container.decodeIfPresent(String.self, forKey: .raw)
        let title = try container.decodeIfPresent(String.self, forKey: .title) ?? raw ?? ""
        let credits = try container.decodeIfPresent([String].self, forKey: .credits) ?? []
        self.raw = raw
        self.title = title
        self.credits = credits
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodeIfPresent(raw, forKey: .raw)
        try container.encode(title, forKey: .title)
        try container.encode(credits, forKey: .credits)
    }
}

/// A single downloadable link attached to a track.
public struct V3Link: Codable, Sendable, Hashable {
    public let url: String
    public let text: String?

    public init(url: String, text: String? = nil) {
        self.url = url
        self.text = text
    }
}

/// A rich-text fragment used by newer tracker sheets.
public struct V3NoteSegment: Codable, Sendable, Hashable {
    public let text: String
    public let href: String?
    public let color: String?
}

public struct V3Track: Codable, Sendable, Hashable {
    public let name: V3TrackName
    public let notes: String?
    public let notesSegments: [V3NoteSegment]?
    public let trackLength: String?
    public let fileDate: String?
    public let leakDate: String?
    public let availableLength: String?
    public let quality: String?
    public let type: String?
    public let subEra: String?
    public let image: String?
    public let artUsed: Bool?
    public let ogFilename: String?
    public let links: [V3Link]?

    public init(
        name: V3TrackName,
        notes: String? = nil,
        notesSegments: [V3NoteSegment]? = nil,
        trackLength: String? = nil,
        fileDate: String? = nil,
        leakDate: String? = nil,
        availableLength: String? = nil,
        quality: String? = nil,
        type: String? = nil,
        subEra: String? = nil,
        image: String? = nil,
        artUsed: Bool? = nil,
        ogFilename: String? = nil,
        links: [V3Link]? = nil
    ) {
        self.name = name
        self.notes = notes
        self.notesSegments = notesSegments
        self.trackLength = trackLength
        self.fileDate = fileDate
        self.leakDate = leakDate
        self.availableLength = availableLength
        self.quality = quality
        self.type = type
        self.subEra = subEra
        self.image = image
        self.artUsed = artUsed
        self.ogFilename = ogFilename
        self.links = links
    }

    /// Every usable link (falls back to `quality` / `availableLength` when they contain URLs).
    public var allLinks: [V3Link] {
        var result: [V3Link] = []
        for link in links ?? [] where link.url.hasPrefix("http") {
            result.append(link)
        }
        if result.isEmpty {
            if let quality, quality.hasPrefix("http") { result.append(V3Link(url: quality)) }
            else if let availableLength, availableLength.hasPrefix("http") { result.append(V3Link(url: availableLength)) }
        }
        return result
    }

    /// A stable identifier derived from the primary link (matches the web app's `generateTrackId`).
    public var stableID: String {
        if let link = allLinks.first?.url { return Self.hashID(link) }
        return Self.hashID(name.title)
    }

    static func hashID(_ string: String) -> String {
        var hash: Int32 = 0
        for scalar in string.unicodeScalars {
            hash = (hash << 5) &- hash &+ Int32(bitPattern: scalar.value)
        }
        let magnitude = UInt32(bitPattern: hash)
        return "tk" + String(magnitude, radix: 36)
    }
}

/// A flat track carries the same fields as `V3Track` plus the era it belongs to.
public struct V3FlatTrack: Decodable, Sendable, Hashable {
    public let track: V3Track
    public let era: String
    public let eraColor: String?
    public let eraTextColor: String?
    public let eraFont: String?
    public let fontFamily: String?
    public let ogFilename: String?

    private enum CodingKeys: String, CodingKey {
        case era, eraColor, eraTextColor, eraFont, fontFamily, ogFilename
    }

    public init(from decoder: any Decoder) throws {
        self.track = try V3Track(from: decoder)
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.era = try container.decodeIfPresent(String.self, forKey: .era) ?? ""
        self.eraColor = try container.decodeIfPresent(String.self, forKey: .eraColor)
        self.eraTextColor = try container.decodeIfPresent(String.self, forKey: .eraTextColor)
        self.eraFont = try container.decodeIfPresent(String.self, forKey: .eraFont)
        self.fontFamily = try container.decodeIfPresent(String.self, forKey: .fontFamily)
        self.ogFilename = try container.decodeIfPresent(String.self, forKey: .ogFilename)
    }
}

public struct V3EraDate: Codable, Sendable, Hashable {
    public let date: String
    public let event: String
    public let era: String
}

public struct V3Tab: Codable, Sendable, Hashable {
    public let name: String
    public let slug: String
    public let gid: String
}

public struct V3Era: Codable, Sendable, Hashable {
    public let name: String
    public let aka: [String]?
    public let stats: [String: Int]?
    public let statsRaw: String?
    public let tracks: [V3Track]
    public let timeline: String?
    public let description: String?
    public let coverArt: String?
    public let eraLogo: String?
    public let color: String?
    public let textColor: String?
    public let font: String?
    public let fontFamily: String?
    public let eraDates: [V3EraDate]?

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.name = try container.decodeIfPresent(String.self, forKey: .name) ?? ""
        self.aka = try container.decodeIfPresent([String].self, forKey: .aka)
        self.stats = try container.decodeIfPresent([String: Int].self, forKey: .stats)
        self.statsRaw = try container.decodeIfPresent(String.self, forKey: .statsRaw)
        self.tracks = try container.decodeIfPresent([V3Track].self, forKey: .tracks) ?? []
        self.timeline = try container.decodeIfPresent(String.self, forKey: .timeline)
        self.description = try container.decodeIfPresent(String.self, forKey: .description)
        self.coverArt = try container.decodeIfPresent(String.self, forKey: .coverArt)
        self.eraLogo = try container.decodeIfPresent(String.self, forKey: .eraLogo)
        self.color = try container.decodeIfPresent(String.self, forKey: .color)
        self.textColor = try container.decodeIfPresent(String.self, forKey: .textColor)
        self.font = try container.decodeIfPresent(String.self, forKey: .font)
        self.fontFamily = try container.decodeIfPresent(String.self, forKey: .fontFamily)
        self.eraDates = try container.decodeIfPresent([V3EraDate].self, forKey: .eraDates)
    }

    private enum CodingKeys: String, CodingKey {
        case name, aka, stats, statsRaw, tracks, timeline, description
        case coverArt, eraLogo, color, textColor, font, fontFamily, eraDates
    }
}

/// The top-level tracker response (`GET /sh/{id}/`).
public struct V3Response: Decodable, Sendable, Hashable {
    public let name: String?
    public let tab: V3Tab?
    public let tabs: [V3Tab]?
    public let headers: [String]?
    public let eras: [V3Era]?
    public let tracks: [V3FlatTrack]?
    public let footnotes: [String]?
    public let eraDates: [V3EraDate]?
    public let credits: StringOrArray?
    public let discord: StringOrArray?
    public let lastUpdated: Int?

    /// `true` when the response uses the flat `tracks` representation instead of `eras`.
    public var isFlat: Bool {
        (tracks?.isEmpty == false) && (eras?.isEmpty ?? true)
    }

    /// Every era + track pair, regardless of representation.
    public var allEraTracks: [(era: V3Era, track: V3Track)] {
        var result: [(V3Era, V3Track)] = []
        for era in eras ?? [] {
            for track in era.tracks { result.append((era, track)) }
        }
        return result
    }

    public var creditsText: String? { credits?.values.joined(separator: ", ") }
    public var discordLinks: [String] { discord?.values ?? [] }

    public var lastUpdatedDate: Date? {
        guard let lastUpdated else { return nil }
        return Date(timeIntervalSince1970: TimeInterval(lastUpdated))
    }
}
