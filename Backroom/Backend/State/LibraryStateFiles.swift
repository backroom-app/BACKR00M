import Combine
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

    func hasPhoneFiles(_ songs: [MediaItem]) -> Bool {
        LibraryScanner.albumHasLocalFiles(songs)
    }

    func watchMusicFolder(_ on: Bool) {
        if on {
            MusicFolderWatch.shared.resume()
        } else {
            MusicFolderWatch.shared.stop()
        }
    }

    func musicFolder(_ folder: URL, isRoot: Bool) -> (folders: [URL], songFiles: [URL])? {
        MusicFolderWatch.contents(of: folder, isRoot: isRoot)
    }

    nonisolated static func trackerLinks(for artistID: String) -> DatabaseStore.LinkCache {
        DatabaseStore.linkCacheEntry(for: artistID)
    }

    nonisolated static func keepTrackerLinks(artistID: String, resolved: [String: String], failed: Set<String>) {
        DatabaseStore.saveLinkCacheEntry(artistID: artistID, resolved: resolved, failed: failed)
    }

    func waitUntilLoaded() async {
        await MediaLibrary.shared.ready()
    }

    var albumsInOrder: [LocalAlbum] {
        MediaLibrary.shared.albums
    }

    static func startMirrors() {
        LibraryMirrors.start()
    }

    static func follow(_ player: PlaybackCoordinator) {
        LibraryMirrors.watch(player)
    }

    static func followDownloads<J: Publisher, L: Publisher>(_ jobs: J, line: L)
    where J.Output == [String: DownloadJobSnapshot], J.Failure == Never, L.Output == String?, L.Failure == Never {
        LibraryMirrors.watchDownloads(jobs, line: line)
    }
}
