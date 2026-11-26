import Foundation

enum TrackNumberPrefix {
    static func stripped(_ title: String) -> String {
        ArchiveTitle.songTitle(fromFileStem: title)
    }
}

enum ArchiveTitle {
    static func songTitle(fromFileStem stem: String) -> String {
        guard let match = stem.wholeMatch(of: #/\d{1,3}\s*[-.]\s*(.+)/#) else { return stem }
        return String(match.1)
    }

    static func isSameSong(libraryTitle: String, libraryArtist: String,
                           fileStem: String, savedTitle: String, savedArtist: String) -> Bool {
        libraryTitle.lowercased() == songTitle(fromFileStem: fileStem).lowercased()
    }
}
