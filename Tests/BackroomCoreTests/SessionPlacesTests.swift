import Foundation
import Testing
@testable import BackroomCore

struct SessionPlacesTests {
    struct Heard: ListenedPlay, Identifiable, Sendable {
        let id = UUID()
        let listenedArtist = "Queen"
        let playedAt: Date
        let heardSeconds: TimeInterval = 200
    }

    @Test func places() {
        let table = """
        Williamsburg\t40.71\t-73.96
        Hell's Kitchen\t40.76\t-73.99
        broken line
        Nowhere\tnorth\twest
        Suva\t-18.14\t178.44
        Labasa\t-16.43\t179.36
        Taveuni\t-16.80\t-179.95

        """
        #expect(PlaceNames.nearest(latitude: 40.758, longitude: -73.9855, in: table) == "Hell's Kitchen", "a fix is named after the nearest place")
        #expect(PlaceNames.nearest(latitude: 40.7081, longitude: -73.9571, in: table) == "Williamsburg", "a fix across the river is named after its own side")
        #expect(PlaceNames.nearest(latitude: 30, longitude: -40, in: table) == nil, "a fix far from every place gets no name")
        #expect(PlaceNames.nearest(latitude: -16.79, longitude: 179.98, in: table) == "Taveuni", "the nearest place can sit across the 180th meridian")
        #expect(PlaceNames.nearest(latitude: 40.76, longitude: -73.99, in: "") == nil, "an empty list names nothing")

        let path = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("Backroom/Resources/PlaceNames.tsv").path
        if let real = try? String(contentsOfFile: path, encoding: .utf8) {
            #expect(PlaceNames.nearest(latitude: 40.7081, longitude: -73.9571, in: real) == "Williamsburg", "the app's place list knows Williamsburg, Brooklyn")
            #expect(PlaceNames.nearest(latitude: 35.6604, longitude: 139.7114, in: real) == "Shibuya", "the app's place list knows Shibuya")
            #expect(PlaceNames.nearest(latitude: 30.2672, longitude: -97.7431, in: real) == "Austin", "the app's place list knows Austin")
            #expect(PlaceNames.nearest(latitude: 30, longitude: -40, in: real) == nil, "the middle of the Atlantic has no name")
            let lines = real.split(separator: "\n", omittingEmptySubsequences: false).dropLast()
            let good = lines.allSatisfy { line in
                let fields = line.split(separator: "\t", omittingEmptySubsequences: false)
                guard fields.count == 3, !fields[0].isEmpty, let lat = Double(fields[1]), let lon = Double(fields[2]) else { return false }
                return abs(lat) <= 90 && abs(lon) <= 180
            }
            #expect(good, "every line of the app's place list is a name, a latitude and a longitude")
            #expect(lines.count > 30_000, "the app's place list covers the world's towns")
            #expect(PlaceNames.nearest(latitude: 27.58, longitude: -82.42, in: real) == "Ellenton", "Parrish, FL (not in GeoNames) is named after its nearest listed town, Ellenton, not Ruskin")
        } else {
            Issue.record("the app has no place list at \(path)")
        }

        let start = Date(timeIntervalSince1970: 1_800_000_000)
        var session = ListeningSession(id: UUID(), startedAt: start, endedAt: start.addingTimeInterval(3600), heard: 3000,
                                       origin: SessionOrigin(kind: .album, id: nil, name: "Blonde"))
        func header(_ session: ListeningSession) -> SessionHeader { SessionHeader(session, chunk: "x") }

        #expect(SessionCalendar.title(header(session), places: true) == "Blonde", "a session with no place keeps its usual name")
        session.startPlace = SessionPlace(name: "Williamsburg", at: start)
        #expect(SessionCalendar.title(header(session)) == "Blonde", "with the switch off a session never shows its place")
        #expect(SessionCalendar.title(header(session), places: true) == "Williamsburg", "a session is named after where it started")
        session.endPlace = SessionPlace(name: "Williamsburg", at: start.addingTimeInterval(3590))
        #expect(SessionCalendar.title(header(session), places: true) == "Williamsburg", "a session that ended where it started has one place")
        session.endPlace = SessionPlace(name: "Hell's Kitchen", at: start.addingTimeInterval(3590))
        #expect(SessionCalendar.title(header(session), places: true) == "Williamsburg to Hell's Kitchen", "a session that ended somewhere else names both places")
        session.endPlace = SessionPlace(name: "Hell's Kitchen", at: start.addingTimeInterval(3600 - SessionPlace.fresh - 60))
        #expect(SessionCalendar.title(header(session), places: true) == "Williamsburg", "a place taken long before the music stopped is not where the session ended")
        session.startPlace = nil
        session.endPlace = SessionPlace(name: "Hell's Kitchen", at: start.addingTimeInterval(3600))
        #expect(SessionCalendar.title(header(session), places: true) == "Hell's Kitchen", "a session that started with the app closed is named after where it ended")

        var parentSession = ListeningSession(id: UUID(), startedAt: start, endedAt: start.addingTimeInterval(600), heard: 500)
        parentSession.startPlace = SessionPlace(name: "Williamsburg", at: start)
        var child = ListeningSession(id: UUID(), parent: parentSession.id, startedAt: start.addingTimeInterval(7200),
                                     endedAt: start.addingTimeInterval(8000), heard: 700)
        child.startPlace = SessionPlace(name: "Shibuya", at: start.addingTimeInterval(7200))
        let line = HistoryText.continued(header(child), parent: header(parentSession), places: true) ?? ""
        #expect(line.hasPrefix("Resumed from Williamsburg, ") == true, "a resumed session names the place of the one it came from")
        let listing = PlaySessions.listing([Heard(playedAt: start.addingTimeInterval(7500))], headers: [header(parentSession), header(child)],
                                           key: PlaySessions.Key(plays: 0, sessions: 0, current: nil, order: .newest, artist: nil, places: true))
        #expect(listing.continued[child.id.uuidString]?.hasPrefix("Resumed from Williamsburg, ") == true, "the session list follows the place switch")
        #expect(listing.titles[child.id.uuidString] == HistoryText.day(start.addingTimeInterval(7200)), "the session list titles a session by its date, also with places on (the place gets its own line)")
        #expect(listing.places[child.id.uuidString] == "Shibuya", "with places on, the session's place shows on its own line, next to a location icon (owner, Dec 14)")
        let off = PlaySessions.listing([Heard(playedAt: start.addingTimeInterval(7500))], headers: [header(parentSession), header(child)],
                                       key: PlaySessions.Key(plays: 0, sessions: 0, current: nil, order: .newest, artist: nil, places: false))
        #expect(off.places.isEmpty, "with places off no session shows a place")

        var tracker = SessionTracker()
        let snapshot = PlayerSnapshot(queue: ["a", "b"], listOrder: [], position: 0, elapsed: 0, shuffled: false,
                                      repeatMode: .off, isPlaying: true, origin: nil)
        _ = tracker.observe(snapshot, at: start)
        let id = tracker.active?.id ?? UUID()
        #expect(tracker.place(SessionPlace(name: "Williamsburg", at: start), end: false, for: UUID()) == false, "a place for another session is not kept")
        #expect(tracker.place(SessionPlace(name: "Williamsburg", at: start), end: false, for: id) == true, "the playing session keeps where it started")
        #expect(tracker.place(SessionPlace(name: "Hell's Kitchen", at: start), end: true, for: id) == true, "the playing session keeps where it was stopped")
        #expect(tracker.active?.startPlace?.name == "Williamsburg", "the start place lands on the playing session")
        #expect(tracker.active?.endPlace?.name == "Hell's Kitchen", "the end place lands on the playing session")
        #expect(header(tracker.active!).startPlace?.name == "Williamsburg", "the session list carries the start place")

        let old = #"{"id":"\#(UUID().uuidString)","startedAt":0,"endedAt":60,"heard":60,"queue":[],"listOrder":[],"position":0,"elapsed":0,"shuffled":false,"repeatMode":"off","plays":[],"edits":0,"schema":1}"#
        let decoded = try? JSONDecoder().decode(ListeningSession.self, from: Data(old.utf8))
        #expect(decoded != nil, "sessions saved before places still open")
        #expect(decoded?.startPlace == nil, "an old session has no place")
        let saved = try? JSONDecoder().decode(ListeningSession.self, from: JSONEncoder().encode(tracker.active!))
        #expect(saved?.endPlace?.name == "Hell's Kitchen", "a session's places are saved with it")
    }
}
