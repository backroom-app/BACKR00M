import Foundation

enum LanternPlan: CaseIterable, Sendable {
    case month
    case year
    case keep

    var renews: Bool { self != .keep }
}

enum UnlockFeature: CaseIterable, Sendable {
    case cleanSongs
}

struct LanternHeld: Equatable, Sendable {
    let plan: LanternPlan?
    let expires: Date?
    let revoked: Bool
    let upgraded: Bool
}

enum LanternHolds {
    static func live(_ held: [LanternHeld], now: Date) -> Bool {
        held.contains { live($0, now: now) }
    }

    private static func live(_ holding: LanternHeld, now: Date) -> Bool {
        guard let plan = holding.plan, !holding.revoked, !holding.upgraded else { return false }
        guard plan.renews else { return true }
        guard let expires = holding.expires else { return false }
        return expires > now
    }
}

enum UnlockMoment: Equatable, Sendable {
    case signedUp
    case settings
    case feature(UnlockFeature)
}

enum LanternBuy {
    case bought
    case boughtAwaitingPass
    case waiting
    case cancelled
    case unconfirmed
    case failed(any Error)
}

enum LanternAsk {
    static func shows(_ moment: UnlockMoment, unlocked: Bool, askedAfterSignUp: Bool) -> Bool {
        switch moment {
        case .signedUp: !unlocked && !askedAfterSignUp
        case .settings: true
        case .feature: !unlocked
        }
    }

    static func allows(debug: Bool, unlocked: () -> Bool) -> Bool {
        debug || unlocked()
    }

    static func notice(for outcome: LanternBuy) -> Notice? {
        switch outcome {
        case .bought, .cancelled: nil
        case .boughtAwaitingPass: "Thanks! Backroom unlocks as soon as it reaches its server."
        case .waiting: "Waiting for approval. Backroom unlocks once the App Store approves it."
        case .unconfirmed: "The App Store couldn't confirm this payment."
        case .failed(let error): Notice.error(error)
        }
    }

    static func closes(after outcome: LanternBuy) -> Bool {
        switch outcome {
        case .bought, .boughtAwaitingPass: true
        case .waiting, .cancelled, .unconfirmed, .failed: false
        }
    }

    static func restoreNotice(unlocked: Bool) -> Notice {
        unlocked ? "Everything is unlocked again." : "Nothing to restore."
    }
}

enum LanternPeriod: Sendable {
    case day, week, month, year
}

enum LanternOfferText {
    static func freeDays(value: Int, unit: LanternPeriod) -> Int {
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

    static func button(_ plan: LanternPlan, price: String, freeDays: Int?) -> String {
        guard plan.renews else { return "Buy Lifetime · \(price)" }
        if let days = free(freeDays) { return "Try Free for \(days) Days" }
        return "Subscribe · \(price)"
    }

    static func fine(_ plan: LanternPlan, price: String, freeDays: Int?) -> String {
        let period = plan == .year ? "a year" : "a month"
        switch (plan.renews, free(freeDays)) {
        case (false, _): return "One payment through the App Store. No subscription."
        case (true, let days?): return "Free for \(days) days, then \(price) \(period). Renews until you cancel in Settings."
        case (true, nil): return "\(price) \(period). Renews until you cancel in Settings."
        }
    }

    private static func free(_ days: Int?) -> Int? {
        guard let days, days > 0 else { return nil }
        return days
    }
}
