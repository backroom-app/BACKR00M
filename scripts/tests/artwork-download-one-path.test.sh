#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
guard=scripts/artwork-download-one-path.sh
app=$PWD/Backroom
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
        let rows = try? await ITunesProvider.results(.lookup, ["id": storeID, "country": "us"], what: "album link")
        return rows?.first?["collectionId"].map { "\($0)" }
    }

    nonisolated private static func fetch(_ url: URL, limit: Int) async -> Data? {
        await ArtworkDownload.data(for: URLRequest(url: url), limit: limit)
    }

    nonisolated private static func split(_ url: URL) async -> Data? {
        await ArtworkDownload.data(
            for: URLRequest(url: url), limit: 10)
    }

    nonisolated private static func download(_ files: [URL]) async -> Data? {
        var movie = Data()
        for file in files {
            guard let chunk = await fetch(file, limit: 10) else { return nil }
            movie.append(contentsOf: chunk)
        }
        return movie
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

    static func checked(_ file: URL) -> Data? {
        guard AddressCheck.isFile(file, inside: artworkFolder) else { return nil }
        return try? Data(contentsOf: file)
    }

    static func bound(_ url: URL?) -> Data? {
        guard let legacy = url, AddressCheck.isFile(legacy, inside: artworkFolder), let data = try? Data(contentsOf: legacy) else { return nil }
        return data
    }

    static func viaFolder(_ file: URL) -> Data? {
        if AddressCheck.isFile(file, inside: ArtworkStore.folder()), let data = try? Data(contentsOf: file) { return data }
        return nil
    }
}'
plant $tmpdir/good/Backend/Artwork/ArtworkCache.swift 'enum ArtworkCache {
    static func save(_ data: Data, to handle: FileHandle) {
        try? handle.write(contentsOf: data)
    }

    static var site: String {
        "https://example.com" // no longer read with .data(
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
plant $tmpdir/good/Backend/Artwork/ImageStore.swift 'enum ImageStore {
    static func decode(_ data: Data) -> UIImage? { UIImage(data: data) }

    private static func diskData(for url: URL) -> Data? {
        try? Data(contentsOf: diskURL(for: url))
    }

    static func decodeFile(atPath path: String) -> CGImageSource? {
        CGImageSourceCreateWithURL(URL(fileURLWithPath: path) as CFURL, nil)
    }

    static func checkedSource(_ file: URL, _ folder: URL) -> CGImageSource? {
        guard AddressCheck.isFile(file, inside: folder) else { return nil }
        return CGImageSourceCreateWithURL(file as CFURL, nil)
    }

    static func listedSource(_ file: URL, _ folder: URL) -> CGImageSource? {
        guard AddressCheck.isFile(file, inside: folder), let source = CGImageSourceCreateWithURL(file as CFURL, nil) else { return nil }
        return source
    }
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
    static func file(_ url: URL) -> Data? { try? Data(contentsOf: url) }
}'
plant $tmpdir/good/Views/Artist/LogoSize.swift 'extension ArtistLogo { static let shownWidth = 1200 }

enum LogoPage {
    static let session = URLSession.shared
}

extension ArtistLogo {
    static func shown(_ file: URL) -> UIImage? {
        ImageStore.decodeFile(atPath: file.path, maxPixel: shownWidth)
    }
}'
plant $tmpdir/good/Backend/Artwork/MotionFiles.swift 'enum MotionFiles {
    static func checked(_ file: URL, in folder: URL) -> AVURLAsset? {
        guard AddressCheck.isFile(file, inside: folder) else { return nil }
        return AVURLAsset(url: file)
    }
    static func bound(_ file: URL, in folder: URL) -> Bool {
        guard AddressCheck.isFile(file, inside: folder) else { return false }
        let asset = AVURLAsset(url: file)
        return asset.isPlayable
    }
    static func listed(_ file: URL?, in folder: URL) -> AVPlayerItem? {
        guard let file, AddressCheck.isFile(file, inside: folder), let item = AVPlayerItem(url: file) else { return nil }
        return item
    }
    static func named(_ path: String) -> AVURLAsset {
        AVURLAsset(url: URL(fileURLWithPath: path))
    }
    static let address = #/"https://example.com"/#
    static let slashes = #/a//b/#
    static let wide = ##/a/#b/##
    static func capped(_ r: URLRequest) async -> Data? {
        await ArtworkDownload.data(
            for: r, limit: 10)
    }
}'
out=$(sh $guard $tmpdir/good 2>&1) || { print -r -- "FAIL the shared capped download, guarded file reads, file writes and the bounded decode were flagged:"; print -r -- "$out"; fail=1 }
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
plant $tmpdir/bad/Backend/Artwork/SessionKinds.swift 'enum SessionKinds {
    static let shared: URLSession = .shared
    static func cover(_ url: URL, session: URLSession = .shared) async -> Data? { nil }
    static func split(_ url: URL) async -> Data? {
        let (data, _) = try? await URLSession
            .shared
            .data(from: url)
        return data
    }
    static func borrowed(_ url: URL) async -> Data? {
        try? await SearchHTTP.session.data(from: url).0
    }
}'
plant $tmpdir/bad/Backend/Artwork/AnimatedArtworkService.swift 'final class AnimatedArtworkService {
    private func resolveAppleAlbumID(storeID: String) async -> String? {
        guard let url = URL(string: "https://itunes.apple.com/lookup?id=\(storeID)") else { return nil }
        let (data, _) = try await URLSession.shared.data(from: url)
        return String(data: data, encoding: .utf8)
    }
}'
plant $tmpdir/bad/Backend/Artwork/ImageStore.swift 'enum ImageStore {
    static func fetchRemote(_ url: URL) async -> Data? { try? await URLSession.shared.bytes(from: url).0 }

    private static func diskData(for url: URL) -> Data? {
        try? Data(contentsOf: diskURL(for: url))
    }

    static func peek(for url: URL) -> Data? {
        try? Data(contentsOf: diskURL(for: url))
    }

    static func load(_ url: URL) -> Data? {
        try? Data(contentsOf: url)
    }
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

    static func negated(_ file: URL) -> Data? {
        guard !AddressCheck.isFile(file, inside: artworkFolder) else { return nil }
        return try? Data(contentsOf: file)
    }

    static func other(_ file: URL, _ safe: URL) -> Data? {
        guard AddressCheck.isFile(safe, inside: artworkFolder), let data = try? Data(contentsOf: file) else { return nil }
        guard AddressCheck.isFile(safe, inside: artworkFolder) else { return nil }
        return try? Data(contentsOf: file)
    }

    static func late(_ file: URL) -> Data? {
        guard let data = try? Data(contentsOf: file), AddressCheck.isFile(file, inside: artworkFolder) else { return nil }
        guard AddressCheck.isFile(file, inside: artworkFolder) == false else { return nil }
        return try? Data(contentsOf: file)
    }

    static func forms(_ file: URL) -> Any? {
        let a = try? Data.init(contentsOf: file)
        let b = NSData(contentsOf: file)
        let c = try? String(contentsOf: file, encoding: .utf8)
        let d = try? Data(
            contentsOf: file)
        return [a, b, c, d]
    }
}'
plant $tmpdir/bad/Backend/Search/SearchProvider.swift 'enum ArtistLogo {
    static func fetchPNG(from url: URL) async -> Data? {
        try? await URLSession.shared.data(from: url).0
    }

    static func saved(_ file: URL) -> Data? {
        try? Data(contentsOf: file)
    }
}

private extension ArtistLogo {
    static func again(_ url: URL) async -> Data? {
        try? await URLSession.shared.data(from: url).0
    }
}'
plant $tmpdir/bad/Views/Artist/LogoFetch.swift 'import UIKit

@MainActor extension ArtistLogo {
    static func elsewhere(_ url: URL) async -> Data? {
        try? await URLSession.shared.data(from: url).0
    }
}'
plant $tmpdir/bad/Backend/Artwork/NextLineLabel.swift 'enum NextLineLabel {
    static func cover(_ r: URLRequest) async -> Data? {
        try? await SearchHTTP.session.data(
            for: r).0
    }
    static func logo(_ url: URL) async -> Data? {
        try? await AppleProvider.session.data(
            from: url).0
    }
    static func stream(_ url: URL) async -> Data? {
        try? await AppleProvider.session.bytes(   
            from: url).0
    }
}'
plant $tmpdir/bad/Backend/Artwork/LookAlike.swift 'enum LookAlike {
    static func cover(_ request: URLRequest) async -> Data? {
        try? await X.MyArtworkDownload.data(for: request, limit: 10)
    }
}'
plant $tmpdir/bad/Backend/Artwork/CheckShapes.swift 'enum CheckShapes {
    static func reversed(_ file: URL, _ f: URL) -> Data? {
        if AddressCheck.isFile(file, inside: f) { return nil }
        return try? Data(contentsOf: file)
    }
    static func sameLine(_ file: URL, _ f: URL) -> Data? {
        if AddressCheck.isFile(file, inside: f) { return nil } else { return try? Data(contentsOf: file) }
    }
    static func ternary(_ file: URL, _ f: URL) -> Data? {
        return AddressCheck.isFile(file, inside: f) ? nil : try? Data(contentsOf: file)
    }
    static func guardedTernary(_ file: URL, _ f: URL) -> Data? {
        guard let data = AddressCheck.isFile(file, inside: f) ? nil : try? Data(contentsOf: file) else { return nil }
        return data
    }
    static func unused(_ file: URL, _ f: URL) -> Data? {
        let ok = AddressCheck.isFile(file, inside: f)
        return try? Data(contentsOf: file)
    }
    static func unusedSameLine(_ file: URL, _ f: URL) -> Data? {
        let ok = AddressCheck.isFile(file, inside: f); let data = try? Data(contentsOf: file)
        return data
    }
    static func insideElse(_ file: URL, _ f: URL) -> Data? {
        guard AddressCheck.isFile(file, inside: f) else {
            return try? Data(contentsOf: file)
        }
        return nil
    }
    static func spaced(_ file: URL) -> Data? {
        try? Data(contentsOf : file)
    }
    static func image(_ url: URL) -> CGImageSource? {
        CGImageSourceCreateWithURL(url as CFURL, nil)
    }
    static func otherImage(_ url: URL, _ safe: URL, _ f: URL) -> CGImageSource? {
        guard AddressCheck.isFile(safe, inside: f) else { return nil }
        return CGImageSourceCreateWithURL(url as CFURL, nil)
    }
}'
plant $tmpdir/bad/Backend/Artwork/LooseChecks.swift 'enum LooseChecks {
    static func comparedFalse(_ file: URL, _ f: URL) -> Data? {
        if false == AddressCheck.isFile(file, inside: f), let d = try? Data(contentsOf: file) { return d }
        return nil
    }
    static func caseFalse(_ file: URL, _ f: URL) -> Data? {
        if case false = AddressCheck.isFile(file, inside: f), let d = try? Data(contentsOf: file) { return d }
        return nil
    }
    static func negatedGroup(_ file: URL, _ f: URL, _ x: Bool) -> Data? {
        if !(x && AddressCheck.isFile(file, inside: f)), let d = try? Data(contentsOf: file) { return d }
        return nil
    }
    static func notYes(_ file: URL, _ f: URL, _ yes: Bool) -> Data? {
        guard AddressCheck.isFile(file, inside: f) != yes else { return nil }
        return try? Data(contentsOf: file)
    }
    static func shadowed(_ file: URL, _ f: URL, _ web: URL?) -> Data? {
        if AddressCheck.isFile(file, inside: f), let file = web, let d = try? Data(contentsOf: file) { return d }
        return nil
    }
    static func shadowedVar(_ file: URL, _ f: URL, _ web: URL?) -> Data? {
        if AddressCheck.isFile(file, inside: f), var file = web, let d = try? Data(contentsOf: file) { return d }
        return nil
    }
    static func shadowedNextLine(_ file: URL, _ f: URL, _ web: URL?) -> Data? {
        if AddressCheck.isFile(file, inside: f),
           let file = web, let d = try? Data(contentsOf: file) { return d }
        return nil
    }
    static func shadowedAfterGuard(_ file: URL, _ f: URL, _ web: URL) -> Data? {
        guard AddressCheck.isFile(file, inside: f) else { return nil }
        let file = web; return try? Data(contentsOf: file)
    }
    static func spacedTask(_ r: URLRequest) {
        SearchHTTP.session.dataTask (with: r).resume()
    }
    static func spacedImage(_ url: URL) -> CGImageSource? {
        CGImageSourceCreateWithURL (url as CFURL, nil)
    }
    static func commented(_ r: URLRequest) async -> Data? {
        try? await SearchHTTP.session.data( // the cover
            for: r).0
    }
    static func afterAddress(_ r: URLRequest) async -> Data? {
        let site = "https://example.com"; return try? await SearchHTTP.session.data(
            for: r).0
    }
    static func interpolated(_ host: String?) async -> Data? {
        let link = "\(host ?? "https://is1-ssl.mzstatic.com")/image"; return try? await SearchHTTP.session.data(from: URL(string: link)!).0
    }
    static func slashesInInterpolation(_ r: URLRequest) async -> Data? {
        let a = "\("//")"; _ = a; let d = try? await SearchHTTP.session.data(for: r).0
        return d
    }
    static func rawString(_ r: URLRequest) async -> Data? {
        let a = #"a"b//"#; _ = a; let d = try? await SearchHTTP.session.data(for: r).0
        return d
    }
    static func rawTask(_ r: URLRequest) {
        let a = #"a"b//"#; _ = a; SearchHTTP.session.dataTask(with: r).resume()
    }
    static func interpolatedSplit(_ host: String?) async -> Data? {
        let link = "\(host ?? "https://is1-ssl.mzstatic.com")/image"; _ = link; let d = try? await SearchHTTP.session.data( // the cover
            from: URL(string: link)!).0
        return d
    }
    static func quotedComment(_ r: URLRequest) async -> Data? {
        try? await SearchHTTP.session.data( // the "cover"
            for: r).0
    }
}'
plant $tmpdir/bad/Backend/Artwork/FetchComments.swift 'enum FetchComments {
    static func blockComment(_ r: URLRequest) async -> Data? {
        try? await SearchHTTP.session.data( /* the cover */
            for: r).0
    }
    static func blockBetween(_ r: URLRequest) async -> Data? {
        try? await SearchHTTP.session.data( /* the cover */ for: r).0
    }
    static func commentLine(_ r: URLRequest) async -> Data? {
        try? await SearchHTTP.session.data(
            // the cover
            for: r).0
    }
    static func longComment(_ r: URLRequest) async -> Data? {
        try? await SearchHTTP.session.data( /* the
            cover */
            for: r).0
    }
    static func afterLongString(_ r: URLRequest) async -> Data? {
        let note = """
            "
            """; let d = try? await SearchHTTP.session.data( // the cover
            for: r).0
        return d
    }
    static func taskWithComment(_ r: URLRequest) {
        SearchHTTP.session.dataTask /* the cover */ (with: r).resume()
    }
}'
plant $tmpdir/bad/Backend/Artwork/ReadShapes.swift 'enum ReadShapes {
    static func reassigned(_ a: URL, _ f: URL, _ web: URL) -> Data? {
        var file = a
        guard AddressCheck.isFile(file, inside: f) else { return nil }
        file = web; return try? Data(contentsOf: file)
    }
    static func wrapped(_ file: URL, _ f: URL) -> Data? {
        if not(AddressCheck.isFile(file, inside: f)), let d = try? Data(contentsOf: file) { return d }
        return nil
    }
    static func projected(_ file: URL, _ f: URL) -> Data? {
        if [AddressCheck.isFile(file, inside: f)].count > 0, let d = try? Data(contentsOf: file) { return d }
        return nil
    }
    static func secondName(_ file: URL, _ f: URL, _ web: URL) -> Data? {
        guard AddressCheck.isFile(file, inside: f) else { return nil }
        let x = 1, file = web; _ = x; return try? Data(contentsOf: file)
    }
    static func changedInOut(_ a: URL, _ f: URL) -> Data? {
        var file = a
        if AddressCheck.isFile(file, inside: f), reset(&file), let d = try? Data(contentsOf: file) { return d }
        return nil
    }
    static func matchedFalse(_ file: URL, _ f: URL) -> Data? {
        if false ~= AddressCheck.isFile(file, inside: f), let d = try? Data(contentsOf: file) { return d }
        return nil
    }
    static func guardMatched(_ file: URL, _ f: URL) -> Data? {
        guard AddressCheck.isFile(file, inside: f) ~= false else { return nil }
        return try? Data(contentsOf: file)
    }
    static func notMember(_ file: URL, _ f: URL) -> Data? {
        if AddressCheck.isFile(file, inside: f).not, let d = try? Data(contentsOf: file) { return d }
        return nil
    }
    static func guardNotMember(_ file: URL, _ f: URL) -> Data? {
        guard AddressCheck.isFile(file, inside: f).not else { return nil }
        return try? Data(contentsOf: file)
    }
    static func orBefore(_ file: URL, _ f: URL, _ x: Bool) -> Data? {
        if x ||
           AddressCheck.isFile(file, inside: f),
           let d = try? Data(contentsOf: file) { return d }
        return nil
    }
    static func changedInFolder(_ a: URL, _ f: URL, _ web: URL) -> Data? {
        var file = a
        if AddressCheck.isFile(file, inside: { file = web; return f }()), let d = try? Data(contentsOf: file) { return d }
        return nil
    }
    static func changedBetween(_ a: URL, _ f: URL, _ web: URL) -> Data? {
        var file = a
        let change = { file = web; return true }
        if AddressCheck.isFile(file, inside: f), change(), let d = try? Data(contentsOf: file) { return d }
        return nil
    }
    static func afterGuardBody(_ a: URL, _ f: URL, _ web: URL) -> Data? {
        var file = a
        guard AddressCheck.isFile(file, inside: f) else { return nil }; do { file = web }
        return try? Data(contentsOf: file)
    }
    static func stringParens(_ file: URL, _ f: URL) -> Data? {
        if pick(")", AddressCheck.isFile(file, inside: f), "("), let d = try? Data(contentsOf: file) { return d }
        return nil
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
plant $tmpdir/bad/Backend/Artwork/OpenLabel.swift 'enum OpenLabel {
    static func cover(_ r: URLRequest) async -> Data? {
        try? await SearchHTTP.session.data(for
            : r).0
    }
    static func logo(_ url: URL) async -> Data? {
        try? await AppleProvider.session.bytes( from
            : url).0
    }
}'
plant $tmpdir/bad/Backend/Artwork/Publisher.swift 'enum Publisher {
    static func cover(_ r: URLRequest) -> AnyPublisher<Data, Never> {
        SearchHTTP.session.dataTaskPublisher(for: r).map(\.data).replaceError(with: Data()).eraseToAnyPublisher()
    }
    static func spaced(_ r: URLRequest) -> AnyPublisher<Data, Never> {
        SearchHTTP.session.dataTaskPublisher (for: r).map(\.data).replaceError(with: Data()).eraseToAnyPublisher()
    }
}'
plant $tmpdir/bad/Backend/Artwork/RegexThenFetch.swift 'enum RegexThenFetch {
    static let re = #/\/*x/#
    static func cover(_ r: URLRequest) async -> Data? {
        try? await SearchHTTP.session.data(
            /* c */ for: r).0
    }
    static let wide = ##/a/#b/##
    static func logo(_ url: URL) async -> Data? {
        try? await SearchHTTP.session.data(
            /* c */ /* d */ from: url).0
    }
    static let lines = #/
        a/*b
        /#
    static func again(_ r: URLRequest) async -> Data? {
        try? await SearchHTTP.session.data(
            for: r).0
    }
    static let bare = /a\/*b/
    static func plain(_ r: URLRequest) async -> Data? {
        try? await SearchHTTP.session.data(
            /* c */ for: r).0
    }
}'
plant $tmpdir/bad/Backend/Artwork/MotionOpen.swift 'enum MotionOpen {
    static func remote(_ remote: URL) -> AVURLAsset {
        AVURLAsset(url: remote)
    }
    static func plain(_ remote: URL) -> AVAsset {
        AVAsset(url: remote)
    }
    static func item(_ remote: URL) -> AVPlayerItem {
        AVPlayerItem(url: remote)
    }
    static func spaced(_ remote: URL) -> AVURLAsset {
        AVURLAsset (url : remote, options: nil)
    }
    static func other(_ file: URL, _ remote: URL, _ f: URL) -> AVURLAsset? {
        guard AddressCheck.isFile(file, inside: f) else { return nil }
        return AVURLAsset(url: remote)
    }
    static func each(_ urls: [URL]) -> [AVURLAsset] {
        urls.map { AVURLAsset(url: $0) }
    }
    static func player(_ remote: URL) -> AVPlayer {
        AVPlayer(url: remote)
    }
    static func built(_ remote: URL) -> AVURLAsset {
        AVURLAsset.init(url: remote)
    }
    static func negated(_ file: URL, _ f: URL) -> AVURLAsset? {
        guard !AddressCheck.isFile(file, inside: f) else { return nil }
        return AVURLAsset(url: file)
    }
}'
plant $tmpdir/bad/Backend/Artwork/BareRegex.swift 'enum BareRegex {
    static let quote = /a"b/
    static func cover(_ r: URLRequest) async -> Data? {
        try? await SearchHTTP.session.data(
            for: r).0
    }
    static let star = (/a\/*b/)
    static func logo(_ url: URL) async -> Data? {
        try? await SearchHTTP.session.data(
            from: url).0
    }
    static func halves(_ a: Double, _ b: Double) -> Double { a / b / 2 }
    static func again(_ r: URLRequest) async -> Data? {
        try? await SearchHTTP.session.data(
            for: r).0
    }
}'
plant $tmpdir/bad/Backend/Artwork/MotionLines.swift 'enum MotionLines {
    static func split(_ remote: URL) -> AVURLAsset {
        AVURLAsset(
            url: remote)
    }
    static func built(_ remote: URL) -> AVAsset {
        AVAsset.init(
            url: remote)
    }
    static func fragmented(_ remote: URL) -> AVFragmentedAsset {
        AVFragmentedAsset(url: remote, options: nil)
    }
    static func fragmentedSplit(_ remote: URL) -> AVFragmentedAsset {
        AVFragmentedAsset(
            /* c */
            url: remote, options: nil)
    }
    static func local(_ path: String) -> AVURLAsset {
        AVURLAsset(
            url: URL(fileURLWithPath: path))
    }
}'
plant $tmpdir/bad/Views/Artist/LogoVideo.swift 'extension ArtistLogo {
    static func clip(_ url: URL) -> AVURLAsset {
        AVURLAsset(url: url)
    }
}'
out=$(sh $guard $tmpdir/bad 2>&1)
[[ $? -ne 0 ]] || { print -r -- "FAIL uncapped artwork downloads, unguarded file reads and full-size lyric cover decodes passed the guard"; fail=1 }
caught "/CoverFetch.swift:2:" "a cover download with URLSession.shared.data(for:)"
caught "/MotionFetch.swift:3:" "a motion download with URLSession.shared.data(from:)"
caught "/SplitFetch.swift:3:" "a download split over two lines (URLSession.shared, then .data()"
caught "/SplitFetch.swift:4:" "the .data( half of a download split over two lines"
caught "/OwnSession.swift:2:" "a download session of its own"
caught "/SessionKinds.swift:2:" "a session kept in a variable typed URLSession"
caught "/SessionKinds.swift:3:" "a session passed in as a default parameter"
caught "/SessionKinds.swift:5:" "a download split over three lines (URLSession, .shared, .data()"
caught "/SessionKinds.swift:7:" "the .data( line of a download split over three lines"
caught "/SessionKinds.swift:11:" "a download through a session declared in another file"
caught "/AnimatedArtworkService.swift:4:" "an iTunes lookup with its own session (iTunes requests go through ITunesProvider.results)"
caught "/ImageStore.swift:2:" "a cover download with URLSession.shared.bytes(from:)"
caught "/ImageStore.swift:9:" "the disk-cache read copied into another ImageStore function"
caught "/ImageStore.swift:13:" "an unguarded file read in ImageStore"
caught "/ArtworkStore.swift:5:" "the artwork pass reading a web address (an || before the folder check)"
caught "/ArtworkStore.swift:12:" "a file read with no folder check in Backend/Artwork"
caught "/ArtworkStore.swift:17:" "a file read after a negated folder check"
caught "/ArtworkStore.swift:21:" "a file read whose folder check is on another variable (same line)"
caught "/ArtworkStore.swift:23:" "a file read whose folder check is on another variable (line before)"
caught "/ArtworkStore.swift:27:" "a file read before its folder check on the same line"
caught "/ArtworkStore.swift:29:" "a file read after a folder check compared with false"
caught "/ArtworkStore.swift:33:" "a file read with Data.init(contentsOf:)"
caught "/ArtworkStore.swift:34:" "a file read with NSData(contentsOf:)"
caught "/ArtworkStore.swift:35:" "a file read with String(contentsOf:)"
caught "/ArtworkStore.swift:37:" "a file read split over two lines (Data(, then contentsOf:)"
caught "/SearchProvider.swift:3:" "an artist logo download around the capped download"
caught "/SearchProvider.swift:7:" "an unguarded file read in the artist logo code"
caught "/SearchProvider.swift:13:" "an artist logo download in an extension of ArtistLogo in the same file"
caught "/LogoFetch.swift:5:" "an artist logo download in an extension of ArtistLogo in another file"
caught "/NextLineLabel.swift:3:" "a session call with its for: label on the next line (SearchHTTP.session.data()"
caught "/NextLineLabel.swift:4:" "the for: line of a session call split after .data("
caught "/NextLineLabel.swift:7:" "a session call with its from: label on the next line (AppleProvider.session.data()"
caught "/NextLineLabel.swift:11:" "a session call split after .bytes( with spaces after it"
caught "/LookAlike.swift:3:" "a call to a look-alike of ArtworkDownload (MyArtworkDownload.data(for:)"
caught "/CheckShapes.swift:4:" "a file read after a check whose true branch returns (if check { return nil })"
caught "/CheckShapes.swift:7:" "a file read in the else branch of a check on the same line"
caught "/CheckShapes.swift:10:" "a file read in a ternary after the check"
caught "/CheckShapes.swift:13:" "a file read in a ternary inside a guard"
caught "/CheckShapes.swift:18:" "a file read after an unused check (let ok = ...)"
caught "/CheckShapes.swift:21:" "a file read after an unused check on the same line"
caught "/CheckShapes.swift:26:" "a file read inside the else block of a guard check"
caught "/CheckShapes.swift:31:" "a file read written contentsOf : (a space before the colon)"
caught "/CheckShapes.swift:34:" "an image source opened from an unchecked address"
caught "/CheckShapes.swift:38:" "an image source opened from an address other than the checked one"
caught "/LooseChecks.swift:3:" "a file read after a check compared with == (false == check)"
caught "/LooseChecks.swift:7:" "a file read after a check matched with if case false ="
caught "/LooseChecks.swift:11:" "a file read after a check negated inside !( ... )"
caught "/LooseChecks.swift:16:" "a file read after a guard check compared with !="
caught "/LooseChecks.swift:19:" "a file read of a variable rebound with let after its check"
caught "/LooseChecks.swift:23:" "a file read of a variable rebound with var after its check"
caught "/LooseChecks.swift:28:" "a file read of a variable rebound on the line after its check"
caught "/LooseChecks.swift:33:" "a file read of a variable rebound after its guard check"
caught "/LooseChecks.swift:36:" "a session task with a space before its parenthesis (dataTask (with:)"
caught "/LooseChecks.swift:39:" "an image source opened with a space before its parenthesis"
caught "/LooseChecks.swift:42:" "a session call split after .data( with a comment after it"
caught "/LooseChecks.swift:43:" "the for: line of a session call split after .data( and a comment"
caught "/LooseChecks.swift:46:" "a session call split after .data( on a line with a web address in a string"
caught "/LooseChecks.swift:47:" "the for: line of a session call split on a line with a web address in a string"
caught "/LooseChecks.swift:50:" "a session call after a web address inside a string interpolation (the // is not a comment)"
caught "/LooseChecks.swift:53:" "a session call after // in a string inside an interpolation"
caught "/LooseChecks.swift:57:" "a session call after // in a raw string"
caught "/LooseChecks.swift:61:" "a session task after // in a raw string"
caught "/LooseChecks.swift:64:" "a session call split after .data( and a comment, on a line with a web address inside an interpolation"
caught "/LooseChecks.swift:65:" "the from: line of a session call split on a line with a web address inside an interpolation"
caught "/LooseChecks.swift:69:" "a session call split after .data( and a comment holding a quote"
caught "/LooseChecks.swift:70:" "the for: line of a session call split after .data( and a comment holding a quote"
caught "/FetchComments.swift:3:" "a session call split after .data( and a /* */ comment"
caught "/FetchComments.swift:4:" "the for: line of a session call split after .data( and a /* */ comment"
caught "/FetchComments.swift:7:" "a session call with a /* */ comment between .data( and for:"
caught "/FetchComments.swift:12:" "the for: line of a session call split by a comment-only line"
caught "/FetchComments.swift:17:" "the for: line of a session call split by a /* */ comment over two lines"
caught "/FetchComments.swift:22:" "a session call split after .data( on the line that ends a multi-line string"
caught "/FetchComments.swift:23:" "the for: line of a session call split on the line that ends a multi-line string"
caught "/FetchComments.swift:27:" "a session task with a /* */ comment before its parenthesis"
caught "/ReadShapes.swift:5:" "a file read of a variable given a new value (no let or var) after its guard check"
caught "/ReadShapes.swift:8:" "a file read after a check wrapped in a call (not(check))"
caught "/ReadShapes.swift:12:" "a file read after a check put in an array ([check].count > 0)"
caught "/ReadShapes.swift:17:" "a file read of a variable rebound as the second name of a let after its guard check"
caught "/ReadShapes.swift:21:" "a file read of a variable changed through & between its check and the read"
caught "/ReadShapes.swift:25:" "a file read after a check matched with ~= (false ~= check)"
caught "/ReadShapes.swift:30:" "a file read after a guard check matched with ~= false"
caught "/ReadShapes.swift:33:" "a file read after a check turned around by a member (check.not)"
caught "/ReadShapes.swift:38:" "a file read after a guard check turned around by a member (check.not)"
caught "/ReadShapes.swift:43:" "a file read after a check joined with || on the line before"
caught "/ReadShapes.swift:48:" "a file read of a variable changed inside the check's folder argument"
caught "/ReadShapes.swift:54:" "a file read of a variable a call between the check and the read can change"
caught "/ReadShapes.swift:60:" "a file read after a guard line that changes the variable after its else block"
caught "/ReadShapes.swift:63:" "a file read after a check inside a call whose strings hold parentheses"
caught "/OpenLabel.swift:3:" "a session call whose label ends the line with its colon on the next (.data(for)"
caught "/OpenLabel.swift:4:" "the colon line of a session call split after .data(for"
caught "/OpenLabel.swift:7:" "a session call split after .bytes( from with spaces after it"
caught "/OpenLabel.swift:8:" "the colon line of a session call split after .bytes( from"
caught "/Publisher.swift:3:" "a session publisher (dataTaskPublisher(for:)"
caught "/Publisher.swift:6:" "a session publisher with a space before its parenthesis"
caught "/RegexThenFetch.swift:4:" "a session call split after .data( below a regex literal holding /* (#/.../#)"
caught "/RegexThenFetch.swift:5:" "the for: line after a /* */ comment of a session call split below a regex literal holding /*"
caught "/RegexThenFetch.swift:9:" "a session call split after .data( below a regex literal with two hashes holding /#"
caught "/RegexThenFetch.swift:10:" "the from: line after two /* */ comments of a session call split after .data("
caught "/RegexThenFetch.swift:16:" "a session call split after .data( below a regex literal over several lines holding /*"
caught "/RegexThenFetch.swift:17:" "the for: line of a session call split below a regex literal over several lines"
caught "/RegexThenFetch.swift:22:" "the for: line after a /* */ comment of a session call split below a bare regex literal holding /*"
caught "/MotionOpen.swift:3:" "AVURLAsset(url:) opening an unchecked address (AVFoundation streams a web address past the byte limits)"
caught "/MotionOpen.swift:6:" "AVAsset(url:) opening an unchecked address"
caught "/MotionOpen.swift:9:" "AVPlayerItem(url:) opening an unchecked address"
caught "/MotionOpen.swift:12:" "AVURLAsset (url : ...) with spaces opening an unchecked address"
caught "/MotionOpen.swift:16:" "AVURLAsset(url:) opening an address other than the checked one"
caught "/MotionOpen.swift:19:" "AVURLAsset(url:) in a closure opening each address it is handed"
caught "/MotionOpen.swift:22:" "AVPlayer(url:) opening an unchecked address"
caught "/MotionOpen.swift:25:" "AVURLAsset.init(url:) opening an unchecked address"
caught "/MotionOpen.swift:29:" "AVURLAsset(url:) after a negated folder check"
caught "/RegexThenFetch.swift:21:" "a session call split after .data( below a bare regex literal holding /*"
caught "/BareRegex.swift:4:" "a session call split after .data( below a bare regex literal holding a quote"
caught "/BareRegex.swift:5:" "the for: line of a session call split below a bare regex literal holding a quote"
caught "/BareRegex.swift:9:" "a session call split after .data( below a bare regex literal in parentheses holding /*"
caught "/BareRegex.swift:10:" "the from: line of a session call split below a bare regex literal in parentheses"
caught "/BareRegex.swift:14:" "a session call split after .data( below a line of plain division"
caught "/MotionLines.swift:4:" "AVURLAsset( with url: on the next line opening an unchecked address"
caught "/MotionLines.swift:8:" "AVAsset.init( with url: on the next line opening an unchecked address"
caught "/MotionLines.swift:11:" "AVFragmentedAsset(url:) opening an unchecked address"
caught "/MotionLines.swift:16:" "AVFragmentedAsset( with a comment line before url: opening an unchecked address"
if print -r -- "$out" | grep -qE '/MotionLines\.swift:(19|20):'; then
  print -r -- "FAIL the guard flagged AVURLAsset( with URL(fileURLWithPath:) on the next line"; fail=1
fi
caught "/LogoVideo.swift:3:" "AVURLAsset(url:) in an extension of ArtistLogo in another file"
caught "/LyricVideoStore.swift:2:" "a full-size lyric cover decode with CGImageSourceCreateImageAtIndex"
caught "/LyricVideoRenderer.swift:2:" "a full-size lyric cover decode with UIImage(contentsOfFile:)"
caught "/LyricClipRenderer.swift:2:" "a full-size lyric cover decode with UIImage(data:)"
if print -r -- "$out" | grep -qE '/ImageStore\.swift:5:'; then
  print -r -- "FAIL the guard flagged ImageStore's own disk-cache read"; fail=1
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
rm -rf $tmpdir/gone; cp -R $tmpdir/good $tmpdir/gone
plant $tmpdir/gone/Backend/Search/SearchProvider.swift 'enum SearchHTTP {}'
out=$(sh $guard $tmpdir/gone 2>&1)
[[ $? -ne 0 ]] || { print -r -- "FAIL the guard passed with no enum ArtistLogo anywhere"; fail=1 }
motion=$app/Backend/Artwork/AnimatedArtworkService.swift
grep -qF 'ITunesProvider.results(.lookup, ["id": storeID, "country": "us"], what: "album link")' $motion || { print -r -- "FAIL the motion cover's iTunes lookup by store id does not go through ITunesProvider.results with the US store it had"; fail=1 }
grep -qF 'ITunesProvider.results(.search, ["term": term, "media": "music", "limit": "10", "country": "us"], what: "album link")' $motion || { print -r -- "FAIL the motion cover's iTunes album search does not go through ITunesProvider.results with the query it had"; fail=1 }
out=$(sh $guard 2>&1) || { print -r -- "FAIL the app has an uncapped artwork download, an unguarded artwork file read or a full-size lyric cover decode:"; print -r -- "$out"; fail=1 }
exit $fail
