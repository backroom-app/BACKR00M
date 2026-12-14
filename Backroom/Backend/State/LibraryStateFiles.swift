import Foundation

extension LibraryState {
    func libraryArtist(of track: MediaItem) -> String? {
        let wanted = [track.libraryArtist, ArtistCredits.primary(track.artistName)]
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }
        for album in albumIDs.compactMap({ albums[$0] }) {
            if let hit = album.tracks.first(where: { wanted.contains($0.libraryArtist.lowercased()) }) {
                return hit.libraryArtist
            }
        }
        return nil
    }
}

extension LibraryState {
    func remove(_ album: LocalAlbum, as shown: AlbumRemoval) -> Bool {
        let songIDs = Set(album.tracks.map(\.id))
        guard shown.archivesFiles else {
            apply(.albumDeleted(songIDs: songIDs))
            return true
        }
        var ids = album.tracks.map(\.id)
        for item in shown.files {
            if let path = item.localFileURL?.path {
                ids.append(contentsOf: OfflineDownloadManager.remoteIDs(forLocalPath: path))
            }
        }
        let archived = archive(shown.files)
        EmptiedFolderPrompt.shared.offer(archived.emptiedFolders)
        guard !archived.moved.isEmpty else { return false }
        for id in ids { OfflineDownloadManager.forgetDownload(remoteID: id) }
        for item in archived.moved {
            if let path = item.localFileURL?.path {
                OfflineDownloadManager.forgetDownload(localPath: path)
            }
        }
        _ = OfflineDownloadManager.takeRetiredStreamRows(matching: ids)
        apply(.albumDeleted(songIDs: songIDs))
        return true
    }
}
