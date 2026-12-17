import Foundation

@MainActor
enum AlbumVersions {
    nonisolated static func groups(_ albums: [LocalAlbum]) -> [[LocalAlbum]] {
        AlbumEditions.group(albums, title: \.title, artists: { LibraryAlbumIndex.artistKeys($0.artistName) },
                            trackCount: { $0.tracks.count }, id: \.id, editionKey: AlbumEditionKey.key)
    }

    nonisolated static func folded(_ albums: [LocalAlbum]) -> [LocalAlbum] {
        groups(albums).map { $0[0] }
    }

    nonisolated static func versions(of album: LocalAlbum, in albums: [LocalAlbum]) -> [LocalAlbum] {
        groups(albums).first { $0.contains { $0.id == album.id } } ?? [album]
    }

    nonisolated private static func songKey(_ title: String) -> String {
        title.tagFolded.filter { $0.isLetter || $0.isNumber }
    }

    nonisolated private static func candidates(for track: MediaItem, in regular: LocalAlbum) -> [MediaItem] {
        regular.tracks.filter { other in
            guard other.source.localFileURL != nil else { return false }
            guard let a = track.duration, let b = other.duration else { return true }
            return abs(a - b) <= 3
        }
    }

    private struct Kept: Codable, Sendable {
        let ids: Set<String>
        let settled: Bool
    }

    private static let keptMemo = Store<String, Kept>(StorePolicy(
        name: "AlbumVersionExtras",
        version: 1,
        memoryLimit: 200,
        isFresh: { kept, _ in kept.settled },
        persistence: .memory
    ))

    private static func memoKey(_ version: LocalAlbum, _ regular: LocalAlbum) -> String {
        let songs = { (album: LocalAlbum) in
            album.tracks.map { track in
                "\(SameRecording.fileStamp(track.id))~\(track.title)~\(track.duration.map { "\($0)" } ?? "-")~\(track.source.localFileURL?.path ?? "-")"
            }.joined(separator: "/")
        }
        return "\(version.id)|\(regular.id)|\(songs(version))|\(songs(regular))"
    }

    static func shownExtras(of version: LocalAlbum, beside regular: LocalAlbum) -> Set<String>? {
        keptMemo.peek(memoKey(version, regular)).value?.ids
    }

    static func extrasSettled(of version: LocalAlbum, beside regular: LocalAlbum) -> Bool {
        if case .fresh = keptMemo.peek(memoKey(version, regular)) { return true }
        return false
    }

    static func rememberKnownExtras(of version: LocalAlbum, beside regular: LocalAlbum) {
        guard !extrasSettled(of: version, beside: regular),
              let kept = cachedExtras(of: version, beside: regular) else { return }
        keptMemo.put(Kept(ids: Set(kept.map(\.id)), settled: true), for: memoKey(version, regular))
    }

    static func loadExtras(of version: LocalAlbum, beside regular: LocalAlbum) async -> Bool {
        let kept = await extras(of: version, beside: regular)
        guard !Task.isCancelled else { return false }
        let ids = Set(kept.map(\.id))
        let settled = cachedExtras(of: version, beside: regular).map { Set($0.map(\.id)) == ids } ?? false
        keptMemo.put(Kept(ids: ids, settled: settled), for: memoKey(version, regular))
        return true
    }

    static func cachedExtras(of version: LocalAlbum, beside regular: LocalAlbum) -> [MediaItem]? {
        guard version.id != regular.id else { return version.tracks }
        let regularTitles = Set(regular.tracks.map { songKey($0.title) })
        var kept: [MediaItem] = []
        for track in version.tracks {
            guard track.source.localFileURL != nil else { kept.append(track); continue }
            let titleIsNew = !regularTitles.contains(songKey(track.title))
            var same = false
            for other in candidates(for: track, in: regular) {
                guard let isSame = SameRecording.known(track.id, other.id, titleIsNew: titleIsNew) else { return nil }
                if isSame { same = true; break }
            }
            if !same { kept.append(track) }
        }
        return kept
    }

    nonisolated static func complete(_ album: LocalAlbum) -> Bool {
        album.tracks.allSatisfy { track in
            guard let url = track.source.localFileURL else { return false }
            return FileManager.default.fileExists(atPath: url.path)
        }
    }

    static func extras(of version: LocalAlbum, beside regular: LocalAlbum) async -> [MediaItem] {
        guard version.id != regular.id else { return version.tracks }
        let ready = await Work.background(.utility) { complete(version) && complete(regular) }
        guard ready else { return version.tracks }
        let regularTitles = Set(regular.tracks.map { songKey($0.title) })
        var kept: [MediaItem] = []
        for track in version.tracks {
            guard let url = track.source.localFileURL else { kept.append(track); continue }
            let titleIsNew = !regularTitles.contains(songKey(track.title))
            var same = false
            for other in candidates(for: track, in: regular) {
                guard !Task.isCancelled else { return version.tracks }
                guard let otherURL = other.source.localFileURL else { continue }
                let isSame = await SameRecording.check(track.id, url, other.id, otherURL, titleIsNew: titleIsNew)
                if isSame { same = true; break }
            }
            if !same { kept.append(track) }
        }
        return kept
    }

    static func fold(_ deluxe: LocalAlbum, into regular: LocalAlbum) -> DeluxeFold.Plan {
        guard deluxe.id != regular.id else { return .swipe }
        if DeluxeFold.onlyExtras(standard: regular.tracks.map { songKey($0.title) },
                                 deluxe: deluxe.tracks.map { songKey($0.title) }) {
            return .oneAlbum(extras: deluxe.tracks.map(\.id))
        }
        let pairs = foldPairs(deluxe, regular)
        return DeluxeFold.plan(standard: regular.tracks.map(\.id), deluxe: deluxe.tracks.map(\.id)) { standard, song in
            guard let pair = pairs[song], pair.candidates.contains(standard) else { return false }
            return SameRecording.known(song, standard, titleIsNew: pair.titleIsNew)
        }
    }

    static func loadFold(_ deluxe: LocalAlbum, into regular: LocalAlbum) async -> DeluxeFold.Plan {
        let first = fold(deluxe, into: regular)
        guard first == .waiting else { return first }
        let ready = await Work.background(.utility) { complete(deluxe) && complete(regular) }
        guard ready else { return fold(deluxe, into: regular) }
        let pairs = foldPairs(deluxe, regular)
        for song in deluxe.tracks {
            guard let url = song.source.localFileURL, let pair = pairs[song.id] else { continue }
            for other in regular.tracks where pair.candidates.contains(other.id) {
                guard !Task.isCancelled else { return .waiting }
                guard SameRecording.known(song.id, other.id, titleIsNew: pair.titleIsNew) == nil,
                      let otherURL = other.source.localFileURL else { continue }
                _ = await SameRecording.check(song.id, url, other.id, otherURL, titleIsNew: pair.titleIsNew)
            }
            if case .swipe = fold(deluxe, into: regular) { return .swipe }
        }
        return fold(deluxe, into: regular)
    }

    private struct FoldPair {
        let candidates: Set<String>
        let titleIsNew: Bool
    }

    private static func foldPairs(_ deluxe: LocalAlbum, _ regular: LocalAlbum) -> [String: FoldPair] {
        let regularTitles = Set(regular.tracks.map { songKey($0.title) })
        var pairs: [String: FoldPair] = [:]
        for song in deluxe.tracks where song.source.localFileURL != nil && pairs[song.id] == nil {
            pairs[song.id] = FoldPair(candidates: Set(candidates(for: song, in: regular).map(\.id)),
                                      titleIsNew: !regularTitles.contains(songKey(song.title)))
        }
        return pairs
    }

    nonisolated static func catalogFold(standard: [MediaItem], deluxe: [MediaItem]) -> DeluxeFold.Plan {
        let byID = Dictionary(standard.map { ($0.id, $0) } + deluxe.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        return DeluxeFold.plan(standard: standard.map(\.id), deluxe: deluxe.map(\.id)) { a, b in
            guard let left = byID[a], let right = byID[b] else { return false }
            if let one = left.isrc, let two = right.isrc, !one.isEmpty, !two.isEmpty { return one == two }
            guard CatalogMerge.folded(left.title) == CatalogMerge.folded(right.title) else { return false }
            return !RecordingPick.otherVersion(
                RecordingPick.Song(title: left.title, artist: left.artistName, album: left.albumTitle, duration: left.duration),
                RecordingPick.Song(title: right.title, artist: right.artistName, album: right.albumTitle, duration: right.duration))
        }
    }
}

@MainActor
enum SameRecording {
    private static let verdicts = Store<String, Bool>(StorePolicy(
        name: "SoundMatch",
        version: 1,
        memoryLimit: 2000,
        isFresh: { _, _ in true },
        discardAfter: .infinity
    ))

    private static let tries = Store<String, Int>(StorePolicy(
        name: "SoundMatchTries",
        version: 1,
        memoryLimit: 2000,
        isFresh: { _, _ in true }
    ))

    private(set) static var heard = 0
    private static let replacedKey = "amr.soundMatch.replacedFiles.v1"
    private static var replaced = FileDefaults.shared.dictionary(forKey: replacedKey) as? [String: Int] ?? [:]

    static func fileReplaced(_ id: String) {
        filesReplaced([id])
    }

    static func filesReplaced(_ ids: [String]) {
        guard !ids.isEmpty else { return }
        for id in ids { replaced[id, default: 0] += 1 }
        heard += 1
        FileDefaults.shared.set(replaced, forKey: replacedKey)
    }

    private static func key(_ a: String, _ b: String, titleIsNew: Bool) -> String {
        "\(stamped(a))|\(stamped(b))|\(titleIsNew ? 1 : 0)"
    }

    private static func stamped(_ id: String) -> String {
        replaced[id].map { "\(id)#\($0)" } ?? id
    }

    static func fileStamp(_ id: String) -> String {
        stamped(id)
    }

    static func known(_ a: String, _ b: String, titleIsNew: Bool = false) -> Bool? {
        let pair = key(a, b, titleIsNew: titleIsNew)
        if case .fresh(let same) = verdicts.cached(pair) { return same }
        if !titleIsNew, case .fresh(let same) = verdicts.cached(key(b, a, titleIsNew: false)) { return same }
        if gaveUp(pair) || (!titleIsNew && gaveUp(key(b, a, titleIsNew: false))) { return false }
        return nil
    }

    private static func gaveUp(_ pair: String) -> Bool {
        guard case .fresh(let tried) = tries.peek(pair) else { return false }
        return !SoundMatchLimits.shouldTry(after: tried)
    }

    static func check(_ a: String, _ aFile: URL, _ b: String, _ bFile: URL, titleIsNew: Bool = false) async -> Bool {
        if let known = known(a, b, titleIsNew: titleIsNew) { return known }
        let pair = key(a, b, titleIsNew: titleIsNew)
        defer { heard += 1 }
        return (try? await verdicts.value(pair) { _ in
            let tried = await tries.restore(pair) ?? 0
            guard SoundMatchLimits.shouldTry(after: tried) else { throw CancellationError() }
            tries.put(tried + 1, for: pair)
            if let same = await sameSound(aFile, bFile, titleIsNew: titleIsNew) {
                tries.invalidate(pair)
                return same
            }
            throw CancellationError()
        }) ?? false
    }

    nonisolated private static func sameSound(_ a: URL, _ b: URL, titleIsNew: Bool) async -> Bool? {
        await Work.background(.utility) {
            if let first = await SoundMatch.seconds(a), let second = await SoundMatch.seconds(b),
               SoundMatchLimits.lengthsTooFarApart(first, second) { return false }
            guard let first = await SoundMatch.load(a), let second = await SoundMatch.load(b) else { return nil }
            return SoundMatch.compare(first, second, titleIsNew: titleIsNew).isSame
        }
    }
}
