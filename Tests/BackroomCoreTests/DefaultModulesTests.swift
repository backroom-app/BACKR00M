import Foundation
import Testing
@testable import BackroomCore

struct DefaultModulesTests {
    @Test func youTubeMusicAndTrackersComeFirst() {
        #expect(DefaultModules.urls.contains(ModuleMoves.youtubeMusicDirect), "YouTube Music is a default module")
        #expect(DefaultModules.urls.contains(ModuleMoves.webCatalog), "the module with the trackers is a default module")
        #expect(DefaultModules.toInstall(installed: [], offered: []) == DefaultModules.urls, "a fresh install gets both")
    }

    @Test func offeredOnce() {
        let yt = ModuleMoves.youtubeMusicDirect
        #expect(DefaultModules.toInstall(installed: [], offered: [yt]) == [ModuleMoves.webCatalog], "a default the user removed is not added back")
        #expect(DefaultModules.toInstall(installed: [yt], offered: []) == [ModuleMoves.webCatalog], "an installed default is not installed twice")
    }
}
