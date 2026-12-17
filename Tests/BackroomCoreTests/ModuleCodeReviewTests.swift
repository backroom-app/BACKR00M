import Foundation
import Testing
@testable import BackroomCore

struct ModuleCodeReviewTests {
    @Test func newCodeFromAModuleBackroomDidNotMakeIsReviewedBeforeItRuns() {
        #expect(ModuleHostConsent.reviews(asks: [], codeChanged: true, verified: false),
                "an update that kept its servers ran new code with no one looking")
    }

    @Test func nothingNewInstallsQuietly() {
        #expect(!ModuleHostConsent.reviews(asks: [], codeChanged: false, verified: false))
        #expect(!ModuleHostConsent.reviews(asks: [], codeChanged: true, verified: true),
                "Backroom's own modules are checked by their pins")
        #expect(ModuleHostConsent.reviews(asks: ["a.example.com"], codeChanged: false, verified: true),
                "a new server is always asked about")
    }
}
