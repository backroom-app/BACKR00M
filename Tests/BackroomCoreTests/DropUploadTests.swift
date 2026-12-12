import Foundation
import Testing
@testable import BackroomCore

@MainActor
struct DropUploadTests {
    private struct Refused: LocalizedError {
        var errorDescription: String? { "too big" }
    }

    @Test func send() async throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }

        func picked(_ names: [String]) throws -> [URL] {
            try names.map { name in
                let url = folder.appendingPathComponent(name)
                try Data(name.utf8).write(to: url)
                return url
            }
        }

        var sent: [String] = []
        let two = try picked(["Intro.mp3", "Outro.m4a"])
        let none = await DropUpload.send(two) { url in
            sent.append(String(decoding: try Data(contentsOf: url), as: UTF8.self))
        }
        #expect(sent == ["Intro.mp3", "Outro.m4a"], "every picked file is uploaded to the drop, in the order picked (got \(sent))")
        #expect(none == nil, "a pick that uploads fully reports no failure")
        #expect(two.allSatisfy { !FileManager.default.fileExists(atPath: $0.path) }, "the picked copies are removed after the upload")

        sent = []
        let mixed = try picked(["Big.wav", "Small.mp3"])
        let failure = await DropUpload.send(mixed) { url in
            if url.lastPathComponent == "Big.wav" { throw Refused() }
            sent.append(url.lastPathComponent)
        }
        #expect(sent == ["Small.mp3"], "one refused file doesn't stop the rest (got \(sent))")
        #expect(failure == "Big.wav: too big", "the failure names the file and why (got \(failure ?? "nil"))")
        #expect(mixed.allSatisfy { !FileManager.default.fileExists(atPath: $0.path) }, "a refused file's copy is removed too")

        let stopped = await DropUpload.send(try picked(["Left.mp3"])) { _ in throw CancellationError() }
        #expect(stopped == nil, "an upload stopped on purpose is no failure (owner, Dec 12: a toast that just says cancelled)")

        sent = []
        let gone = await DropUpload.send([]) { sent.append($0.lastPathComponent) }
        #expect(sent.isEmpty && gone == nil, "an empty pick uploads nothing")
    }

    @Test func severalFailuresNameTheFirstAndCountThemAll() async throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let picked = try ["Big.wav", "Fine.mp3", "Huge.flac", "Left.aiff", "Long.aiff"].map { name in
            let url = folder.appendingPathComponent(name)
            try Data(name.utf8).write(to: url)
            return url
        }
        let failure = await DropUpload.send(picked) { url in
            switch url.lastPathComponent {
            case "Fine.mp3": return
            case "Left.aiff": throw CancellationError()
            default: throw Refused()
            }
        }
        #expect(failure == "3 files didn't upload. Big.wav: too big",
                "with several failures the notice counts them and names the first one picked, never only the last (review c, tests-8; got \(failure ?? "nil"))")
    }

    @Test func twoFailuresAreCountedToo() async throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let picked = try ["Big.wav", "Fine.mp3", "Huge.flac"].map { name in
            let url = folder.appendingPathComponent(name)
            try Data(name.utf8).write(to: url)
            return url
        }
        let failure = await DropUpload.send(picked) { url in
            if url.lastPathComponent != "Fine.mp3" { throw Refused() }
        }
        #expect(failure == "2 files didn't upload. Big.wav: too big",
                "two failures are counted like more, never read as one (review M2; got \(failure ?? "nil"))")
    }
}
