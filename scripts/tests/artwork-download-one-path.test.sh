#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
guard=scripts/artwork-download-one-path.sh
fail=0
plant() {
  mkdir -p ${1:h}
  print -r -- "$2" > $1
}
caught() {
  print -r -- "$out" | grep -qF -- "$1" || { print -r -- "FAIL the guard missed $2"; fail=1 }
}
plant $tmpdir/good/Backend/Artwork/ArtworkDownload.swift 'enum ArtworkDownload {
    static func outcome(for request: URLRequest, limit: Int) async -> ArtworkLimits.Outcome {
        let task = URLSession.shared.dataTask(with: request)
        return await finish(task)
    }
}'
plant $tmpdir/good/Backend/Artwork/AnimatedArtworkService.swift 'final class AnimatedArtworkService {
    private func resolveAppleAlbumID(storeID: String) async -> String? {
        guard let url = URL(string: "https://itunes.apple.com/lookup?id=\(storeID)") else { return nil }
        let (data, _) = try await URLSession.shared.data(from: url)
        return String(data: data, encoding: .utf8)
    }

    private func resolveAppleAlbumID(album: String) async -> String? {
        var components = URLComponents(string: "https://itunes.apple.com/search")!
        components.queryItems = [URLQueryItem(name: "term", value: album)]
        guard let url = components.url else { return nil }
        let (data, _) = try await URLSession.shared
            .data(from: url)
        return String(data: data, encoding: .utf8)
    }

    nonisolated private static func fetch(_ url: URL, limit: Int) async -> Data? {
        await ArtworkDownload.data(for: URLRequest(url: url), limit: limit)
    }
}'
plant $tmpdir/good/Backend/Artwork/ArtworkStore.swift 'enum ArtworkStore {
    static func pass(_ legacy: URL) -> Data? {
        if !isSlotArtworkFile(legacy),
           AddressCheck.isFile(legacy, inside: artworkFolder),
           let data = try? Data(contentsOf: legacy) {
            return data
        }
        return nil
    }

    static func copy(_ file: URL) -> Data? {
        guard AddressCheck.isFile(file, inside: artworkFolder), let data = try? Data(contentsOf: file) else { return nil }
        return data
    }
}'
plant $tmpdir/good/Backend/Artwork/LyricVideoStore.swift 'enum LyricVideoStore {
    static func cover(_ path: String) -> UIImage? {
        ImageStore.decodeLockScreenFile(atPath: path)
    }
}'
plant $tmpdir/good/Backend/Artwork/LyricVideoRenderer.swift 'enum LyricVideoRenderer {
    static func cover(_ data: Data) -> CGImage? { ImageStore.decodeLockScreen(data)?.cgImage }
}'
plant $tmpdir/good/Backend/Store/ImageStore.swift 'enum ImageStore {
    static func decode(_ data: Data) -> UIImage? { UIImage(data: data) }
}'
plant $tmpdir/good/Backend/Search/SearchProvider.swift 'struct AppleProvider {
    static let session: URLSession = {
        URLSession(configuration: .ephemeral)
    }()
}

enum ArtistLogo {
    static func fetchPNG(from url: URL) async -> Data? {
        await ArtworkDownload.data(for: URLRequest(url: url), limit: ArtworkLimits.stillBytes)
    }
}

enum SearchHTTP {
    static func get(_ url: URL) async throws -> Data { try await URLSession.shared.data(from: url).0 }
}'
out=$(sh $guard $tmpdir/good 2>&1) || { print -r -- "FAIL the shared capped download, the iTunes lookups, guarded file reads and the bounded decode were flagged:"; print -r -- "$out"; fail=1 }
cp -R $tmpdir/good $tmpdir/bad
plant $tmpdir/bad/Backend/Artwork/CoverFetch.swift 'enum CoverFetch {
    static func cover(_ request: URLRequest) async -> Data? { try? await URLSession.shared.data(for: request).0 }
}'
plant $tmpdir/bad/Backend/Artwork/MotionFetch.swift 'enum MotionFetch {
    static func movie(_ url: URL) async -> Data? {
        guard let (data, _) = try? await URLSession.shared.data(from: url) else { return nil }
        return data
    }
}'
plant $tmpdir/bad/Backend/Artwork/SplitFetch.swift 'enum SplitFetch {
    static func cover(_ url: URL) async -> Data? {
        let (data, _) = try? await URLSession.shared
            .data(from: url)
        return data
    }
}'
plant $tmpdir/bad/Backend/Artwork/OwnSession.swift 'enum OwnSession {
    static let session = URLSession(configuration: .default)
}'
plant $tmpdir/bad/Backend/Artwork/AnimatedArtworkService.swift 'final class AnimatedArtworkService {
    private func resolveAppleAlbumID(storeID: String) async -> String? {
        guard let url = URL(string: "https://itunes.apple.com/lookup?id=\(storeID)") else { return nil }
        let (data, _) = try await URLSession.shared.data(from: url)
        let (art, _) = try await URLSession.shared.data(from: coverAddress)
        return String(data: data + art, encoding: .utf8)
    }

    private func resolveAppleAlbumID(cover: URL) async -> String? {
        let (data, _) = try await URLSession.shared.data(from: cover)
        return String(data: data, encoding: .utf8)
    }
}'
plant $tmpdir/bad/Backend/Store/ImageStore.swift 'enum ImageStore {
    static func fetchRemote(_ url: URL) async -> Data? { try? await URLSession.shared.bytes(from: url).0 }
}'
plant $tmpdir/bad/Backend/Artwork/ArtworkStore.swift 'enum ArtworkStore {
    static func pass(_ legacy: URL) -> Data? {
        if !isSlotArtworkFile(legacy),
           !legacy.isFileURL || AddressCheck.isFile(legacy, inside: artworkFolder),
           let data = try? Data(contentsOf: legacy) {
            return data
        }
        return nil
    }

    static func copy(_ file: URL) -> Data? {
        try? Data(contentsOf: file)
    }
}'
plant $tmpdir/bad/Backend/Search/SearchProvider.swift 'enum ArtistLogo {
    static func fetchPNG(from url: URL) async -> Data? {
        try? await URLSession.shared.data(from: url).0
    }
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
[[ $? -ne 0 ]] || { print -r -- "FAIL uncapped artwork downloads, unguarded file reads and full-size lyric cover decodes passed the guard"; fail=1 }
caught "/CoverFetch.swift:2:" "a cover download with URLSession.shared.data(for:)"
caught "/MotionFetch.swift:3:" "a motion download with URLSession.shared.data(from:)"
caught "/SplitFetch.swift:3:" "a download split over two lines (URLSession.shared, then .data()"
caught "/OwnSession.swift:2:" "a download session of its own"
caught "/AnimatedArtworkService.swift:5:" "a cover download right after an iTunes lookup in resolveAppleAlbumID"
caught "/AnimatedArtworkService.swift:10:" "a cover download in a function named resolveAppleAlbumID with no iTunes address"
caught "/ImageStore.swift:2:" "a cover download with URLSession.shared.bytes(from:)"
caught "/ArtworkStore.swift:5:" "the artwork pass reading a web address (an || before the folder check)"
caught "/ArtworkStore.swift:12:" "a file read with no folder check in Backend/Artwork"
caught "/SearchProvider.swift:3:" "an artist logo download around the capped download"
caught "/LyricVideoStore.swift:2:" "a full-size lyric cover decode with CGImageSourceCreateImageAtIndex"
caught "/LyricVideoRenderer.swift:2:" "a full-size lyric cover decode with UIImage(contentsOfFile:)"
caught "/LyricClipRenderer.swift:2:" "a full-size lyric cover decode with UIImage(data:)"
if print -r -- "$out" | grep -qE '/AnimatedArtworkService\.swift:4:'; then
  print -r -- "FAIL the guard flagged the iTunes lookup right after its itunes.apple.com address"; fail=1
fi
for file in ArtworkDownload.swift ImageStore.swift SearchProvider.swift LyricVideoStore.swift LyricVideoRenderer.swift; do
  rm -rf $tmpdir/gone; cp -R $tmpdir/good $tmpdir/gone
  find $tmpdir/gone -name $file -delete
  out=$(sh $guard $tmpdir/gone 2>&1)
  [[ $? -ne 0 ]] || { print -r -- "FAIL the guard passed with $file missing"; fail=1 }
done
rm -rf $tmpdir/gone; cp -R $tmpdir/good $tmpdir/gone
rm $tmpdir/gone/Backend/Artwork/Lyric*.swift
out=$(sh $guard $tmpdir/gone 2>&1)
[[ $? -ne 0 ]] || { print -r -- "FAIL the guard passed with no Lyric*.swift files"; fail=1 }
plant $tmpdir/gone/Backend/Artwork/LyricVideoStore.swift 'enum LyricVideoStore {}'
plant $tmpdir/gone/Backend/Search/SearchProvider.swift 'enum SearchHTTP {}'
out=$(sh $guard $tmpdir/gone 2>&1)
[[ $? -ne 0 ]] || { print -r -- "FAIL the guard passed with no ArtistLogo in SearchProvider.swift"; fail=1 }
out=$(sh $guard 2>&1) || { print -r -- "FAIL the app has an uncapped artwork download, an unguarded artwork file read or a full-size lyric cover decode:"; print -r -- "$out"; fail=1 }
exit $fail
