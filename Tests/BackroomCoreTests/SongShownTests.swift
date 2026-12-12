import Foundation
import Testing
@testable import BackroomCore

struct SongShownTests {
    private let stream = URL(string: "https://audio-ssl.itunes.apple.com/a.m4a")!
    private let video = URL(string: "https://video-ssl.itunes.apple.com/v.m4v")!

    private func catalog(_ id: String, trackID: String? = nil, title: String = "Song", explicit: Bool = false,
                         album: String = "Album", url: URL? = nil) -> MediaItem {
        var item = MediaItem(id: id, title: title, artistName: "Artist", albumTitle: album, albumArtistName: "Artist",
                             duration: 200, artworkURL: nil,
                             source: .catalogTrack(provider: "apple", trackID: trackID ?? id, streamURL: url ?? stream))
        item.isExplicit = explicit
        return item
    }

    private func file(_ path: String, album: String = "Album") -> MediaItem {
        MediaItem(id: "local." + path, title: "Song", artistName: "Artist", albumTitle: album, albumArtistName: "Artist",
                  duration: 200, artworkURL: nil, source: .localFile(fileURL: URL(fileURLWithPath: path)))
    }

    private func job(_ progress: Double, done: Bool = false, error: String? = nil) -> DownloadJobSnapshot {
        DownloadJobSnapshot(progress: progress, isCompleted: done, error: error)
    }

    private func shown(_ item: MediaItem, job: DownloadJobSnapshot? = nil, saved: Bool = false, gone: Bool = false,
                       _ state: SongShown.State = .init()) -> SongShown {
        let status = TrackDownloadStatus.make(isOffline: !item.source.isStream || saved,
                                              job: job, skipped: DownloadPlan.isPreviewOnly(item))
        return SongShown.make(item, download: status, savedOnPhone: saved, audioGone: gone, in: state)
    }

    @Test func halfDownloadedAlbumIsAnsweredSongBySong() {
        let songs = [
            shown(catalog("1"), saved: true),
            shown(catalog("2"), job: job(0.4)),
            shown(catalog("3"))
        ]
        #expect(songs.map(\.download) == [.offline, .downloading(0.4), .notDownloaded], "each song keeps its own download answer")
        #expect(songs.map(\.place) == [.saved, .online, .online], "only the finished song is saved on the phone")
        #expect(AlbumDownloadSummary.phase(songs.map(\.download)) == .downloading, "the album shows progress while one song runs")
    }

    @Test func cancelledMidwayGoesBackToTheArrow() {
        let song = shown(catalog("1"), job: nil)
        #expect(song.download == .notDownloaded, "a cancelled download clears its job and shows the arrow")
        #expect(song.place == .online, "a cancelled download leaves nothing on the phone")
    }

    @Test func failedDownloadGoesBackToTheArrow() {
        let song = shown(catalog("1"), job: job(0.6, error: "link expired"))
        #expect(song.download == .failed("link expired"), "a failed download says why, never progress")
        #expect(!song.download.isDownloading, "a failed download shows no ring")
        #expect(song.place == .online, "a failed download is not saved")
    }

    @Test func aFileOnThePhoneWinsOverAFailedJob() {
        let song = shown(catalog("1"), job: job(0.6, error: "link expired"), saved: true)
        #expect(song.download == .offline, "a song saved on the phone shows downloaded even when its job failed")
        #expect(song.place == .saved, "and it is saved")
    }

    @Test func fileDeletedOutsideTheApp() {
        let item = file("/var/mobile/Music/a.m4a")
        let state = SongShown.State(library: [SongKey.stable(item.id)])
        let song = shown(item, saved: true, gone: true, state)
        #expect(shown(item, saved: true, state).place == .onPhone, "the same song with its file there is on the phone")
        #expect(song.place == .gone, "a library song whose file was deleted outside the app is gone")
        #expect(song.download == .offline, "a gone file keeps the local download answer until the next scan drops it")
    }

    @Test func downloadedTwiceOnOneAlbumIsASameAlbumCopy() {
        let first = file("/private/var/mobile/Music/Album/a.m4a")
        let second = file("/private/var/mobile/Music/Album/a 2.m4a")
        let copies = [first.id: [VersionDuplicates.Copy](), second.id: []]
        let state = SongShown.State(library: [first.id, second.id], copies: copies)
        #expect(shown(first, saved: true, state).copy == .sameAlbum, "the same recording twice on one album is the duplicate warning")
        #expect(shown(second, saved: true, state).copy == .sameAlbum, "both copies say so")
        #expect(shown(file("/private/var/mobile/Music/Album/b.m4a"), saved: true, state).copy == .single, "a song with no copy is single")
    }

    @Test func sameRecordingOnTwoAlbums() {
        let single = file("/private/var/mobile/Music/Single/a.m4a", album: "Single")
        let album = file("/private/var/mobile/Music/Album/a.m4a")
        let copies = [single.id: [VersionDuplicates.Copy(sourceID: album.id, albumTitle: "Album")],
                      album.id: [VersionDuplicates.Copy(sourceID: single.id, albumTitle: "Single")]]
        let state = SongShown.State(library: [single.id, album.id], copies: copies)
        #expect(shown(single, saved: true, state).copy == .otherAlbums(["Album"]), "the single names the album it is also on")
        #expect(shown(album, saved: true, state).copy == .otherAlbums(["Single"]), "the album names the single")
    }

    @Test func regularEditionSavedThroughItsDeluxeTwin() {
        let regular = catalog("regular-1", trackID: "1001", album: "BULLY")
        let playbackRule = TrackDownloadStatus.make(isOffline: true, job: nil)
        let song = SongShown.make(regular, download: playbackRule, savedOnPhone: true, in: .init())
        #expect(song.download == .offline, "a regular song whose deluxe twin is saved shows downloaded, as playback plays it from the phone")
        #expect(song.place == .saved, "the twin's file counts as saved")
    }

    @Test func streamCopyNextToAFile() {
        let local = file("/private/var/mobile/Music/Album/a.m4a")
        let streamCopy = catalog("streamed-1")
        let state = SongShown.State(library: [local.id], favorites: [local.id])
        let fileSong = shown(local, saved: true, state)
        let streamSong = shown(streamCopy, saved: true, state)
        #expect(fileSong.place == .onPhone, "the file is on the phone")
        #expect(streamSong.place == .saved, "the stream copy matched to the file is saved")
        #expect(fileSong.isFavorite && !streamSong.isFavorite, "favorites follow each copy's own key")
    }

    @Test func songOnlyInHistory() {
        let kept = file("/private/var/mobile/Music/Old/a.m4a")
        #expect(shown(kept, saved: true).place == .historyOnly, "a file no longer in the library is history only")
        let deleted = file("/private/var/mobile/Music/Old/b.m4a")
        #expect(shown(deleted, saved: true, gone: true).place == .gone, "a history song whose file is gone is gone")
        #expect(shown(catalog("9")).place == .online, "a streamed song from history stays online")
    }

    @Test func cleanedCopy() {
        let item = catalog("1", explicit: true)
        #expect(shown(item, saved: true, .init(playsClean: ["1"])).rating == .cleaned, "an explicit song playing its clean copy shows C")
        #expect(shown(item).rating == .explicit, "an explicit song without a clean copy shows E")
        #expect(shown(catalog("2"), .init(playsClean: ["2"])).rating == .plain, "a song that is not explicit shows no badge")
    }

    @Test func appClosedMidDownload() {
        let song = shown(catalog("1"), job: nil, saved: false)
        #expect(song.download == .notDownloaded, "a job lost with the app and no file shows the arrow until the batch resumes")
        #expect(song.place == .online, "nothing half written counts as saved")
    }

    @Test func downloadIsShownAsGiven() {
        let statuses: [TrackDownloadStatus] = [.offline, .downloading(0.3), .notDownloaded, .skipped]
        for status in statuses {
            #expect(SongShown.make(catalog("1"), download: status, savedOnPhone: false, in: .init()).download == status,
                    "the download answer is shown as the downloads owner gives it")
        }
    }

    @Test func previewOnlyVideoIsSkipped() {
        let song = shown(catalog("v", url: video), saved: true)
        #expect(song.isVideo, "a catalog music video is a video")
        #expect(song.download == .skipped, "a preview-only video is never shown as downloaded")
    }

    @Test func favoriteByStableKey() {
        let item = file("/var/mobile/Music/a.m4a")
        let state = SongShown.State(favorites: [SongKey.stable("local./private/var/mobile/Music/a.m4a")])
        #expect(shown(item, state).isFavorite, "a favorite saved under /private/var shows on the /var spelling")
    }

    @Test func playbackMatchesByIDThenKey() {
        let item = file("/var/mobile/Music/a.m4a")
        let other = "local./private/var/mobile/Music/a.m4a"
        #expect(shown(item, .init(nowPlaying: .init(id: item.id, showsPlaying: true))).playback == .playing, "the playing song by id")
        #expect(shown(item, .init(nowPlaying: .init(id: other, showsPlaying: false))).playback == .paused, "the same file under another spelling")
        #expect(shown(catalog("2"), .init(nowPlaying: .init(id: "3", showsPlaying: true))).playback == .idle, "another song is idle")
        let loading = SongShown.State(nowPlaying: .init(id: "2", showsPlaying: true), loadingID: "2")
        #expect(shown(catalog("2"), loading).playback == .loading, "a loading song shows the ring, not playing")
        #expect(shown(catalog("4"), .init(loadingID: nil)).playback == .idle, "a looked-up song with no id loads no row")
    }

    @Test func passesWhatItIsThrough() {
        let song = shown(catalog("1", title: "Title"))
        #expect(song.title == "Title" && song.artist == "Artist" && song.album == "Album", "the item's words are shown as they are")
        #expect(song.length == 200 && song.key == "1", "length and key come from the item")
    }
}
