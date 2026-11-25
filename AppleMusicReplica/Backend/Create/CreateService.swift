import AVFoundation
import Foundation

/// The Create tab's backend: Supabase Auth, its REST API and the three Edge
/// Functions (`sign-upload`, `sign-play`, `delete-account`), over plain
/// URLSession — the whole contract is a handful of JSON calls, so no SDK.
/// Audio lives in Cloudflare R2; the functions hand out short-lived URLs.
@MainActor
final class CreateService: ObservableObject {
    static let shared = CreateService()

    // Public by design: RLS on every table is what protects the data.
    private let base = URL(string: "https://vijczwrpucywnpjxfoex.supabase.co")!
    private let apiKey = "sb_publishable_ewKOm3nu2vOjjPqr2zwmZg_lqT7ieyb"

    struct Session: Codable {
        var accessToken: String
        var refreshToken: String
        var expiresAt: Date
        var email: String?
    }

    struct Drop: Codable, Identifiable, Hashable {
        let id: String
        var title: String
        /// PostgREST embedded count of uploaded tracks: `[{"count": n}]`.
        var tracks: [Count]? = nil
        struct Count: Codable, Hashable { let count: Int }
        var trackCount: Int { tracks?.first?.count ?? 0 }
    }

    struct Track: Codable, Identifiable, Hashable {
        let id: String
        let drop_id: String
        let title: String
        let artist_text: String?
        let duration_s: Double?
    }

    struct APIError: LocalizedError {
        let message: String
        var status: Int? = nil
        var serverText: String? = nil
        var errorDescription: String? { message }
    }

    enum AuthAction { case signIn, signUp, reset }

    static func friendlyMessage(for error: Error, action: AuthAction) -> String {
        if let api = error as? APIError, api.status == nil { return api.message }
        let status = (error as? APIError)?.status
        if status == 429 { return "Too many attempts. Try again in a few minutes." }
        if action == .signIn, status == 400 { return "Wrong email or password." }
        switch action {
        case .signIn: return "Couldn't sign in. Try again."
        case .signUp: return "Couldn't create the account. Try again."
        case .reset: return "Couldn't send the email. Try again."
        }
    }

    @Published private(set) var session: Session?

    private static let keychainAccount = "create.session"

    private init() {
        if let raw = Self.keychainString(Self.keychainAccount),
           let saved = try? JSONDecoder().decode(Session.self, from: Data(raw.utf8)) {
            session = saved
        }
    }

    var isSignedIn: Bool { session != nil }

    private static func keychainString(_ account: String) -> String? {
        KeychainStore.moveFileValueToKeychain(account: account)
        return KeychainStore.rawRead(account: account)
    }

    // MARK: - Auth (email one-time code)

    /// `create: false` for sign-in, so a typo'd address doesn't make a new account.
    func sendCode(to email: String, create: Bool = true) async throws {
        _ = try await call("auth/v1/otp?redirect_to=\(Self.callback)",
                           body: ["email": email, "create_user": create], auth: false)
    }

    /// Where the email's link lands: Auth verifies it, then redirects here
    /// with the session in the fragment (allow-listed in Auth → URL Configuration).
    static let callback = "backroom://auth-callback"
    @Published var callbackError: String?

    func handleCallback(_ url: URL) {
        var f = URLComponents()
        f.query = url.fragment
        let v = { (k: String) in f.queryItems?.first(where: { $0.name == k })?.value
            ?? URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems?.first(where: { $0.name == k })?.value }
        guard let access = v("access_token"), let refresh = v("refresh_token") else {
            callbackError = v("error_description") ?? "That sign-in link didn't work. Send a new one."
            return
        }
        let s = Session(accessToken: access, refreshToken: refresh,
                        expiresAt: Date().addingTimeInterval(Double(v("expires_in") ?? "") ?? 3600),
                        email: nil)
        session = s
        callbackError = nil
        if let json = try? JSONEncoder().encode(s) {
            KeychainStore.rawSave(String(decoding: json, as: UTF8.self), account: Self.keychainAccount)
        }
    }

    func verify(email: String, code: String) async throws {
        let token = code.trimmingCharacters(in: .whitespacesAndNewlines)
        let data = try await call("auth/v1/verify", body: ["type": "email", "email": email, "token": token], auth: false)
        try store(tokenResponse: data, email: email)
        remember(email: email)
    }

    func signIn(email: String, password: String) async throws {
        let data = try await call("auth/v1/token?grant_type=password",
                                  body: ["email": email, "password": password], auth: false)
        try store(tokenResponse: data, email: email)
        remember(email: email, password: password)
    }

    /// Pre-fills the sign-in form with the last credentials that worked.
    /// The password is kept only in Debug builds (a testing convenience).
    var savedEmail: String { Self.keychainString("create.email") ?? "" }
    var savedPassword: String {
        #if DEBUG
        KeychainStore.read(account: "create.password") ?? ""
        #else
        ""
        #endif
    }

    func remember(email: String, password: String? = nil) {
        KeychainStore.rawSave(email, account: "create.email")
        #if DEBUG
        if let password { KeychainStore.save(password, account: "create.password") }
        #endif
    }

    /// With "Confirm email" off in Auth (no mail needed while testing) the
    /// response carries a session; with it on, the user must confirm first.
    func signUp(email: String, password: String) async throws {
        let data = try await call("auth/v1/signup", body: ["email": email, "password": password], auth: false)
        guard (try? JSONSerialization.jsonObject(with: data) as? [String: Any])?["access_token"] != nil else {
            throw APIError(message: "Check your email to confirm the account, then sign in.")
        }
        try store(tokenResponse: data, email: email)
        remember(email: email, password: password)
    }

    func sendPasswordReset(to email: String) async throws {
        _ = try await call("auth/v1/recover", body: ["email": email], auth: false)
    }

    /// `purge: false` is for an expired session: the user didn't ask to leave,
    /// so their history and playlists stay as they are.
    func signOut(purge: Bool = true) {
        let token = session?.accessToken
        let email = session?.email
        session = nil
        KeychainStore.rawDelete(account: Self.keychainAccount)
        if let token {
            // Not `call`: it refreshes an expiring token, and refresh() calls signOut() on failure.
            var req = URLRequest(url: URL(string: "auth/v1/logout?scope=local", relativeTo: base)!)
            req.httpMethod = "POST"
            req.setValue(apiKey, forHTTPHeaderField: "apikey")
            req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
            Task { [req] in _ = try? await URLSession.shared.data(for: req) } // best effort, never blocks sign-out
        }
        if purge { purgeLocalCreateData(artist: email) }
    }

    /// Removes this account's uploads from the device: queue, saved session,
    /// history, playlists, cached audio and queued scrobbles. Playback stops
    /// first if it is an upload.
    func purgeLocalCreateData(artist email: String?) {
        let player = MusicBackend.shared.player
        let isCreate: (MediaItem) -> Bool = { $0.source.isCreateTrack }

        let known: [MediaItem] = player.queue + PlayHistoryStore.shared.entries.map(\.item)
        let playlistItems: [MediaItem] = PlaylistStore.shared.playlists.flatMap(\.items)
        for id in Set((known + playlistItems).filter(isCreate).map(\.id)) {
            if let file = PreloadStore.fileURL(for: id) { PreloadStore.remove(file) }
        }

        if let current = player.currentTrack, isCreate(current) { player.reset() }
        if player.queue.contains(where: isCreate) {
            let position = player.queue.prefix(player.queuePosition).filter { !isCreate($0) }.count
            player.setQueue(player.queue.filter { !isCreate($0) }, position: position)
            player.persistSession()
        }
        if let saved = PlaybackSessionStore.shared.load(),
           saved.track.source.isCreateTrack || saved.queue.contains(where: isCreate) {
            PlaybackSessionStore.shared.clear()
        }

        PlayHistoryStore.shared.removeEntries { isCreate($0.item) }
        for playlist in PlaylistStore.shared.playlists {
            for item in playlist.items where isCreate(item) {
                LibraryState.shared.apply(.playlistItemRemoved(itemID: item.id, playlistID: playlist.id))
            }
        }
        // Only the old email-as-artist scrobbles can be told apart in the queue.
        if let email { MusicBackend.shared.scrobbleService.dropPending(artist: email) }
    }

    /// App Review 5.1.1(v): removes the R2 audio, the auth user and (by
    /// cascade) every row, then forgets the local session.
    func deleteAccount() async throws {
        _ = try await call("functions/v1/delete-account", body: [String: String]())
        signOut()
    }

    func store(tokenResponse data: Data, email: String?) throws {
        struct Token: Decodable {
            let access_token: String
            let refresh_token: String
            let expires_in: Double
            let user: User?
            struct User: Decodable { let email: String? }
        }
        let t = try JSONDecoder().decode(Token.self, from: data)
        let s = Session(accessToken: t.access_token, refreshToken: t.refresh_token,
                        expiresAt: Date().addingTimeInterval(t.expires_in),
                        email: t.user?.email ?? email ?? session?.email)
        session = s
        if let json = try? JSONEncoder().encode(s) {
            KeychainStore.rawSave(String(decoding: json, as: UTF8.self), account: Self.keychainAccount)
        }
    }

    private var refreshing: Task<Void, Error>?

    /// One refresh at a time: concurrent calls wait on the same task, because
    /// Supabase rotates refresh tokens and a second use of the old one fails.
    private func refresh() async throws {
        if let refreshing { return try await refreshing.value }
        guard let token = session?.refreshToken else { throw APIError(message: "Sign in first.") }
        let task = Task { @MainActor in
            defer { self.refreshing = nil }
            do {
                let data = try await self.call("auth/v1/token?grant_type=refresh_token",
                                                body: ["refresh_token": token], auth: false)
                try self.store(tokenResponse: data, email: nil)
            } catch let e as APIError where e.status == 400 || e.status == 401 {
                self.signOut(purge: false) // refresh token revoked or expired: back to the sign-in screen
                throw e
            }
        }
        refreshing = task
        try await task.value
    }

    // MARK: - Data

    func drops() async throws -> [Drop] {
        try await get("rest/v1/drops?select=id,title,tracks(count)&tracks.uploaded=eq.true"
                      + "&tracks.removed_at=is.null&order=created_at.desc")
    }

    func renameDrop(_ id: String, to title: String) async throws {
        _ = try await call("rest/v1/drops?id=eq.\(id)", method: "PATCH", body: ["title": title])
    }

    /// Files a report (App Store 1.2); `reports` is insert-only under RLS.
    func report(trackID: String, reason: String) async throws {
        _ = try await call("rest/v1/reports", body: ["track_id": trackID, "reason": String(reason.prefix(1000))])
    }

    func createDrop(title: String) async throws -> Drop {
        let data = try await call("rest/v1/drops", body: ["title": title],
                                  extraHeaders: ["Prefer": "return=representation"])
        guard let drop = try JSONDecoder().decode([Drop].self, from: data).first else {
            throw APIError(message: "The drop was not created.")
        }
        return drop
    }

    func tracks(in dropID: String) async throws -> [Track] {
        try await get("rest/v1/tracks?select=id,drop_id,title,artist_text,duration_s"
                      + "&drop_id=eq.\(dropID)&uploaded=eq.true&removed_at=is.null&order=created_at")
    }

    /// Audio types `sign-upload` accepts, keyed by file extension.
    static let mimeByExtension = ["mp3": "audio/mpeg", "m4a": "audio/mp4", "aac": "audio/aac",
                                  "wav": "audio/wav", "flac": "audio/flac",
                                  "aiff": "audio/aiff", "aif": "audio/aiff"]

    func upload(fileAt url: URL, to dropID: String) async throws {
        let ext = url.pathExtension.lowercased()
        guard let mime = Self.mimeByExtension[ext] else {
            throw APIError(message: "Only MP3, M4A, AAC, WAV, FLAC and AIFF files can be uploaded.")
        }
        let bytes = (try url.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
        let title = url.deletingPathExtension().lastPathComponent
        let duration = try? await AVURLAsset(url: url).load(.duration).seconds

        struct Signed: Decodable { let track_id: String; let upload_url: URL }
        let signedData = try await call("functions/v1/sign-upload", body: [
            "drop_id": dropID, "title": title, "filename": url.lastPathComponent,
            "mime": mime, "bytes": bytes,
        ] as [String: Any])
        let signed = try JSONDecoder().decode(Signed.self, from: signedData)

        var put = URLRequest(url: signed.upload_url)
        put.httpMethod = "PUT"
        put.setValue(mime, forHTTPHeaderField: "Content-Type")
        let (_, response) = try await URLSession.shared.upload(for: put, fromFile: url)
        guard (response as? HTTPURLResponse)?.statusCode ?? 0 < 300 else {
            throw APIError(message: "The upload failed (\((response as? HTTPURLResponse)?.statusCode ?? 0)).")
        }

        try await finishUpload(trackID: signed.track_id)
        if let duration, duration.isFinite, duration > 0 {
            _ = try await call("rest/v1/tracks?id=eq.\(signed.track_id)", method: "PATCH",
                               body: ["duration_s": duration])
        }
    }

    private func finishUpload(trackID: String) async throws {
        do {
            _ = try await call("functions/v1/finish-upload", body: ["track_id": trackID])
        } catch let error as APIError where error.status == 409 {
            throw APIError(message: "The upload didn't match the file size. Please try again.", status: 409)
        } catch let error as APIError where error.status == 413 {
            throw APIError(message: error.serverText ?? "Request failed", status: 413)
        }
    }

    /// A fresh presigned GET (valid one hour), fetched at play time so a queue
    /// left paused overnight never hands the player an expired link.
    func playURL(trackID: String) async throws -> URL {
        struct Play: Decodable { let play_url: URL }
        let data = try await call("functions/v1/sign-play", body: ["track_id": trackID])
        return try JSONDecoder().decode(Play.self, from: data).play_url
    }

    func mediaItem(_ track: Track, dropTitle: String) -> MediaItem {
        MediaItem(id: "create.\(track.id)", title: track.title,
                  artistName: track.artist_text ?? "Me",
                  albumTitle: dropTitle, albumArtistName: nil,
                  duration: track.duration_s, artworkURL: nil,
                  source: .createTrack(trackID: track.id))
    }

    // MARK: - HTTP

    private func get<T: Decodable>(_ path: String) async throws -> T {
        try JSONDecoder().decode(T.self, from: try await call(path, method: "GET", body: nil))
    }

    /// One request with the API key and (when `auth`) the user's bearer token,
    /// refreshed first when it is about to expire and once more on a 401.
    private func call(_ path: String, method: String = "POST", body: Any?,
                      auth: Bool = true, extraHeaders: [String: String] = [:],
                      retried: Bool = false) async throws -> Data {
        if auth, let s = session, s.expiresAt < Date().addingTimeInterval(60) { try await refresh() }
        if auth, session == nil { throw APIError(message: "Sign in first.") }

        var req = URLRequest(url: URL(string: path, relativeTo: base)!)
        req.httpMethod = method
        req.setValue(apiKey, forHTTPHeaderField: "apikey")
        req.setValue("Bearer \(auth ? session!.accessToken : apiKey)", forHTTPHeaderField: "Authorization")
        for (k, v) in extraHeaders { req.setValue(v, forHTTPHeaderField: k) }
        if let body {
            req.setValue("application/json", forHTTPHeaderField: "Content-Type")
            req.httpBody = try JSONSerialization.data(withJSONObject: body)
        }
        let (data, response) = try await URLSession.shared.data(for: req)
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        if status == 401, auth, !retried {
            try await refresh()
            return try await call(path, method: method, body: body, auth: auth,
                                  extraHeaders: extraHeaders, retried: true)
        }
        guard (200..<300).contains(status) else {
            let serverText = (try? JSONDecoder().decode([String: String].self, from: data))?["error"]
            throw APIError(message: "Request failed", status: status, serverText: serverText)
        }
        return data
    }
}
