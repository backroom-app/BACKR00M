import Foundation
import Testing
@testable import BackroomCore

struct MotionCoverTests {
    @Test func motionCover() {


        func motion(_ text: String) -> Bool {
            ArtworkLimits.isMotionAddress(URL(string: text))
        }
        #expect(motion("https://mvod.itunes.apple.com/itunes-assets/a/b/master.m3u8"), "an https motion cover address is used")
        #expect(motion("HTTPS://mvod.itunes.apple.com/a/video.mp4"), "an upper-case https motion cover address is used")
        #expect(!(motion("http://mvod.itunes.apple.com/itunes-assets/a/b/master.m3u8")), "a plain http motion cover address is refused")
        #expect(!(motion("file:///private/var/mobile/Containers/Data/Application/x/Documents/Favorites.json")), "a file motion cover address is refused")
        #expect(!(motion("data:video/mp4;base64,AAAAIGZ0eXBpc29t")), "a data motion cover address is refused")
        #expect(!(motion("ftp://example.com/video.mp4")), "an ftp motion cover address is refused")
        #expect(!(motion("https:///video.mp4")), "an https motion cover address with no host is refused")
        #expect(!(ArtworkLimits.isMotionAddress(nil)), "a missing motion cover address is refused")

        let master = URL(string: "https://mvod.itunes.apple.com/itunes-assets/a/b/master.m3u8")!
        func line(_ text: String, _ base: URL = master) -> String? {
            ArtworkLimits.playlistAddress(text, relativeTo: base)?.absoluteString
        }
        #expect(line("720/index.m3u8") == "https://mvod.itunes.apple.com/itunes-assets/a/b/720/index.m3u8", "a relative line in an https playlist is used")
        #expect(line("https://cdn.example.com/x/video.mp4") == "https://cdn.example.com/x/video.mp4", "a full https line is used")
        #expect(line("//cdn.example.com/x/video.mp4") == "https://cdn.example.com/x/video.mp4", "a scheme-relative line takes the playlist's https")
        #expect(line("http://cdn.example.com/x/video.mp4") == nil, "a plain http variant, map or piece line is dropped")
        #expect(line("HTTP://cdn.example.com/x/video.mp4") == nil, "an upper-case plain http line is dropped")
        #expect(line("720/index.m3u8", URL(string: "http://cdn.example.com/a/master.m3u8")!) == nil, "a line in a plain http playlist is dropped")

        let mb = 1024 * 1024
        #expect(ArtworkLimits.motionBytes == 50 * mb, "one motion cover reads at most 50 MB in all, playlists included")
        #expect(ArtworkLimits.motionPieces == 64, "a motion cover's media playlist lists at most 64 entries")
        var reads = ArtworkLimits.MotionReads()
        #expect(reads.limit(playlist: true) == ArtworkLimits.playlistBytes, "a motion playlist reads at most the playlist limit")
        #expect(reads.limit(playlist: false) == ArtworkLimits.motionBytes, "a motion movie reads at most the motion limit")
        #expect(reads.took(300 * 1024) == true, "a main playlist within the limit is kept")
        #expect(reads.took(200 * 1024) == true, "a media playlist within the limit is kept")
        #expect(reads.limit(playlist: false) == ArtworkLimits.motionBytes - 500 * 1024, "what the playlists read counts against the movie")
        #expect(reads.took(20 * mb) == true, "a first 20 MB piece is kept")
        #expect(reads.took(20 * mb) == true, "a second 20 MB piece is kept")
        #expect(reads.limit(playlist: false) == 10 * mb - 500 * 1024, "each piece counts against the cover's total")
        #expect(reads.limit(playlist: true) == ArtworkLimits.playlistBytes, "a playlist still reads up to its own limit while the total has room")
        #expect(reads.took(10 * mb) == false, "a piece past the cover's total is refused")
        #expect(reads.limit(playlist: false) == 0, "nothing more is read once the cover's total is passed")
        #expect(reads.limit(playlist: true) == 0, "no playlist is read once the cover's total is passed")
        var nearEnd = ArtworkLimits.MotionReads()
        #expect(nearEnd.took(ArtworkLimits.motionBytes - 1000) == true, "a movie just within the total is kept")
        #expect(nearEnd.limit(playlist: true) == 1000, "a playlist near the end reads only what the cover has left")
        var odd = ArtworkLimits.MotionReads()
        #expect(odd.took(-1) == false, "a negative read is refused")
        #expect(odd.took(ArtworkLimits.motionBytes + 1) == false, "a single piece over the cover's total is refused")

        #expect(ArtworkLimits.motionSeconds == 60, "a motion cover plays at most a minute")
        #expect(ArtworkLimits.isMotionLength(seconds: 12.5), "a 12.5 s motion cover is kept")
        #expect(ArtworkLimits.isMotionLength(seconds: 60), "a one-minute motion cover is kept")
        #expect(!(ArtworkLimits.isMotionLength(seconds: 60.5)), "a motion cover longer than a minute is refused")
        #expect(!(ArtworkLimits.isMotionLength(seconds: 3600)), "an hour-long motion cover is refused")
        #expect(ArtworkLimits.isMotionLength(seconds: 0), "a motion cover that reports no length (a fragmented MP4 can) is refused for a week")
        #expect(ArtworkLimits.isMotionLength(seconds: -1), "a motion cover that reports a negative length is refused for a week")
        #expect(ArtworkLimits.isMotionLength(seconds: .nan), "a motion cover whose length is not known is refused for a week")
        #expect(ArtworkLimits.isMotionLength(seconds: .infinity), "a motion cover whose length is indefinite is refused for a week")
        #expect(ArtworkLimits.isKnownLength(seconds: 12.5), "a motion cover's 12.5 s length is not used for the crop")
        #expect(ArtworkLimits.isKnownLength(seconds: 3600), "a motion cover's hour-long length is not used for the crop")
        #expect(!(ArtworkLimits.isKnownLength(seconds: 0)), "a motion cover that reports no length is cropped to nothing")
        #expect(!(ArtworkLimits.isKnownLength(seconds: -1)), "a motion cover that reports a negative length is cropped to nothing")
        #expect(!(ArtworkLimits.isKnownLength(seconds: .nan)), "a motion cover whose length is not known is cropped by its unknown length")
        #expect(!(ArtworkLimits.isKnownLength(seconds: .infinity)), "a motion cover of indefinite length is cropped by its unknown length")

        #expect(ArtworkLimits.motionCacheBytes == 200_000_000, "saved motion covers take at most 200 MB")
        #expect(ArtworkLimits.motionCacheBytes >= 2 * ArtworkLimits.motionBytes, "a new motion cover always fits once older ones are cleared")
        let day = Date(timeIntervalSince1970: 1_800_000_000)
        func saved(_ name: String, _ size: Int, _ age: Double) -> FolderTrim.Entry {
            FolderTrim.Entry(url: URL(fileURLWithPath: "/tmp/AnimatedArtwork/\(name).mp4"), size: size, date: day.addingTimeInterval(-age))
        }
        let folder = [saved("old", 80, 300), saved("mid", 60, 200), saved("new", 40, 100)]
        func names(_ urls: [URL]?) -> [String]? {
            urls?.map { $0.deletingPathExtension().lastPathComponent }
        }
        #expect(names(FolderTrim.room(for: 20, in: folder, limit: 200)) == [], "a movie that fits clears nothing")
        #expect(names(FolderTrim.room(for: 50, in: folder, limit: 200)) == ["old"], "the oldest motion cover goes to make room for a new one")
        #expect(names(FolderTrim.room(for: 170, in: folder, limit: 200)) == ["old", "mid", "new"], "older motion covers go oldest first until the new one fits")
        #expect(names(FolderTrim.room(for: 201, in: folder, limit: 200)) == nil, "a movie bigger than the whole budget is refused")
        #expect(names(FolderTrim.room(for: -1, in: folder, limit: 200)) == nil, "a movie of negative size is refused")
        #expect(names(FolderTrim.room(for: 200, in: [], limit: 200)) == [], "a movie the size of the budget fits an empty folder")
        #expect(names(FolderTrim.room(for: 10, in: [saved("huge", 500, 1)], limit: 200)) == ["huge"], "a folder already over budget is cleared for a new movie")
        func shown(_ url: URL) -> Bool { url.lastPathComponent == "old.mp4" }
        #expect(names(FolderTrim.room(for: 50, in: folder, limit: 200, keeping: shown)) == ["mid"], "the motion cover on the lock screen is deleted to make room for a new one")
        #expect(names(FolderTrim.room(for: 110, in: folder, limit: 200, keeping: shown)) == ["mid", "new"], "the motion cover on the lock screen is deleted before newer ones to make room")
        #expect(names(FolderTrim.room(for: 170, in: folder, limit: 200, keeping: shown)) == nil, "a movie that fits only by deleting the cover on the lock screen is saved")
        #expect(names(FolderTrim.evictions(folder, limit: 50, keeping: shown)) == ["mid", "new"], "the trim deletes the motion cover on the lock screen")

        #expect(ArtworkLimits.motionMissSeconds == 15 * 60, "a motion cover that could not be fetched is tried again after 15 minutes")
        #expect(ArtworkLimits.motionRefusalSeconds >= 24 * 60 * 60, "a motion cover refused for its size is not fetched again for at least a day")
        #expect(ArtworkLimits.motionRefusalSeconds >= 24 * ArtworkLimits.motionMissSeconds, "a size refusal is remembered much longer than a network miss")
        let lockScreen = ArtworkLimits.motionMissKeys(albumID: "1440", album: "BULLY", artist: "Ye", type: "tall")
        let nowPlaying = ArtworkLimits.motionMissKeys(albumID: "1440", album: "Bully", artist: "YE", type: "tall")
        let beforeLookup = ArtworkLimits.motionMissKeys(albumID: nil, album: "Bully", artist: "YE", type: "tall")
        #expect(lockScreen == ["1440_tall"], "a lock-screen refusal is kept under a key other than the cover's file name, or also under the album's title")
        #expect(nowPlaying == lockScreen, "Now Playing records a refusal under a key the lock screen does not check")
        #expect(beforeLookup == [ArtworkLimits.motionAlbumKey(album: "Bully", artist: "Ye", type: "tall")].compactMap { $0 }, "a lookup that finds no Apple album is not remembered under the album's title")
        #expect(Set(beforeLookup).isDisjoint(with: Set(lockScreen)), "a refusal of a cover whose Apple album is known stops another album with the same title and artist from looking its Apple album up")
        let blueKeys = ArtworkLimits.motionMissKeys(albumID: "1001", album: "Weezer", artist: "Weezer", type: "tall")
        let greenKeys = ArtworkLimits.motionMissKeys(albumID: "2002", album: "Weezer", artist: "Weezer", type: "tall")
        #expect(Set(blueKeys).isDisjoint(with: Set(greenKeys)), "a refused or missed moving cover of one self-titled album (the Blue Album) stops another album with the same title and artist (the Green Album)")
        #expect(ArtworkLimits.motionMissKeys(albumID: "1440", album: nil, artist: "Ye", type: "square") == ["1440_square"], "a song with no album title is remembered under its cover's file name only")
        #expect(ArtworkLimits.motionMissKeys(albumID: "1440", album: "", artist: "Ye", type: "square") == ["1440_square"], "an empty album title is not a key")
        #expect(Set(lockScreen).isDisjoint(with: Set(ArtworkLimits.motionMissKeys(albumID: "1440", album: "Bully", artist: "Ye", type: "square"))), "a refused tall cover does not stop the square one")

        func motionRead(status: Int?, expected: Int64 = -1, chunks: [Int] = [10], limit: Int = 1000,
                        failed: Bool = false, cancelled: Bool = false, timedOut: Bool = false) -> ArtworkLimits.Outcome {
            var intake = ArtworkLimits.Intake(limit: limit, onlyTooBigRefused: true)
            if intake.start(status: status, expected: expected) {
                for size in chunks {
                    guard intake.add(Data(repeating: 1, count: size)) else { break }
                }
            }
            return intake.finish(failed: failed, cancelled: cancelled, timedOut: timedOut)
        }
        #expect(motionRead(status: 200) == .data(Data(repeating: 1, count: 10)), "a motion cover piece within the limit gives its bytes")
        #expect(motionRead(status: 200, chunks: [400], failed: true, timedOut: true) == .failed, "a motion cover piece that stalls until the time limit is refused for a week instead of tried again in 15 minutes")
        #expect(motionRead(status: nil, chunks: [], failed: true, timedOut: true) == .failed, "a motion cover host that never answers within the time limit is refused for a week")
        #expect(motionRead(status: 200, chunks: [400], failed: true, cancelled: true) == .failed, "a motion cover download cancelled halfway is refused for a week")
        #expect(motionRead(status: nil, chunks: [], failed: true, cancelled: true) == .failed, "a motion cover download cancelled before any answer is refused for a week")
        #expect(motionRead(status: 429, failed: true, cancelled: true) == .failed, "a 429 from the motion cover host is refused for a week")
        #expect(motionRead(status: 403, failed: true, cancelled: true) == .failed, "an expired motion cover address (403) is refused for a week")
        #expect(motionRead(status: 404, failed: true, cancelled: true) == .failed, "a 404 from the motion cover host is refused for a week")
        #expect(motionRead(status: 503, failed: true, cancelled: true) == .failed, "a 503 from the motion cover host is refused for a week")
        #expect(motionRead(status: 200, chunks: [], failed: false) == .data(Data()), "an empty motion cover answer is not a size refusal")
        var unanswered = ArtworkLimits.Intake(limit: 1000, onlyTooBigRefused: true)
        #expect(unanswered.finish(failed: false) == .failed, "a motion cover read that ends with no answer is refused for a week")
        #expect(motionRead(status: 200, expected: 5000) == .refused, "a motion cover piece announcing more than the cover has left is tried again every 15 minutes")
        #expect(motionRead(status: 200, expected: 5000, failed: true, cancelled: true) == .refused, "a motion cover piece refused for its announced size is tried again after the cancel")
        #expect(motionRead(status: 200, chunks: [600, 600], failed: true, cancelled: true) == .refused, "a motion cover piece that grows past what the cover has left is tried again every 15 minutes")
        #expect(motionRead(status: 200, chunks: [600, 600], failed: true, timedOut: true) == .refused, "a motion cover piece stopped at the limit is tried again when it then times out")
        #expect(motionRead(status: 200, chunks: [1], limit: 0) == .refused, "a motion cover piece read once the cover's total is used up is tried again every 15 minutes")
        var still = ArtworkLimits.Intake(limit: 1000)
        _ = still.start(status: 200, expected: -1)
        #expect(still.finish(failed: true, timedOut: true) == .refused, "a still cover that times out is tried again (the still-cover rule changed)")
        var stillCancel = ArtworkLimits.Intake(limit: 1000)
        #expect(stillCancel.finish(failed: true, cancelled: true) == .refused, "a still cover download cancelled before any answer is tried again (the still-cover rule changed)")
        var stillMissing = ArtworkLimits.Intake(limit: 1000)
        _ = stillMissing.start(status: 404, expected: -1)
        #expect(stillMissing.finish(failed: true, cancelled: true) == .refused, "a still cover's 404 is tried again (the still-cover rule changed)")

        #expect((5...30).contains(ArtworkLimits.motionCallSeconds), "a module asked for a motion cover gives up within 30 s")
        #expect((60...300).contains(ArtworkLimits.motionSaveSeconds), "a motion cover save gives up within 5 minutes, and a 50 MB cover has at least a minute")

        #expect(!(ArtworkLimits.MotionReads().wifiOnly), "a motion cover may use cellular unless Only preload on Wi-Fi is on")
        #expect(ArtworkLimits.MotionReads(wifiOnly: true).wifiOnly, "a motion cover's reads keep Only preload on Wi-Fi")

        let owners = ["1440_tall": "apple", "1440_square": "apple", "2210_square": "other", "3300_tall": "apple"]
        let albums = ["bully|ye": "1440", "donda 2|ye": "2210", "vultures|ye": "3300", "old|ye": "5000"]
        let sharing = ArtworkLimits.motionLeft(forgetting: "apple", servedMotion: true, owners: owners, albums: albums, othersServeMotion: true)
        #expect(sharing.removes("1440_tall") && sharing.removes("1440_square") && sharing.removes("3300_tall"), "an uninstalled module's motion covers stay on the phone")
        #expect(!(sharing.removes("2210_square")), "uninstalling one module removes another module's motion cover")
        #expect(sharing.removes("5000_square") && sharing.removes("test"), "uninstalling the module that served motion covers keeps covers saved before owners were recorded, so album pages show them with no module to serve them")
        #expect(sharing.owners == ["2210_square": "other"], "the uninstalled module is still listed as the owner of motion covers")
        #expect(sharing.albums == ["donda 2|ye": "2210"], "Now Playing still points at an uninstalled module's motion cover, or at one saved before owners were recorded")
        let alone = ArtworkLimits.motionLeft(forgetting: "apple", servedMotion: true, owners: owners, albums: albums, othersServeMotion: false)
        #expect(alone.removes("2210_square") && alone.removes("5000_square") && alone.removes("test"), "with no module left to serve motion covers, older motion covers stay on the phone")
        #expect(alone.owners.isEmpty && alone.albums.isEmpty, "with no module left to serve motion covers, the motion cover lists are kept")
        let unknown = ArtworkLimits.motionLeft(forgetting: "gone", servedMotion: true, owners: owners, albums: albums, othersServeMotion: true)
        #expect(!unknown.removes("1440_tall"), "uninstalling a module that saved no motion cover removes covers other modules saved (1440_tall)")
        #expect(!unknown.removes("2210_square"), "uninstalling a module that saved no motion cover removes covers other modules saved (2210_square)")
        #expect(unknown.owners == owners, "uninstalling a module that saved no motion cover changes the owner list")
        #expect(unknown.removes("5000_square") && unknown.albums == ["bully|ye": "1440", "donda 2|ye": "2210", "vultures|ye": "3300"], "uninstalling a module that served motion covers keeps the covers no module is recorded for (they may be its own) and their album entries")
        let lyrics = ArtworkLimits.motionLeft(forgetting: "lyrics", servedMotion: false, owners: owners, albums: albums, othersServeMotion: false)
        #expect(!lyrics.removes("1440_tall"), "uninstalling a lyrics module while the artwork module failed to load removes a motion cover (1440_tall)")
        #expect(!lyrics.removes("5000_square"), "uninstalling a lyrics module while the artwork module failed to load removes a motion cover (5000_square)")
        #expect(!lyrics.removes("test"), "uninstalling a lyrics module while the artwork module failed to load removes a motion cover (test)")
        #expect(lyrics.owners == owners && lyrics.albums == albums, "uninstalling a lyrics module while the artwork module failed to load empties the motion cover lists")
        #expect(!(lyrics.changes), "uninstalling a module that never served motion covers changes the motion covers")
        #expect(alone.changes && sharing.changes, "uninstalling the motion cover module changes nothing")
        let stray = ArtworkLimits.motionLeft(forgetting: "other", servedMotion: false, owners: owners, albums: albums, othersServeMotion: true)
        #expect(stray.removes("2210_square") && stray.owners == ["1440_tall": "apple", "1440_square": "apple", "3300_tall": "apple"], "a module that owns saved motion covers keeps them after it is uninstalled because it no longer lists the capability")
        #expect(!stray.removes("5000_square"), "uninstalling a module that no longer lists the capability removes a cover it did not save (5000_square)")
        #expect(!stray.removes("1440_tall"), "uninstalling a module that no longer lists the capability removes a cover it did not save (1440_tall)")
        #expect(stray.changes && unknown.changes, "uninstalling a module that served motion covers changes nothing")
        let failedLyrics = ArtworkLimits.motionLeft(forgetting: "lyrics", servedMotion: nil, owners: owners, albums: albums, othersServeMotion: true)
        #expect(!failedLyrics.removes("5000_square") && !failedLyrics.removes("test"), "uninstalling a lyrics module that failed to load removes the motion covers saved before owners were recorded")
        #expect(!(failedLyrics.changes) && failedLyrics.owners == owners && failedLyrics.albums == albums, "uninstalling a module that failed to load and saved no motion cover changes the motion cover lists")
        let failedArtwork = ArtworkLimits.motionLeft(forgetting: "apple", servedMotion: nil, owners: owners, albums: albums, othersServeMotion: false)
        #expect(failedArtwork.removes("1440_tall") && failedArtwork.removes("3300_tall"), "uninstalling an artwork module that failed to load keeps the motion covers it saved")
        #expect(!failedArtwork.removes("5000_square") && !failedArtwork.removes("2210_square"), "uninstalling an artwork module that failed to load removes motion covers it is not recorded as saving")
        #expect(failedArtwork.owners == ["2210_square": "other"] && failedArtwork.albums == ["donda 2|ye": "2210", "old|ye": "5000"], "uninstalling an artwork module that failed to load changes the album entries of covers it did not save")

        #expect(ArtworkLimits.motionAlbumKey(album: "Bully", artist: "YE", type: "tall") == ArtworkLimits.motionAlbumKey(album: "BULLY", artist: "Ye", type: "tall"), "two songs of one album restart the lock-screen motion cover when their names differ only in case")
        #expect(!(ArtworkLimits.motionAlbumKey(album: "Bully", artist: "Ye", type: "tall") == ArtworkLimits.motionAlbumKey(album: "Bully", artist: "Ye", type: "square")), "a square motion cover is kept for the tall lock-screen slot")
        #expect(!(ArtworkLimits.motionAlbumKey(album: "Bully", artist: "Ye", type: "tall") == ArtworkLimits.motionAlbumKey(album: "Donda 2", artist: "Ye", type: "tall")), "another album's motion cover is kept on the lock screen")
        #expect(ArtworkLimits.motionAlbumKey(album: nil, artist: "Ye", type: "tall") == nil, "songs with no album share one lock-screen motion cover")
        #expect(ArtworkLimits.motionAlbumKey(album: "", artist: "Ye", type: "tall") == nil, "songs with an empty album name share one lock-screen motion cover")
        #expect(ArtworkLimits.motionMissKeys(albumID: nil, album: "Bully", artist: "Ye", type: "tall").first == ArtworkLimits.motionAlbumKey(album: "Bully", artist: "Ye", type: "tall"), "the album key and the miss key spell the album differently")

        let weezer = ArtworkLimits.motionAlbumKey(album: "Weezer", artist: "Weezer", type: "tall")
        let blueCover = "https://is1-ssl.mzstatic.com/image/thumb/Music/blue/600x600bb.jpg"
        let greenCover = "https://is1-ssl.mzstatic.com/image/thumb/Music/green/600x600bb.jpg"
        var blue = ArtworkLimits.MotionShown(albumID: "1001")
        #expect(!(blue.shows(album: weezer, address: blueCover, storeID: "111")), "a moving cover is kept for a song before any song of its album was shown with it")
        blue.add(album: weezer, address: blueCover, storeID: "111")
        #expect(blue.albumID == "1001", "the shown moving cover forgets which Apple album it is")
        #expect(blue.shows(album: weezer, address: blueCover, storeID: "112"), "the next song of the self-titled Blue Album restarts its moving cover")
        #expect(!(blue.shows(album: weezer, address: greenCover, storeID: "221")), "a song of the Green Album (same title, same artist) keeps the Blue Album's moving cover with no lookup")
        #expect(!(blue.shows(album: weezer, address: nil, storeID: nil)), "a song with no cover address and no store id keeps the shown album's moving cover with no lookup")
        #expect(blue.shows(album: weezer, address: greenCover, storeID: "111"), "the song whose moving cover is shown loses it when its cover address changes")
        #expect(!(blue.shows(album: ArtworkLimits.motionAlbumKey(album: "Pinkerton", artist: "Weezer", type: "tall"), address: blueCover, storeID: "111")), "a song of another album keeps the moving cover because it shares a cover address or store id")
        #expect(!(blue.shows(album: ArtworkLimits.motionAlbumKey(album: "Weezer", artist: "Weezer", type: "square"), address: blueCover, storeID: "111")), "a square moving cover is kept for the tall lock-screen slot")
        #expect(!(blue.shows(album: nil, address: blueCover, storeID: "111")), "a song with no album title keeps the shown moving cover")
        let trackCover = "file:///var/mobile/Containers/Data/Application/x/Documents/Artwork/track2.jpg"
        #expect(!(blue.shows(album: weezer, address: trackCover, storeID: nil)), "a song of the album with its own cover file keeps the moving cover before the lookup says it is the same album")
        blue.add(album: weezer, address: trackCover, storeID: nil)
        #expect(blue.shows(album: weezer, address: trackCover, storeID: nil), "a song the lookup found to be the same album is looked up again on every play")
        #expect(!(blue.shows(album: weezer, address: greenCover, storeID: "221")), "adding one song to the shown album lets a song of another album keep its moving cover")
        let discTwo = "https://covers.example/weezer-disc-2.jpg"
        #expect(blue.shows(album: weezer, address: discTwo, storeID: nil, knownAlbumID: "1001"), "a song of the shown album with its own cover file and no store id drops the moving cover until its lookup ends, though the lookup already found the album")
        #expect(!(blue.shows(album: weezer, address: discTwo, storeID: nil, knownAlbumID: "2002")), "a song whose lookup found another album keeps the shown album's moving cover")
        #expect(!(blue.shows(album: weezer, address: discTwo, storeID: nil, knownAlbumID: nil)), "a song not looked up yet keeps the shown album's moving cover")
        #expect(!(blue.shows(album: ArtworkLimits.motionAlbumKey(album: "Weezer", artist: "Weezer", type: "square"), address: discTwo, storeID: nil, knownAlbumID: "1001")), "a square moving cover is kept for the tall lock-screen slot when the album id is known")
        #expect(!(blue.shows(album: nil, address: discTwo, storeID: nil, knownAlbumID: "1001")), "a song with no album title keeps the shown moving cover when the album id is known")


    }
}
