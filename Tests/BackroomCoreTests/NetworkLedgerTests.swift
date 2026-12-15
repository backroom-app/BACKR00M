import Foundation
import Testing
@testable import BackroomCore

struct NetworkLedgerTests {
    private static let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }()

    private func at(_ month: Int, _ day: Int) -> Date {
        Self.calendar.date(from: DateComponents(year: 2026, month: month, day: day, hour: 12))!
    }

    @Test func countsThisMonthByHost() {
        let visits = [
            NetworkVisit(host: "Apple", purpose: "Place names for your sessions", requests: 3, bytes: 0, at: at(12, 13)),
            NetworkVisit(host: "Apple", purpose: "Place names for your sessions", requests: 5, bytes: 0, at: at(12, 11)),
            NetworkVisit(host: "overpass-api.de", purpose: "Speed limits", requests: 1, bytes: 12_000_000, at: at(12, 14)),
            NetworkVisit(host: "Apple", purpose: "Place names for your sessions", requests: 9, bytes: 0, at: at(11, 30))
        ]
        let month = NetworkLedger.month(visits, now: at(12, 15), calendar: Self.calendar)
        #expect(month.map(\.host) == ["Apple", "overpass-api.de"], "one line per host, most requests first")
        #expect(month.first?.requests == 8, "only this month's requests count")
        #expect(month.last?.bytes == 12_000_000, "downloads add their size")
        #expect(NetworkLedger.total(visits, now: at(12, 15), calendar: Self.calendar) == 9, "the menu's count is this month's requests")
    }

    @Test func keepsTheNewestVisits() {
        let visits = (0..<500).map { NetworkVisit(host: "Apple", purpose: "x", requests: 1, bytes: 0, at: at(12, 1).addingTimeInterval(Double($0))) }
        let kept = NetworkLedger.adding(NetworkVisit(host: "Apple", purpose: "x", requests: 1, bytes: 0, at: at(12, 2)), to: visits)
        #expect(kept.count == NetworkLedger.kept, "the list stays short")
        #expect(kept.first?.at == at(12, 2), "newest first")
    }

    @Test func sizesReadLikeTheDesign() {
        #expect(NetworkLedger.size(12_000_000) == "12 MB")
        #expect(NetworkLedger.size(1_500) == "2 KB")
        #expect(NetworkLedger.size(0) == "0 KB")
    }

    @Test func groupsADaysPlaceLookupsLikeTheDesign() {
        let first = NetworkVisit(host: "Apple", purpose: NetworkLedger.placeNames, requests: 1, bytes: 0, at: at(12, 13))
        let again = NetworkVisit(host: "Apple", purpose: NetworkLedger.placeNames, requests: 1, bytes: 0, at: at(12, 13).addingTimeInterval(60))
        let third = NetworkVisit(host: "Apple", purpose: NetworkLedger.placeNames, requests: 1, bytes: 0, at: at(12, 13).addingTimeInterval(120))
        let day = [third, again, first].reduce([NetworkVisit]()) { NetworkLedger.adding($1, to: $0, calendar: Self.calendar) }
        #expect(day.count == 1 && day.first?.requests == 3, "one day's lookups are one line")
        #expect(day.first.map(NetworkLedger.title) == "Looked up 3 place names", "the owner's mockup: Looked up 3 place names")
        let nextDay = NetworkLedger.adding(NetworkVisit(host: "Apple", purpose: NetworkLedger.placeNames, requests: 1, bytes: 0, at: at(12, 14)),
                                           to: day, calendar: Self.calendar)
        #expect(nextDay.count == 2, "another day starts a new line")
        #expect(nextDay.first.map(NetworkLedger.title) == "Looked up 1 place name", "one name, said once")
        let download = NetworkVisit(host: "overpass-api.de", purpose: "Speed-limit packs", requests: 12, bytes: 12_000_000, at: at(12, 14), title: "Downloaded speed limits near Tampa")
        let both = NetworkLedger.adding(download, to: NetworkLedger.adding(download, to: [], calendar: Self.calendar), calendar: Self.calendar)
        #expect(both.count == 2, "each download is its own line")
        #expect(NetworkLedger.line(download) == "12 requests to overpass-api.de · 12 MB", "requests, host and size, as in the mockup")
        #expect(NetworkLedger.line(first) == "1 request to Apple", "no size when nothing was downloaded")
    }

    @Test func listsModuleRequestsPerModuleAndServer() {
        let lyrics = NetworkLedger.module("Lyrics")
        let catalog = NetworkLedger.module("Web Catalog")
        #expect(lyrics == "Lyrics module", "a module's requests say which module sent them")
        #expect(NetworkLedger.refused("Lyrics") == "Lyrics module, refused", "refused requests are their own line")
        let visits = [
            NetworkVisit(host: "music.apple.com", purpose: catalog, requests: 4, bytes: 4_000, at: at(12, 14)),
            NetworkVisit(host: "music.apple.com", purpose: lyrics, requests: 2, bytes: 1_000, at: at(12, 14)),
            NetworkVisit(host: "lrclib.net", purpose: lyrics, requests: 1, bytes: 500, at: at(12, 14))
        ]
        let month = NetworkLedger.month(visits, now: at(12, 15), calendar: Self.calendar)
        #expect(month.count == 3, "one line per module and server, also when two modules reach one server")
        #expect(month.first == NetworkHost(host: "music.apple.com", purpose: catalog, requests: 4, bytes: 4_000))
        #expect(month.contains(NetworkHost(host: "music.apple.com", purpose: lyrics, requests: 2, bytes: 1_000)))
    }
}
