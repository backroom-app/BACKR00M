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
        serverPass || held.contains { live($0, now: now) }
    }

    private static func live(_ holding: ProHolding, now: Date) -> Bool {
        guard let product = ProProduct(rawValue: holding.productID), !holding.revoked, !holding.upgraded else { return false }
        guard product.renews else { return true }
        guard let expires = holding.expires else { return false }
        return expires > now
    }
}

enum ProMoment: Equatable, Sendable {
    case signedUp
    case settings
    case feature(ProFeature)
}

enum ProPaywall {
    static func shows(_ moment: ProMoment, isPro: Bool, shownAfterSignUp: Bool) -> Bool {
        switch moment {
        case .signedUp: !isPro && !shownAfterSignUp
        case .settings: true
        case .feature: !isPro
        }
    }

    static func allows(_ feature: ProFeature, isPro: Bool, debug: Bool) -> Bool {
        debug || isPro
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
        switch outcome {
        case .bought, .cancelled: nil
        case .pending: "Waiting for approval. Pro turns on once the purchase goes through."
        case .unverified: "The App Store couldn't confirm this purchase."
        case .failed(let error): Notice.error(error)
        }
    }

    static func closes(after outcome: ProPurchaseOutcome) -> Bool {
        if case .bought = outcome { return true }
        return false
    }

    static func restoreNotice(isPro: Bool) -> Notice {
        isPro ? "Pro is on." : "No Pro purchases to restore."
    }
}

enum ProTrialUnit: Sendable {
    case day, week, month, year
}

enum ProOffer {
    static func trialDays(value: Int, unit: ProTrialUnit) -> Int {
        switch unit {
        case .day: value
        case .week: value * 7
        case .month: value * 30
        case .year: value * 365
        }
    }

    static func yearSaving(month: Decimal, year: Decimal) -> Int? {
        let twelve = month * 12
        guard twelve > 0, year < twelve else { return nil }
        let share = NSDecimalNumber(decimal: 1 - year / twelve).doubleValue
        let percent = Int((share * 100).rounded())
        return percent > 0 ? percent : nil
    }

    static func button(_ product: ProProduct, price: String, trialDays: Int?) -> String {
        guard product.renews else { return "Buy Lifetime · \(price)" }
        if let days = trial(trialDays) { return "Try Free for \(days) Days" }
        return "Subscribe · \(price)"
    }

    static func fine(_ product: ProProduct, price: String, trialDays: Int?) -> String {
        let period = product == .year ? "a year" : "a month"
        switch (product.renews, trial(trialDays)) {
        case (false, _): return "One payment through the App Store. No subscription."
        case (true, let days?): return "Free for \(days) days, then \(price) \(period). Renews until you cancel in Settings."
        case (true, nil): return "\(price) \(period). Renews until you cancel in Settings."
        }
    }

    private static func trial(_ days: Int?) -> Int? {
        guard let days, days > 0 else { return nil }
        return days
    }
}
