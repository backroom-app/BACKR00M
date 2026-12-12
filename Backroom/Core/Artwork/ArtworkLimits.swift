import Foundation

enum ArtworkLimits {
    static let stillBytes = 20 * 1024 * 1024
    static let motionBytes = 50 * 1024 * 1024
    static let playlistBytes = 1024 * 1024
    static let mostPixels = 50_000_000
    static let longestSide = 12_000
    static let lockScreenPixels = 1560
    static let coverFetchesAtOnce = 4
    static let coverTimeout: TimeInterval = 20
    static let motionVariantSide = 1200

    static func canDecode(width: Int?, height: Int?) -> Bool {
        guard let width, let height, width > 0, height > 0,
              width <= longestSide, height <= longestSide else { return false }
        return width * height <= mostPixels
    }

    static func isMotionVideo(width: Double, height: Double) -> Bool {
        guard width.isFinite, height.isFinite, width > 0, height > 0,
              max(width, height) <= Double(2 * motionVariantSide) else { return false }
        return canDecode(width: Int(width.rounded(.up)), height: Int(height.rounded(.up)))
    }

    static func isMotionAddress(_ url: URL?) -> Bool {
        isWebAddress(url) && url?.scheme?.lowercased() == "https"
    }

    static let motionPieces = 64
    static let motionSeconds: Double = 60
    static let motionCacheBytes = 200_000_000
    static let motionMissSeconds: TimeInterval = 15 * 60
    static let motionRefusalSeconds: TimeInterval = 7 * 24 * 60 * 60
    static let motionCallSeconds: TimeInterval = 20
    static let motionSaveSeconds: TimeInterval = 180

    static func motionMissKeys(albumID: String?, album: String?, artist: String, type: String) -> [String] {
        if let albumID { return ["\(albumID)_\(type)"] }
        return motionAlbumKey(album: album, artist: artist, type: type).map { [$0] } ?? []
    }

    static func motionAlbumKey(album: String?, artist: String, type: String) -> String? {
        guard let album, !album.isEmpty else { return nil }
        return "\(album.lowercased())|\(artist.lowercased())|\(type)"
    }

    struct MotionShown: Equatable, Sendable {
        let albumID: String
        private var songs: Set<String> = []

        init(albumID: String) {
            self.albumID = albumID
        }

        func shows(album: String?, address: String?, storeID: String?, knownAlbumID: String? = nil) -> Bool {
            if !songs.isDisjoint(with: Self.marks(album: album, address: address, storeID: storeID)) { return true }
            guard let album, knownAlbumID == albumID else { return false }
            return songs.contains { $0.hasPrefix("\(album)|") }
        }

        mutating func add(album: String?, address: String?, storeID: String?) {
            songs.formUnion(Self.marks(album: album, address: address, storeID: storeID))
        }

        private static func marks(album: String?, address: String?, storeID: String?) -> [String] {
            guard let album else { return [] }
            return [address.map { "\(album)|cover|\($0)" }, storeID.map { "\(album)|song|\($0)" }].compactMap { $0 }
        }
    }

    static func isMotionLength(seconds: Double) -> Bool {
        !isKnownLength(seconds: seconds) || seconds <= motionSeconds
    }

    static func isKnownLength(seconds: Double) -> Bool {
        seconds.isFinite && seconds > 0
    }

    struct MotionReads: Sendable {
        let wifiOnly: Bool
        private(set) var left = motionBytes

        init(wifiOnly: Bool = false) {
            self.wifiOnly = wifiOnly
        }

        func limit(playlist: Bool) -> Int {
            playlist ? min(playlistBytes, left) : left
        }

        mutating func took(_ count: Int) -> Bool {
            guard count >= 0, count <= left else {
                left = 0
                return false
            }
            left -= count
            return true
        }
    }

    struct MotionLeft: Equatable, Sendable {
        let everything: Bool
        let names: Set<String>
        let keptForOthers: Set<String>?
        let owners: [String: String]
        let albums: [String: String]

        func removes(_ name: String) -> Bool {
            if everything { return true }
            if let keptForOthers { return !keptForOthers.contains(name) }
            return names.contains(name)
        }

        var changes: Bool { everything || keptForOthers != nil || !names.isEmpty }
    }

    static func motionLeft(forgetting moduleID: String, servedMotion: Bool?, owners: [String: String], albums: [String: String],
                           othersServeMotion: Bool) -> MotionLeft {
        let names = Set(owners.filter { $0.value == moduleID }.keys)
        guard servedMotion == true || !names.isEmpty else {
            return MotionLeft(everything: false, names: [], keptForOthers: nil, owners: owners, albums: albums)
        }
        guard othersServeMotion || servedMotion == nil else {
            return MotionLeft(everything: true, names: Set(owners.keys), keptForOthers: nil, owners: [:], albums: [:])
        }
        let others = owners.filter { $0.value != moduleID }
        guard servedMotion == true else {
            let albumIDs = Set(names.compactMap(motionAlbumID))
            return MotionLeft(everything: false, names: names, keptForOthers: nil, owners: others,
                              albums: albums.filter { !albumIDs.contains($0.value) })
        }
        let keptIDs = Set(others.keys.compactMap(motionAlbumID))
        return MotionLeft(everything: false, names: names, keptForOthers: Set(others.keys), owners: others,
                          albums: albums.filter { keptIDs.contains($0.value) })
    }

    private static func motionAlbumID(_ name: String) -> String? {
        name.lastIndex(of: "_").map { String(name[..<$0]) }
    }

    static func lockScreenSide(width: Int?, height: Int?) -> Int {
        guard canDecode(width: width, height: height), let width, let height else { return lockScreenPixels }
        let long = max(width, height), short = min(width, height)
        return min((lockScreenPixels * long + short - 1) / short, long)
    }

    static func isLockScreenCover(width: Int?, height: Int?) -> Bool {
        guard canDecode(width: width, height: height), let width, let height else { return false }
        return min(width, height) <= lockScreenPixels + 1
    }

    static func isGoodAnswer(status: Int?) -> Bool {
        guard let status else { return false }
        return (200..<300).contains(status)
    }

    static func fits(expected: Int64, limit: Int) -> Bool {
        expected < 0 || expected <= Int64(limit)
    }

    static func isWebAddress(_ url: URL?) -> Bool {
        guard let url, let scheme = url.scheme?.lowercased(), scheme == "http" || scheme == "https",
              let host = url.host, !host.isEmpty else { return false }
        return true
    }

    static func playlistAddress(_ line: some StringProtocol, relativeTo playlist: URL) -> URL? {
        let entry = line.trimmingCharacters(in: .whitespaces)
        guard !entry.isEmpty, !entry.hasPrefix("#"), isMotionAddress(playlist),
              let url = URL(string: entry, relativeTo: playlist)?.absoluteURL, isMotionAddress(url) else { return nil }
        return url
    }

    struct Intake: Sendable {
        let limit: Int
        let onlyTooBigRefused: Bool
        private var data = Data()
        private var started = false
        private var ending: Outcome?
        private var tooBig = false

        init(limit: Int, onlyTooBigRefused: Bool = false) {
            self.limit = limit
            self.onlyTooBigRefused = onlyTooBigRefused
        }

        mutating func start(status: Int?, expected: Int64) -> Bool {
            guard !started, ending == nil, limit >= 0, isGoodAnswer(status: status),
                  fits(expected: expected, limit: limit) else {
                if !started, ending == nil, isGoodAnswer(status: status) { tooBig = !fits(expected: expected, limit: limit) }
                ending = ending ?? (isServerError(status: status) ? .failed : .refused)
                return false
            }
            started = true
            if expected > 0 { data.reserveCapacity(Int(expected)) }
            return true
        }

        mutating func add(_ chunk: Data) -> Bool {
            guard started, ending == nil, chunk.count <= limit - data.count else {
                if started, ending == nil { tooBig = true }
                ending = ending ?? .refused
                data = Data()
                return false
            }
            data.append(chunk)
            return true
        }

        mutating func finish(failed: Bool, cancelled: Bool = false, timedOut: Bool = false) -> Outcome {
            let outcome = ended(failed: failed, cancelled: cancelled, timedOut: timedOut)
            return onlyTooBigRefused && outcome == .refused && !tooBig ? .failed : outcome
        }

        private mutating func ended(failed: Bool, cancelled: Bool, timedOut: Bool) -> Outcome {
            defer { data = Data() }
            if let ending { return ending }
            if cancelled || timedOut { return .refused }
            if failed { return .failed }
            return started ? .data(data) : .refused
        }
    }

    enum Outcome: Equatable, Sendable {
        case data(Data)
        case refused
        case failed

        var data: Data? {
            guard case .data(let data) = self else { return nil }
            return data
        }

        var isWorthRetrying: Bool { self == .failed }
    }

    static func isServerError(status: Int?) -> Bool {
        guard let status else { return false }
        return (500..<600).contains(status)
    }
}

extension ArtworkLimits {
    static let decodeBuckets = [192, 384, 512, 768, 1024, 1400]

    static func decodeBucket(_ pixels: Int) -> Int {
        decodeBuckets.first { $0 >= pixels } ?? pixels
    }

    static let largestReuse = 2

    static func isReusable(_ size: Int, for pixels: Int) -> Bool {
        size >= pixels && size <= pixels * largestReuse
    }

    static func reusableSize(_ cached: some Sequence<Int>, for pixels: Int) -> Int? {
        cached.filter { isReusable($0, for: pixels) }.min()
    }

    static let pickedCoverSide = 2048

    static func pickedCoverSize(width: Int?, height: Int?) -> (width: Int, height: Int)? {
        guard canDecode(width: width, height: height), let width, let height else { return nil }
        let long = max(width, height)
        guard long > pickedCoverSide else { return (width, height) }
        return (max(1, (width * pickedCoverSide + long / 2) / long), max(1, (height * pickedCoverSide + long / 2) / long))
    }

    static func keepsPickedCover(width: Int?, height: Int?, bytes: Int) -> Bool {
        guard canDecode(width: width, height: height), let width, let height else { return false }
        return max(width, height) <= pickedCoverSide && bytes <= stillBytes
    }
}
