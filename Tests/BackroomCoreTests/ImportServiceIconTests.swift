import Foundation
import Testing
@testable import BackroomCore

struct ImportServiceIconTests {
    @Test func everyServiceHasItsApp() {
        #expect(ImportService.allCases.allSatisfy { !$0.appStoreID.isEmpty }, "every service in Import Library shows its own app icon")
        #expect(Set(ImportService.allCases.map(\.appStoreID)).count == ImportService.allCases.count, "no two services share an app")
        #expect(ImportService.spotify.appStoreID == "324684580", "Spotify's App Store app")
        #expect(ImportService.appleMusic.appStoreID == "1108187390", "Apple Music's App Store app")
        #expect(ImportService.youtubeMusic.appStoreID == "1017492454", "YouTube Music's App Store app")
    }

    @Test func serviceFromApp() {
        #expect(ImportService(appStoreID: "336353151") == .soundcloud, "an App Store answer is matched back to its service")
        #expect(ImportService(appStoreID: "1") == nil, "an unknown app matches no service")
    }
}
