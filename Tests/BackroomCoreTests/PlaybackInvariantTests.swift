import Foundation
import Testing
@testable import BackroomCore

struct PlaybackInvariantTests {
    struct Seeded: RandomNumberGenerator {
        var state: UInt64
        mutating func next() -> UInt64 {
            state &+= 0x9E37_79B9_7F4A_7C15
            var z = state
            z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
            z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
            return z ^ (z >> 31)
        }
    }

    enum Event: CaseIterable {
        case tapSong, playPause, skipNext, skipBack, swipe, seek, stall, recover, timePasses,
             networkDrop, networkBack, relaunch, shuffle, buffered
    }

    struct Saved {
        let queue: [MediaItem]
        let position: Int
        let elapsed: TimeInterval
    }

    struct Player {
        var list: [MediaItem] = []
        var queue: [MediaItem] = []
        var position = 0
        var shuffled = false
        var pausedByUser = true
        var engine: PlaybackRules.Engine = .none
        var buffered = false
        var stall = StallWatch()
        var now: TimeInterval = 0
        var elapsed: TimeInterval = 0
        var listen = ListenClock()
        var online = true
        var lastNotice: PlayFailureReport?
        var saved: Saved?
        var cover: URL?
        var coverAlbum: String?

        var current: MediaItem? { queue.indices.contains(position) ? queue[position] : nil }

        var showsPlaying: Bool {
            PlaybackRules.showsPlaying(engine: engine, starting: stall.isStalled, pausedByUser: pausedByUser)
        }

        mutating func start(at index: Int) {
            position = index
            elapsed = 0
            listen = ListenClock()
            pausedByUser = false
            engine = online ? .playing : .waiting
            buffered = online
            stall = StallWatch()
            let song = queue[position]
            let album = AlbumCoverChoice.albumKey(title: song.albumTitle, albumArtist: song.albumArtistName, artist: song.artistName)
            let found: URL? = song.albumTitle == "Lost" ? nil : URL(fileURLWithPath: "/motion/\(song.albumTitle ?? "-").mp4")
            cover = AlbumCoverChoice.tall(shown: cover, shownAlbum: coverAlbum, album: album, found: found)
            coverAlbum = album
        }

        mutating func tick() {
            now += 0.2
            if engine == .playing {
                elapsed = min(elapsed + 0.2, current?.duration ?? elapsed)
                listen.played(to: elapsed)
            }
            switch stall.step(engine: engine, wantsToPlay: !pausedByUser && current != nil, buffered: buffered,
                              atEnd: false, now: now) {
            case .none, .wait:
                break
            case .retry:
                if buffered { engine = .playing }
            case .giveUp:
                lastNotice = PlainReason.report(StallError(), provider: "YouTube Music", online: online, fromModule: true)
                engine = .paused
                pausedByUser = true
            }
        }
    }

    static func songs(_ count: Int, rng: inout Seeded) -> [MediaItem] {
        let albums = ["Graduation", "Lost", "Yeezus"]
        return (0..<count).map { n in
            let album = albums[Int.random(in: 0..<albums.count, using: &rng)]
            let featured = Bool.random(using: &rng) ? " feat. Guest \(n)" : ""
            return MediaItem(id: "song\(n)", title: "Song \(n)", artistName: "Kanye West\(featured)", albumTitle: album,
                             albumArtistName: Bool.random(using: &rng) ? "Kanye West" : nil,
                             duration: TimeInterval(Int.random(in: 60...300, using: &rng)),
                             source: .moduleTrack(moduleID: "youtube-music-direct", trackID: "t\(n)"))
        }
    }

    func check(_ p: Player, after event: Event, step: Int, seed: UInt64) {
        let at = "seed \(seed) step \(step) after \(event)"
        if !p.queue.isEmpty {
            #expect(p.queue.indices.contains(p.position), "the playing row is in the queue (\(at))")
            #expect(Set(p.queue.map(\.id)) == Set(p.list.map(\.id)) && p.queue.count == p.list.count,
                    "shuffle and unshuffle keep every song once (\(at))")
        }
        if p.pausedByUser {
            #expect(!p.showsPlaying || p.engine == .playing, "a pause the listener asked for is never shown as playing by a stall (\(at))")
        }
        if !p.pausedByUser, p.current != nil, p.engine != .playing {
            #expect(p.showsPlaying, "a song the app paused by itself shows as loading, not paused, so the next tap never re-pauses it (\(at))")
        }
        if p.stall.isStalled {
            #expect(p.now - (p.stall.since ?? p.now) < StallWatch.giveUpAfter, "a stall is retried or given up, never left silent (\(at))")
        }
        #expect(p.listen.heard >= 0 && p.listen.heard <= p.now + 0.001, "heard time never runs ahead of the clock (\(at))")
        if let notice = p.lastNotice {
            #expect(notice.opensModules != notice.waitsForNetwork, "a failure is either the network's or the module's, with Modules offered only for the module (\(at))")
        }
        if let song = p.current, song.albumTitle != "Lost" {
            #expect(p.cover != nil, "a song of an album with a tall cover shows it (\(at))")
        }
    }

    @Test func aThousandRandomSequencesKeepTheOwnersRules() {
        for seed in UInt64(1)...UInt64(1000) {
            run(seed: seed, steps: 100)
        }
    }

    func run(seed: UInt64, steps: Int) {
        var rng = Seeded(state: seed)
        var p = Player()
        for step in 0..<steps {
            let event = Event.allCases.randomElement(using: &rng)!
            switch event {
            case .tapSong:
                p.list = Self.songs(Int.random(in: 1...12, using: &rng), rng: &rng)
                let tapped = p.list.randomElement(using: &rng)!
                p.queue = PlaybackRules.queueOrder(p.list, startingWith: tapped, shuffled: p.shuffled)
                let index = p.queue.firstIndex { $0.id == tapped.id }!
                #expect(!p.shuffled || index == 0, "a shuffled list starts with the tapped song")
                p.start(at: index)
            case .playPause:
                guard p.current != nil else { break }
                let wantsPlay = PlaybackRules.tapPlays(engine: p.engine, starting: p.stall.isStalled, pausedByUser: p.pausedByUser)
                p.pausedByUser = !wantsPlay
                if wantsPlay {
                    p.engine = p.buffered ? .playing : .waiting
                    #expect(p.showsPlaying, "tapping play shows playing at once (seed \(seed) step \(step))")
                } else {
                    p.engine = .paused
                    p.stall = StallWatch()
                    #expect(!p.showsPlaying)
                }
            case .skipNext, .swipe:
                guard !p.queue.isEmpty else { break }
                if p.position + 1 < p.queue.count { p.start(at: p.position + 1) }
            case .skipBack:
                guard !p.queue.isEmpty else { break }
                p.start(at: max(p.position - 1, 0))
            case .seek:
                guard let song = p.current else { break }
                p.elapsed = Double.random(in: 0...(song.duration ?? 1), using: &rng)
                p.listen.jumped(to: p.elapsed)
                if !p.pausedByUser { p.engine = .waiting }
            case .stall:
                if p.engine == .playing { p.engine = .paused; p.buffered = false }
            case .recover, .buffered:
                p.buffered = p.online
            case .timePasses:
                for _ in 0..<Int.random(in: 1...150, using: &rng) {
                    p.tick()
                    check(p, after: event, step: step, seed: seed)
                }
            case .networkDrop:
                p.online = false
                p.buffered = false
                if p.engine == .playing { p.engine = .waiting }
                let report = PlainReason.report(URLError(.notConnectedToInternet), provider: "YouTube Music", online: false, fromModule: true)
                #expect(report?.waitsForNetwork == true && report?.opensModules == false, "being offline never blames the module")
            case .networkBack:
                p.online = true
            case .relaunch:
                p.saved = p.current.map { _ in Saved(queue: p.queue, position: p.position, elapsed: p.elapsed) }
                var fresh = Player()
                fresh.online = p.online
                if let saved = p.saved {
                    fresh.list = p.list
                    fresh.queue = saved.queue
                    fresh.position = saved.position
                    fresh.elapsed = saved.elapsed
                    fresh.listen = ListenClock(at: saved.elapsed)
                    #expect(fresh.current?.id == p.current?.id, "a relaunch comes back on the same song")
                    #expect(!fresh.showsPlaying, "a relaunch never starts playing by itself")
                }
                fresh.shuffled = p.shuffled
                fresh.cover = p.cover
                fresh.coverAlbum = p.coverAlbum
                p = fresh
            case .shuffle:
                guard !p.queue.isEmpty else { p.shuffled.toggle(); break }
                let playing = p.queue[p.position]
                if p.shuffled {
                    let back = PlaybackRules.unshuffled(p.queue, original: p.list, position: p.position)
                    p.queue = back.queue
                    p.position = back.position
                } else {
                    p.queue = PlaybackRules.shuffleUpNext(p.queue, after: p.position)
                }
                p.shuffled.toggle()
                #expect(p.queue[p.position].id == playing.id, "shuffling never changes the playing song")
            }
            p.tick()
            check(p, after: event, step: step, seed: seed)
        }
    }

    @Test(arguments: Array(UInt64(1)...UInt64(20)))
    func randomAddressesNeverPlayAPreview(seed: UInt64) {
        var rng = Seeded(state: seed)
        let hosts = ["audio-ssl.itunes.apple.com", "video-ssl.itunes.apple.com", "rr1---sn.googlevideo.com",
                     "cdns-preview-a.dzcdn.net", "is1-ssl.mzstatic.com", "r2.example.com"]
        let paths = ["/itunes-assets/AudioPreview115/a.m4a", "/videoplayback", "/stream/c.mp3", "/song.flac", "/Video1/a.m4v"]
        for _ in 0..<200 {
            let host = hosts.randomElement(using: &rng)!
            let path = paths.randomElement(using: &rng)!
            let url = URL(string: "https://\(host)\(path)")!
            let video = Bool.random(using: &rng)
            if PreviewAudio.mayPlay(url, musicVideo: false) {
                let apple = host.hasSuffix("apple.com") || host.hasSuffix("mzstatic.com")
                #expect(!host.hasPrefix("audio-ssl") && !host.hasPrefix("cdns-preview") && !(apple && path.contains("AudioPreview")),
                        "\(url) is a preview and was let through")
            }
            if video { #expect(PreviewAudio.mayPlay(url, musicVideo: true), "a music video always plays") }
            if host.hasPrefix("video-ssl"), path.contains("AudioPreview") {
                #expect(!PreviewAudio.mayPlay(url, musicVideo: false), "an audio preview on the video host is still a preview")
            }
        }
    }
}
