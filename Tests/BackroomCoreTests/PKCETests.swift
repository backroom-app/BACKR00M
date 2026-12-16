import Foundation
import Testing
@testable import BackroomCore

struct PKCETests {
    @Test func theChallengeIsTheVerifiersSHA256InURLSafeBase64() {
        #expect(PKCE.challenge(for: "dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk") == "E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM",
                "RFC 7636 appendix B")
    }

    @Test func theVerifierIsURLSafeAndLongEnough() {
        let bytes: [UInt8] = [116, 24, 223, 180, 151, 153, 224, 37, 79, 250, 96, 125, 216, 173, 187, 186,
                              22, 212, 37, 77, 105, 214, 191, 240, 91, 88, 5, 88, 83, 132, 141, 121]
        #expect(PKCE.verifier(from: bytes) == "dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk", "RFC 7636 appendix B")
        let long = PKCE.verifier(from: Array(repeating: 255, count: 32))
        #expect((43...128).contains(long.count))
        #expect(!long.contains("+") && !long.contains("/") && !long.contains("="))
    }
}
