import XCTest
@testable import Backroom

/// The two Last.fm regressions the code review found: transport garbage was
/// classified as a permanent rejection (wiping the offline scrobble cache),
/// and form values were encoded with a set that leaves `& = +` as delimiters.
final class LastFMTests: XCTestCase {
    // MARK: - FMResponse classification

    private func error(in body: String) -> LastFMClient.LastFMError? {
        FMResponse(data: Data(body.utf8)).error
    }

    func testHTMLOutagePageIsRetryable() {
        let body = "<html><body><h1>502 Bad Gateway</h1></body></html>"
        guard case .retryable = error(in: body) else {
            return XCTFail("HTML outage page must be retryable, got \(String(describing: error(in: body)))")
        }
    }

    func testEmptyBodyIsRetryable() {
        guard case .retryable = error(in: "") else {
            return XCTFail("Empty body must be retryable")
        }
    }

    func testCaptivePortalIsRetryable() {
        let body = "<!DOCTYPE html><title>Sign in to network</title>"
        guard case .retryable = error(in: body) else {
            return XCTFail("Captive portal HTML must be retryable")
        }
    }

    func testStatusOKHasNoError() {
        let body = #"<?xml version="1.0"?><lfm status="ok"><scrobbles accepted="1" ignored="0"/></lfm>"#
        XCTAssertNil(error(in: body))
    }

    func testGenuineRejectionKeepsDropPath() {
        let body = #"<?xml version="1.0"?><lfm status="failed"><error code="6">Invalid parameters</error></lfm>"#
        if case .rejected(let code, _) = error(in: body) {
            XCTAssertEqual(code, 6)
        } else {
            XCTFail("Real API error 6 must classify as rejected")
        }
    }

    func testServiceOfflineIsRetryable() {
        let body = #"<?xml version="1.0"?><lfm status="failed"><error code="11">Service offline</error></lfm>"#
        guard case .retryable = error(in: body) else {
            return XCTFail("Error 11 must be retryable")
        }
    }

    func testRateLimitIsRetryable() {
        let body = #"<?xml version="1.0"?><lfm status="failed"><error code="29">Rate limit exceeded</error></lfm>"#
        guard case .retryable = error(in: body) else {
            return XCTFail("Error 29 (rate limit) must be retryable so queued plays are kept")
        }
    }

    func testTemporaryErrorIsRetryable() {
        let body = #"<?xml version="1.0"?><lfm status="failed"><error code="16">Temporary error</error></lfm>"#
        guard case .retryable = error(in: body) else {
            return XCTFail("Error 16 must be retryable")
        }
    }

    func testInvalidSession() {
        let body = #"<?xml version="1.0"?><lfm status="failed"><error code="9">Invalid session key</error></lfm>"#
        guard case .invalidSession = error(in: body) else {
            return XCTFail("Error 9 must classify as invalid session")
        }
    }

    // MARK: - Form encoding

    /// application/x-www-form-urlencoded delimiters (& = +) and reserved
    /// chars must be percent-encoded in VALUES; keys stay raw (artist[0]).
    func testFormBodyEncodesDelimitersAndReservedCharacters() {
        let params: [String: String] = [
            "artist": "Earth, Wind & Fire",
            "track": "Love = Love + More",
            "artist[0]": "AC/DC",
        ]
        guard let data = LastFMClient.urlEncodedBody(for: params),
              let body = String(data: data, encoding: .utf8) else {
            return XCTFail("Body must encode")
        }
        // Parse the unordered body back into key → raw-value pairs.
        var decoded: [String: String] = [:]
        for pair in body.split(separator: "&") {
            let parts = pair.split(separator: "=", maxSplits: 1)
            guard parts.count == 2 else { return XCTFail("Malformed pair \(pair)") }
            decoded[String(parts[0])] = String(parts[1])
        }
        XCTAssertEqual(decoded["artist"], "Earth%2C%20Wind%20%26%20Fire")
        XCTAssertEqual(decoded["track"], "Love%20%3D%20Love%20%2B%20More")
        XCTAssertEqual(decoded["artist[0]"], "AC%2FDC")
        XCTAssertEqual(decoded.count, 3, "Delimiters inside values must not split parameters")
    }
}

@MainActor
final class CreateSessionStorageTests: XCTestCase {
    private let service = CreateService(keychainPrefix: "test.create.")

    override func tearDown() {
        KeychainStore.rawDelete(account: "test.create.session")
        KeychainStore.rawDelete(account: "test.create.email")
        KeychainStore.delete(account: "test.create.password")
        KeychainStore.delete(account: "test.create.migrate")
        super.tearDown()
    }

    func testSignInSessionIsKeptInKeychain() throws {
        let json = Data(#"{"access_token":"a","refresh_token":"r","expires_in":3600,"user":{"email":"t@example.com"}}"#.utf8)
        try service.store(tokenResponse: json, email: nil)
        XCTAssertNotNil(KeychainStore.rawRead(account: "test.create.session"))
    }

    func testEmailIsKeptInKeychain() {
        service.remember(email: "t@example.com", password: "p")
        XCTAssertEqual(KeychainStore.rawRead(account: "test.create.email"), "t@example.com")
    }

    func testFileValueMovesIntoKeychainOnce() {
        KeychainStore.save("kept", account: "test.create.migrate")
        KeychainStore.moveFileValueToKeychain(account: "test.create.migrate")
        XCTAssertEqual(KeychainStore.rawRead(account: "test.create.migrate"), "kept")
    }
}

@MainActor
final class CreateFriendlyMessageTests: XCTestCase {
    private func failure(_ status: Int, _ json: String) -> CreateService.APIError {
        CreateService.APIError.httpFailure(status: status, body: Data(json.utf8))
    }

    func testWrongPasswordGetsPlainMessage() {
        let error = failure(400, #"{"error_code":"invalid_credentials","msg":"Invalid login credentials"}"#)
        XCTAssertEqual(CreateService.friendlyMessage(for: error, action: .signIn), "Wrong email or password.")
    }

    func testServerFailureNeverShowsServerText() {
        let error = failure(500, #"{"message":"relation \"tracks\" does not exist"}"#)
        XCTAssertEqual(CreateService.friendlyMessage(for: error, action: .signIn), "The server couldn't sign you in (error 500).")
    }

    func testRateLimitGetsWaitMessage() {
        let error = failure(429, #"{"msg":"rate limit"}"#)
        XCTAssertEqual(CreateService.friendlyMessage(for: error, action: .signUp), "Too many attempts. Wait a few minutes, then send it again.")
    }

    func testNetworkFailureGetsGenericMessage() {
        XCTAssertEqual(CreateService.friendlyMessage(for: URLError(.notConnectedToInternet), action: .signIn),
                       "Couldn't reach Backroom. Check your connection, then send it again.")
    }

    func testResetFailureSaysEmailNotSent() {
        let error = failure(400, #"{"msg":"bad email"}"#)
        XCTAssertEqual(CreateService.friendlyMessage(for: error, action: .reset), "The server couldn't send the email (error 400).")
    }

    func testAppWrittenMessageWithoutStatusPassesThrough() {
        let error = CreateService.APIError(message: "Check your email to confirm the account, then sign in.")
        XCTAssertEqual(CreateService.friendlyMessage(for: error, action: .signUp), "Check your email to confirm the account, then sign in.")
    }
}

@MainActor
final class CreateAudioTypeTests: XCTestCase {
    func testAIFFAndAACUploadsAreAccepted() {
        XCTAssertEqual(CreateService.mimeByExtension["aiff"], "audio/aiff")
        XCTAssertEqual(CreateService.mimeByExtension["aif"], "audio/aiff")
        XCTAssertEqual(CreateService.mimeByExtension["aac"], "audio/aac")
    }
}
