import Foundation
import Testing
@testable import BackroomCore

struct DefaultModulesTests {
    let youTube = "youtube-music-direct"
    let web = "web-catalog"
    let lyrics = "backroom-lyrics"
    let trackers = "trackers"
    let artistGrid = "artistgrid"
    var all: [String] { [youTube, web, lyrics, trackers, artistGrid] }
    let later = ["backroom-import", "backroom-scrobble", "backroom-covers"]
    let mark = DefaultModules.laterMark
    var pinnedLater: [String] { DefaultModules.later.filter { ModulePins.pin(for: $0.url) != nil }.map(\.id) }
    var fresh: [String] { all + pinnedLater }
    var every: [String] { all + later }

    func ids(_ plan: DefaultModules.Plan) -> [String] { plan.install.map(\.id) }

    @Test func freshInstallGetsBoth() {
        let plan = DefaultModules.plan(installed: [], hasModuleList: false, stored: { _ in nil }, busy: false)
        #expect(ids(plan) == fresh, "YouTube Music first, then the Apple Music catalog, Lyrics and the trackers, then Import, Scrobbling and Cover Art once pinned")
        #expect(Array(plan.install.map(\.url).prefix(4)) == [ModuleMoves.youtubeMusicDirect, ModuleMoves.webCatalog, ModuleMoves.lyrics, ModuleMoves.trackers])
        #expect(plan.offered == [mark], "a default counts as offered only once it is installed; the record only marks this build")
    }

    @Test func freshInstallSecondLaunch() {
        let installed = DefaultModules.plan(installed: every, hasModuleList: true, stored: { _ in [mark] + every }, busy: false)
        #expect(ids(installed).isEmpty, "after all installed, the second launch installs nothing")
        #expect(installed.offered == [mark] + every)
        let failed = DefaultModules.plan(installed: [], hasModuleList: false, stored: { _ in [mark] }, busy: false)
        #expect(ids(failed) == fresh, "when every install failed, nothing was saved and the next launch tries again")
        let half = DefaultModules.plan(installed: [youTube], hasModuleList: true, stored: { _ in [mark, youTube] }, busy: false)
        #expect(ids(half) == [web, lyrics, trackers, artistGrid] + pinnedLater, "when only YouTube Music installed, the next launch adds the others")
    }

    @Test func offlineFirstLaunchThenOwnModuleStillGetsBoth() {
        let offline = DefaultModules.plan(installed: [], hasModuleList: false, stored: { _ in nil }, busy: false)
        #expect(offline.offered == [mark], "the first launch of this build writes an offered list holding only its mark, even when its installs then fail")
        let second = DefaultModules.plan(installed: ["own-module"], hasModuleList: true, stored: { _ in offline.offered }, busy: false)
        #expect(ids(second) == fresh, "a fresh install that was offline at first and then got a module of the user's own still gets the defaults (review2-3)")
        #expect(second.offered == [mark])
        let empty = DefaultModules.plan(installed: [], hasModuleList: true, stored: { _ in [mark] }, busy: false)
        #expect(ids(empty) == fresh, "an offered list this build wrote is never an old install, whatever the module list holds")
    }

    @Test func existingInstallWithOtherModulesGetsNone() {
        let first = DefaultModules.plan(installed: ["some-other"], hasModuleList: true, stored: { _ in nil }, busy: false)
        #expect(ids(first).isEmpty, "a phone that had a module list before this build may have removed the defaults: nothing is installed")
        #expect(first.offered == every + [mark], "every default is recorded as offered at once")
        let second = DefaultModules.plan(installed: ["some-other"], hasModuleList: true, stored: { _ in first.offered }, busy: false)
        #expect(ids(second).isEmpty, "and the next launch installs nothing either")
        #expect(second.offered == every + [mark])
    }

    @Test func existingInstallWithNoModulesGetsNone() {
        let first = DefaultModules.plan(installed: [], hasModuleList: true, stored: { _ in nil }, busy: false)
        #expect(ids(first).isEmpty, "a phone whose user removed every module keeps an empty module list, so nothing comes back")
        #expect(first.offered == every + [mark])
        let second = DefaultModules.plan(installed: [], hasModuleList: true, stored: { _ in first.offered }, busy: false)
        #expect(ids(second).isEmpty, "and the next launch installs nothing either")
    }

    @Test func existingInstallKeepsWhatItHas() {
        let plan = DefaultModules.plan(installed: [youTube, "some-other"], hasModuleList: true, stored: { _ in nil }, busy: false)
        #expect(ids(plan).isEmpty, "a YouTube Music added before this build is kept, and the trackers module is not added")
        #expect(plan.offered == every + [mark])
    }

    @Test func installedByIDFromAnyAddressIsOfferedAndUntouched() {
        let plan = DefaultModules.plan(installed: [youTube, "other"], hasModuleList: true, stored: { _ in [web, lyrics, trackers, artistGrid] }, busy: false)
        #expect(ids(plan).isEmpty, "a YouTube Music the user added from another address is not installed over")
        #expect(plan.offered == [web, lyrics, trackers, artistGrid, youTube] + later + [mark], "a default already on the phone is recorded as offered, so removing it later sticks")
    }

    @Test func removedAfterOfferedNeverComesBack() {
        let first = DefaultModules.plan(installed: all, hasModuleList: true, stored: { _ in all }, busy: false)
        let afterRemoving = DefaultModules.plan(installed: [web, lyrics, trackers], hasModuleList: true, stored: { _ in first.offered }, busy: false)
        #expect(ids(afterRemoving).isEmpty, "YouTube Music removed by the user is not added back")
        #expect(Set(afterRemoving.offered) == Set(every + [mark]))
        #expect(ids(DefaultModules.plan(installed: [], hasModuleList: true, stored: { _ in all }, busy: false)).isEmpty, "all removed stay removed")
    }

    @Test func addressesSavedByOlderBuildsCount() {
        let plan = DefaultModules.plan(installed: [], hasModuleList: true, stored: { _ in [ModuleMoves.youtubeMusicDirect] }, busy: false)
        #expect(ids(plan) == [web, lyrics, trackers, artistGrid], "an older build saved the address it installed; that default stays offered")
        #expect(plan.offered == [youTube] + later + [mark], "the address becomes the module's name")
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
        #expect(plan.offered == every + [mark])
        #expect(asked == [DefaultModules.offeredKey])
        let recorded = DefaultModules.plan(installed: ["some-other"], hasModuleList: true, stored: { _ in [mark] }, busy: false)
        #expect(ids(recorded) == fresh, "a record this build wrote with nothing in it still installs them all")
    }

    @Test func phonesOfferedTheOldPairGetLyricsAndTrackersOnce() {
        let old = DefaultModules.plan(installed: [youTube, web], hasModuleList: true, stored: { _ in [youTube, web] }, busy: false)
        #expect(ids(old) == [lyrics, trackers, artistGrid], "a phone offered YouTube Music and Web Catalog by an older build gets Lyrics and the trackers once (owner, Dec 15: Lyrics is its own module)")
        #expect(old.install.map(\.url) == [ModuleMoves.lyrics, ModuleMoves.trackers, ModuleMoves.artistGrid])
        let removedWeb = DefaultModules.plan(installed: [youTube], hasModuleList: true, stored: { _ in [youTube, web] }, busy: false)
        #expect(ids(removedWeb) == [lyrics, trackers, artistGrid], "the new modules come even when the user had removed Web Catalog, which is not added back")
        let after = DefaultModules.plan(installed: [youTube], hasModuleList: true, stored: { _ in [youTube, web, lyrics, trackers, artistGrid] }, busy: false)
        #expect(ids(after).isEmpty, "once offered, Lyrics and the trackers removed by the user stay removed")
        let hasTrackers = DefaultModules.plan(installed: [youTube, web, trackers], hasModuleList: true, stored: { _ in [youTube, web] }, busy: false)
        #expect(ids(hasTrackers) == [lyrics, artistGrid], "a trackers module already on the phone is not installed again")
        let hadOldTrackers = DefaultModules.plan(installed: [youTube, web, lyrics, trackers], hasModuleList: true,
                                                 stored: { _ in [mark, youTube, web, lyrics, trackers] }, busy: false)
        #expect(ids(hadOldTrackers) == [artistGrid], "Trackers now reads spreadsheets itself, so a phone that had the old ArtistGrid-only Trackers gets ArtistGrid once (owner, Dec 16)")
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
        #expect(saved.values[DefaultModules.offeredKey] == every + [mark], "and every default is saved as offered under the record's own key")
        let new = Saved()
        #expect(DefaultModules.start(installed: [], hasModuleList: false, busy: false, record: new.record).map(\.id) == fresh)
        #expect(new.values[DefaultModules.offeredKey] == [mark], "a fresh install saves its record at once, so an offline first launch still counts")
    }

    @MainActor @Test func onlyAnInstallThatWorkedIsRecorded() async {
        let saved = Saved()
        let install = DefaultModules.start(installed: [], hasModuleList: false, busy: false, record: saved.record)
        var tried: [String] = []
        await DefaultModules.install(install, record: saved.record) { module in
            tried.append(module.id)
            return module.id == web
        }
        #expect(tried == fresh, "every planned default is tried, one at a time, in order")
        #expect(saved.values[DefaultModules.offeredKey] == [mark, web], "only the default that installed is recorded, so a failed one is tried again (review N3)")
        #expect(saved.writes == 2, "the start save and one record")
    }

    @Test func importScrobblingAndCoverArtComeOnlyToNewInstalls() {
        #expect(DefaultModules.later.map(\.id) == later, "Import, Scrobbling and Cover Art are defaults (owner, Dec 16)")
        let old = DefaultModules.plan(installed: [youTube, web], hasModuleList: true, stored: { _ in all }, busy: false)
        #expect(ids(old).isEmpty, "a phone set up by an older build never gets them: the owner turned them on for new installs only")
        #expect(old.offered == all + later + [mark], "they are recorded as offered at once, so they never come later")
        let removed = DefaultModules.plan(installed: [], hasModuleList: true, stored: { _ in [mark] + all + later }, busy: false)
        #expect(ids(removed).isEmpty, "one a new install removed stays removed")
        let waiting = DefaultModules.plan(installed: all, hasModuleList: true, stored: { _ in [mark] + all }, busy: false)
        #expect(ids(waiting) == pinnedLater, "a new install gets each one once Backroom pins its copy")
        for module in DefaultModules.later {
            #expect(DefaultModules.ready(module) == (ModulePins.pin(for: module.url) != nil), "\(module.id) installs only from a pinned copy")
        }
        #expect(DefaultModules.all.allSatisfy(DefaultModules.ready), "the first defaults are ready as they are")
    }
}
