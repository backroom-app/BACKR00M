import Foundation
import Testing
@testable import BackroomCore

struct ProPlansTests {
    let now = Date(timeIntervalSince1970: 1_800_000_000)

    func held(_ product: ProProduct, expires: TimeInterval? = 86400, revoked: Bool = false, upgraded: Bool = false) -> ProHolding {
        ProHolding(productID: product.rawValue, expires: expires.map { now.addingTimeInterval($0) }, revoked: revoked, upgraded: upgraded)
    }

    @Test func theProductsAreTheOnesTheServerKnows() {
        #expect(ProProduct.ids == ["backroom.lantern.month", "backroom.lantern.year", "backroom.lantern.keep"], "lantern-claim and apple_claim know these three ids")
        #expect(ProProduct.month.renews && ProProduct.year.renews, "monthly and yearly are auto-renewable subscriptions")
        #expect(!ProProduct.lifetime.renews, "lifetime is a one-time purchase")
    }

    @Test func aLiveSubscriptionIsPro() {
        #expect(ProEntitlement.isPro([held(.month)], serverPass: false, now: now), "a monthly plan that has not expired is Pro")
        #expect(ProEntitlement.isPro([held(.year)], serverPass: false, now: now), "a yearly plan that has not expired is Pro")
        #expect(ProEntitlement.isPro([held(.lifetime, expires: nil)], serverPass: false, now: now), "lifetime never expires")
    }

    @Test func anEndedRefundedOrForeignPurchaseIsNotPro() {
        #expect(!ProEntitlement.isPro([], serverPass: false, now: now), "nothing held is Free")
        #expect(!ProEntitlement.isPro([held(.month, expires: -1)], serverPass: false, now: now), "an expired plan is Free")
        #expect(!ProEntitlement.isPro([held(.month, expires: 0)], serverPass: false, now: now), "a plan ending right now is Free")
        #expect(!ProEntitlement.isPro([held(.month, expires: nil)], serverPass: false, now: now), "a subscription with no end date is not trusted")
        #expect(!ProEntitlement.isPro([held(.year, revoked: true)], serverPass: false, now: now), "a refunded plan is Free")
        #expect(!ProEntitlement.isPro([held(.lifetime, expires: nil, revoked: true)], serverPass: false, now: now), "a refunded lifetime is Free")
        #expect(!ProEntitlement.isPro([held(.month, upgraded: true)], serverPass: false, now: now), "an upgraded-away plan does not count by itself")
        #expect(!ProEntitlement.isPro([ProHolding(productID: "other.app.item", expires: nil, revoked: false, upgraded: false)], serverPass: false, now: now), "another product is not Pro")
        #expect(ProEntitlement.isPro([held(.month, upgraded: true), held(.year)], serverPass: false, now: now), "the plan it was upgraded to counts")
    }

    @Test func aServerPassIsProToo() {
        #expect(ProEntitlement.isPro([], serverPass: true, now: now), "a grant or guest pass from the server is Pro with nothing bought")
    }

    @Test func thePaywallShowsOnceAfterSignUp() {
        #expect(ProPaywall.shows(.signedUp, isPro: false, shownAfterSignUp: false), "a new account sees the paywall once")
        #expect(!ProPaywall.shows(.signedUp, isPro: false, shownAfterSignUp: true), "never a second time after another sign-up on the phone")
        #expect(!ProPaywall.shows(.signedUp, isPro: true, shownAfterSignUp: false), "someone already Pro is not asked to buy")
    }

    @Test func settingsAlwaysOpensIt() {
        #expect(ProPaywall.shows(.settings, isPro: false, shownAfterSignUp: true), "the Settings row opens the paywall")
        #expect(ProPaywall.shows(.settings, isPro: true, shownAfterSignUp: true), "the Settings row opens it for Pro too, to see the plan and restore")
    }

    @Test func aProFeatureAsksOnlyFree() {
        #expect(ProPaywall.shows(.feature(.cleanSongs), isPro: false, shownAfterSignUp: true), "tapping a Pro feature while Free shows the paywall")
        #expect(!ProPaywall.shows(.feature(.cleanSongs), isPro: true, shownAfterSignUp: false), "Pro just uses the feature")
    }

    @Test func proFeaturesNeedPro() {
        #expect(ProFeature.allCases == [.cleanSongs], "making a clean version is the one Pro feature the app has")
        #expect(!ProPaywall.allows(.cleanSongs, isPro: false, debug: false), "Free can't clean songs")
        #expect(ProPaywall.allows(.cleanSongs, isPro: true, debug: false), "Pro cleans songs")
        #expect(ProPaywall.allows(.cleanSongs, isPro: false, debug: true), "Debug builds keep every feature on, as before")
    }

    struct Refused: Error {}

    @Test func purchaseOutcomesSayWhatHappened() {
        #expect(ProPurchase.notice(for: .bought) == nil, "a purchase that went through closes the paywall quietly")
        #expect(ProPurchase.closes(after: .bought), "the paywall closes after a purchase")
        #expect(ProPurchase.notice(for: .cancelled) == nil, "a cancelled purchase says nothing")
        #expect(!ProPurchase.closes(after: .cancelled), "the paywall stays after a cancel")
        #expect(ProPurchase.notice(for: .pending) == "Waiting for approval. Pro turns on once the purchase goes through.", "Ask to Buy or a bank check waits")
        #expect(!ProPurchase.closes(after: .pending), "the paywall stays while it waits")
        #expect(ProPurchase.notice(for: .unverified) == "The App Store couldn't confirm this purchase.", "an unverified transaction never turns Pro on")
        #expect(!ProPurchase.closes(after: .unverified), "the paywall stays after an unverified purchase")
        #expect(ProPurchase.notice(for: .failed(CancellationError())) == nil, "a cancelled request is never a notice")
        #expect(ProPurchase.notice(for: .failed(Refused())) != nil, "a failed purchase says so")
        #expect(!ProPurchase.closes(after: .failed(Refused())), "the paywall stays after a failure")
    }

    @Test func restoreSaysWhatItFound() {
        #expect(ProPurchase.restoreNotice(isPro: true) == "Pro is on.", "a restore that finds Pro says so")
        #expect(ProPurchase.restoreNotice(isPro: false) == "No Pro purchases to restore.", "a restore that finds nothing says so")
    }

    @Test func trialLengthsComeFromTheOffer() {
        #expect(ProOffer.trialDays(value: 7, unit: .day) == 7)
        #expect(ProOffer.trialDays(value: 1, unit: .week) == 7)
        #expect(ProOffer.trialDays(value: 2, unit: .week) == 14)
        #expect(ProOffer.trialDays(value: 1, unit: .month) == 30)
        #expect(ProOffer.trialDays(value: 1, unit: .year) == 365)
    }

    @Test func yearlySavingIsWorkedOutFromThePrices() {
        #expect(ProOffer.yearSaving(month: Decimal(string: "4.99")!, year: 39) == 35, "$39 a year against $4.99 a month saves 35%, as drawn")
        #expect(ProOffer.yearSaving(month: Decimal(string: "1.99")!, year: Decimal(string: "19.99")!) == 16, "$19.99 a year against $1.99 a month saves 16%")
        #expect(ProOffer.yearSaving(month: 1, year: 12) == nil, "no saving shows none")
        #expect(ProOffer.yearSaving(month: 1, year: 20) == nil, "a dearer year shows none")
        #expect(ProOffer.yearSaving(month: 0, year: 20) == nil, "a missing month price shows none")
    }

    @Test func buttonsCarryTheStorePriceNeverAWrittenOne() {
        #expect(ProOffer.button(.year, price: "€24,99", trialDays: 7) == "Try Free for 7 Days", "an eligible trial is the first step")
        #expect(ProOffer.button(.year, price: "€24,99", trialDays: nil) == "Subscribe · €24,99", "no trial: the App Store's own price")
        #expect(ProOffer.button(.month, price: "$4.99", trialDays: 0) == "Subscribe · $4.99", "a zero-day offer is no trial")
        #expect(ProOffer.button(.lifetime, price: "$80.00", trialDays: 7) == "Buy Lifetime · $80.00", "lifetime has no trial")
    }

    @Test func theFinePrintSaysWhatRenews() {
        #expect(ProOffer.fine(.year, price: "$19.99", trialDays: 7) == "Free for 7 days, then $19.99 a year. Renews until you cancel in Settings.")
        #expect(ProOffer.fine(.month, price: "$4.99", trialDays: nil) == "$4.99 a month. Renews until you cancel in Settings.")
        #expect(ProOffer.fine(.lifetime, price: "$80.00", trialDays: nil) == "One payment through the App Store. No subscription.")
    }
}
