import Foundation
import Testing
@testable import BackroomCore

struct PushRulesTests {
    @Test func tokenIsLowercaseHex() {
        #expect(PushRules.hex([0x00, 0x0f, 0xab, 0xff]) == "000fabff", "APNs token bytes become two lowercase hex digits each, zeros kept")
        #expect(PushRules.hex([]) == "", "no bytes, no token")
    }

    @Test func recapPushOpensTheRecap() {
        #expect(PushRules.opensRecap(["kind": "recap"]), "kind=recap at the top opens the weekly recap")
        #expect(PushRules.opensRecap(["data": ["kind": "recap"]]), "kind=recap inside data opens it too")
        #expect(!PushRules.opensRecap(["kind": "reaction"]), "another kind does not open the recap")
        #expect(!PushRules.opensRecap(["aps": ["alert": "hi"]]), "a push with no kind does not open the recap")
        #expect(!PushRules.opensRecap(["kind": 3]), "a kind that is not text does not open the recap")
    }

    @Test func sandboxOutsideTheAppStore() {
        #expect(PushRules.sandbox(debug: true, receiptName: nil), "Debug builds register with the sandbox")
        #expect(PushRules.sandbox(debug: false, receiptName: "sandboxReceipt"), "TestFlight registers with the sandbox")
        #expect(!PushRules.sandbox(debug: false, receiptName: "receipt"), "App Store builds register with production")
        #expect(!PushRules.sandbox(debug: false, receiptName: nil), "a Release build with no receipt counts as production")
    }
}
