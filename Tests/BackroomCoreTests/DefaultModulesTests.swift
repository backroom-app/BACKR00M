import Foundation
import Testing
@testable import BackroomCore

struct DefaultModulesTests {
    let youTube = "youtube-music-direct"
    let web = "web-catalog"
    let lyrics = "backroom-lyrics"
    let trackers = "trackers"
    let wikipedia = "wikipedia"
    let wikipediaAddress = "https://raw.githubusercontent.com/backroom-app/wikipedia/main/modules/wikipedia.js"
    var all: [String] { [youTube, web, lyrics, trackers, wikipedia] }

    func ids(_ plan: DefaultModules.Plan) -> [String] { plan.install.map(\.id) }

    @Test func freshInstallGetsBoth() {
        let plan = DefaultModules.plan(installed: [], hasModuleList: false, stored: { _ in nil }, busy: false)
        #expect(ids(plan) == all, "YouTube Music first, then Apple Web, Lyrics, the trackers and Wikipedia")
        #expect(plan.install.map(\.url) == [ModuleMoves.youtubeMusicDirect, ModuleMoves.webCatalog, ModuleMoves.lyrics, ModuleMoves.trackers, wikipediaAddress])
        #expect(plan.offered.isEmpty, "a default counts as offered only once it is installed")
    }

    @Test func freshInstallSecondLaunch() {
        let installed = DefaultModules.plan(installed: all, hasModuleList: true, stored: { _ in all }, busy: false)
        #expect(ids(installed).isEmpty, "after all installed, the second launch installs nothing")
        #expect(installed.offered == all)
        let failed = DefaultModules.plan(installed: [], hasModuleList: false, stored: { _ in [] }, busy: false)
        #expect(ids(failed) == all, "when every install failed, nothing was saved and the next launch tries again")
        let half = DefaultModules.plan(installed: [youTube], hasModuleList: true, stored: { _ in [youTube] }, busy: false)
        #expect(ids(half) == [web, lyrics, trackers, wikipedia], "when only YouTube Music installed, the next launch adds the others")
    }

    @Test func offlineFirstLaunchThenOwnModuleStillGetsBoth() {
        let offline = DefaultModules.plan(installed: [], hasModuleList: false, stored: { _ in nil }, busy: false)
        #expect(offline.offered == [], "the first launch of this build writes an empty offered list, even when its installs then fail")
        let later = DefaultModules.plan(installed: ["own-module"], hasModuleList: true, stored: { _ in offline.offered }, busy: false)
        #expect(ids(later) == all, "a fresh install that was offline at first and then got a module of the user's own still gets both defaults (review2-3)")
        #expect(later.offered == [])
        let empty = DefaultModules.plan(installed: [], hasModuleList: true, stored: { _ in [] }, busy: false)
        #expect(ids(empty) == all, "an offered list this build wrote is never an old install, whatever the module list holds")
    }

    @Test func existingInstallWithOtherModulesGetsNone() {
        let first = DefaultModules.plan(installed: ["some-other"], hasModuleList: true, stored: { _ in nil }, busy: false)
        #expect(ids(first).isEmpty, "a phone that had a module list before this build may have removed the defaults: nothing is installed")
        #expect(first.offered == all, "every default is recorded as offered at once")
        let second = DefaultModules.plan(installed: ["some-other"], hasModuleList: true, stored: { _ in first.offered }, busy: false)
        #expect(ids(second).isEmpty, "and the next launch installs nothing either")
        #expect(second.offered == all)
    }

    @Test func existingInstallWithNoModulesGetsNone() {
        let first = DefaultModules.plan(installed: [], hasModuleList: true, stored: { _ in nil }, busy: false)
        #expect(ids(first).isEmpty, "a phone whose user removed every module keeps an empty module list, so nothing comes back")
        #expect(first.offered == all)
        let second = DefaultModules.plan(installed: [], hasModuleList: true, stored: { _ in first.offered }, busy: false)
        #expect(ids(second).isEmpty, "and the next launch installs nothing either")
    }

    @Test func existingInstallKeepsWhatItHas() {
        let plan = DefaultModules.plan(installed: [youTube, "some-other"], hasModuleList: true, stored: { _ in nil }, busy: false)
        #expect(ids(plan).isEmpty, "a YouTube Music added before this build is kept, and the trackers module is not added")
        #expect(plan.offered == all)
    }

    @Test func installedByIDFromAnyAddressIsOfferedAndUntouched() {
        let plan = DefaultModules.plan(installed: [youTube, "other"], hasModuleList: true, stored: { _ in [web, lyrics, trackers, wikipedia] }, busy: false)
        #expect(ids(plan).isEmpty, "a YouTube Music the user added from another address is not installed over")
        #expect(plan.offered == [web, lyrics, trackers, wikipedia, youTube], "a default already on the phone is recorded as offered, so removing it later sticks")
    }

    @Test func removedAfterOfferedNeverComesBack() {
        let first = DefaultModules.plan(installed: all, hasModuleList: true, stored: { _ in all }, busy: false)
        let afterRemoving = DefaultModules.plan(installed: [web, lyrics, trackers, wikipedia], hasModuleList: true, stored: { _ in first.offered }, busy: false)
        #expect(ids(afterRemoving).isEmpty, "YouTube Music removed by the user is not added back")
        #expect(Set(afterRemoving.offered) == Set(all))
        #expect(ids(DefaultModules.plan(installed: [], hasModuleList: true, stored: { _ in all }, busy: false)).isEmpty, "all removed stay removed")
    }

    @Test func addressesSavedByOlderBuildsCount() {
        let plan = DefaultModules.plan(installed: [], hasModuleList: true, stored: { _ in [ModuleMoves.youtubeMusicDirect] }, busy: false)
        #expect(ids(plan) == [web, lyrics, trackers, wikipedia], "an older build saved the address it installed; that default stays offered")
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
        #expect(plan.offered == all)
        #expect(asked == [DefaultModules.offeredKey])
        let recorded = DefaultModules.plan(installed: ["some-other"], hasModuleList: true, stored: { _ in [] }, busy: false)
        #expect(ids(recorded) == all, "an empty record this build wrote still installs them all")
    }

    @Test func phonesOfferedTheOldPairGetLyricsAndTrackersOnce() {
        let old = DefaultModules.plan(installed: [youTube, web], hasModuleList: true, stored: { _ in [youTube, web] }, busy: false)
        #expect(ids(old) == [lyrics, trackers, wikipedia], "a phone offered YouTube Music and Web Catalog by an older build gets Lyrics and the trackers once (owner, Dec 15: Lyrics is its own module)")
        #expect(old.install.map(\.url) == [ModuleMoves.lyrics, ModuleMoves.trackers, wikipediaAddress])
        let removedWeb = DefaultModules.plan(installed: [youTube], hasModuleList: true, stored: { _ in [youTube, web] }, busy: false)
        #expect(ids(removedWeb) == [lyrics, trackers, wikipedia], "the new modules come even when the user had removed Web Catalog, which is not added back")
        let after = DefaultModules.plan(installed: [youTube], hasModuleList: true, stored: { _ in [youTube, web, lyrics, trackers, wikipedia] }, busy: false)
        #expect(ids(after).isEmpty, "once offered, Lyrics and the trackers removed by the user stay removed")
        let hasTrackers = DefaultModules.plan(installed: [youTube, web, trackers], hasModuleList: true, stored: { _ in [youTube, web] }, busy: false)
        #expect(ids(hasTrackers) == [lyrics, wikipedia], "a trackers module already on the phone is not installed again")
    }

    @Test func phonesOfferedTheFourGetWikipediaOnce() {
        let four = [youTube, web, lyrics, trackers]
        let old = DefaultModules.plan(installed: four, hasModuleList: true, stored: { _ in four }, busy: false)
        #expect(ids(old) == [wikipedia], "a phone with Web Catalog (now Apple Web) from an older build gets Wikipedia once, so artist and album pages keep their Wikipedia text (owner, Dec 16: Wikipedia is its own module)")
        #expect(old.install.map(\.url) == [wikipediaAddress])
        let removedWeb = DefaultModules.plan(installed: [youTube], hasModuleList: true, stored: { _ in four }, busy: false)
        #expect(ids(removedWeb) == [wikipedia], "Wikipedia comes even when the user removed Apple Web, which is not added back")
        let after = DefaultModules.plan(installed: four, hasModuleList: true, stored: { _ in four + [wikipedia] }, busy: false)
        #expect(ids(after).isEmpty, "once offered, a Wikipedia the user removed stays removed")
        #expect(DefaultModules.all.first { $0.id == web }?.url == ModuleMoves.webCatalog, "Apple Web keeps the id and address of Web Catalog, so installed phones keep it without a move")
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
        #expect(saved.values[DefaultModules.offeredKey] == all, "and every default is saved as offered under the record's own key")
        let fresh = Saved()
        #expect(DefaultModules.start(installed: [], hasModuleList: false, busy: false, record: fresh.record).map(\.id) == all)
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
        #expect(tried == all, "every planned default is tried, one at a time, in order")
        #expect(saved.values[DefaultModules.offeredKey] == [web], "only the default that installed is recorded, so a failed one is tried again (review N3)")
        #expect(saved.writes == 2, "the start save and one record")
    }
}
