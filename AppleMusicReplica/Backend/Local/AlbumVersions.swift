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

    private static let verdicts = Store<String, Bool>(StorePolicy(
        name: "SoundMatch",
        version: 1,
        memoryLimit: 2000,
        isFresh: { _, _ in true }
    ))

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

    private static func pairKey(_ track: MediaItem, _ other: MediaItem, titleIsNew: Bool) -> String {
        "\(track.id)|\(other.id)|\(titleIsNew ? 1 : 0)"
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
                guard case .fresh(let isSame) = verdicts.cached(pairKey(track, other, titleIsNew: titleIsNew)) else { return nil }
                if isSame { same = true; break }
            }
            if !same { kept.append(track) }
        }
        return kept
    }

    static func extras(of version: LocalAlbum, beside regular: LocalAlbum) async -> [MediaItem] {
        guard version.id != regular.id else { return version.tracks }
        let regularTitles = Set(regular.tracks.map { songKey($0.title) })
        var kept: [MediaItem] = []
        for track in version.tracks {
            guard let url = track.source.localFileURL else { kept.append(track); continue }
            let titleIsNew = !regularTitles.contains(songKey(track.title))
            var same = false
            for other in candidates(for: track, in: regular) {
                guard let otherURL = other.source.localFileURL else { continue }
                let isSame = (try? await verdicts.value(pairKey(track, other, titleIsNew: titleIsNew)) { _ in
                    await sameSound(url, otherURL, titleIsNew: titleIsNew)
                }) ?? false
                if isSame { same = true; break }
            }
            if !same { kept.append(track) }
        }
        return kept
    }

    nonisolated private static func sameSound(_ a: URL, _ b: URL, titleIsNew: Bool) async -> Bool {
        await Work.background(.utility) {
            guard let first = await SoundMatch.load(a), let second = await SoundMatch.load(b) else { return false }
            return SoundMatch.compare(first, second, titleIsNew: titleIsNew).isSame
        }
    }
}
