import XCTest
@testable import Backroom

final class LastFMSignatureTests: XCTestCase {
    func testSignatureAppendsTheSecretAfterTheSortedPairs() {
        let params = ["method": "auth.getMobileSession", "api_key": "K", "username": "u", "password": "pw"]
        XCTAssertEqual(LastFMClient.signature(for: params, secret: "SECRET"),
                       "ddcb8a11374497032a627c0b2fbc2575")
    }
}
