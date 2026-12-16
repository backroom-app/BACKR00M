import Foundation

enum PlayArt {
    static func ownsArt(_ item: MediaItem) -> Bool {
        item.isTrackerStream
    }

    static func motionAlbum(_ item: MediaItem?) -> String? {
        guard let item, !ownsArt(item) else { return nil }
        return item.albumTitle
    }

    static func apart(_ item: MediaItem) -> String {
        guard ownsArt(item) else { return "" }
        return "\u{1F}" + (item.artworkURL?.absoluteString ?? "")
    }

    struct Cover: Sendable, Equatable {
        private(set) var item: MediaItem?
        private var released = false

        init() {}

        var url: URL? { item?.artworkURL }

        mutating func add(_ candidate: MediaItem) {
            guard candidate.artworkURL != nil else { return }
            let fromRelease = !PlayArt.ownsArt(candidate)
            guard item == nil || (fromRelease && !released) else { return }
            item = candidate
            released = fromRelease
        }
    }
}
