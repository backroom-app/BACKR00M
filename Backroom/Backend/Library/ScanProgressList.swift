import Foundation

struct ScanProgressList: Sendable {
    private var byKey: [String: MediaItem]

    init(_ tracks: [MediaItem]) {
        var byKey: [String: MediaItem] = [:]
        byKey.reserveCapacity(tracks.count)
        for track in tracks {
            let key = Self.identityKey(track)
            if let held = byKey[key], held.id <= track.id { continue }
            byKey[key] = track
        }
        self.byKey = byKey
    }

    static func identityKey(_ item: MediaItem) -> String {
        item.localFileURL.map { "file:" + $0.standardizedFileURL.path } ?? "id:" + item.id
    }

    mutating func merge(_ batch: [MediaItem]) {
        for track in batch {
            byKey[Self.identityKey(track)] = track
        }
    }

    var tracks: [MediaItem] { Array(byKey.values) }
}
