import Foundation
import Testing
@testable import BackroomCore

struct DefaultModulesTests {
    let youTube = "youtube-music-direct"
    let web = "web-catalog"

    func ids(_ plan: DefaultModules.Plan) -> [String] { plan.install.map(\.id) }

    @Test func freshInstallGetsBoth() {
        let plan = DefaultModules.plan(installed: [], hasModuleList: false, stored: { _ in nil }, busy: false)
        #expect(ids(plan) == [youTube, web], "YouTube Music first, then the module with the trackers")
        #expect(plan.install.map(\.url) == [ModuleMoves.youtubeMusicDirect, ModuleMoves.webCatalog])
        #expect(plan.offered.isEmpty, "a default counts as offered only once it is installed")
    }

    @Test func freshInstallSecondLaunch() {
        let installed = DefaultModules.plan(installed: [youTube, web], hasModuleList: true, stored: { _ in [youTube, web] }, busy: false)
        #expect(ids(installed).isEmpty, "after both installed, the second launch installs nothing")
        #expect(installed.offered == [youTube, web])
        let failed = DefaultModules.plan(installed: [], hasModuleList: false, stored: { _ in [] }, busy: false)
        #expect(ids(failed) == [youTube, web], "when both installs failed, nothing was saved and the next launch tries again")
        let half = DefaultModules.plan(installed: [youTube], hasModuleList: true, stored: { _ in [youTube] }, busy: false)
        #expect(ids(half) == [web], "when only YouTube Music installed, the next launch adds the trackers module")
    }

    @Test func offlineFirstLaunchThenOwnModuleStillGetsBoth() {
        let offline = DefaultModules.plan(installed: [], hasModuleList: false, stored: { _ in nil }, busy: false)
        #expect(offline.offered == [], "the first launch of this build writes an empty offered list, even when its installs then fail")
        let later = DefaultModules.plan(installed: ["own-module"], hasModuleList: true, stored: { _ in offline.offered }, busy: false)
        #expect(ids(later) == [youTube, web], "a fresh install that was offline at first and then got a module of the user's own still gets both defaults (review2-3)")
        #expect(later.offered == [])
        let empty = DefaultModules.plan(installed: [], hasModuleList: true, stored: { _ in [] }, busy: false)
        #expect(ids(empty) == [youTube, web], "an offered list this build wrote is never an old install, whatever the module list holds")
    }

    @Test func existingInstallWithOtherModulesGetsNone() {
        let first = DefaultModules.plan(installed: ["some-other"], hasModuleList: true, stored: { _ in nil }, busy: false)
        #expect(ids(first).isEmpty, "a phone that had a module list before this build may have removed the defaults: nothing is installed")
        #expect(first.offered == [youTube, web], "both defaults are recorded as offered at once")
        let second = DefaultModules.plan(installed: ["some-other"], hasModuleList: true, stored: { _ in first.offered }, busy: false)
        #expect(ids(second).isEmpty, "and the next launch installs nothing either")
        #expect(second.offered == [youTube, web])
    }

    @Test func existingInstallWithNoModulesGetsNone() {
        let first = DefaultModules.plan(installed: [], hasModuleList: true, stored: { _ in nil }, busy: false)
        #expect(ids(first).isEmpty, "a phone whose user removed every module keeps an empty module list, so nothing comes back")
        #expect(first.offered == [youTube, web])
        let second = DefaultModules.plan(installed: [], hasModuleList: true, stored: { _ in first.offered }, busy: false)
        #expect(ids(second).isEmpty, "and the next launch installs nothing either")
    }

    @Test func existingInstallKeepsWhatItHas() {
        let plan = DefaultModules.plan(installed: [youTube, "some-other"], hasModuleList: true, stored: { _ in nil }, busy: false)
        #expect(ids(plan).isEmpty, "a YouTube Music added before this build is kept, and the trackers module is not added")
        #expect(plan.offered == [youTube, web])
    }

    @Test func installedByIDFromAnyAddressIsOfferedAndUntouched() {
        let plan = DefaultModules.plan(installed: [youTube, "other"], hasModuleList: true, stored: { _ in [web] }, busy: false)
        #expect(ids(plan).isEmpty, "a YouTube Music the user added from another address is not installed over")
        #expect(plan.offered == [web, youTube], "a default already on the phone is recorded as offered, so removing it later sticks")
    }

    @Test func removedAfterOfferedNeverComesBack() {
        let first = DefaultModules.plan(installed: [youTube, web], hasModuleList: true, stored: { _ in [youTube, web] }, busy: false)
        let afterRemoving = DefaultModules.plan(installed: [web], hasModuleList: true, stored: { _ in first.offered }, busy: false)
        #expect(ids(afterRemoving).isEmpty, "YouTube Music removed by the user is not added back")
        #expect(Set(afterRemoving.offered) == [youTube, web])
        #expect(ids(DefaultModules.plan(installed: [], hasModuleList: true, stored: { _ in [youTube, web] }, busy: false)).isEmpty, "both removed stay removed")
    }

    @Test func addressesSavedByOlderBuildsCount() {
        let plan = DefaultModules.plan(installed: [], hasModuleList: true, stored: { _ in [ModuleMoves.youtubeMusicDirect] }, busy: false)
        #expect(ids(plan) == [web], "an older build saved the address it installed; that default stays offered")
        #expect(plan.offered == [youTube], "the address becomes the module's name")
    }

    @Test func oneInstallAtATime() {
        let busy = DefaultModules.plan(installed: [], hasModuleList: false, stored: { _ in [] }, busy: true)
        #expect(ids(busy).isEmpty, "nothing more is installed while an install of the defaults is still running")
    }

    @Test func offeringRecordsOnce() {
        #expect(DefaultModules.offering(youTube, stored: { _ in [] }) == [youTube])
        #expect(DefaultModules.offering(youTube, stored: { _ in [youTube] }) == [youTube], "recorded once")
    }

    @Test func neverRecordedIsReadAsNeverRecorded() {
        var asked: [String] = []
        let plan = DefaultModules.plan(installed: ["some-other"], hasModuleList: true, stored: { key in asked.append(key); return nil }, busy: false)
        #expect(ids(plan).isEmpty, "a phone that had modules and no record gets none: a missing record is not an empty one (review c, guards-6)")
        #expect(plan.offered == [youTube, web])
        #expect(asked == [DefaultModules.offeredKey])
        let recorded = DefaultModules.plan(installed: ["some-other"], hasModuleList: true, stored: { _ in [] }, busy: false)
        #expect(ids(recorded) == [youTube, web], "an empty record this build wrote still installs both")
    }

    @Test func offeringAddsToTheStoredRecord() {
        #expect(DefaultModules.offering(web, stored: { _ in [youTube] }) == [youTube, web])
        #expect(DefaultModules.offering(youTube, stored: { _ in nil }) == [youTube], "no record yet starts one")
        var asked: [String] = []
        _ = DefaultModules.offering(web, stored: { key in asked.append(key); return [youTube] })
        #expect(asked == [DefaultModules.offeredKey], "the record is read under its own name (review N7)")
        #expect(DefaultModules.offeredKey == "AMRDefaultModulesOffered.v1", "the record keeps its name, so phones keep what they were offered")
    }

    @MainActor
    final class Saved {
        var values: [String: [String]] = [:]
        var writes = 0
        var record: DefaultModules.Record {
            DefaultModules.Record(read: { self.values[$0] }, write: { self.values[$1] = $0; self.writes += 1 })
        }
    }

    @MainActor @Test func startSavesWhatThePlanOffered() {
        let saved = Saved()
        let install = DefaultModules.start(installed: [youTube], hasModuleList: true, busy: false, record: saved.record)
        #expect(install.map(\.id) == [], "a phone with modules and no record gets none (review N3)")
        #expect(saved.values[DefaultModules.offeredKey] == [youTube, web], "and both are saved as offered under the record's own key")
        let fresh = Saved()
        #expect(DefaultModules.start(installed: [], hasModuleList: false, busy: false, record: fresh.record).map(\.id) == [youTube, web])
        #expect(fresh.values[DefaultModules.offeredKey] == [], "a fresh install saves an empty record at once, so an offline first launch still counts")
    }

    @MainActor @Test func onlyAnInstallThatWorkedIsRecorded() async {
        let saved = Saved()
        let install = DefaultModules.start(installed: [], hasModuleList: false, busy: false, record: saved.record)
        var tried: [String] = []
        await DefaultModules.install(install, record: saved.record) { module in
            tried.append(module.id)
            return module.id == web
        }
        #expect(tried == [youTube, web], "every planned default is tried, one at a time, in order")
        #expect(saved.values[DefaultModules.offeredKey] == [web], "only the default that installed is recorded, so a failed one is tried again (review N3)")
        #expect(saved.writes == 2, "the start save and one record")
    }
}
