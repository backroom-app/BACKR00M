import XCTest
@testable import Backroom

@MainActor
final class CreateSignInLinkTests: XCTestCase {
    private let prefix = "test.link."
    private lazy var service = CreateService(keychainPrefix: prefix)
    private let link = URL(string: "backroom://auth-callback#access_token=a&refresh_token=r&expires_in=3600")!

    override func tearDown() {
        for name in ["session", "email", "linkRequest", "usedLinks"] { KeychainStore.rawDelete(account: prefix + name) }
        KeychainStore.delete(account: prefix + "password")
        super.tearDown()
    }

    func testUsedSignInLinkIsRefusedTheSecondTime() {
        service.noteLinkRequested(for: "t@example.com")
        service.handleCallback(link)
        service.signOut(purge: false)
        service.noteLinkRequested(for: "t@example.com")
        service.handleCallback(link)
        XCTAssertNil(service.session)
    }

    func testFailedLinkShowsTheAppsOwnSentence() {
        service.noteLinkRequested(for: "t@example.com")
        service.handleCallback(URL(string: "backroom://auth-callback#error=access_denied&error_description=Email+link+is+invalid+or+has+expired")!)
        XCTAssertEqual(service.callbackError, "That sign-in link didn't work. Send a new one.")
    }

    func testOldLinkErrorClearsOnSignIn() throws {
        service.noteLinkRequested(for: "t@example.com")
        service.handleCallback(URL(string: "backroom://auth-callback#error=access_denied")!)
        try service.store(tokenResponse: Data(#"{"access_token":"a","refresh_token":"p","expires_in":3600}"#.utf8), email: nil)
        XCTAssertNil(service.callbackError)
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

final class HeldSignInRenewal: URLProtocol {
    static let marker = "renew-under-test"
    static let held = Locked<[HeldSignInRenewal]>([])
    static let arrived = Locked<XCTestExpectation?>(nil)

    override class func canInit(with request: URLRequest) -> Bool {
        request.url?.host?.hasSuffix("supabase.co") == true
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        guard Self.bodyText(of: request).contains(Self.marker) else {
            answer(status: 200, body: "[]")
            return
        }
        Self.held.withLock { $0.append(self) }
        Self.arrived.current?.fulfill()
    }

    override func stopLoading() {}

    func answer(status: Int, body: String) {
        guard let url = request.url,
              let response = HTTPURLResponse(url: url, statusCode: status, httpVersion: nil, headerFields: nil) else { return }
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data(body.utf8))
        client?.urlProtocolDidFinishLoading(self)
    }

    private static func bodyText(of request: URLRequest) -> String {
        if let body = request.httpBody { return String(decoding: body, as: UTF8.self) }
        guard let stream = request.httpBodyStream else { return "" }
        stream.open()
        defer { stream.close() }
        var data = Data()
        var buffer = [UInt8](repeating: 0, count: 4096)
        while stream.hasBytesAvailable {
            let count = stream.read(&buffer, maxLength: buffer.count)
            guard count > 0 else { break }
            data.append(buffer, count: count)
        }
        return String(decoding: data, as: UTF8.self)
    }
}

@MainActor
final class CreateSignInRenewalTests: XCTestCase {
    private let prefix = "test.renew."
    private lazy var service = CreateService(keychainPrefix: prefix)

    override func setUp() {
        super.setUp()
        HeldSignInRenewal.held.set([])
        URLProtocol.registerClass(HeldSignInRenewal.self)
    }

    override func tearDown() {
        URLProtocol.unregisterClass(HeldSignInRenewal.self)
        HeldSignInRenewal.arrived.set(nil)
        for name in ["session", "email", "linkRequest"] { KeychainStore.rawDelete(account: prefix + name) }
        KeychainStore.delete(account: prefix + "password")
        super.tearDown()
    }

    private func token(_ refresh: String, expiresIn: Int) -> Data {
        Data(#"{"access_token":"a-\#(refresh)","refresh_token":"\#(refresh)","expires_in":\#(expiresIn)}"#.utf8)
    }

    private func startRenewal() async throws -> Task<Void, Never> {
        try service.store(tokenResponse: token(HeldSignInRenewal.marker, expiresIn: 0), email: nil)
        let arrived = expectation(description: "renewal sent")
        HeldSignInRenewal.arrived.set(arrived)
        let service = service
        let task = Task { @MainActor in _ = try? await service.drops() }
        await fulfillment(of: [arrived], timeout: 10)
        return task
    }

    private func answerRenewal() {
        let body = #"{"access_token":"late","refresh_token":"late","expires_in":3600}"#
        HeldSignInRenewal.held.current.forEach { $0.answer(status: 200, body: body) }
    }

    func testSignOutDuringRenewalStaysSignedOut() async throws {
        let task = try await startRenewal()
        service.signOut(purge: false)
        answerRenewal()
        await task.value
        XCTAssertNil(service.session)
        XCTAssertNil(KeychainStore.rawRead(account: prefix + "session"))
    }

    func testSignInDuringRenewalKeepsTheNewAccount() async throws {
        let task = try await startRenewal()
        try service.store(tokenResponse: token("newer", expiresIn: 3600), email: nil)
        answerRenewal()
        await task.value
        XCTAssertEqual(service.session?.refreshToken, "newer")
    }
}

final class CreateFailureTextTests: XCTestCase {
    func testFullStorageSaysSo() {
        let error = CreateService.APIError.httpFailure(status: 413, serverText: "storage quota reached (5 GB)")
        XCTAssertEqual(error.message, "Your Create storage is full. Delete some uploads to make room.")
    }

    func testTooBigFileSaysSo() {
        let error = CreateService.APIError.httpFailure(status: 413, serverText: "file too large (500 MB max)")
        XCTAssertEqual(error.message, "This file is too big to upload.")
    }

    func testOtherFailuresReadPlainly() {
        let error = CreateService.APIError.httpFailure(status: 500, serverText: "could not start upload")
        XCTAssertEqual(error.message, "Something went wrong. Try again.")
    }
}

@MainActor
final class CreateAuthMessageTests: XCTestCase {
    func testExpiredCodeSaysSendANewOne() {
        let error = CreateService.APIError(message: "x", status: 403, code: "otp_expired")
        XCTAssertEqual(CreateService.friendlyMessage(for: error, action: .signIn), "That code has expired or is wrong. Send a new one.")
    }

    func testShortPasswordSaysSo() {
        let error = CreateService.APIError(message: "x", status: 422, code: "weak_password")
        XCTAssertEqual(CreateService.friendlyMessage(for: error, action: .signUp), "That password is too short. Use at least 6 characters.")
    }

    func testWrongPasswordIsReadFromTheCode() {
        let error = CreateService.APIError(message: "x", status: 400, code: "invalid_credentials")
        XCTAssertEqual(CreateService.friendlyMessage(for: error, action: .signIn), "Wrong email or password.")
    }
}

final class CreateReportTests: XCTestCase {
    func testLongReportFitsTheServerLimit() {
        let family = "\u{1F468}\u{200D}\u{1F469}\u{200D}\u{1F467}"
        let cut = CreateService.reportReason(String(repeating: family, count: 300))
        XCTAssertLessThanOrEqual(cut.unicodeScalars.count, 1000)
        XCTAssertFalse(cut.isEmpty)
    }

    func testShortReportIsKept() {
        XCTAssertEqual(CreateService.reportReason("Not mine"), "Not mine")
    }
}
