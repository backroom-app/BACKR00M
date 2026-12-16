import Foundation
import Testing
@testable import BackroomCore

struct DownloadLanesTests {
    struct Run {
        var seconds = 0.0
        var mostOnOneHost = 0
    }

    private static func run(songs: Int, resolve: Double, transfer: Double, link: DownloadLanes.Link,
                            host: (Int) -> String) -> Run {
        let slots = DownloadLanes.slots(link)
        let ahead = DownloadLanes.ahead(slots: slots)
        let limit = DownloadLanes.perHost(link)
        var aheadAt: [Int: Double] = [:]
        var aheadNext = 0
        var started = 0
        var children: [(song: Int, ready: Double, end: Double?)] = []
        var busy: [String: Int] = [:]
        var result = Run()
        var now = 0.0
        let step = 0.05
        func start(_ song: Int) {
            started += 1
            while aheadNext < min(started + ahead, songs) {
                aheadAt[aheadNext] = now
                aheadNext += 1
            }
            let ready = aheadAt[song].map { max(now, $0 + resolve) } ?? now + resolve
            children.append((song, ready, nil))
        }
        var next = 0
        while next < min(slots, songs) { start(next); next += 1 }
        while !children.isEmpty {
            for index in children.indices where children[index].end == nil && children[index].ready <= now {
                let key = DownloadLanes.hostKey(URL(string: host(children[index].song)))
                guard DownloadLanes.mayEnter(key, busy: busy, limit: limit) else { continue }
                if let key {
                    busy[key, default: 0] += 1
                    result.mostOnOneHost = max(result.mostOnOneHost, busy[key, default: 0])
                }
                children[index].end = now + transfer
            }
            now += step
            for child in children where (child.end ?? .infinity) <= now {
                if let key = DownloadLanes.hostKey(URL(string: host(child.song))) { busy[key, default: 0] -= 1 }
            }
            let done = children.filter { ($0.end ?? .infinity) <= now }.count
            children.removeAll { ($0.end ?? .infinity) <= now }
            for _ in 0..<done where next < songs {
                start(next)
                next += 1
            }
        }
        result.seconds = now
        return result
    }

    private static func youTube(_ song: Int) -> String { "https://rr\(song % 9).sn-abc.googlevideo.com/videoplayback?id=\(song)" }

    @Test func aBigPlaylistDownloadsAtLeastTwiceAsFastOnWiFi() {
        let oldWay = 50 * (1.5 + 3.0)
        let now = Self.run(songs: 200, resolve: 1.5, transfer: 3.0, link: .wifi, host: Self.youTube)
        #expect(now.seconds <= oldWay / 2, "a 200-song playlist still downloads four at a time, each waiting for its own link (\(Int(now.seconds)) s, was \(Int(oldWay)) s)")
    }

    @Test func linksAreFoundAheadOfTheDownloads() {
        let now = Self.run(songs: 40, resolve: 2.0, transfer: 0.5, link: .cellular, host: Self.youTube)
        #expect(now.seconds < 10 * 2.5, "each download still waits for its own link before it starts (\(Int(now.seconds)) s)")
        #expect(DownloadLanes.ahead(slots: DownloadLanes.slots(.cellular)) <= DownloadLanes.slots(.cellular) * 2, "links are looked up far ahead of the downloads, so they can expire before use")
    }

    @Test func oneServerNeverGetsMoreThanItsShare() {
        for link in [DownloadLanes.Link.wifi, .cellular, .lowData, .unknown] {
            let now = Self.run(songs: 60, resolve: 0.5, transfer: 1.0, link: link, host: Self.youTube)
            #expect(now.mostOnOneHost <= DownloadLanes.perHost(link), "one server gets more downloads at once than its share on \(link)")
            #expect(DownloadLanes.perHost(link) <= 6, "a module's server gets more than 6 downloads at once on \(link), which rate-limits us")
        }
        #expect(DownloadLanes.hostKey(URL(string: "https://rr3.sn-abc.googlevideo.com/x")) == "googlevideo.com", "song servers of one service count as separate hosts")
    }

    @Test func slotsFollowTheNetwork() {
        #expect(DownloadLanes.slots(.wifi) > DownloadLanes.slots(.cellular), "Wi-Fi downloads no more at once than cellular")
        #expect(DownloadLanes.slots(.lowData) < DownloadLanes.slots(.cellular), "Low Data Mode downloads as many at once as cellular")
        #expect(DownloadLanes.link(metered: true, lowData: true) == .lowData, "Low Data Mode is not read before cellular")
        #expect(DownloadLanes.link(metered: false, lowData: false) == .wifi, "Wi-Fi is not read as Wi-Fi")
    }
}
