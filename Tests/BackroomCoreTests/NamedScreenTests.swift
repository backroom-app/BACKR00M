import Foundation
import Testing
@testable import BackroomCore

struct NamedScreenTests {
    typealias Tick = ScreenSettle.Tick

    private func settle(_ route: ScreenRoute = .direct(.libraryHome), cover: Bool = false, limit: Int = 50) -> ScreenSettle {
        ScreenSettle(route: route, expectsCover: cover, limit: limit)
    }

    private func still(_ mark: ScreenMark = .libraryHome, covered: String? = nil) -> Tick {
        Tick(marks: [mark], covered: covered, fingerprint: 7)
    }

    private func answers(_ rule: inout ScreenSettle, _ ticks: [Tick]) -> [ScreenSettle.Answer] {
        ticks.map { rule.next($0) }
    }

    private var via: ScreenRoute { .via(start: .terms, action: .openInbox, mark: .libraryHome) }

    @Test func namesAreFileNames() {
        for screen in NamedScreen.allCases {
            #expect(screen.rawValue.range(of: "^[a-z0-9-]+$", options: .regularExpression) != nil, "\(screen.rawValue) is the picture's file name")
        }
    }

    @Test func termsComesFirstAndAloneExpectsItsCover() {
        #expect(NamedScreen.allCases.first == .terms)
        #expect(NamedScreen.allCases.filter(\.expectsCover) == [.terms])
    }

    @Test func onlySettingsPushesSettings() {
        #expect(NamedScreen.allCases.filter(\.pushesSettings) == [.settings])
    }

    @Test func eachScreenStartsWhereItsMarkIs() {
        #expect(NamedScreen.libraryEmpty.homePage == .library && NamedScreen.libraryEmpty.condition == .libraryEmpty)
        #expect(NamedScreen.social.homePage == .social && NamedScreen.social.route.target == .social)
        #expect(NamedScreen.settings.homePage == .library && NamedScreen.settings.route.target == .settings)
    }

    @Test func inboxOpensFromSocial() {
        guard case .via(let start, let action, let mark) = NamedScreen.inbox.route else {
            Issue.record("inbox is reached in two steps")
            return
        }
        #expect(start == .social && action == .openInbox && mark == .inbox)
        #expect(NamedScreen.inbox.homePage == .social)
        var rule = ScreenSettle(.inbox)
        let social = Tick(marks: [.social], fingerprint: 3)
        let inbox = Tick(marks: [.inbox], fingerprint: 4)
        #expect(answers(&rule, [social, inbox, inbox, inbox]) == [.act(.openInbox), .wait, .wait, .ready], "Social shows, the inbox opens, then two still ticks")
    }

    @Test func everyHomePageIsShown() {
        for screen in NamedScreen.allCases {
            guard let page = screen.homePage else { continue }
            #expect(HomePage.shown.contains(page), "\(screen.rawValue) starts on a page the app shows")
        }
    }

    @Test func requestedReadsTheFlagsValue() {
        let flag = "-screen"
        #expect(NamedScreen.requested(in: ["app"], flag: flag) == nil)
        #expect(NamedScreen.requested(in: ["app", flag], flag: flag) == nil)
        #expect(NamedScreen.requested(in: ["app", flag, "nowhere"], flag: flag) == nil)
        #expect(NamedScreen.requested(in: ["app", flag, "library-empty"], flag: flag) == .libraryEmpty)
        #expect(NamedScreen.requested(in: ["app", "library-empty"], flag: flag) == nil)
    }

    @Test func aMarkIsShownWhenItHoldsTheCentre() {
        let bounds = CGRect(x: 0, y: 0, width: 400, height: 800)
        #expect(ScreenMark.isShown(frame: CGRect(x: 0, y: 0, width: 400, height: 800), in: bounds))
        #expect(ScreenMark.isShown(frame: CGRect(x: 199, y: 399, width: 2, height: 2), in: bounds))
        #expect(!ScreenMark.isShown(frame: CGRect(x: 201, y: 0, width: 199, height: 800), in: bounds), "a frame one point past the centre is not shown")
        #expect(!ScreenMark.isShown(frame: CGRect(x: 400, y: 0, width: 400, height: 800), in: bounds), "the next page, moved off by one screen width, is not shown")
    }

    @Test func oneStillTickIsNotReadyTwoAre() {
        var rule = settle()
        #expect(answers(&rule, [still(), still(), still()]) == [.wait, .wait, .ready], "the first tick has nothing to compare with; the next two are still")
    }

    @Test func readyComesOnce() {
        var rule = settle()
        #expect(answers(&rule, [still(), still(), still(), still(), still()]) == [.wait, .wait, .ready, .wait, .wait])
    }

    @Test func anAnimationResetsTheStillCount() {
        var rule = settle()
        let moving = Tick(marks: [.libraryHome], animating: "CALayer/opacity", fingerprint: 7)
        #expect(answers(&rule, [still(), still(), moving, still(), still()]) == [.wait, .wait, .wait, .wait, .ready])
    }

    @Test func aFingerprintChangeResets() {
        var rule = settle()
        let other = Tick(marks: [.libraryHome], fingerprint: 8)
        #expect(answers(&rule, [still(), still(), other, still(), still(), still()]) == [.wait, .wait, .wait, .wait, .wait, .ready], "the tick after the change differs from it too")
    }

    @Test func anUnmetConditionBlocks() {
        var rule = settle()
        let empty = Tick(marks: [.libraryHome], conditionMet: false, fingerprint: 7)
        #expect(answers(&rule, [empty, empty, empty, still(), still()]) == [.wait, .wait, .wait, .wait, .ready])
    }

    @Test func aMissingMarkBlocks() {
        var rule = settle()
        let elsewhere = Tick(marks: [.terms], fingerprint: 7)
        #expect(answers(&rule, [elsewhere, elsewhere, elsewhere, still(), still()]) == [.wait, .wait, .wait, .wait, .ready])
    }

    @Test func aCoverBlocksAScreenThatExpectsNone() {
        var rule = settle()
        let toast = still(covered: "ToastWindow/ToastHost")
        #expect(answers(&rule, [toast, toast, toast, still(), still()]) == [.wait, .wait, .wait, .wait, .ready])
    }

    @Test func termsNeedsItsCover() {
        var rule = settle(.direct(.terms), cover: true)
        #expect(answers(&rule, [still(.terms), still(.terms), still(.terms)]) == [.wait, .wait, .wait], "terms is a fullScreenCover: without it the screen is not shown")
        let gate = still(.terms, covered: "TermsGate")
        #expect(answers(&rule, [gate, gate]) == [.wait, .ready])
    }

    @Test func actComesOnceOnlyForVia() {
        var rule = settle(via)
        #expect(answers(&rule, [still(.terms), still(.terms), still(.terms)]) == [.act(.openInbox), .wait, .wait])
        var direct = settle(.direct(.terms))
        #expect(!answers(&direct, [still(.terms), still(.terms), still(.terms)]).contains(.act(.openInbox)))
    }

    @Test func actResetsTheStillCount() {
        var rule = settle(via)
        let both = Tick(marks: [.terms, .libraryHome], fingerprint: 7)
        #expect(answers(&rule, [both, both, both]) == [.act(.openInbox), .wait, .ready], "the tick that acts is not still; two more still ticks are needed after it")
    }

    @Test func viaIsNotReadyBeforeItActs() {
        var rule = settle(via)
        #expect(answers(&rule, [still(), still(), still()]) == [.wait, .wait, .wait], "the target alone, before the start screen acted, is not the screen")
    }

    @Test func failsAtTheLimitNamingTheCover() {
        var rule = settle(limit: 3)
        let toast = still(covered: "ToastWindow/ToastHost")
        #expect(answers(&rule, [toast, toast, toast, toast]) == [.wait, .wait, .fail("covered by ToastWindow/ToastHost"), .wait])
    }

    @Test func failsWhenTheStartIsNeverShown() {
        var rule = settle(via, limit: 2)
        #expect(answers(&rule, [still(), still()]) == [.wait, .fail("start never shown")])
    }

    @Test func failsWhenTheTargetIsNeverShown() {
        var rule = settle(limit: 2)
        let elsewhere = Tick(marks: [.terms], fingerprint: 7)
        #expect(answers(&rule, [elsewhere, elsewhere]) == [.wait, .fail("never shown")])
    }

    @Test func failsWhenTheConditionIsNeverMet() {
        var rule = settle(limit: 2)
        let empty = Tick(marks: [.libraryHome], conditionMet: false, fingerprint: 7)
        #expect(answers(&rule, [empty, empty]) == [.wait, .fail("condition never met")])
    }

    @Test func failsNamingTheAnimation() {
        var rule = settle(limit: 3)
        let moving = Tick(marks: [.libraryHome], animating: "_UITabBarGlass/opacity", fingerprint: 7)
        #expect(answers(&rule, [moving, moving, moving]) == [.wait, .wait, .fail("never still (animating _UITabBarGlass/opacity)")])
    }

    @Test func failsNamingTheChangedPart() {
        var rule = settle(limit: 3)
        let ticks = (1...3).map { Tick(marks: [.libraryHome], fingerprint: $0, changed: "CALayer/backgroundColor") }
        #expect(answers(&rule, ticks) == [.wait, .wait, .fail("never still (changed CALayer/backgroundColor)")])
    }

    @Test func aReadyOnTheLimitTickWins() {
        var rule = settle(limit: 3)
        #expect(answers(&rule, [still(), still(), still()]) == [.wait, .wait, .ready])
    }

    @Test func screenSettleTakesTheScreensRoute() {
        var rule = ScreenSettle(.terms)
        let gate = still(.terms, covered: "TermsGate")
        #expect(answers(&rule, [gate, gate, gate]) == [.wait, .wait, .ready])
        #expect(rule.limit == 1200)
    }

    @Test func theLinesTheHostParses() {
        #expect(NamedScreen.readyLine(name: "terms", top: 62, scale: 3) == "SCREEN-READY terms top=62.0 scale=3.0")
        #expect(NamedScreen.failLine(name: "library-empty", reason: "never shown", facts: "top=Main") == "SCREEN-FAIL library-empty never shown top=Main")
    }
}
