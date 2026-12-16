import Foundation
import Testing
@testable import BackroomCore

struct SafeLogTests {
    enum PlayFailure: Error { case missing(title: String, path: String) }

    @Test func errorsLogOnlyDomainAndCode() {
        let signed = "https://audio.example.r2.dev/private/upload.m4a?X-Amz-Signature=0a1b2c3d"
        let urlError = URLError(.timedOut, userInfo: [
            "NSErrorFailingURLStringKey": signed,
            NSURLErrorFailingURLErrorKey: URL(string: signed)!,
        ])
        #expect(String(describing: urlError).contains("X-Amz-Signature"),
                "the old log text carries the signed address, so it must stay out of public logs")
        #expect(SafeLog.error(urlError) == "NSURLErrorDomain -1001",
                "a network error shows only its domain and code, got \(SafeLog.error(urlError))")
        #expect(!SafeLog.error(urlError).contains("r2.dev"), "the signed address stays out of the public text")

        let titled = PlayFailure.missing(title: "Private Song", path: "/var/mobile/Documents/Artist/Album/Song.m4a")
        #expect(!SafeLog.error(titled).contains("Private Song"), "a song title inside the error stays private")
        #expect(!SafeLog.error(titled).contains("/var/mobile"), "a file path inside the error stays private")
        #expect(SafeLog.error(titled).hasSuffix("PlayFailure 0"), "a Swift error shows its type and case number, got \(SafeLog.error(titled))")

        let described = NSError(domain: "AVFoundationErrorDomain", code: -11800, userInfo: [
            NSLocalizedDescriptionKey: "Could not open Song.m4a by Someone",
            NSUnderlyingErrorKey: NSError(domain: NSPOSIXErrorDomain, code: 2, userInfo: [NSFilePathErrorKey: "/private/Song.m4a"]),
        ])
        #expect(SafeLog.error(described) == "AVFoundationErrorDomain -11800",
                "a framework error shows only its domain and code, got \(SafeLog.error(described))")
    }
}
