import Foundation
import Testing
@testable import BackroomCore

struct ImportServiceListTests {
    @Test func noAmazonMusic() {
        #expect(!ImportService.allCases.map(\.rawValue).contains("Amazon Music"), "owner Dec 15: Import Library lists no Amazon Music")
        #expect(ImportService(appStoreID: "510855668") == nil, "Amazon Music's app matches no import service")
    }

    @Test func signInServicesStay() {
        let names = Set(ImportService.allCases.map(\.rawValue))
        #expect(names.isSuperset(of: ["Spotify", "SoundCloud", "Tidal", "Deezer", "Apple Music", "YouTube Music"]))
    }
}
