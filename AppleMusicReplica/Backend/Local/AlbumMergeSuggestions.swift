import Foundation

/// Which library albums look like one album split across uploads. Used by the
/// Settings Merge row (for its count) and by the merger screen (for its
/// suggestions), so both always agree. It lived on BackendSettingsView before.
enum AlbumMergeSuggestions {
    /// Fuzzy split-album detection, same idea as the download dedupe's
    /// version grouping: albums whose titles fold to the same key probably
    /// came from one era split across uploads. The merge itself is always
    /// user-confirmed, so near-misses are safe to suggest.
    static func suggestionGroups(in albums: [LocalAlbum]) -> [[LocalAlbum]] {
        var buckets: [String: [LocalAlbum]] = [:]
        for album in albums {
            buckets[foldAlbumTitle(album.title), default: []].append(album)
        }
        return buckets.values.filter { $0.count > 1 }
            .sorted { $0[0].title < $1[0].title }
    }

    /// Lowercase letters+digits only, with bracketed/parenthetical suffixes
    /// ([v2], (Disc 2), (Deluxe)…) stripped — the version noise that splits
    /// one album into several rows.
    static func foldAlbumTitle(_ title: String) -> String {
        var s = title.lowercased()
        // Strip bracketed runs first, then parenthesized ones.
        while let open = s.firstIndex(of: "["), let close = s[open...].firstIndex(of: "]") {
            s.removeSubrange(open...close)
        }
        while let open = s.firstIndex(of: "("), let close = s[open...].firstIndex(of: ")") {
            s.removeSubrange(open...close)
        }
        return s.filter { $0.isLetter || $0.isNumber }
    }
}
