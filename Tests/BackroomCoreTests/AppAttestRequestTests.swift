import Foundation
import Testing
@testable import BackroomCore

struct AppAttestRequestTests {
    let challenge = String(repeating: "c", count: 43)

    @Test func theClientDataMatchesTheServer() {
        let body = Data(#"{"track_id":"t1"}"#.utf8)
        let data = AppAttestRequest.assertClientData(purpose: "sign-play", challenge: challenge, body: body)
        #expect(String(decoding: data, as: UTF8.self) == "backroom-app-attest-v1\nassert\nsign-play\n\(challenge)\n"
                + "102626a2c6345f47dd65bbae426a0741b3f40cc7189f2f04b2876f47cba11b12")
        #expect(AppAttestRequest.clientDataHash(data).hex == "9f6410621d945dd7830b41a4e960a3962046b1654ee33ca7a04e17f9faeb5797",
                "the same hash the Deno gate computes for this request")
        #expect(AppAttestRequest.clientDataHash(AppAttestRequest.attestClientData(challenge: challenge)).hex
                == "b3ea4163abaaa59382cf3544e69309ef8e6171523284de44342b38b70cae295f")
    }

    @Test func anotherBodyOrFunctionSignsSomethingElse() {
        let one = AppAttestRequest.assertClientData(purpose: "sign-play", challenge: challenge, body: Data("{}".utf8))
        #expect(one != AppAttestRequest.assertClientData(purpose: "sign-upload", challenge: challenge, body: Data("{}".utf8)))
        #expect(one != AppAttestRequest.assertClientData(purpose: "sign-play", challenge: challenge, body: Data("{ }".utf8)))
    }

    @Test func onlyTheListedFunctionsAreSigned() {
        let gated: Set<String> = ["sign-upload", "sign-play"]
        #expect(AppAttestRequest.purpose(forPath: "functions/v1/sign-upload", gated: gated) == "sign-upload")
        #expect(AppAttestRequest.purpose(forPath: "functions/v1/delete-account", gated: gated) == nil)
        #expect(AppAttestRequest.purpose(forPath: "rest/v1/rpc/sign-play", gated: gated) == nil, "only Edge Functions")
        #expect(AppAttestRequest.purpose(forPath: "functions/v1/sign-play/x", gated: gated) == nil)
    }

    @Test func theServerSaysWhatToDoNext() {
        let register = Data(#"{"error":"x","attest":"register"}"#.utf8)
        #expect(AppAttestRequest.answer(status: 403, body: register) == .register)
        #expect(AppAttestRequest.answer(status: 503, body: Data(#"{"attest":"retry"}"#.utf8)) == .retry)
        #expect(AppAttestRequest.answer(status: 403, body: Data(#"{"error":"not your purchase"}"#.utf8)) == nil,
                "a 403 that is not about the app check is left to the caller")
        #expect(AppAttestRequest.answer(status: 400, body: register) == nil)
    }

    @Test func challengesAreKeptOnlyWhileTheServerStillTakesThem() {
        let now = Date(timeIntervalSince1970: 1_000_000)
        let body = Data(#"{"challenges":["\#(challenge)","short","\#(challenge)"],"expires_in":600}"#.utf8)
        let pool = AppAttestRequest.challenges(from: body, at: now)
        #expect(pool.count == 2, "a malformed challenge is dropped")
        #expect(pool.first?.until == now.addingTimeInterval(540), "used a minute before the server forgets it")
        #expect(AppAttestRequest.usable(pool, at: now.addingTimeInterval(539)).count == 2)
        #expect(AppAttestRequest.usable(pool, at: now.addingTimeInterval(540)).isEmpty)
        let long = Data(#"{"challenges":["\#(challenge)"],"expires_in":86400}"#.utf8)
        #expect(AppAttestRequest.challenges(from: long, at: now).first?.until == now.addingTimeInterval(540),
                "never trusts a longer life than the server keeps")
    }

    @Test func aFailedCheckWaitsTenMinutesBeforeAskingAgain() {
        let failed = Date(timeIntervalSince1970: 5000)
        #expect(AppAttestRequest.mayAsk(lastFailure: nil, now: failed))
        #expect(!AppAttestRequest.mayAsk(lastFailure: failed, now: failed.addingTimeInterval(599)),
                "a server without App Attest yet costs one request every ten minutes, not one per song")
        #expect(AppAttestRequest.mayAsk(lastFailure: failed, now: failed.addingTimeInterval(600)))
        #expect(AppAttestRequest.mayAsk(lastFailure: failed, now: failed.addingTimeInterval(-1)), "a clock set back does not lock it out")
    }
}
