import Foundation
import Testing
@testable import BackroomCore

struct DemucsLayoutTests {
    typealias L = DemucsLayout

    @Test func pieces() {
        #expect(L.starts(count: 1000) == [0], "a short song is one piece")
        #expect(L.starts(count: L.segment) == [0], "a song exactly one piece long is one piece")
        let long = 180 * 44100
        let starts = L.starts(count: long)
        #expect(starts.first == 0, "pieces start at the beginning")
        #expect(starts.last.map { $0 + L.segment } == long, "the last piece ends at the song's end")
        #expect(zip(starts, starts.dropFirst()).allSatisfy { $1 - $0 <= L.stride && $1 > $0 }, "pieces overlap by at least a quarter")
    }

    @Test func weightsAndPadding() throws {
        #expect(L.weight(L.segment / 2 - 1) == 1 && L.weight(L.segment / 2) == 1, "the middle of a piece counts fully")
        #expect(L.weight(0) > 0 && L.weight(L.segment - 1) > 0, "the edges still count a little")
        #expect((0..<L.segment).allSatisfy { L.weight($0) == L.weight(L.segment - 1 - $0) }, "the weights are symmetric")
        #expect(L.reflected(0, length: L.segment) == L.pad, "the padding mirrors the start")
        #expect(L.reflected(L.pad - 1, length: L.segment) == 1, "the mirror skips the first sample")
        #expect(L.reflected(L.pad, length: L.segment) == 0, "the song starts after the padding")
        #expect(L.reflected(L.pad + L.segment, length: L.segment) == L.segment - 2, "the padding mirrors the end")
        let last = (L.frames - 1) * L.hop + L.fftSize - 1
        let index = L.reflected(last, length: L.segment)
        #expect(index >= 0 && index < L.segment, "every frame reads inside the piece")
        #expect(L.paddedLength >= last + 1, "the rebuild buffer holds every frame")
        #expect(L.frames == (L.segment + L.hop - 1) / L.hop, "frames cover the piece")
        let window = L.window()
        try #require(window.count == L.fftSize, "the window has one weight per FFT point")
        #expect(window[0] == 0 && abs(window[L.fftSize / 2] - 1) < 1e-6, "the window is a periodic Hann")
    }
}
