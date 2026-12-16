import Foundation
import Testing
@testable import BackroomCore

struct ScrobbleDestinationTests {
    private static let server = URL(string: "https://example.supabase.co")!

    @Test func signingIsLastFMsForBothServices() {
        let params = ["method": "auth.getSession", "token": "yyyyyy", "api_key": "xxxxxxxx"]
        #expect(ScrobbleSigning.signature(params, secret: "mysecret") == "f462da5c166769c6c6014860b36a02af",
                "Last.fm's documented auth.getSession example signs the same way")
        var withFormat = params
        withFormat["format"] = "json"
        withFormat["callback"] = "cb"
        withFormat["api_sig"] = "anything"
        #expect(ScrobbleSigning.signature(withFormat, secret: "mysecret") == "f462da5c166769c6c6014860b36a02af",
                "format, callback and api_sig are left out of the signature")
    }

    @Test func aBatchIsIndexedAndHoldsAtMostFifty() {
        let start = Date(timeIntervalSince1970: 1_287_140_447)
        let items = (0..<60).map { i in
            ScrobbleItem(artist: "Artist \(i)", track: "Track \(i)", album: i == 0 ? "Album" : nil,
                         albumArtist: i == 1 ? "Various" : nil,
                         timestamp: start.addingTimeInterval(Double(i)), duration: 200)
        }
        let params = ScrobbleSigning.batch(items)
        #expect(params["artist[0]"] == "Artist 0" && params["track[0]"] == "Track 0", "the first scrobble")
        #expect(params["timestamp[0]"] == "1287140447", "timestamps are whole seconds")
        #expect(params["album[0]"] == "Album" && params["album[1]"] == nil, "an album only when known")
        #expect(params["albumArtist[1]"] == "Various", "the album artist")
        #expect(params["artist[49]"] == "Artist 49" && params["artist[50]"] == nil, "at most 50 in one request")
        #expect(ScrobbleSigning.batchSize == 50)
    }

    @Test func eachServiceHasItsOwnAddressAndQueue() {
        #expect(ScrobbleDestination.lastFM.endpoint(server: Self.server).absoluteString == "https://ws.audioscrobbler.com/2.0/")
        #expect(ScrobbleDestination.backroom.endpoint(server: Self.server).absoluteString
                == "https://example.supabase.co/functions/v1/scrobble/2.0/",
                "Backroom's own service sits on the Backroom server")
        #expect(ScrobbleDestination.lastFM.queueFile == "Scrobble Queue.json", "Last.fm keeps the queue file it always had")
        #expect(ScrobbleDestination.backroom.queueFile != ScrobbleDestination.lastFM.queueFile, "one queue per service")
        #expect(ScrobbleDestination.backroom.name == "Backroom" && ScrobbleDestination.lastFM.name == "Last.fm")
    }

    @Test func playsGoToEveryServiceThatIsSetUp() {
        #expect(ScrobbleTargets.destinations(lastFMReady: true, backroomSignedIn: true, backroomOn: true) == [.backroom, .lastFM])
        #expect(ScrobbleTargets.destinations(lastFMReady: false, backroomSignedIn: true, backroomOn: true) == [.backroom])
        #expect(ScrobbleTargets.destinations(lastFMReady: true, backroomSignedIn: false, backroomOn: true) == [.lastFM],
                "signed out of Backroom, nothing goes to Backroom")
        #expect(ScrobbleTargets.destinations(lastFMReady: true, backroomSignedIn: true, backroomOn: false) == [.lastFM],
                "Backroom scrobbling switched off")
        #expect(ScrobbleTargets.destinations(lastFMReady: false, backroomSignedIn: false, backroomOn: true).isEmpty)
    }

    @Test func theAppSessionIsReadOnlyWhenWhole() throws {
        let good = Data(#"{"api_key":"0123456789abcdef0123456789abcdef","shared_secret":"fedcba9876543210fedcba9876543210","name":"maya","key":"aaaabbbbccccddddeeeeffff00001111"}"#.utf8)
        let session = try #require(BackroomScrobbleSession.read(good))
        #expect(session.apiKey == "0123456789abcdef0123456789abcdef" && session.name == "maya")
        #expect(session.secret == "fedcba9876543210fedcba9876543210" && session.key == "aaaabbbbccccddddeeeeffff00001111")
        let shortKey = Data(#"{"api_key":"0123","shared_secret":"fedcba9876543210fedcba9876543210","name":"maya","key":"aaaabbbbccccddddeeeeffff00001111"}"#.utf8)
        #expect(BackroomScrobbleSession.read(shortKey) == nil, "a key that is not 32 hex letters")
        #expect(BackroomScrobbleSession.read(Data(#"{"error":"sign in to Backroom first"}"#.utf8)) == nil, "an error answer")
    }

    @Test func aDeadBackroomSessionIsRenewedOnceAndLastFMWaitsForTheUser() {
        #expect(ScrobbleRetry.next(after: .invalidSession, at: .backroom, renewed: false) == .renewSession,
                "Backroom makes a new session from the sign-in the phone already has")
        #expect(ScrobbleRetry.next(after: .invalidSession, at: .backroom, renewed: true) == .keepForLater,
                "only once per request")
        #expect(ScrobbleRetry.next(after: .invalidSession, at: .lastFM, renewed: false) == .keepForLater,
                "Last.fm needs the user to sign in again")
        #expect(ScrobbleRetry.next(after: .temporary, at: .backroom, renewed: false) == .keepForLater)
        #expect(ScrobbleRetry.next(after: .offline, at: .lastFM, renewed: false) == .keepForLater)
        #expect(ScrobbleRetry.next(after: .rejected, at: .backroom, renewed: false) == .drop)
    }
}
