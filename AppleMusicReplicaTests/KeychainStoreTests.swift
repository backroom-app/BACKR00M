import XCTest
@testable import Backroom

final class KeychainStoreTests: XCTestCase {
    private let account = "test.leftover.signin"

    override func tearDown() {
        KeychainStore.rawDelete(account: account)
        super.tearDown()
    }

    func testAFreshInstallForgetsASignInLeftInTheKeychain() throws {
        let marker = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        KeychainStore.rawSave("old", account: account)
        KeychainStore.forgetLeftovers([account], unless: marker)
        XCTAssertNil(KeychainStore.rawRead(account: account))
        XCTAssertTrue(FileManager.default.fileExists(atPath: marker.path))

        KeychainStore.rawSave("new", account: account)
        KeychainStore.forgetLeftovers([account], unless: marker)
        XCTAssertEqual(KeychainStore.rawRead(account: account), "new")
        try? FileManager.default.removeItem(at: marker)
    }
}
