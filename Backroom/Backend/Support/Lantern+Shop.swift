import Foundation
import StoreKit
import UIKit

extension Lantern {
    struct Offer: Identifiable, Sendable {
        let plan: LanternPlan
        let name: String
        let detail: String
        let price: String
        let amount: Decimal
        let perMonth: String
        let freeDays: Int?
        var id: String { "\(plan)" }
    }
}

@MainActor
final class LanternShop: ObservableObject {
    static let shared = LanternShop()

    @Published private(set) var offers: [Lantern.Offer] = []
    @Published private(set) var group = ""
    @Published private(set) var failed = false
    @Published private(set) var holdsLive = false
    @Published private(set) var changes = 0

    private var products: [LanternPlan: Product] = [:]

    private init() {}

    func offer(_ plan: LanternPlan) -> Lantern.Offer? {
        offers.first { $0.plan == plan }
    }

    func changed() {
        changes += 1
    }

    func load() async {
        do {
            let found = try await Lantern.products()
            var kept: [LanternPlan: Product] = [:]
            var made: [Lantern.Offer] = []
            for product in found {
                guard let plan = Lantern.plans[product.id] else { continue }
                kept[plan] = product
                made.append(await Self.offer(plan, product))
                if let name = product.subscription?.groupDisplayName, !name.isEmpty { group = name }
            }
            products = kept
            offers = LanternPlan.allCases.compactMap { plan in made.first { $0.plan == plan } }
            failed = offers.isEmpty
        } catch {
            failed = offers.isEmpty
        }
        await readHeld()
    }

    func buy(_ plan: LanternPlan) async -> LanternBuy {
        guard let product = products[plan] else { return .failed(URLError(.resourceUnavailable)) }
        let outcome = await Lantern.buying(product)
        await readHeld()
        changed()
        return outcome
    }

    func restore() async -> Notice? {
        do {
            try await Lantern.restore()
        } catch {
            await readHeld()
            changed()
            return Notice.error(error)
        }
        await readHeld()
        changed()
        return LanternAsk.restoreNotice(unlocked: Lantern.allows(.extras))
    }

    func manage() async {
        guard let scene = UIApplication.shared.appKeyWindow?.windowScene else { return }
        do {
            try await AppStore.showManageSubscriptions(in: scene)
        } catch {
            debugLog("lantern manage sheet: \(SafeLog.error(error))")
        }
        changed()
    }

    private func readHeld() async {
        var held: [LanternHeld] = []
        for await result in Transaction.currentEntitlements {
            guard case .verified(let transaction) = result else { continue }
            held.append(LanternHeld(plan: Lantern.plans[transaction.productID], expires: transaction.expirationDate,
                                    revoked: transaction.revocationDate != nil, upgraded: transaction.isUpgraded))
        }
        holdsLive = LanternHolds.live(held, now: Date())
    }

    private static func offer(_ plan: LanternPlan, _ product: Product) async -> Lantern.Offer {
        var days: Int?
        if let terms = product.subscription, let intro = terms.introductoryOffer, intro.price == 0,
           await terms.isEligibleForIntroOffer {
            days = LanternOfferText.freeDays(value: intro.period.value, unit: unit(intro.period.unit))
        }
        return Lantern.Offer(plan: plan, name: product.displayName, detail: product.description,
                             price: product.displayPrice, amount: product.price,
                             perMonth: (product.price / 12).formatted(product.priceFormatStyle), freeDays: days)
    }

    private static func unit(_ unit: Product.SubscriptionPeriod.Unit) -> LanternPeriod {
        switch unit {
        case .day: .day
        case .week: .week
        case .month: .month
        case .year: .year
        @unknown default: .day
        }
    }
}
