import Foundation
import Testing
@testable import BackroomCore

struct LanternOfferTests {
    let now = Date(timeIntervalSince1970: 1_800_000_000)

    func held(_ plan: LanternPlan?, expires: TimeInterval? = 86400, revoked: Bool = false, upgraded: Bool = false) -> LanternHeld {
        LanternHeld(plan: plan, expires: expires.map { now.addingTimeInterval($0) }, revoked: revoked, upgraded: upgraded)
    }

    @Test func plansThatRenew() {
        #expect(LanternPlan.month.renews && LanternPlan.year.renews, "monthly and yearly are auto-renewable")
        #expect(!LanternPlan.keep.renews, "lifetime is a one-time payment")
    }

    @Test func aLiveHoldingCounts() {
        #expect(LanternHolds.live([held(.month)], now: now), "a monthly plan that has not ended counts")
        #expect(LanternHolds.live([held(.year)], now: now), "a yearly plan that has not ended counts")
        #expect(LanternHolds.live([held(.keep, expires: nil)], now: now), "lifetime never ends")
    }

    @Test func anEndedRefundedOrForeignHoldingDoesNot() {
        #expect(!LanternHolds.live([], now: now), "nothing held")
        #expect(!LanternHolds.live([held(.month, expires: -1)], now: now), "an ended plan")
        #expect(!LanternHolds.live([held(.month, expires: 0)], now: now), "a plan ending right now")
        #expect(!LanternHolds.live([held(.month, expires: nil)], now: now), "a renewing plan with no end date is not trusted")
        #expect(!LanternHolds.live([held(.year, revoked: true)], now: now), "a refunded plan")
        #expect(!LanternHolds.live([held(.keep, expires: nil, revoked: true)], now: now), "a refunded lifetime")
        #expect(!LanternHolds.live([held(.month, upgraded: true)], now: now), "a plan upgraded away does not count by itself")
        #expect(!LanternHolds.live([held(nil, expires: nil)], now: now), "another product")
        #expect(LanternHolds.live([held(.month, upgraded: true), held(.year)], now: now), "the plan it was upgraded to counts")
    }

    @Test func theSheetShowsOnceAfterSignUp() {
        #expect(LanternAsk.shows(.signedUp, unlocked: false, askedAfterSignUp: false), "a new account sees the plans once")
        #expect(!LanternAsk.shows(.signedUp, unlocked: false, askedAfterSignUp: true), "never a second time after another sign-up on the phone")
        #expect(!LanternAsk.shows(.signedUp, unlocked: true, askedAfterSignUp: false), "someone already unlocked is not asked to pay")
    }

    @Test func settingsAlwaysOpensIt() {
        #expect(LanternAsk.shows(.settings, unlocked: false, askedAfterSignUp: true), "the Settings row opens the plans")
        #expect(LanternAsk.shows(.settings, unlocked: true, askedAfterSignUp: true), "and for someone unlocked, to manage and restore")
    }

    @Test func aGatedFeatureAsksOnlyWhileLocked() {
        #expect(LanternAsk.shows(.feature(.cleanSongs), unlocked: false, askedAfterSignUp: true), "tapping a gated feature while locked shows the plans")
        #expect(!LanternAsk.shows(.feature(.cleanSongs), unlocked: true, askedAfterSignUp: false), "unlocked just uses it")
    }

    @Test func gatedFeaturesNeedTheUnlock() {
        #expect(UnlockFeature.allCases == [.cleanSongs], "making a clean version is the one gated feature the app has")
        #expect(!LanternAsk.allows(debug: false) { false }, "locked can't use it")
        #expect(LanternAsk.allows(debug: false) { true }, "unlocked can")
        var asked = false
        #expect(LanternAsk.allows(debug: true) { asked = true; return false }, "Debug builds keep it on, as before")
        #expect(!asked, "Debug never reads the pass")
    }

    struct Refused: Error {}

    @Test func buyOutcomesSayWhatHappened() {
        #expect(LanternAsk.notice(for: .bought) == nil, "a payment that went through closes quietly")
        #expect(LanternAsk.closes(after: .bought), "the sheet closes after it")
        #expect(LanternAsk.notice(for: .boughtAwaitingPass) == "Thanks! Backroom unlocks as soon as it reaches its server.", "a payment the server has not turned into a pass yet says so")
        #expect(LanternAsk.closes(after: .boughtAwaitingPass), "the sheet closes after it too")
        #expect(LanternAsk.notice(for: .cancelled) == nil, "a cancel says nothing")
        #expect(!LanternAsk.closes(after: .cancelled), "the sheet stays after a cancel")
        #expect(LanternAsk.notice(for: .waiting) == "Waiting for approval. Backroom unlocks once the App Store approves it.", "Ask to Buy or a bank check waits")
        #expect(!LanternAsk.closes(after: .waiting), "the sheet stays while it waits")
        #expect(LanternAsk.notice(for: .unconfirmed) == "The App Store couldn't confirm this payment.", "an unverified transaction unlocks nothing")
        #expect(!LanternAsk.closes(after: .unconfirmed), "the sheet stays after it")
        #expect(LanternAsk.notice(for: .failed(CancellationError())) == nil, "a cancelled request is never a notice")
        #expect(LanternAsk.notice(for: .failed(Refused())) != nil, "a failure says so")
        #expect(!LanternAsk.closes(after: .failed(Refused())), "the sheet stays after a failure")
    }

    @Test func restoreSaysWhatItFound() {
        #expect(LanternAsk.restoreNotice(unlocked: true) == "Everything is unlocked again.")
        #expect(LanternAsk.restoreNotice(unlocked: false) == "Nothing to restore.")
    }

    @Test func freeDaysComeFromTheOffer() {
        #expect(LanternOfferText.freeDays(value: 7, unit: .day) == 7)
        #expect(LanternOfferText.freeDays(value: 1, unit: .week) == 7)
        #expect(LanternOfferText.freeDays(value: 2, unit: .week) == 14)
        #expect(LanternOfferText.freeDays(value: 1, unit: .month) == 30)
        #expect(LanternOfferText.freeDays(value: 1, unit: .year) == 365)
    }

    @Test func yearlySavingIsWorkedOutFromThePrices() {
        #expect(LanternOfferText.yearSaving(month: Decimal(string: "4.99")!, year: 39) == 35, "$39 a year against $4.99 a month saves 35%, as drawn")
        #expect(LanternOfferText.yearSaving(month: Decimal(string: "1.99")!, year: Decimal(string: "19.99")!) == 16)
        #expect(LanternOfferText.yearSaving(month: 1, year: 12) == nil, "no saving shows none")
        #expect(LanternOfferText.yearSaving(month: 1, year: 20) == nil, "a dearer year shows none")
        #expect(LanternOfferText.yearSaving(month: 0, year: 20) == nil, "a missing month price shows none")
    }

    @Test func buttonsCarryTheStorePriceNeverAWrittenOne() {
        #expect(LanternOfferText.button(.year, price: "€24,99", freeDays: 7) == "Try Free for 7 Days", "an eligible free week is the first step")
        #expect(LanternOfferText.button(.year, price: "€24,99", freeDays: nil) == "Subscribe · €24,99", "no free week: the App Store's own price")
        #expect(LanternOfferText.button(.month, price: "$4.99", freeDays: 0) == "Subscribe · $4.99", "a zero-day offer is not free time")
        #expect(LanternOfferText.button(.keep, price: "$80.00", freeDays: 7) == "Buy Lifetime · $80.00", "lifetime has no free time")
    }

    @Test func theFinePrintSaysWhatRenews() {
        #expect(LanternOfferText.fine(.year, price: "$19.99", freeDays: 7) == "Free for 7 days, then $19.99 a year. Renews until you cancel in Settings.")
        #expect(LanternOfferText.fine(.month, price: "$4.99", freeDays: nil) == "$4.99 a month. Renews until you cancel in Settings.")
        #expect(LanternOfferText.fine(.keep, price: "$80.00", freeDays: nil) == "One payment through the App Store. No subscription.")
    }
}
