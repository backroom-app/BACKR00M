import Foundation

/// A tracker module that reads trackers itself (`readTracker`), and may list its own artists
/// (`getArtists`). The app builds one per added tracker module, in the user's module order.
public struct TrackerSource: Sendable {
    public let id: String
    public let name: String
    public let artists: (@Sendable () async throws -> [Artist])?
    public let read: @Sendable (String) async throws -> Data

    public init(
        id: String,
        name: String,
        artists: (@Sendable () async throws -> [Artist])? = nil,
        read: @escaping @Sendable (String) async throws -> Data
    ) {
        self.id = id
        self.name = name
        self.artists = artists
        self.read = read
    }
}
