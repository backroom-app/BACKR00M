import Foundation

extension LibraryState {
    func shown(_ item: MediaItem) -> SongShown {
        shown([item])[0]
    }

    func shown(_ items: [MediaItem]) -> [SongShown] {
        let player = MusicBackend.shared.player
        let copies = MediaLibrary.shared.duplicateCopies(of: items).mapValues { found in
            found.map { VersionDuplicates.Copy(sourceID: $0.sourceID, albumTitle: $0.albumTitle) }
        }
        let clean = CleanLibrary.shared
        return SongShown.list(
            items,
            download: { AlbumDownloads.statuses([$0])[0] },
            audioGone: { audioGone(of: $0) },
            inLibrary: { holds(key: $0) },
            isFavorite: { favorites.contains($0) },
            playsClean: { clean.isClean($0) },
            copies: copies,
            nowPlaying: player.currentTrack.map { SongShown.NowPlaying(id: $0.id, showsPlaying: player.isPlaying) },
            loadingID: SongLoading.shared.song?.id
        )
    }

    func audioGone(of item: MediaItem) -> Bool {
        guard case .localFile(let url) = item.source else { return false }
        return !FileManager.default.fileExists(atPath: url.path)
    }
}
