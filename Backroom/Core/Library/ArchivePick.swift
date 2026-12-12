import Foundation

enum ArchivePick {
    static func songs(_ songs: [MediaItem], archive: URL, exists: (URL) -> Bool) -> [MediaItem] {
        let archived = SongKey.canonicalPath(archive.standardizedFileURL.path) + "/"
        var seen = Set<String>()
        return songs.filter { song in
            guard let file = song.localFileURL else { return false }
            let path = SongKey.canonicalPath(file.standardizedFileURL.path)
            guard !path.hasPrefix(archived), exists(file) else { return false }
            return seen.insert(path).inserted
        }
    }
}
