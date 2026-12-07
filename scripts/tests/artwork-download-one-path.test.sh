#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
guard=scripts/artwork-download-one-path.sh
fail=0
plant() {
  mkdir -p ${1:h}
  print -r -- "$2" > $1
}
plant $tmpdir/good/Backend/Artwork/ArtworkDownload.swift 'enum ArtworkDownload {
    static func data(for request: URLRequest, limit: Int) async -> Data? {
        guard let (bytes, _) = try? await URLSession.shared.bytes(for: request) else { return nil }
        return try? await ArtworkLimits.collect(bytes, limit: limit, expected: -1)
    }
}'
plant $tmpdir/good/Backend/Artwork/AnimatedArtworkService.swift 'final class AnimatedArtworkService {
    private func resolveAppleAlbumID(storeID: String) async -> String? {
        let (data, _) = try await URLSession.shared.data(from: url)
        return String(data: data, encoding: .utf8)
    }

    nonisolated private static func fetch(_ url: URL, limit: Int) async -> Data? {
        await ArtworkDownload.data(for: URLRequest(url: url), limit: limit)
    }
}'
plant $tmpdir/good/Backend/Artwork/LyricVideoStore.swift 'enum LyricVideoStore {
    static func cover(_ path: String) -> UIImage? {
        ImageStore.decodeFile(atPath: path, maxPixel: ArtworkLimits.lockScreenPixels)
    }
}'
plant $tmpdir/good/Backend/Store/ImageStore.swift 'enum ImageStore {
    static func decode(_ data: Data) -> UIImage? { UIImage(data: data) }
}'
out=$(sh $guard $tmpdir/good 2>&1) || { print -r -- "FAIL the shared capped download and bounded decode were flagged:"; print -r -- "$out"; fail=1 }
plant $tmpdir/bad/Backend/Artwork/CoverFetch.swift 'enum CoverFetch {
    static func cover(_ request: URLRequest) async -> Data? { try? await URLSession.shared.data(for: request).0 }
}'
plant $tmpdir/bad/Backend/Artwork/MotionFetch.swift 'enum MotionFetch {
    static func movie(_ url: URL) async -> Data? {
        guard let (data, _) = try? await URLSession.shared.data(from: url) else { return nil }
        return data
    }
}'
plant $tmpdir/bad/Backend/Artwork/AnimatedArtworkService.swift 'final class AnimatedArtworkService {
    private func resolveAppleAlbumID(storeID: String) async -> String? { nil }

    nonisolated private static func fetch(_ url: URL) async -> Data? {
        try? await URLSession.shared.data(from: url).0
    }
}'
plant $tmpdir/bad/Backend/Store/ImageStore.swift 'enum ImageStore {
    static func fetchRemote(_ url: URL) async -> Data? { try? await URLSession.shared.bytes(from: url).0 }
}'
plant $tmpdir/bad/Backend/Artwork/LyricVideoStore.swift 'enum LyricVideoStore {
    static func still(_ src: CGImageSource) -> CGImage? { CGImageSourceCreateImageAtIndex(src, 0, nil) }
}'
plant $tmpdir/bad/Backend/Artwork/LyricVideoRenderer.swift 'enum LyricVideoRenderer {
    static func cover(_ path: String) -> CGImage? { UIImage(contentsOfFile: path)?.cgImage }
}'
plant $tmpdir/bad/Backend/Artwork/LyricClipRenderer.swift 'enum LyricClipRenderer {
    static func cover(_ data: Data) -> CGImage? { UIImage(data: data)?.cgImage }
}'
out=$(sh $guard $tmpdir/bad 2>&1)
[[ $? -ne 0 ]] || { print -r -- "FAIL uncapped artwork downloads and full-size lyric cover decodes passed the guard"; fail=1 }
for f in CoverFetch MotionFetch AnimatedArtworkService ImageStore LyricVideoStore LyricVideoRenderer LyricClipRenderer; do
  print -r -- "$out" | grep -q "/$f.swift:" || { print -r -- "FAIL the guard missed $f.swift"; fail=1 }
done
out=$(sh $guard 2>&1) || { print -r -- "FAIL the app has an uncapped artwork download or a full-size lyric cover decode:"; print -r -- "$out"; fail=1 }
exit $fail
