import Foundation
import Testing
@testable import BackroomCore

struct PlanStateTests {
    let now = Date(timeIntervalSince1970: 1_800_000_000)

    @Test func theServerAnswerIsRead() {
        let body = Data(#"[{"level":"dated","until":"2027-01-15T10:00:00.123456+00:00","sandbox":false}]"#.utf8)
        let state = PlanState.fromServer(body, at: now)
        #expect(state?.level == .dated)
        #expect(state?.until == Date(timeIntervalSince1970: 1_800_007_200))
        #expect(state?.source == .server && state?.checked == now)
        #expect(PlanState.fromServer(Data(#"[{"level":"lasting","until":null,"sandbox":false}]"#.utf8), at: now)?.active(at: now) == true)
        #expect(PlanState.fromServer(Data(#"[{"level":"none","until":null,"sandbox":false}]"#.utf8), at: now)?.active(at: now) == false)
        #expect(PlanState.fromServer(Data(#"[{"level":"dated","until":null}]"#.utf8), at: now) == nil, "a dated plan with no end is not believed")
        #expect(PlanState.fromServer(Data(#"[{"level":"gold"}]"#.utf8), at: now) == nil)
    }

    @Test func anEndedPlanIsNotActive() {
        let ended = PlanState(level: .dated, until: now.addingTimeInterval(-1), sandbox: false, source: .server, checked: now)
        #expect(!ended.active(at: now))
        #expect(ended.active(at: now.addingTimeInterval(-2)))
    }

    func held(_ level: PlanState.Level, _ since: TimeInterval, ends: TimeInterval? = nil, refunded: Bool = false) -> PlanState.Held {
        PlanState.Held(level: level, since: now.addingTimeInterval(since), ends: ends.map { now.addingTimeInterval($0) }, refunded: refunded)
    }

    @Test func theServerWinsOverStoreKitOnceHeard() {
        let none = PlanState(level: .none, until: nil, sandbox: false, source: .server, checked: now.addingTimeInterval(-60))
        #expect(PlanState.resolve(server: none, held: [held(.dated, -86400, ends: 86400)], now: now) == none,
                "something the server already saw and turned down (refund, another account) stays off")
        let resolved = PlanState.resolve(server: none, held: [held(.dated, -10, ends: 86400)], now: now)
        #expect(resolved.active(at: now) && resolved.source == .storeKit, "bought since the last answer counts until the server answers")
        let on = PlanState(level: .dated, until: now.addingTimeInterval(500), sandbox: false, source: .server, checked: now)
        #expect(PlanState.resolve(server: on, held: [], now: now) == on)
    }

    @Test func storeKitFillsInBeforeTheServerAnswers() {
        #expect(PlanState.resolve(server: nil, held: [], now: now) == .unknown)
        #expect(PlanState.resolve(server: nil, held: [held(.lasting, -5)], now: now).level == .lasting)
        #expect(!PlanState.resolve(server: nil, held: [held(.dated, -9e6, ends: -5)], now: now).active(at: now),
                "an ended plan in StoreKit is not active")
        #expect(!PlanState.resolve(server: nil, held: [held(.lasting, -5, refunded: true)], now: now).active(at: now),
                "a refunded one is not active")
        #expect(PlanState.resolve(server: nil, held: [held(.none, -5, ends: 500)], now: now) == .unknown)
        #expect(PlanState.resolve(server: .unknown, held: [held(.lasting, -5)], now: now).level == .lasting,
                "a state that never came from the server is not a server answer")
    }
}
