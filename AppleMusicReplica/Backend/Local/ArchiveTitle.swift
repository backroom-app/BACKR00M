import Foundation

enum TrackNumberPrefix {
    static func stripped(_ title: String) -> String {
        guard let match = title.wholeMatch(of: #/\d+\s*[-.]\s+(.+)/#) else { return title }
        let rest = String(match.1).trimmingCharacters(in: .whitespaces)
        return rest.isEmpty ? title : rest
    }
}

enum ArchiveTitle {
    static func songTitle(fromFileStem stem: String) -> String {
        TrackNumberPrefix.stripped(stem)
    }

    static func isSameSong(libraryTitle: String, libraryArtist: String,
                           fileStem: String, savedTitle: String, savedArtist: String) -> Bool {
        let titles = [savedTitle, songTitle(fromFileStem: fileStem)].map { $0.lowercased() }
        guard titles.contains(libraryTitle.lowercased()) else { return false }
        return savedArtist.isEmpty || libraryArtist.caseInsensitiveCompare(savedArtist) == .orderedSame
    }
}
