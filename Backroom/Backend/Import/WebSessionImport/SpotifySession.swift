import Foundation

@MainActor
enum SpotifySession {
    private static let pageCap = 60
    private static let playlistCap = 300

    enum Outcome {
        case anonymous
        case lists([ImportedList])
        case failed(Notice?)
    }

    private struct Answer {
        let data: Data
        let status: Int
        let retryAfter: String?
    }

    private static func get(_ url: URL, token: String) async -> Answer? {
        guard url.scheme == "https", url.host == SpotifyLibrary.host else { return nil }
        var request = URLRequest(url: url)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.timeoutInterval = 12
        NetworkActivity.note(request.url, "Spotify import")
        guard let (data, response) = try? await URLSession.shared.data(for: request), let http = response as? HTTPURLResponse else { return nil }
        return Answer(data: data, status: http.statusCode, retryAfter: http.value(forHTTPHeaderField: "Retry-After"))
    }

    static func token(code: String, attempt: SpotifySignIn.Attempt) async -> String? {
        var request = URLRequest(url: SpotifySignIn.tokenAddress)
        request.httpMethod = "POST"
        request.httpBody = SpotifySignIn.tokenBody(code: code, attempt: attempt)
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 12
        NetworkActivity.note(request.url, "Spotify sign-in")
        guard let (data, response) = try? await URLSession.shared.data(for: request),
              (response as? HTTPURLResponse)?.statusCode == 200 else { return nil }
        return SpotifySignIn.token(from: data)
    }

    static func isSignedIn(token: String) async -> Bool {
        guard let url = URL(string: "https://api.spotify.com/v1/me"), let answer = await get(url, token: token) else { return false }
        return answer.status == 200
    }

    private static func pages<Item: Equatable>(_ first: URL, token: String, progress: (String) -> Void,
                                               problem: inout SpotifyImportProblem?,
                                               _ read: (Data) -> SpotifyLibrary.Page<Item>?) async -> [Item]? {
        var items: [Item] = []
        var url: URL? = first
        var refusals = 0
        var pagesRead = 0
        while pagesRead < pageCap, let current = url {
            guard let answer = await get(current, token: token) else {
                problem = .unreachable
                return items.isEmpty ? nil : items
            }
            if answer.status == 429 {
                refusals += 1
                let retryAfter = ImportPace.retryAfter(answer.retryAfter, now: Date())
                guard let wait = SpotifyImportProblem.wait(retryAfter: retryAfter, refusals: refusals) else {
                    problem = SpotifyImportProblem.of(status: answer.status, retryAfter: retryAfter)
                    return items.isEmpty ? nil : items
                }
                progress("Spotify asked Backroom to wait \(Int(wait.rounded(.up))) s…")
                await Work.pause(wait)
                continue
            }
            refusals = 0
            pagesRead += 1
            guard answer.status == 200, let page = read(answer.data) else {
                problem = SpotifyImportProblem.of(status: answer.status, retryAfter: nil) ?? .answered(status: answer.status)
                return items.isEmpty ? nil : items
            }
            items += page.items
            url = page.next
        }
        return items
    }

    static func read(token: String, progress: @escaping (String) -> Void) async -> Outcome {
        guard await isSignedIn(token: token) else { return .anonymous }
        if let read = await ImportModuleRead.read(service: "spotify", bearer: token, progress: progress) { return .lists(read) }
        var lists: [ImportedList] = []
        var problem: SpotifyImportProblem?
        progress("Reading \(SpotifyLibrary.likedName)…")
        if let liked = await pages(SpotifyLibrary.likedAddress, token: token, progress: progress, problem: &problem, SpotifyLibrary.tracks),
           !liked.isEmpty {
            lists.append(ImportedList(name: SpotifyLibrary.likedName, songs: liked))
        }
        let playlists = await pages(SpotifyLibrary.playlistsAddress, token: token, progress: progress, problem: &problem,
                                    SpotifyLibrary.playlists) ?? []
        let wanted = playlists.prefix(playlistCap)
        for (index, playlist) in wanted.enumerated() {
            if case .limited = problem { break }
            progress("Reading \(playlist.name) (\(index + 1) of \(wanted.count))…")
            guard let url = SpotifyLibrary.tracksAddress(playlist: playlist.id),
                  let songs = await pages(url, token: token, progress: progress, problem: &problem, SpotifyLibrary.tracks),
                  !songs.isEmpty else { continue }
            lists.append(ImportedList(name: playlist.name, songs: songs))
        }
        return lists.isEmpty ? .failed(problem?.notice) : .lists(lists)
    }
}
