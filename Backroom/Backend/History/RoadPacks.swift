import Foundation
import Observation

@MainActor
@Observable
final class NetworkActivity {
    static let shared = NetworkActivity()

    @ObservationIgnored private let file = SavedFile<[NetworkVisit]>("Network Activity.json", format: .json)
    private(set) var visits: [NetworkVisit] = []

    private init() {
        visits = file.value ?? []
    }

    func record(host: String, purpose: String, requests: Int = 1, bytes: Int = 0, title: String? = nil) {
        visits = NetworkLedger.adding(NetworkVisit(host: host, purpose: purpose, requests: requests, bytes: bytes, at: Date(),
                                                   title: title), to: visits)
        file.save(visits)
    }
}

@MainActor
@Observable
final class RoadPacks {
    static let shared = RoadPacks(folder: DatabaseStore.folder
        .appendingPathComponent(HistoryStore.folderName, isDirectory: true)
        .appendingPathComponent("Roads", isDirectory: true))

    static let host = "overpass-api.de"
    static let purpose = "Speed-limit packs, by area"
    static let credit = "Speed limits © OpenStreetMap contributors"
    private static let largest = 40_000_000

    enum Problem: Error, Equatable, Sendable {
        case busy, offline, failed
    }

    @ObservationIgnored private let files: SavedFolder<[RoadSegment]>
    @ObservationIgnored private let session: URLSession
    private(set) var progress: (done: Int, of: Int)?
    private(set) var problem: Problem?
    @ObservationIgnored private(set) var cause: (any Error)?
    private(set) var version = 0

    init(folder: URL) {
        files = SavedFolder(directory: folder)
        let configuration = URLSessionConfiguration.ephemeral
        configuration.urlCache = nil
        configuration.httpCookieStorage = nil
        configuration.httpShouldSetCookies = false
        configuration.timeoutIntervalForRequest = 120
        configuration.waitsForConnectivity = false
        session = URLSession(configuration: configuration)
    }

    private static func file(_ tile: RoadTile) -> String { tile.name + ".json" }

    func missing(_ tiles: [RoadTile]) -> [RoadTile] {
        tiles.filter { !files.exists(Self.file($0)) }
    }

    func limits(for tiles: [RoadTile]) async -> RoadLimits {
        let files = files
        var segments: [RoadSegment] = []
        for tile in tiles {
            segments += await files.load(Self.file(tile)) ?? []
        }
        let found = segments
        return await Work.background(.utility) { RoadLimits(found) }
    }

    func download(_ tiles: [RoadTile], onCellular: Bool) async {
        guard progress == nil else { return }
        let wanted = Array(missing(tiles).prefix(RoadTile.mostAsked))
        guard !wanted.isEmpty else { return }
        guard onCellular || NetworkPath.mayPreload(wifiOnly: true) else { return }
        problem = nil
        cause = nil
        progress = (0, wanted.count)
        var sent = 0
        var bytes = 0
        defer { progress = nil }
        for (index, tile) in wanted.enumerated() {
            guard !Task.isCancelled else { break }
            let (result, size) = await fetch(tile)
            sent += 1
            bytes += size
            switch result {
            case .success(let segments):
                files.save(segments, as: Self.file(tile))
                version += 1
                progress = (index + 1, wanted.count)
            case .failure(let problem):
                self.problem = problem
            }
            if case .failure = result { break }
        }
        let middle = wanted[wanted.count / 2]
        let town = await Work.background(.utility) {
            PlaceNames.nearest(latitude: middle.south + RoadTile.side / 2, longitude: middle.west + RoadTile.side / 2)
        }
        NetworkActivity.shared.record(host: Self.host, purpose: Self.purpose, requests: sent, bytes: bytes,
                                      title: town.map { "Downloaded speed limits near \($0)" } ?? "Downloaded speed limits")
    }

    private func fetch(_ tile: RoadTile) async -> (Result<[RoadSegment], Problem>, Int) {
        guard let url = URL(string: "https://\(Self.host)/api/interpreter") else { return (.failure(.failed), 0) }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0"
        request.setValue("Backroom/\(version) (+https://joinbackroom.app; support@joinbackroom.app)", forHTTPHeaderField: "User-Agent")
        let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "-._~"))
        request.httpBody = Data(("data=" + (tile.query.addingPercentEncoding(withAllowedCharacters: allowed) ?? "")).utf8)
        let answer: (Data, URLResponse)
        do {
            answer = try await session.data(for: request)
        } catch {
            cause = error
            return (.failure(error.isCancellation ? .failed : (NetworkPath.isOnline == false ? .offline : .failed)), 0)
        }
        let (data, response) = answer
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard status != 429, status != 504 else { return (.failure(.busy), data.count) }
        let body = data
        let said = await Work.background(.utility) { OverpassRoads.problem(body) }
        guard (200..<300).contains(status), data.count <= Self.largest, said == nil else {
            cause = OverpassFailure(said: said ?? (data.count > Self.largest ? "the answer was too big" : "HTTP \(status)"))
            return (.failure(.failed), data.count)
        }
        let parsed: Result<[RoadSegment], Problem> = await Work.background(.utility) {
            (try? OverpassRoads.parse(body)).map { .success($0) } ?? .failure(.failed)
        }
        if case .failure = parsed { cause = OverpassFailure(said: OverpassRoads.notMapData) }
        return (parsed, data.count)
    }
}
