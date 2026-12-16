import Foundation
import Testing
@testable import BackroomCore

struct RedactorTests {
    struct Samples: Decodable {
        struct Sensitive: Decodable {
            let text: String
            let secrets: [String]
            let names: Names?
        }
        struct Names: Decodable {
            let titles: [String]?
            let people: [String]?
        }
        let sensitive: [Sensitive]
        let clean: [String]
    }

    static func samples() throws -> Samples {
        let file = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Fixtures/redaction-samples.json")
        return try JSONDecoder().decode(Samples.self, from: Data(contentsOf: file))
    }

    @Test func everySensitiveSampleLosesItsSecrets() throws {
        let samples = try Self.samples()
        #expect(samples.sensitive.count >= 25)
        for sample in samples.sensitive {
            let names = RedactionNames(titles: sample.names?.titles ?? [], people: sample.names?.people ?? [])
            let out = Redactor.text(sample.text, names: names)
            for secret in sample.secrets {
                #expect(!out.localizedCaseInsensitiveContains(secret), "\(secret) is still in \(out)")
            }
            #expect(out.contains("<"), "a redaction leaves a typed placeholder: \(out)")
        }
    }

    @Test func cleanSamplesComeBackUnchanged() throws {
        let names = RedactionNames(titles: ["Signal", "Code", "Fatal Error", "Main"], people: ["Backroom"])
        for clean in try Self.samples().clean {
            #expect(Redactor.text(clean) == clean, "changed: \(Redactor.text(clean))")
            #expect(Redactor.text(clean, names: names) == clean,
                    "a short or common title must not wipe a crash word: \(Redactor.text(clean, names: names))")
        }
    }

    @Test func placeholdersSayWhatWasThere() {
        #expect(Redactor.text("a@b.co") == "<email>")
        #expect(Redactor.text("1B4E28BA-2FA1-11D2-883F-0016D3CCA427") == "<uuid>")
        #expect(Redactor.text("https://x.test/a") == "<url>")
        #expect(Redactor.text("10.0.0.1") == "<ip>")
        #expect(Redactor.text("(415) 555-0123") == "<phone>")
        #expect(Redactor.text("go /var/mobile/x") == "go <path>")
        #expect(Redactor.text("Kill Bill on", names: RedactionNames(titles: ["Kill Bill"])) == "<title> on")
        #expect(Redactor.known("Kill Bill Vol 2 on", names: RedactionNames(titles: ["Kill Bill", "Kill Bill Vol 2"])) == "<title> on",
                "the longest name goes first")
        #expect(Redactor.text("hi Maya Lee", names: RedactionNames(people: ["Maya Lee"])) == "hi <name>")
        #expect(Redactor.text("line one\n/var/mobile/a\nline three") == "line one\n<path>\nline three",
                "a path takes only the rest of its own line in a log")
    }

    @Test func aTitleNeverEatsAPlaceholder() {
        let names = RedactionNames(titles: ["handle", "address"])
        #expect(Redactor.known("<handle> <address>", names: names) == "<handle> <address>")
        #expect(Redactor.known("my handle", names: names) == "my <title>")
    }

    @Test func aBigLogWithABigLibraryStaysQuick() {
        let titles = (0..<20_000).map { "Song Number \($0) Remix" }
        let log = String(repeating: "tap at row 12 in Song Number 19999 Remix list\n", count: 20_000)
        let started = Date()
        let out = Redactor.known(log, names: RedactionNames(titles: titles))
        #expect(!out.contains("Song Number 19999"))
        #expect(Date().timeIntervalSince(started) < 20, "took \(Date().timeIntervalSince(started)) s")
    }
}
