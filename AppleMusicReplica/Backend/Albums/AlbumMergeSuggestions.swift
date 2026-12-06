import Foundation

enum AlbumMergeSuggestions {
    static func suggestionGroups(in albums: [LocalAlbum]) -> [[LocalAlbum]] {
        var buckets: [String: [LocalAlbum]] = [:]
        for album in albums {
            let title = foldAlbumTitle(album.title)
            guard !title.isEmpty else { continue }
            buckets[title + "\n" + ArtistCredits.primary(album.artistName).tagFolded, default: []].append(album)
        }
        return buckets.values.filter { $0.count > 1 }
            .sorted { ($0[0].title, $0[0].artistName) < ($1[0].title, $1[0].artistName) }
    }

    static func foldAlbumTitle(_ title: String) -> String {
        var s = title.lowercased()
        for (opening, closing) in [("[", "]"), ("(", ")")] as [(Character, Character)] {
            while let open = s.firstIndex(of: opening), let close = s[open...].firstIndex(of: closing) {
                s.removeSubrange(open...close)
            }
        }
        return s.filter { $0.isLetter || $0.isNumber }
    }
}
