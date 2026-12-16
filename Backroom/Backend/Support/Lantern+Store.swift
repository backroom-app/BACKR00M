import Foundation
import StoreKit

extension Lantern {
    static let plans: [String: LanternPlan] = [
        "backroom.lantern.month": .month,
        "backroom.lantern.year": .year,
        "backroom.lantern.keep": .keep,
    ]

    static var productIDs: Set<String> { Set(plans.keys) }

    private static let nextLaunchOnly = Set(400..<500).subtracting([401, 403, 408, 409, 429])

    @MainActor private static var listener: Task<Void, Never>?
    @MainActor private static var waiting: Set<UInt64> = []
    @MainActor private(set) static var claimsSent = 0
    @MainActor private(set) static var claimsOpen = 0

    @MainActor
    static var claimsWaiting: Bool {
        !waiting.isEmpty
    }

    static func products() async throws -> [Product] {
        try await Product.products(for: productIDs)
    }

    @MainActor
    @discardableResult
    static func buy(_ product: Product) async throws -> Bool {
        switch await buying(product) {
        case .bought: return true
        case .failed(let error): throw error
        case .boughtAwaitingPass, .waiting, .cancelled, .unconfirmed: return false
        }
    }

    @MainActor
    static func buying(_ product: Product) async -> LanternBuy {
        guard productIDs.contains(product.id), let user = CreateService.shared.socialUserID,
              let account = UUID(uuidString: user) else { return .failed(CreateService.APIError.signInFirst) }
        do {
            switch try await product.purchase(options: [.appAccountToken(account)]) {
            case .success(let result):
                guard case .verified = result else { return .unconfirmed }
                return await claim(result, asked: true) ? .bought : .boughtAwaitingPass
            case .pending:
                return .waiting
            case .userCancelled:
                return .cancelled
            @unknown default:
                return .cancelled
            }
        } catch {
            return .failed(error)
        }
    }

    @MainActor
    static func restore() async throws {
        endQuiet()
        var given = false
        do {
            try await AppStore.sync()
            for await result in Transaction.currentEntitlements {
                given = await claim(result, asked: true) || given
            }
        } catch {
            await refresh(force: true)
            throw error
        }
        if !given { await refresh(force: true) }
    }

    @MainActor
    static func listen() {
        guard listener == nil else { return }
        listener = Task {
            for await result in Transaction.updates {
                await claim(result)
            }
        }
    }

    @MainActor
    static func claimWaiting() async {
        let ids = waiting
        waiting = []
        for await result in Transaction.unfinished {
            if case .verified(let transaction) = result, ids.contains(transaction.id) {
                await claim(result)
            }
        }
    }

    @MainActor
    @discardableResult
    private static func claim(_ result: VerificationResult<Transaction>, asked: Bool = false) async -> Bool {
        guard case .verified(let transaction) = result, productIDs.contains(transaction.productID) else { return false }
        guard let user = CreateService.shared.socialUserID, let device = device() else {
            waiting.insert(transaction.id)
            return false
        }
        waiting.remove(transaction.id)
        guard asked || !refusedLately(transaction.originalID, for: user) else { return false }
        endQuiet()
        let ask = Ask()
        claimsSent += 1
        claimsOpen += 1
        defer { claimsOpen -= 1 }
        do {
            let reply = try await CreateService.shared.lanternClaim(jws: result.jwsRepresentation, device: device, nonce: ask.nonce)
            keep(reply, for: user, asked: ask)
            await transaction.finish()
            await Plan.shared.refresh()
            return reply != nil
        } catch let refusal as CreateService.APIError where refusal.status == 409 {
            await transaction.finish()
            return false
        } catch let refusal as CreateService.APIError where refusal.status == 403 {
            remember(refused: transaction.originalID, for: user)
            return false
        } catch let refusal as CreateService.APIError where refusal.status.map(nextLaunchOnly.contains) ?? false {
            return false
        } catch {
            waiting.insert(transaction.id)
            return false
        }
    }
}
