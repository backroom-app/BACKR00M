import Foundation
import StoreKit

extension Lantern {
    static let productIDs: Set<String> = ["backroom.lantern.month", "backroom.lantern.year", "backroom.lantern.keep"]

    private static let finalRefusals: Set<Int> = [400, 403, 409]

    @MainActor private static var listener: Task<Void, Never>?

    static func products() async throws -> [Product] {
        try await Product.products(for: productIDs)
    }

    @MainActor
    @discardableResult
    static func buy(_ product: Product) async throws -> Bool {
        guard productIDs.contains(product.id), let user = CreateService.shared.socialUserID,
              let account = UUID(uuidString: user) else { throw CreateService.APIError.signInFirst }
        switch try await product.purchase(options: [.appAccountToken(account)]) {
        case .success(let result):
            return await claim(result)
        case .pending, .userCancelled:
            return false
        @unknown default:
            return false
        }
    }

    @MainActor
    static func restore() async throws {
        try await AppStore.sync()
        for await result in Transaction.currentEntitlements {
            await claim(result)
        }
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
    @discardableResult
    private static func claim(_ result: VerificationResult<Transaction>) async -> Bool {
        guard case .verified(let transaction) = result, productIDs.contains(transaction.productID),
              let user = CreateService.shared.socialUserID, let device = device() else { return false }
        do {
            let reply = try await CreateService.shared.lanternClaim(jws: result.jwsRepresentation, device: device)
            keep(reply, for: user)
            await transaction.finish()
            return reply != nil
        } catch let refused as CreateService.APIError where refused.status.map(finalRefusals.contains) ?? false {
            await transaction.finish()
            return false
        } catch {
            return false
        }
    }
}
