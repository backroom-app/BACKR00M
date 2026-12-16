import Combine
import Foundation
import StoreKit

extension Lantern {
    @MainActor
    final class Plan: ObservableObject {
        static let shared = Plan()

        @Published private(set) var state = PlanState.unknown

        private static let levels: [String: PlanState.Level] = [
            "backroom.lantern.month": .dated, "backroom.lantern.year": .dated, "backroom.lantern.keep": .lasting,
        ]
        private var heard: (user: String, state: PlanState)?
        private var asking: Task<PlanState, Never>?

        private init() {}

        var active: Bool {
            state.active(at: Date())
        }

        @discardableResult
        func refresh() async -> PlanState {
            if let asking { return await asking.value }
            let task = Task { await ask() }
            asking = task
            let answer = await task.value
            asking = nil
            return answer
        }

        private func ask() async -> PlanState {
            let held = await Self.held()
            let user = CreateService.shared.socialUserID
            if let user, let body = try? await CreateService.shared.planStatus(),
               let answer = PlanState.fromServer(body, at: Date()) {
                heard = (user, answer)
            }
            let server = heard.flatMap { $0.user == user ? $0.state : nil }
            let next = PlanState.resolve(server: server, held: held, now: Date())
            if next != state { state = next }
            return next
        }

        private static func held() async -> [PlanState.Held] {
            var out: [PlanState.Held] = []
            for await result in Transaction.currentEntitlements {
                guard case .verified(let transaction) = result, let level = levels[transaction.productID] else { continue }
                out.append(PlanState.Held(level: level, since: transaction.purchaseDate,
                                          ends: transaction.expirationDate, refunded: transaction.revocationDate != nil))
            }
            return out
        }
    }
}
