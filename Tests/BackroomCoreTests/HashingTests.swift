import Foundation
import Testing
@testable import BackroomCore

struct HashingTests {
    private static let vectors: [(kind: String, input: String, hex: String)] = {
        let path = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Tests/Fixtures/hash-vectors.tsv").path
        let text = (try? String(contentsOfFile: path, encoding: .utf8)) ?? ""
        return text.split(separator: "\n").map { line in
            let fields = line.split(separator: "\t", omittingEmptySubsequences: false).map(String.init)
            return (fields[0], fields[1], fields[2])
        }
    }()

    @Test func vectorsAreRead() {
        #expect(Self.vectors.count == 8, "the fixed vectors are all read")
    }

    @Test func sha256NamesMatchTheFixedVectors() {
        for vector in Self.vectors where vector.kind == "sha256" {
            #expect(Hashing.sha256Hex(vector.input) == vector.hex, "SHA-256 of \(vector.input) keeps its name")
            #expect(Hashing.sha256Hex(Data(vector.input.utf8)) == vector.hex, "SHA-256 of the bytes of \(vector.input) keeps its name")
        }
    }

    @Test func md5MatchesTheFixedVectors() {
        for vector in Self.vectors where vector.kind == "md5" {
            #expect(Hashing.md5Hex(vector.input) == vector.hex, "MD5 of \(vector.input) keeps its value")
        }
    }

    @Test func rawDigestIsThirtyTwoBytes() {
        let bytes = Hashing.sha256(Data("abc".utf8))
        #expect(bytes.count == 32, "a SHA-256 digest is 32 bytes")
        #expect(bytes.first == 0xba, "the digest's first byte is the hex's first pair")
    }
}
