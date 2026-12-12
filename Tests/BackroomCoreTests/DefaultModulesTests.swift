import Foundation
import Testing
@testable import BackroomCore

struct DefaultModulesTests {
    let youTube = "youtube-music-direct"
    let web = "web-catalog"

    func ids(_ plan: DefaultModules.Plan) -> [String] { plan.install.map(\.id) }

    @Test func freshInstallGetsBoth() {
        let plan = DefaultModules.plan(installed: [], hasModuleList: false, offered: [], busy: false)
        #expect(ids(plan) == [youTube, web], "YouTube Music first, then the module with the trackers")
        #expect(plan.install.map(\.url) == [ModuleMoves.youtubeMusicDirect, ModuleMoves.webCatalog])
        #expect(plan.offered.isEmpty, "a default counts as offered only once it is installed")
    }

    @Test func installedByIDFromAnyAddressIsOfferedAndUntouched() {
        let plan = DefaultModules.plan(installed: [youTube, "other"], hasModuleList: false, offered: [], busy: false)
        #expect(ids(plan) == [web], "a YouTube Music the user added from another address is not installed over")
        #expect(plan.offered == [youTube], "a default already on the phone is recorded as offered, so removing it later sticks")
    }

    @Test func removedAfterOfferedNeverComesBack() {
        let first = DefaultModules.plan(installed: [youTube, web], hasModuleList: false, offered: [], busy: false)
        let afterRemoving = DefaultModules.plan(installed: [web], hasModuleList: false, offered: first.offered, busy: false)
        #expect(ids(afterRemoving).isEmpty, "YouTube Music removed by the user is not added back")
        #expect(Set(afterRemoving.offered) == [youTube, web])
        #expect(ids(DefaultModules.plan(installed: [], hasModuleList: false, offered: [youTube, web], busy: false)).isEmpty, "both removed stay removed")
    }

    @Test func addressesSavedByOlderBuildsCount() {
        let plan = DefaultModules.plan(installed: [], hasModuleList: false, offered: [ModuleMoves.youtubeMusicDirect], busy: false)
        #expect(ids(plan) == [web], "an older build saved the address it installed; that default stays offered")
        #expect(plan.offered == [youTube], "the address becomes the module's name")
    }

    @Test func oneInstallAtATime() {
        let busy = DefaultModules.plan(installed: [], hasModuleList: false, offered: [], busy: true)
        #expect(ids(busy).isEmpty, "nothing more is installed while an install of the defaults is still running")
    }

    @Test func offeringRecordsOnce() {
        #expect(DefaultModules.offering(youTube, to: []) == [youTube])
        #expect(DefaultModules.offering(youTube, to: [youTube]) == [youTube], "recorded once")
    }
}
