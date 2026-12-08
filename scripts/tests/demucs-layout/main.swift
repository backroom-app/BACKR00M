import Foundation
var failures = 0
func check(_ ok: Bool, _ name: String) {
    if !ok { print("FAIL \(name)"); failures += 1 }
}
typealias L = DemucsLayout
check(L.starts(count: 1000) == [0], "a short song is one piece")
check(L.starts(count: L.segment) == [0], "a song exactly one piece long is one piece")
let long = 180 * 44100
let starts = L.starts(count: long)
check(starts.first == 0, "pieces start at the beginning")
check(starts.last.map { $0 + L.segment } == long, "the last piece ends at the song's end")
check(zip(starts, starts.dropFirst()).allSatisfy { $1 - $0 <= L.stride && $1 > $0 }, "pieces overlap by at least a quarter")
check(L.weight(L.segment / 2 - 1) == 1 && L.weight(L.segment / 2) == 1, "the middle of a piece counts fully")
check(L.weight(0) > 0 && L.weight(L.segment - 1) > 0, "the edges still count a little")
check((0..<L.segment).allSatisfy { L.weight($0) == L.weight(L.segment - 1 - $0) }, "the weights are symmetric")
check(L.reflected(0, length: L.segment) == L.pad, "the padding mirrors the start")
check(L.reflected(L.pad - 1, length: L.segment) == 1, "the mirror skips the first sample")
check(L.reflected(L.pad, length: L.segment) == 0, "the song starts after the padding")
check(L.reflected(L.pad + L.segment, length: L.segment) == L.segment - 2, "the padding mirrors the end")
let last = (L.frames - 1) * L.hop + L.fftSize - 1
let index = L.reflected(last, length: L.segment)
check(index >= 0 && index < L.segment, "every frame reads inside the piece")
check(L.paddedLength >= last + 1, "the rebuild buffer holds every frame")
check(L.frames == (L.segment + L.hop - 1) / L.hop, "frames cover the piece")
let window = L.window()
check(window[0] == 0 && abs(window[L.fftSize / 2] - 1) < 1e-6, "the window is a periodic Hann")
if failures > 0 { exit(1) }
print("demucs-layout: ok")
