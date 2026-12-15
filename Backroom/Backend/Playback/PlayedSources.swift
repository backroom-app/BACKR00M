import Foundation

@MainActor
enum PlayedSources {
    private static let played = Store<String, PlayedSource>(StorePolicy(
        name: "PlayedSources",
        version: 1,
        memoryLimit: 200,
        isFresh: { _, _ in true },
        persistence: .memory
    ))

    static func record(_ source: PlayedSource, for trackID: String) {
        played.put(source, for: trackID)
    }

    static func of(_ trackID: String) -> PlayedSource? {
        played.peek(trackID).value
    }
}

extension PlaybackResolver.ResolveError: ListenerFacingError {}
