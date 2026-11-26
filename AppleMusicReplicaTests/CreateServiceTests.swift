import XCTest
@testable import Backroom

@MainActor
final class CreateSignInLinkTests: XCTestCase {
    private let prefix = "test.link."
    private lazy var service = CreateService(keychainPrefix: prefix)
    private let link = URL(string: "backroom://auth-callback#access_token=a&refresh_token=r&expires_in=3600")!

    override func tearDown() {
        for name in ["session", "email", "linkRequest"] { KeychainStore.rawDelete(account: prefix + name) }
        KeychainStore.delete(account: prefix + "password")
        super.tearDown()
    }

    func testUnrequestedSignInLinkIsIgnored() {
        service.handleCallback(link)
        XCTAssertNil(service.session)
    }

    func testRequestedSignInLinkSignsIn() {
        service.noteLinkRequested(for: "t@example.com")
        service.handleCallback(link)
        XCTAssertEqual(service.session?.refreshToken, "r")
    }

    func testLinkToAnotherAddressIsIgnored() {
        service.noteLinkRequested(for: "t@example.com")
        service.handleCallback(URL(string: "backroom://other#access_token=a&refresh_token=r")!)
        XCTAssertNil(service.session)
    }
}
