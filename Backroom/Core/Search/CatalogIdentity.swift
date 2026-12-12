import Foundation

enum CatalogMerge {
    static func matchKey(title: String, artist: String) -> String {
        "\(normalizedTitle(title))|\(artistKey(artist))"
    }

    static func artistKey(_ raw: String) -> String {
        key(folded(leadingArtist(raw)), fallback: raw)
    }

    static func creditedArtists(_ raw: String) -> [String] {
        var rest = Substring(raw)
        var names: [String] = []
        while let marker = firstCreditMarker(in: rest) {
            names.append(String(rest[..<marker.lowerBound]))
            rest = rest[marker.upperBound...]
        }
        names.append(String(rest))
        return names.map { key(folded($0), fallback: $0) }.filter { !$0.isEmpty }
    }

    static func folded(_ raw: String) -> String {
        raw.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
            .replacingOccurrences(of: "['\u{2019}]", with: "", options: .regularExpression)
    }

    private static let creditMarkers = [" & ", ", ", " feat. ", " feat ", " ft. ", " ft ",
                                        " featuring ", " with ", " x "]

    static func leadingArtist(_ raw: String) -> String {
        let text = Substring(raw)
        return text[..<(firstCreditMarker(in: text)?.lowerBound ?? text.endIndex)].trimmingCharacters(in: .whitespaces)
    }

    private static func firstCreditMarker(in text: Substring) -> Range<Substring.Index>? {
        creditMarkers.compactMap { text.range(of: $0, options: .caseInsensitive) }.min { $0.lowerBound < $1.lowerBound }
    }

    static func guestCreditBase(of credit: String, among credits: [String]) -> String? {
        let lead = folded(leadingArtist(credit))
        guard lead != folded(credit) else { return nil }
        return credits.first { folded($0) == lead }
    }

    static func artistID(named name: String, among rows: [(id: String?, name: String?)]) -> String? {
        let wanted = folded(name).trimmingCharacters(in: .whitespaces)
        return rows.first { row in
            row.id != nil && row.name.map { folded($0).trimmingCharacters(in: .whitespaces) == wanted } == true
        }?.id
    }

    private static let fillerWords: Set<String> = ["the", "a", "an", "and", "of"]

    static func normalizedTitle(_ raw: String) -> String {
        var text = folded(raw)
        text = droppingReleaseParentheticals(in: text)
            .replacingOccurrences(of: #"\s+official( music)? (video|audio)\s*$"#, with: "", options: .regularExpression)
        while let dash = text.range(of: " - ", options: .backwards),
              namesOnlyARelease(text[dash.upperBound...]) {
            text = String(text[..<dash.lowerBound])
        }
        return key(text, fallback: raw)
    }

    private static func key(_ cut: String, fallback raw: String) -> String {
        let kept = words(cut)
        if !kept.isEmpty { return kept.joined(separator: " ") }
        let rest = cut.trimmingCharacters(in: .whitespacesAndNewlines)
        return rest.isEmpty ? folded(raw).trimmingCharacters(in: .whitespacesAndNewlines) : rest
    }

    private static func droppingReleaseParentheticals(in text: String) -> String {
        var output = ""
        var index = text.startIndex
        while index < text.endIndex {
            let character = text[index]
            guard character == "(" || character == "[" else {
                output.append(character)
                index = text.index(after: index)
                continue
            }
            let closing: Character = character == "(" ? ")" : "]"
            guard let end = text[index...].firstIndex(of: closing) else {
                output.append(contentsOf: text[index...])
                break
            }
            let inner = text[text.index(after: index)..<end]
            output += namesAnotherRecording(inner) ? " \(inner) " : " "
            index = text.index(after: end)
        }
        return output
    }

    static let otherVersionWords: Set<String> = [
        "remix", "remixes", "rmx", "bootleg", "mashup", "rework",
        "live", "acoustic", "unplugged", "instrumental", "karaoke", "acapella", "cappella",
        "cover", "demo", "session", "sessions", "slowed", "sped", "reverb", "nightcore", "8d", "mixed",
    ]

    private static let variationMarkers = otherVersionWords.union(["part", "parts", "pt"])

    private static let releaseMarkers: Set<String> = [
        "remaster", "remastered", "remastering", "version", "edit", "mix",
        "mono", "stereo", "explicit", "deluxe", "bonus",
        "feat", "ft", "featuring",
    ]

    private static func namesOnlyARelease(_ suffix: Substring) -> Bool {
        let parts = tokens(suffix)
        return parts.contains { releaseMarkers.contains($0) }
            && !parts.contains { variationMarkers.contains($0) }
    }

    private static func namesAnotherRecording(_ inner: Substring) -> Bool {
        tokens(inner).contains { variationMarkers.contains($0) }
    }

    private static func tokens(_ text: some StringProtocol) -> [String] {
        text.lowercased().split(whereSeparator: { !$0.isLetter && !$0.isNumber }).map(String.init)
    }

    private static func words(_ text: String) -> [String] {
        tokens(text).filter { !fillerWords.contains($0) }
    }
}

enum AlbumArtistTarget: Equatable {
    case online(id: String, name: String)
    case library(String)
    case none

    static func resolve(tapped: String, credits: [String], artistID: String?,
                        inLibrary: (String) -> Bool) -> AlbumArtistTarget {
        let isLead = credits.count <= 1
            || credits.first.map { CatalogMerge.folded($0) == CatalogMerge.folded(tapped) } == true
        if isLead, let artistID, !artistID.isEmpty { return .online(id: artistID, name: tapped) }
        return inLibrary(tapped) ? .library(tapped) : .none
    }
}

enum SongVideoPairs {
    static func partners(titles: [String], isVideo: [Bool]) -> [Int: Int] {
        let keys = titles.map(CatalogMerge.normalizedTitle)
        var freeVideos: [String: [Int]] = [:]
        for index in titles.indices where isVideo[index] { freeVideos[keys[index], default: []].append(index) }
        var pairs: [Int: Int] = [:]
        for index in titles.indices where !isVideo[index] {
            guard var videos = freeVideos[keys[index]], !videos.isEmpty else { continue }
            pairs[index] = videos.removeFirst()
            freeVideos[keys[index]] = videos
        }
        return pairs
    }

    static func queue(titles: [String], isVideo: [Bool], videoPicked: (Int) -> Bool,
                      tapped: Int?) -> (kept: [Int], tapped: Int?) {
        let pairs = partners(titles: titles, isVideo: isVideo)
        let pairedVideos = Set(pairs.values)
        var kept: [Int] = []
        var start: Int?
        for index in titles.indices where !pairedVideos.contains(index) {
            let chosen = pairs[index].flatMap { videoPicked(index) ? $0 : nil } ?? index
            if index == tapped { start = kept.count }
            kept.append(chosen)
        }
        return (kept, start)
    }
}

enum AlbumEditions {
    static func group<Item>(_ items: [Item], title: (Item) -> String, artists: (Item) -> Set<String>,
                            trackCount: (Item) -> Int?, id: (Item) -> String,
                            editionKey: (String) -> String) -> [[Item]] {
        var groups: [[Item]] = []
        var byTitle: [String: [Int]] = [:]
        for item in items {
            let key = editionKey(title(item))
            let credits = artists(item)
            let match = key.isEmpty || credits.isEmpty ? nil : byTitle[key]?.first { index in
                !artists(groups[index][0]).isDisjoint(with: credits)
            }
            if let match {
                groups[match].append(item)
            } else {
                byTitle[key, default: []].append(groups.count)
                groups.append([item])
            }
        }
        return groups.map { list in
            list.sorted { a, b in
                let left = trackCount(a) ?? .max, right = trackCount(b) ?? .max
                if left != right { return left < right }
                if title(a).count != title(b).count { return title(a).count < title(b).count }
                return id(a) < id(b)
            }
        }
    }

    static func members<Item>(of groups: [[Item]], id: (Item) -> String) -> [String: [String]] {
        var seen = Set<String>()
        var found: [String: [String]] = [:]
        for group in groups {
            let ids = group.map(id)
            for member in ids where seen.insert(member).inserted && ids.count > 1 {
                found[member] = ids
            }
        }
        return found
    }

    static func otherAlbums<Item>(_ items: [Item], besides album: Item, title: (Item) -> String,
                                  artists: (Item) -> Set<String>, editionKey: (String) -> String) -> [Item] {
        let key = editionKey(title(album)), credits = artists(album)
        guard !key.isEmpty, !credits.isEmpty else { return items }
        return items.filter { editionKey(title($0)) != key || artists($0).isDisjoint(with: credits) }
    }

    static func distinct<Item>(_ items: [Item], title: (Item) -> String, artist: (Item) -> String,
                               isExplicit: (Item) -> Bool, source: (Item) -> String) -> [Item] {
        var sources: [String: String] = [:]
        return items.filter { item in
            let lead = CatalogMerge.folded(CatalogMerge.leadingArtist(artist(item))).lowercased()
            let full = CatalogMerge.folded(title(item)).lowercased()
            let key = [lead, full, isExplicit(item) ? "e" : ""].joined(separator: "\u{1}")
            let from = source(item)
            if let first = sources[key] { return first == from }
            sources[key] = from
            return true
        }
    }
}

enum LibraryTwin {
    struct Song: Hashable {
        let title: String
        let artists: [String]
        var album: String? = nil
        var fileName: String? = nil
    }

    static func matches(_ wanted: Song, in songs: [Song], title: (String) -> String,
                        version: (String) -> Int, editionKey: (String) -> String) -> [Int] {
        let album = name(wanted.album ?? "")
        return sameSong(wanted, in: songs, title: title, version: version, editionKey: editionKey).filter {
            name(songs[$0].album ?? "") == album || (wanted.fileName != nil && songs[$0].fileName == wanted.fileName)
        }
    }

    static func sameSong(_ wanted: Song, in songs: [Song], title: (String) -> String,
                         version: (String) -> Int, editionKey: (String) -> String) -> [Int] {
        var names: [String: String] = [:]
        var titles: [String: String] = [:]
        func folded(_ raw: String) -> String {
            if let known = names[raw] { return known }
            let made = name(raw)
            names[raw] = made
            return made
        }
        func foldedTitle(_ raw: String) -> String {
            if let known = titles[raw] { return known }
            let made = folded(title(raw))
            titles[raw] = made
            return made
        }
        let artists = Set(wanted.artists.map(folded).filter { !$0.isEmpty })
        let wantedTitle = foldedTitle(wanted.title)
        guard !artists.isEmpty, !wantedTitle.isEmpty else { return [] }
        let wantedVersion = version(wanted.title)
        let wantedAlbum = folded(wanted.album ?? "")
        var sameAlbum: [Int] = []
        var elsewhere: [Int] = []
        for (index, song) in songs.enumerated() {
            guard song.artists.contains(where: { artists.contains(folded($0)) }),
                  foldedTitle(song.title) == wantedTitle,
                  !RecordingPick.otherEdition(wanted.album, song.album, editionKey: editionKey) else { continue }
            let number = version(song.title)
            if wantedVersion > 0, number > 0, number != wantedVersion { continue }
            if folded(song.album ?? "") == wantedAlbum { sameAlbum.append(index) } else { elsewhere.append(index) }
        }
        return sameAlbum + elsewhere
    }

    private static func name(_ raw: String) -> String {
        CatalogMerge.folded(raw).trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

enum RecordingPick {
    static let rulesVersion = 5
    static let lengthSlack: TimeInterval = 2

    struct Song {
        let title: String
        let artist: String
        var album: String? = nil
        var duration: TimeInterval? = nil
    }

    struct Result {
        let index: Int
        let ownVersion: Bool
        let audios: Int
    }

    static func otherVersion(_ wantedSong: Song, _ candidate: Song) -> Bool {
        switch lengthFits(wantedSong, candidate) {
        case true?: return false
        case false?: return true
        case nil:
            let a = albumName(wantedSong.album), b = albumName(candidate.album)
            return !a.isEmpty && !b.isEmpty && a != b
        }
    }

    static func otherEdition(_ wantedAlbum: String?, _ album: String?, editionKey: (String) -> String) -> Bool {
        let a = albumName(wantedAlbum), b = albumName(album)
        guard !a.isEmpty, !b.isEmpty, a != b else { return false }
        let key = editionKey(wantedAlbum ?? "")
        return !key.isEmpty && key == editionKey(album ?? "")
    }

    private static func lengthFits(_ wantedSong: Song, _ candidate: Song) -> Bool? {
        guard let a = wantedSong.duration, let b = candidate.duration, a > 0, b > 0 else { return nil }
        return abs(a - b) <= lengthSlack
    }

    private static func albumName(_ title: String?) -> String {
        CatalogMerge.folded(title ?? "")
            .replacingOccurrences(of: #"\s+-\s+(single|ep)\s*$"#, with: "", options: .regularExpression)
            .split { !$0.isLetter && !$0.isNumber }
            .joined(separator: " ")
    }

    private static func sameAlbum(_ wantedSong: Song, _ candidate: Song) -> Bool {
        let a = albumName(wantedSong.album)
        return !a.isEmpty && a == albumName(candidate.album)
    }

    private static func versionPoints(_ wantedSong: Song, _ candidate: Song) -> Int {
        let album = sameAlbum(wantedSong, candidate) ? 2 : 0
        guard let fits = lengthFits(wantedSong, candidate) else { return album }
        return album + (fits ? 3 : -3)
    }

    private static let versionNoise = CatalogMerge.otherVersionWords.union([
        "lyric", "lyrics", "reaction", "tutorial", "edit", "mix", "teaser", "trailer",
    ])

    private static let stopWords: Set<String> = [
        "the", "a", "an", "and", "of", "feat", "ft", "featuring", "with",
        "official", "video", "audio", "hd", "hq", "mv", "topic", "provided",
        "auto", "generated", "by", "records", "music",
    ]

    static func pick(_ wantedSong: Song, from candidates: [Song]) -> Result? {
        let queryTitle = wanted(wantedSong.title)
        let wholeTitle = words(CatalogMerge.normalizedTitle(wantedSong.title))
        var best: (index: Int, rank: (Int, Int, Int, Int))?
        var audios = 0
        for (index, candidate) in candidates.enumerated()
        where (queryTitle.isEmpty || !queryTitle.isDisjoint(with: words(candidate.title)))
            && sharesArtist(wantedSong, candidate) {
            let score = score(wantedSong, candidate)
            guard score >= 3 else { continue }
            let whole = wholeTitle.isSubset(of: words(CatalogMerge.normalizedTitle(candidate.title)))
            let clean = unwantedWords(wantedSong, candidate) == 0
            if whole && clean { audios += 1 }
            let rank = (whole ? 1 : 0, clean ? 1 : 0, versionPoints(wantedSong, candidate), score)
            if best.map({ rank > $0.rank }) ?? true {
                best = (index, rank)
            }
        }
        guard let best else { return nil }
        let chosen = candidates[best.index]
        let fits = lengthFits(wantedSong, chosen)
        let ownVersion = fits ?? sameAlbum(wantedSong, chosen)
        return Result(index: best.index, ownVersion: ownVersion, audios: audios)
    }

    private static func sharesArtist(_ song: Song, _ candidate: Song) -> Bool {
        let leadArtist = wanted(CatalogMerge.leadingArtist(song.artist))
        guard !leadArtist.isEmpty else { return true }
        return leadArtist.isSubset(of: words(candidate.artist).union(words(candidate.title)))
    }

    private static func score(_ song: Song, _ candidate: Song) -> Int {
        let queryTitle = wanted(song.title)
        let queryArtist = wanted(song.artist)
        let candidateTitle = words(candidate.title)
        let candidateArtist = words(candidate.artist)

        var score = 0
        score += queryTitle.intersection(candidateTitle).count
        score += queryArtist.intersection(candidateArtist.union(candidateTitle)).count * 2

        return score - unwantedWords(song, candidate) * 3
    }

    private static func unwantedWords(_ song: Song, _ candidate: Song) -> Int {
        let queried = wanted(song.title).union(wanted(song.artist))
        return words(candidate.title).filter { versionNoise.contains($0) && !queried.contains($0) }.count
    }

    private static func words(_ text: String) -> Set<String> {
        let lowered = text.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: nil)
        return Set(lowered.split { !$0.isLetter && !$0.isNumber }.map(String.init))
    }

    private static func wanted(_ text: String) -> Set<String> {
        let all = words(text)
        let kept = all.subtracting(stopWords)
        return kept.isEmpty ? all : kept
    }
}
