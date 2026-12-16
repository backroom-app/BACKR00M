import Foundation

enum ProProduct: String, CaseIterable, Sendable {
    case month = "backroom.lantern.month"
    case year = "backroom.lantern.year"
    case lifetime = "backroom.lantern.keep"

    static let subscriptionGroup = "Backroom Pro"

    static var ids: Set<String> { Set(allCases.map(\.rawValue)) }

    var renews: Bool { self != .lifetime }
}

enum ProFeature: String, CaseIterable, Sendable {
    case cleanSongs
}

struct ProHolding: Equatable, Sendable {
    let productID: String
    let expires: Date?
    let revoked: Bool
    let upgraded: Bool
}

enum ProEntitlement {
    static func isPro(_ held: [ProHolding], serverPass: Bool, now: Date) -> Bool {
        false
    }
}

enum ProMoment: Equatable, Sendable {
    case signedUp
    case settings
    case feature(ProFeature)
}

enum ProPaywall {
    static func shows(_ moment: ProMoment, isPro: Bool, shownAfterSignUp: Bool) -> Bool {
        false
    }

    static func allows(_ feature: ProFeature, isPro: Bool, debug: Bool) -> Bool {
        true
    }
}

enum ProPurchaseOutcome {
    case bought
    case pending
    case cancelled
    case unverified
    case failed(any Error)
}

enum ProPurchase {
    static func notice(for outcome: ProPurchaseOutcome) -> Notice? {
        nil
    }

    static func closes(after outcome: ProPurchaseOutcome) -> Bool {
        false
    }

    static func restoreNotice(isPro: Bool) -> Notice {
        ""
    }
}

enum ProTrialUnit: Sendable {
    case day, week, month, year
}

enum ProOffer {
    static func trialDays(value: Int, unit: ProTrialUnit) -> Int {
        0
    }

    static func yearSaving(month: Decimal, year: Decimal) -> Int? {
        nil
    }

    static func button(_ product: ProProduct, price: String, trialDays: Int?) -> String {
        ""
    }

    static func fine(_ product: ProProduct, price: String, trialDays: Int?) -> String {
        ""
    }
}
