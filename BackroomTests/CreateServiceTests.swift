import XCTest
@testable import Backroom

final class SignInLinkServer: URLProtocol {
    static let emails = Locked<[String: String]>([:])
    static let seen = Locked<[String]>([])

    override class func canInit(with request: URLRequest) -> Bool {
        request.url?.host?.hasSuffix("supabase.co") == true
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        let asked = "\(request.httpMethod ?? "GET") \(request.url?.path ?? "")" + (request.url?.query.map { "?" + $0 } ?? "")
        Self.seen.withLock { $0.append(asked) }
        let bearer = (request.value(forHTTPHeaderField: "Authorization") ?? "").replacingOccurrences(of: "Bearer ", with: "")
        let asksForUser = request.url?.path == "/auth/v1/user"
        let email = asksForUser ? Self.emails.current[bearer] : nil
        let status = asksForUser && email == nil ? 401 : 200
        let body = email.map { #"{"email":"\#($0)"}"# } ?? "{}"
        guard let url = request.url,
              let response = HTTPURLResponse(url: url, statusCode: status, httpVersion: nil, headerFields: nil) else { return }
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data(body.utf8))
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}

@MainActor
final class CreateSignInLinkTests: XCTestCase {
    private let prefix = "test.link."
    private lazy var service = CreateService(keychainPrefix: prefix, protocolClasses: [SignInLinkServer.self])
    private let link = URL(string: "backroom://auth-callback#access_token=a&refresh_token=r&expires_in=3600")!
    private let brokenLink = "That sign-in link didn't work. Send a new one."

    override func setUp() {
        super.setUp()
        SignInLinkServer.emails.set(["a": "t@example.com", "b": "someone.else@example.com"])
        SignInLinkServer.seen.set([])
        URLProtocol.registerClass(SignInLinkServer.self)
    }

    override func tearDown() {
        URLProtocol.unregisterClass(SignInLinkServer.self)
        for name in ["session", "email", "linkRequest", "usedLinks", "goodbye"] { KeychainStore.rawDelete(account: prefix + name) }
        KeychainStore.delete(account: prefix + "password")
        super.tearDown()
    }

    private func open(_ address: String) async {
        await service.handleCallback(URL(string: address)!)?.value
    }

    func testUsedSignInLinkIsRefusedTheSecondTime() async {
        service.noteLinkRequested(for: "t@example.com")
        await service.handleCallback(link)?.value
        service.signOut(purge: false)
        service.noteLinkRequested(for: "t@example.com")
        await service.handleCallback(link)?.value
        XCTAssertNil(service.session)
    }

    func testFailedLinkShowsTheAppsOwnSentence() {
        service.noteLinkRequested(for: "t@example.com")
        service.handleCallback(URL(string: "backroom://auth-callback#error=access_denied&error_description=Email+link+is+invalid+or+has+expired")!)
        XCTAssertEqual(service.callbackError?.text, brokenLink)
    }

    func testOldLinkErrorClearsOnSignIn() throws {
        service.noteLinkRequested(for: "t@example.com")
        service.handleCallback(URL(string: "backroom://auth-callback#error=access_denied")!)
        try service.store(tokenResponse: Data(#"{"access_token":"a","refresh_token":"p","expires_in":3600}"#.utf8), email: nil)
        XCTAssertNil(service.callbackError)
    }

    func testUnrequestedSignInLinkIsIgnored() async {
        await service.handleCallback(link)?.value
        XCTAssertNil(service.session)
    }

    func testRequestedLinkCarryingTokensIsRefused() async {
        service.noteLinkRequested(for: "T@Example.com")
        await service.handleCallback(link)?.value
        XCTAssertNil(service.session)
        XCTAssertEqual(service.callbackError?.text, brokenLink)
    }

    func testLinkToAnotherAddressIsIgnored() {
        service.noteLinkRequested(for: "t@example.com")
        service.handleCallback(URL(string: "backroom://other#access_token=a&refresh_token=r")!)
        XCTAssertNil(service.session)
    }

    func testLinkAfterCodeSignInAndSignOutIsIgnored() async throws {
        service.noteLinkRequested(for: "t@example.com")
        try service.store(tokenResponse: Data(#"{"access_token":"a","refresh_token":"p","expires_in":3600}"#.utf8), email: "t@example.com")
        service.signOut(purge: false)
        await open("backroom://auth-callback#access_token=a&refresh_token=r2")
        XCTAssertNil(service.session)
    }

    func testLinkAfterSignOutWithoutSignInIsIgnored() async {
        service.noteLinkRequested(for: "t@example.com")
        service.signOut(purge: false)
        await open("backroom://auth-callback#access_token=a&refresh_token=r3")
        XCTAssertNil(service.session)
    }

    func testOldRequestIsIgnored() async {
        service.noteLinkRequested(for: "t@example.com", at: Date().addingTimeInterval(-2 * 3600))
        await service.handleCallback(link)?.value
        XCTAssertNil(service.session)
    }

    func testLinkForAnotherAccountIsRefused() async {
        service.noteLinkRequested(for: "t@example.com")
        await open("backroom://auth-callback#access_token=b&refresh_token=r4")
        XCTAssertNil(service.session)
        XCTAssertEqual(service.callbackError?.text, brokenLink)
    }

    func testLinkTheServerDoesNotKnowIsRefused() async {
        service.noteLinkRequested(for: "t@example.com")
        await open("backroom://auth-callback#access_token=unknown&refresh_token=r5")
        XCTAssertNil(service.session)
        XCTAssertEqual(service.callbackError?.text, brokenLink)
    }

    func testOneRequestLetsOneLinkThrough() async {
        service.noteLinkRequested(for: "t@example.com")
        await open("backroom://auth-callback#access_token=b&refresh_token=r6")
        await open("backroom://auth-callback#access_token=a&refresh_token=r7")
        XCTAssertNil(service.session)
    }

    private let me = "0f8fad5b-d9cb-469f-a165-70867728950e"

    private func signInWithToken() throws {
        let claims = Data(#"{"sub":"\#(me)","exp":\#(Int(Date().timeIntervalSince1970) + 3600)}"#.utf8).base64EncodedString()
            .replacingOccurrences(of: "=", with: "").replacingOccurrences(of: "+", with: "-").replacingOccurrences(of: "/", with: "_")
        try service.store(tokenResponse: Data(#"{"access_token":"x.\#(claims).y","refresh_token":"p","expires_in":3600}"#.utf8), email: nil)
    }

    func testSignOutClearsListeningAndEndsTheServerSession() async throws {
        try signInWithToken()
        service.signOut(purge: false)
        await service.endServerSessions()
        let seen = SignInLinkServer.seen.current
        XCTAssertTrue(seen.contains("DELETE /rest/v1/listening_now?user_id=eq.\(me)"), "\(seen)")
        XCTAssertTrue(seen.contains("POST /auth/v1/logout?scope=local"), "\(seen)")
        XCTAssertNil(KeychainStore.rawRead(account: prefix + "goodbye"))
    }

    func testSignOutEverywhereEndsEverySession() async throws {
        try signInWithToken()
        service.signOut(purge: false, everywhere: true)
        await service.endServerSessions()
        XCTAssertTrue(SignInLinkServer.seen.current.contains("POST /auth/v1/logout?scope=global"))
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
    private lazy var service = CreateService(keychainPrefix: prefix, protocolClasses: [HeldSignInRenewal.self])

    override func setUp() {
        super.setUp()
        HeldSignInRenewal.held.set([])
        URLProtocol.registerClass(HeldSignInRenewal.self)
    }

    override func tearDown() {
        URLProtocol.unregisterClass(HeldSignInRenewal.self)
        HeldSignInRenewal.arrived.set(nil)
        for name in ["session", "email", "linkRequest", "usedLinks", "goodbye"] { KeychainStore.rawDelete(account: prefix + name) }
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
    private func failure(_ status: Int, _ json: String) -> CreateService.APIError {
        CreateService.APIError.httpFailure(status: status, body: Data(json.utf8))
    }

    func testExpiredCodeSaysSendANewOne() {
        let error = failure(403, #"{"error_code":"otp_expired","msg":"x"}"#)
        XCTAssertEqual(CreateService.friendlyMessage(for: error, action: .signIn), "That code has expired or is wrong. Send a new one.")
    }

    func testShortPasswordSaysSo() {
        let error = failure(422, #"{"error_code":"weak_password","msg":"Password should be at least 6 characters."}"#)
        XCTAssertEqual(CreateService.friendlyMessage(for: error, action: .signUp), "That password is too short. Use at least 6 characters.")
    }

    func testWrongPasswordIsReadFromTheCode() {
        let error = failure(400, #"{"error_code":"invalid_credentials","msg":"x"}"#)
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
