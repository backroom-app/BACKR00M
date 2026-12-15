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
        DownloadJobSnapshot(progress: progress, isCompleted: done, failure: error.map { .init(kind: .notFound, words: $0) })
    }

    private func shown(_ item: MediaItem, job: DownloadJobSnapshot? = nil, saved: Bool = false, gone: Bool = false,
                       _ state: SongShown.State = .init()) -> SongShown {
        let status = TrackDownloadStatus.make(isOffline: !item.source.isStream || saved,
                                              job: job, skipped: DownloadPlan.isPreviewOnly(item))
        return SongShown.make(item, download: status, audioGone: gone, in: state)
    }

    @Test func halfDownloadedAlbumIsAnsweredSongBySong() {
        let songs = [
            shown(catalog("1"), saved: true),
            shown(catalog("2"), job: job(0.4)),
            shown(catalog("3"))
        ]
        #expect(songs.map(\.download) == [.offline, .downloading(0.4), .notDownloaded], "each song keeps its own download answer")
        #expect(songs.map(\.place) == [.online, .online, .online], "a catalog song stays online; only the download answer says saved")
        #expect(AlbumDownloadSummary.phase(songs.map(\.download)) == .downloading, "the album shows progress while one song runs")
    }

    @Test func listKeepsEachSongsDownloadAnswerWhateverElseItShows() {
        let items = [catalog("1"), file("/gone.m4a"), catalog("3", explicit: true), file("/here.m4a")]
        let answers: [String: TrackDownloadStatus] = ["1": .offline, "local./gone.m4a": .offline, "3": .downloading(0.5), "local./here.m4a": .offline]
        let list = SongShown.list(items, download: { answers[$0.id]! }, audioGone: { $0.id == "local./gone.m4a" },
                                  inLibrary: { _ in true }, isFavorite: { _ in true }, playsClean: { _ in true },
                                  copies: ["1": [.init(sourceID: "9", albumTitle: "Other")]],
                                  nowPlaying: .init(id: "3", showsPlaying: true), loadingID: "1")
        #expect(list.map(\.download) == items.map { answers[$0.id]! },
                "a shown song's download is the download answer as given, so the album's download button reads AlbumDownloads.statuses alone")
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
        #expect(song.place == .online, "where the audio is does not repeat the download answer")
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
        #expect(shown(single, saved: true, state).copy == .otherAlbums([.init(sourceID: album.id, albumTitle: "Album")]),
                "the single names the album it is also on and the copy there")
        #expect(shown(album, saved: true, state).copy == .otherAlbums([.init(sourceID: single.id, albumTitle: "Single")]), "the album names the single")
    }

    @Test func regularEditionSavedThroughItsDeluxeTwin() {
        let regular = catalog("regular-1", trackID: "1001", album: "BULLY")
        let playbackRule = TrackDownloadStatus.make(isOffline: true, job: nil)
        let song = SongShown.make(regular, download: playbackRule, in: .init())
        #expect(song.download == .offline, "a regular song whose deluxe twin is saved shows downloaded, as playback plays it from the phone")
    }

    @Test func streamCopyNextToAFile() {
        let local = file("/private/var/mobile/Music/Album/a.m4a")
        let streamCopy = catalog("streamed-1")
        let state = SongShown.State(library: [local.id], favorites: [local.id])
        let fileSong = shown(local, saved: true, state)
        let streamSong = shown(streamCopy, saved: true, state)
        #expect(fileSong.place == .onPhone, "the file is on the phone")
        #expect(streamSong.download == .offline, "the stream copy matched to the file shows downloaded")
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
        let lost = shown(catalog("1"), job: nil, saved: false)
        #expect(lost.download == .notDownloaded, "a job lost with the app shows the arrow until the resumed job starts")
        #expect(shown(catalog("1"), job: job(0.2)).download == .downloading(0.2), "the resumed job shows its progress")
        #expect(lost.place == .online, "nothing half written counts as on the phone")
    }

    @Test func downloadIsShownAsGiven() {
        let statuses: [TrackDownloadStatus] = [.offline, .downloading(0.3), .notDownloaded, .skipped]
        for status in statuses {
            #expect(SongShown.make(catalog("1"), download: status, in: .init()).download == status,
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
        #expect(shown(catalog("2"), loading).playback == .loading(showsPlaying: true), "a loading song shows the ring, and keeps whether it plays")
        let pausedLoading = SongShown.State(nowPlaying: .init(id: "2", showsPlaying: false), loadingID: "2")
        #expect(shown(catalog("2"), pausedLoading).playback == .loading(showsPlaying: false), "a song paused while it loads stays paused")
        #expect(shown(catalog("2"), .init(nowPlaying: .init(id: "3", showsPlaying: true), loadingID: "2")).playback == .loading(showsPlaying: false), "another song playing does not make the loading one play")
        #expect(shown(catalog("4"), .init(loadingID: nil)).playback == .idle, "a looked-up song with no id loads no row")
    }

    @Test func loadingMarksOnlyTheTappedRow() {
        let item = file("/var/mobile/Music/a.m4a")
        let twin = "local./private/var/mobile/Music/a.m4a"
        #expect(shown(item, .init(loadingID: twin)).playback == .idle, "the ring marks the row that was tapped, not its twin under another spelling")
        #expect(shown(item, .init(nowPlaying: .init(id: twin, showsPlaying: true), loadingID: twin)).playback == .playing,
                "while the twin loads, this row follows playing by key")
    }

    @Test func listReadsTheStateOnce() {
        let a = file("/private/var/mobile/Music/Album/a.m4a")
        let b = catalog("2", explicit: true)
        let c = file("/var/mobile/Music/Gone/c.m4a")
        var asked = 0
        let songs = SongShown.list(
            [a, b, c],
            download: { $0.id == "2" ? .downloading(0.5) : .offline },
            audioGone: { $0.id == c.id },
            inLibrary: { asked += 1; return $0 == SongKey.stable(a.id) },
            isFavorite: { $0 == SongKey.stable(c.id) },
            playsClean: { $0 == "2" },
            copies: [a.id: []],
            nowPlaying: .init(id: "local./var/mobile/Music/Album/a.m4a", showsPlaying: false),
            loadingID: "2")
        #expect(asked == 3, "each song asks the library once")
        #expect(songs.map(\.place) == [.onPhone, .online, .gone], "each place from its own song")
        #expect(songs.map(\.download) == [.offline, .downloading(0.5), .offline], "each download answer as given")
        #expect(songs.map(\.isFavorite) == [false, false, true], "favorites by stable key")
        #expect(songs.map(\.rating) == [.plain, .cleaned, .plain], "clean by id")
        #expect(songs.map(\.copy) == [.sameAlbum, .single, .single], "copies from the one list answer")
        #expect(songs.map(\.playback) == [.paused, .loading(showsPlaying: false), .idle], "playing by key, loading by id")
    }

    @Test func passesWhatItIsThrough() {
        let song = shown(catalog("1", title: "Title"))
        #expect(song.title == "Title" && song.artist == "Artist" && song.album == "Album", "the item's words are shown as they are")
        #expect(song.length == 200 && song.key == "1", "length and key come from the item")
    }
}
