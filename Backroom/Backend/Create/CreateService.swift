import AVFoundation
import Foundation
import os

@MainActor
final class CreateService: ObservableObject {
    static let shared = CreateService()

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
        var tracks: [Count]?
        struct Count: Codable, Hashable { let count: Int }
        var trackCount: Int { tracks?.first?.count ?? 0 }
    }

    struct Track: Codable, Identifiable, Hashable {
        let id: String
        let drop_id: String
        let title: String
        let artist_text: String?
        let duration_s: Double?

        var itemID: String { "create.\(id)" }
    }

    struct APIError: LocalizedError {
        let message: String
        var status: Int?
        var serverText: String?
        var code: String?
        var reason: AuthReason?
        var errorDescription: String? { message }

        static let signInFirst = APIError(message: "Sign in first.")

        static let somethingWentWrong = "Something went wrong. Try again."

        static func httpFailure(status: Int, body: Data) -> APIError {
            struct Body: Decodable {
                let error: String?
                let error_code: String?
            }
            let parsed = try? JSONDecoder().decode(Body.self, from: body)
            var failure = httpFailure(status: status, serverText: parsed?.error)
            failure.code = parsed?.error_code
            failure.reason = AuthReason.of(status: status, body: body)
            return failure
        }

        static func httpFailure(status: Int, serverText: String?) -> APIError {
            let shown: String
            if status == 413 {
                shown = serverText?.hasPrefix("storage quota") == true
                    ? "Your Create storage is full. Delete some uploads to make room."
                    : "This file is too big to upload."
            } else {
                shown = somethingWentWrong
            }
            return APIError(message: shown, status: status, serverText: serverText)
        }
    }

    enum AuthAction { case signIn, signUp, reset, newPassword }

    static func friendlyMessage(for error: Error, action: AuthAction) -> Notice? {
        if error.isCancellation { return nil }
        guard let api = error as? APIError else {
            return error is URLError ? "Couldn't reach Backroom. Check your connection, then send it again." : Notice.error(error)
        }
        guard let reason = api.reason else { return Notice.error(api) }
        switch reason {
        case .wrongPassword: return "Wrong email or password."
        case .codeExpired: return "That code has expired or is wrong. Send a new one."
        case .passwordTooShort(let least): return "That password is too short. Use at least \(least) characters."
        case .passwordKnown: return "That password is on a list of known passwords. Pick another one."
        case .passwordNeedsMix: return "Use letters, numbers and symbols in your password."
        case .samePassword: return "Pick a password you haven't used before."
        case .alreadyRegistered: return "That email already has an account. Enter its password to sign in."
        case .notConfirmed: return "Confirm your email first: open the link in the email we sent."
        case .rateLimited: return "Too many attempts. Wait a few minutes, then send it again."
        case .invalidEmail: return "That email address can't be used. Check it for typos."
        case .signupsOff: return "New accounts are closed right now."
        case .server(let status):
            switch action {
            case .signIn: return "The server couldn't sign you in (error \(status))."
            case .signUp: return "The server couldn't create the account (error \(status))."
            case .reset: return "The server couldn't send the email (error \(status))."
            case .newPassword: return "The server couldn't change the password (error \(status))."
            }
        }
    }

    @Published private(set) var session: Session? {
        didSet {
            sessionChanges += 1
            persistSession()
            if isMainAccount, oldValue == nil, session != nil { Task { await Lantern.refresh() } }
            if oldValue == nil, session != nil { PushDevices.start() }
        }
    }

    private var sessionChanges = 0

    private func persistSession() {
        guard let session else {
            KeychainStore.rawDelete(account: key.session)
            return
        }
        callbackError = nil
        if let json = try? JSONEncoder().encode(session) {
            KeychainStore.rawSave(String(decoding: json, as: UTF8.self), account: key.session)
        }
    }

    private struct Keys {
        let session: String
        let email: String
        let password: String
        let linkRequest: String
        let usedLinks: String
        let goodbye: String
        let linkVerifier: String

        init(prefix: String) {
            session = prefix + "session"
            email = prefix + "email"
            password = prefix + "password"
            linkRequest = prefix + "linkRequest"
            usedLinks = prefix + "usedLinks"
            goodbye = prefix + "goodbye"
            linkVerifier = prefix + "linkVerifier"
        }
    }

    private let key: Keys
    private let http: URLSession
    private let isMainAccount: Bool

    init(keychainPrefix: String = "create.", protocolClasses: [AnyClass] = []) {
        http = Self.ownSession(protocolClasses: protocolClasses)
        key = Keys(prefix: keychainPrefix)
        isMainAccount = keychainPrefix == "create."
        KeychainStore.forgetLeftovers([key.session, key.email, key.linkRequest, key.usedLinks, key.goodbye, key.linkVerifier]
                                      + Lantern.leftoverAccounts,
                                      unless: KeychainStore.installMarker)
        KeychainStore.moveFileValueToKeychain(account: key.session)
        KeychainStore.moveFileValueToKeychain(account: key.email)
        if let raw = KeychainStore.rawRead(account: key.session),
           let saved = try? JSONDecoder().decode(Session.self, from: Data(raw.utf8)) {
            session = saved
        }
        if KeychainStore.rawRead(account: key.goodbye) != nil {
            Task { await self.endServerSessions() }
        }
    }

    private nonisolated static func ownSession(protocolClasses: [AnyClass]) -> URLSession {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.urlCache = nil
        configuration.httpCookieStorage = nil
        configuration.httpShouldSetCookies = false
        configuration.requestCachePolicy = .reloadIgnoringLocalAndRemoteCacheData
        configuration.protocolClasses = protocolClasses + (configuration.protocolClasses ?? [])
        return URLSession(configuration: configuration)
    }

    var isSignedIn: Bool { session != nil }

    func sendCode(to email: String, create: Bool = true) async throws {
        _ = try await call("auth/v1/otp?redirect_to=\(Self.callback)",
                           body: linkBody(["email": email, "create_user": create]), auth: false)
        noteLinkRequested(for: email)
    }

    static let pkceLinks = false

    private func linkBody(_ body: [String: Any]) -> [String: Any] {
        guard Self.pkceLinks else { return body }
        let verifier = PKCE.verifier(from: (0..<32).map { _ in UInt8.random(in: .min ... .max) })
        KeychainStore.rawSave(verifier, account: key.linkVerifier)
        return body.merging(["code_challenge": PKCE.challenge(for: verifier), "code_challenge_method": "s256"]) { $1 }
    }

    private func takeLinkVerifier() -> String? {
        defer { KeychainStore.rawDelete(account: key.linkVerifier) }
        return KeychainStore.rawRead(account: key.linkVerifier)
    }

    static let callback = "backroom://auth-callback"

    static func isCallback(_ url: URL) -> Bool {
        url.scheme == "backroom" && url.host == URL(string: callback)?.host
    }
    @Published var callbackError: Notice?
    @Published private(set) var avatarsAvailable = true
    private var inboxActorsAvailable = true
    private var chatSongIDsAvailable = true

    private static let brokenLink: Notice = "That sign-in link didn't work. Send a new one."
    private static let linkRequestLife: TimeInterval = 3600

    func noteLinkRequested(for email: String, at time: Date = Date()) {
        KeychainStore.rawSave("\(time.timeIntervalSince1970)\n\(email)", account: key.linkRequest)
    }

    private func takeLinkRequest() -> String? {
        defer { KeychainStore.rawDelete(account: key.linkRequest) }
        return pendingLinkRequest()
    }

    private func pendingLinkRequest() -> String? {
        guard let raw = KeychainStore.rawRead(account: key.linkRequest) else { return nil }
        let parts = raw.split(separator: "\n", maxSplits: 1).map(String.init)
        guard parts.count == 2, let asked = TimeInterval(parts[0]),
              (0..<Self.linkRequestLife).contains(Date().timeIntervalSince1970 - asked) else { return nil }
        return parts[1]
    }

    @discardableResult
    func handleCallback(_ url: URL) -> Task<Void, Never>? {
        guard Self.isCallback(url), session == nil, pendingLinkRequest() != nil else { return nil }
        var f = URLComponents()
        f.query = url.fragment
        let v = { (k: String) in f.queryItems?.first(where: { $0.name == k })?.value
            ?? URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems?.first(where: { $0.name == k })?.value }
        if Self.pkceLinks { return exchange(code: v("code"), tokensInLink: v("access_token") != nil, recovery: v("type") == "recovery") }
        guard let access = v("access_token"), let refresh = v("refresh_token") else {
            callbackError = Self.brokenLink
            return nil
        }
        guard let requested = takeLinkRequest() else { return nil }
        guard markLinkUsed(refresh) else { return nil }
        let recovery = v("type") == "recovery"
        let changes = sessionChanges
        return Task {
            let email = try? await self.serverEmail(accessToken: access)
            guard self.session == nil, self.sessionChanges == changes else { return }
            guard let email, Self.sameAddress(email, requested) else {
                self.callbackError = Self.brokenLink
                return
            }
            self.session = Session(accessToken: access, refreshToken: refresh,
                                   expiresAt: SocialFriends.expiry(fromAccessToken: access) ?? Date(),
                                   email: email)
            if recovery { self.needsNewPassword = true }
        }
    }

    private func exchange(code: String?, tokensInLink: Bool, recovery: Bool) -> Task<Void, Never>? {
        guard let code, !tokensInLink else {
            callbackError = Self.brokenLink
            return nil
        }
        guard let requested = takeLinkRequest(), let verifier = takeLinkVerifier() else { return nil }
        let changes = sessionChanges
        return Task {
            do {
                let data = try await self.call("auth/v1/token?grant_type=pkce",
                                               body: ["auth_code": code, "code_verifier": verifier], auth: false)
                guard self.session == nil, self.sessionChanges == changes else { return }
                try self.store(tokenResponse: data, email: requested)
                if recovery { self.needsNewPassword = true }
            } catch {
                self.callbackError = Self.brokenLink
            }
        }
    }

    private func serverEmail(accessToken: String) async throws -> String? {
        struct User: Decodable { let email: String? }
        guard let req = request("auth/v1/user", method: "GET", bearer: accessToken) else { return nil }
        let (data, response) = try await send(req)
        guard Self.isSuccess(response) else { return nil }
        return try JSONDecoder().decode(User.self, from: data).email
    }

    private nonisolated static func sameAddress(_ one: String, _ other: String) -> Bool {
        let plain = { (text: String) in text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }
        return !plain(one).isEmpty && plain(one) == plain(other)
    }

    private func markLinkUsed(_ refreshToken: String) -> Bool {
        let mark = Hashing.sha256Hex(refreshToken)
        var used = (KeychainStore.rawRead(account: key.usedLinks) ?? "").split(separator: "\n").map(String.init)
        guard !used.contains(mark) else { return false }
        used = Array((used + [mark]).suffix(Self.usedLinksKept))
        KeychainStore.rawSave(used.joined(separator: "\n"), account: key.usedLinks)
        return true
    }

    private static let usedLinksKept = 50

    func verify(email: String, code: String, type: String = "email") async throws {
        let token = code.trimmingCharacters(in: .whitespacesAndNewlines)
        let data = try await call("auth/v1/verify", body: ["type": type, "email": email, "token": token], auth: false)
        try store(tokenResponse: data, email: email)
        remember(email: email)
    }

    func signIn(email: String, password: String) async throws {
        let data = try await call("auth/v1/token?grant_type=password",
                                  body: ["email": email, "password": password], auth: false)
        try store(tokenResponse: data, email: email)
        remember(email: email, password: password)
    }

    var savedEmail: String { KeychainStore.rawRead(account: key.email) ?? "" }
    var savedPassword: String {
        #if DEBUG
        KeychainStore.read(account: key.password) ?? ""
        #else
        ""
        #endif
    }

    func remember(email: String, password: String? = nil) {
        KeychainStore.rawSave(email, account: key.email)
        #if DEBUG
        if let password { KeychainStore.save(password, account: key.password) }
        #endif
    }

    @discardableResult
    func signUp(email: String, password: String) async throws -> SignUpReply {
        let data = try await call("auth/v1/signup?redirect_to=\(Self.callback)",
                                  body: ["email": email, "password": password], auth: false)
        struct Reply: Decodable { let access_token: String? }
        let reply = SignUpReply.outcome(hasSession: try JSONDecoder().decode(Reply.self, from: data).access_token != nil)
        remember(email: email, password: password)
        switch reply {
        case .signedIn: try store(tokenResponse: data, email: email)
        case .confirmEmail: noteLinkRequested(for: email)
        }
        return reply
    }

    @Published var needsNewPassword = false

    func sendPasswordReset(to email: String) async throws {
        _ = try await call("auth/v1/recover?redirect_to=\(Self.callback)", body: linkBody(["email": email]), auth: false)
        noteLinkRequested(for: email)
    }

    func verifyReset(email: String, code: String) async throws {
        try await verify(email: email, code: code, type: "recovery")
        needsNewPassword = true
    }

    func setPassword(_ password: String) async throws {
        _ = try await call("auth/v1/user", method: "PUT", body: ["password": password])
        if let email = session?.email { remember(email: email, password: password) }
        needsNewPassword = false
    }

    func signOut(purge: Bool = true, everywhere: Bool = false) {
        KeychainStore.rawDelete(account: key.linkRequest)
        if let ended = session {
            goodbyes = Array((goodbyes + [Goodbye(session: ended, everywhere: everywhere)]).suffix(Self.goodbyesKept))
            if let token = PushDevices.token { Task { await self.removePushDevice(token, accessToken: ended.accessToken) } }
        }
        session = nil
        needsNewPassword = false
        if isMainAccount { Lantern.forget() }
        Task { await self.endServerSessions() }
        if purge { purgeLocalCreateData() }
    }

    private struct Goodbye: Codable {
        var session: Session
        var everywhere: Bool
    }

    private enum Renewal {
        case renewed(Session)
        case ended
        case unreachable
    }

    private static let goodbyesKept = 10
    private var endingServerSessions = false

    private var goodbyes: [Goodbye] {
        get {
            KeychainStore.rawRead(account: key.goodbye)
                .flatMap { try? JSONDecoder().decode([Goodbye].self, from: Data($0.utf8)) } ?? []
        }
        set {
            guard !newValue.isEmpty, let json = try? JSONEncoder().encode(newValue) else {
                KeychainStore.rawDelete(account: key.goodbye)
                return
            }
            KeychainStore.rawSave(String(decoding: json, as: UTF8.self), account: key.goodbye)
        }
    }

    private func replaceGoodbye(_ old: Goodbye, with new: Goodbye?) {
        var list = goodbyes
        guard let index = list.firstIndex(where: { $0.session.refreshToken == old.session.refreshToken }) else { return }
        if let new { list[index] = new } else { list.remove(at: index) }
        goodbyes = list
    }

    func endServerSessions() async {
        guard !endingServerSessions else { return }
        endingServerSessions = true
        defer { endingServerSessions = false }
        var tried = Set<String>()
        while let next = goodbyes.first(where: { !tried.contains($0.session.refreshToken) }) {
            tried.insert(next.session.refreshToken)
            guard await endServerSession(next) else { return }
        }
    }

    private func endServerSession(_ goodbye: Goodbye) async -> Bool {
        var current = goodbye
        if current.session.expiresAt < Date().addingTimeInterval(60) {
            switch await renew(current.session) {
            case .unreachable: return false
            case .ended:
                replaceGoodbye(goodbye, with: nil)
                return true
            case .renewed(let fresh):
                current.session = fresh
                replaceGoodbye(goodbye, with: current)
            }
        }
        let token = current.session.accessToken
        if let me = SocialFriends.userID(fromAccessToken: token),
           let path = SocialFriends.ownRowPath("listening_now", column: "user_id", me: me),
           let req = request(path, method: "DELETE", bearer: token) {
            guard (try? await send(req)) != nil else { return false }
        }
        guard let req = request("auth/v1/logout?scope=\(current.everywhere ? "global" : "local")", method: "POST", bearer: token),
              let reply = try? await send(req), Self.sessionIsGone(after: reply.1) else { return false }
        replaceGoodbye(current, with: nil)
        return true
    }

    private nonisolated static func sessionIsGone(after response: URLResponse) -> Bool {
        let status = status(of: response)
        return isSuccess(response) || ((400..<500).contains(status) && status != 429)
    }

    private func renew(_ old: Session) async -> Renewal {
        guard var req = request("auth/v1/token?grant_type=refresh_token", method: "POST", bearer: apiKey),
              let body = try? JSONSerialization.data(withJSONObject: ["refresh_token": old.refreshToken]) else { return .unreachable }
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = body
        guard let reply = try? await send(req) else { return .unreachable }
        let status = Self.status(of: reply.1)
        if status == 400 || status == 401 { return .ended }
        guard Self.isSuccess(reply.1),
              let fresh = try? Self.newSession(fromTokenResponse: reply.0, email: old.email) else { return .unreachable }
        return .renewed(fresh)
    }

    func purgeLocalCreateData() {
        let player = MusicBackend.shared.player
        let isCreate: (MediaItem) -> Bool = { $0.source.isCreateTrack }

        let known: [MediaItem] = player.queue + PlayHistoryStore.shared.entries.map(\.item)
        let playlistItems: [MediaItem] = PlaylistStore.shared.playlists.flatMap(\.items)
        let favorites = LibraryState.shared.favoriteSongs.filter(isCreate)
        for id in Set((known + playlistItems + favorites).filter(isCreate).map(\.id)) {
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
        for item in favorites {
            AlbumDownloads.deleteOwnCopy(id: item.id)
            LibraryState.shared.apply(.favorite(item, false))
        }
    }

    func deleteAccount() async throws {
        _ = try await call("functions/v1/delete-account", body: [String: String]())
        signOut(everywhere: true)
        forgetSavedLogin()
    }

    private func forgetSavedLogin() {
        KeychainStore.rawDelete(account: key.email)
        KeychainStore.delete(account: key.password)
    }

    func store(tokenResponse data: Data, email: String?) throws {
        let s = try Self.newSession(fromTokenResponse: data, email: email ?? session?.email)
        KeychainStore.rawDelete(account: key.linkRequest)
        session = s
    }

    private static func newSession(fromTokenResponse data: Data, email: String?) throws -> Session {
        struct Token: Decodable {
            let access_token: String
            let refresh_token: String
            let expires_in: Double
            let user: User?
            struct User: Decodable { let email: String? }
        }
        let t = try JSONDecoder().decode(Token.self, from: data)
        return Session(accessToken: t.access_token, refreshToken: t.refresh_token,
                       expiresAt: Date().addingTimeInterval(t.expires_in),
                       email: t.user?.email ?? email)
    }

    private var refreshing: (token: String, task: Task<Void, Error>)?

    private func refresh() async throws {
        guard let token = session?.refreshToken else { throw APIError.signInFirst }
        if let refreshing, refreshing.token == token { return try await refreshing.task.value }
        let task = Task { @MainActor in
            defer { if self.refreshing?.token == token { self.refreshing = nil } }
            do {
                let data = try await self.call("auth/v1/token?grant_type=refresh_token",
                                                body: ["refresh_token": token], auth: false)
                guard self.session?.refreshToken == token else { return }
                try self.store(tokenResponse: data, email: nil)
            } catch let e as APIError where e.status == 400 || e.status == 401 {
                if self.session?.refreshToken == token { self.signOut(purge: false) }
                throw e
            }
        }
        refreshing = (token, task)
        try await task.value
    }

    func drops() async throws -> [Drop] {
        try await get("rest/v1/drops?select=id,title,tracks(count)&tracks.uploaded=eq.true"
                      + "&tracks.removed_at=is.null&order=created_at.desc")
    }

    func renameDrop(_ id: String, to title: String) async throws {
        _ = try await call("rest/v1/drops?id=eq.\(id)", method: "PATCH", body: ["title": title])
    }

    func report(trackID: String, reason: String) async throws {
        _ = try await call("rest/v1/reports", body: ["track_id": trackID, "reason": Self.reportReason(reason)])
    }

    func report(_ person: SocialReportCall) async throws {
        _ = try await rpc("report_person", body: ["p_key": person.key, "p_user": person.person,
                                                  "p_reason": person.reason,
                                                  "p_title": person.title ?? NSNull(),
                                                  "p_artist": person.artist ?? NSNull()])
    }

    nonisolated static let reportLimit = 1000

    nonisolated static func reportReason(_ text: String) -> String {
        var kept = ""
        var used = 0
        for character in text {
            used += character.unicodeScalars.count
            guard used <= reportLimit else { break }
            kept.append(character)
        }
        return kept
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
        let duration = (try? await AVURLAsset(url: url).load(.duration).seconds).flatMap { $0.isFinite && $0 > 0 ? $0 : nil }

        struct Signed: Decodable { let track_id: String; let upload_url: URL; let length_saved: Bool? }
        var signBody: [String: Any] = [
            "drop_id": dropID, "title": title, "filename": url.lastPathComponent,
            "mime": mime, "bytes": bytes,
        ]
        if let duration { signBody["duration_s"] = duration }
        let signedData = try await call("functions/v1/sign-upload", body: signBody)
        let signed = try JSONDecoder().decode(Signed.self, from: signedData)

        var put = URLRequest(url: signed.upload_url)
        put.httpMethod = "PUT"
        put.setValue(mime, forHTTPHeaderField: "Content-Type")
        NetworkActivity.note(put.url, "Backroom uploads")
        let (_, response) = try await http.upload(for: put, fromFile: url)
        guard Self.isSuccess(response) else {
            throw APIError(message: "The upload failed. Try again.", status: (response as? HTTPURLResponse)?.statusCode)
        }

        try await finishUpload(trackID: signed.track_id)
        if let duration, signed.length_saved != true {
            _ = try? await call("rest/v1/tracks?id=eq.\(signed.track_id)", method: "PATCH",
                                body: ["duration_s": duration])
        }
    }

    private func finishUpload(trackID: String) async throws {
        do {
            _ = try await call("functions/v1/finish-upload", body: ["track_id": trackID])
        } catch let error as APIError where error.status == 409 {
            throw APIError(message: "The upload didn't match the file size. Please try again.", status: 409)
        }
    }

    static let lanternLimit: Duration = .seconds(30)

    func lanternPass(device: String, nonce: String) async throws -> String? {
        try Self.lanternReply(try await lanternCall("functions/v1/lantern", body: ["dev": device, "n": nonce]))
    }

    func lanternClaim(jws: String, device: String, nonce: String) async throws -> String? {
        try Self.lanternReply(try await lanternCall("functions/v1/lantern-claim", body: ["jws": jws, "dev": device, "n": nonce]))
    }

    private func lanternCall(_ path: String, body: [String: String]) async throws -> Data {
        try await Work.deadline(Self.lanternLimit) { @MainActor in try await self.call(path, body: body) }
    }

    private nonisolated static func lanternReply(_ data: Data) throws -> String? {
        struct Reply: Decodable {
            let pass: String?

            enum Keys: String, CodingKey { case pass }

            init(from decoder: Decoder) throws {
                pass = try decoder.container(keyedBy: Keys.self).decode(String?.self, forKey: .pass)
            }
        }
        return try JSONDecoder().decode(Reply.self, from: data).pass
    }

    func playURL(trackID: String) async throws -> URL {
        struct Play: Decodable { let play_url: URL }
        let data = try await call("functions/v1/sign-play", body: ["track_id": trackID])
        return try JSONDecoder().decode(Play.self, from: data).play_url
    }

    func mediaItem(_ track: Track, dropTitle: String) -> MediaItem {
        MediaItem(id: track.itemID, title: track.title,
                  artistName: track.artist_text ?? "Me",
                  albumTitle: dropTitle, albumArtistName: nil,
                  duration: SongLength.usable(track.duration_s), artworkURL: nil,
                  source: .createTrack(trackID: track.id)).withCappedTags()
    }

    private func request(_ path: String, method: String, bearer: String) -> URLRequest? {
        guard let url = URL(string: path, relativeTo: base) else { return nil }
        var req = URLRequest(url: url)
        req.httpMethod = method
        req.cachePolicy = .reloadIgnoringLocalCacheData
        req.setValue(apiKey, forHTTPHeaderField: "apikey")
        req.setValue("Bearer \(bearer)", forHTTPHeaderField: "Authorization")
        return req
    }

    private func send(_ req: URLRequest) async throws -> (Data, URLResponse) {
        NetworkActivity.note(req.url, "Backroom account and Social")
        try await http.data(for: req)
    }

    private nonisolated static func status(of response: URLResponse) -> Int {
        (response as? HTTPURLResponse)?.statusCode ?? 0
    }

    private nonisolated static func isSuccess(_ response: URLResponse) -> Bool {
        (200..<300).contains(status(of: response))
    }

    private func get<T: Decodable>(_ path: String, method: String = "GET", body: Any? = nil) async throws -> T {
        try JSONDecoder().decode(T.self, from: try await call(path, method: method, body: body))
    }

    private func call(_ path: String, method: String = "POST", body: Any?,
                      auth: Bool = true, extraHeaders: [String: String] = [:],
                      photo: Data? = nil, retried: Bool = false) async throws -> Data {
        if auth, let s = session, s.expiresAt < Date().addingTimeInterval(60) { try await refresh() }
        let bearer: String
        if auth {
            guard let session else { throw APIError.signInFirst }
            bearer = session.accessToken
        } else {
            bearer = apiKey
        }
        guard var req = request(path, method: method, bearer: bearer) else {
            throw APIError(message: APIError.somethingWentWrong)
        }
        for (k, v) in extraHeaders { req.setValue(v, forHTTPHeaderField: k) }
        if let body {
            req.setValue("application/json", forHTTPHeaderField: "Content-Type")
            req.httpBody = try JSONSerialization.data(withJSONObject: body)
        }
        if let photo {
            req.setValue("image/jpeg", forHTTPHeaderField: "Content-Type")
            req.httpBody = photo
        }
        let (data, response) = try await send(req)
        let status = Self.status(of: response)
        if status == 401, auth, !retried {
            try await refresh()
            return try await call(path, method: method, body: body, auth: auth,
                                  extraHeaders: extraHeaders, photo: photo, retried: true)
        }
        guard Self.isSuccess(response) else {
            throw APIError.httpFailure(status: status, body: data)
        }
        return data
    }
}

struct AccountStorage: Decodable, Equatable {
    let usedBytes: Int64
    let limitBytes: Int64

    enum CodingKeys: String, CodingKey {
        case usedBytes = "used_bytes"
        case limitBytes = "limit_bytes"
    }

    var text: String? {
        guard limitBytes > 0 else { return nil }
        return "\(Self.gigabytes(usedBytes)) GB of \(Self.gigabytes(limitBytes, trimmed: true)) GB used"
    }

    private static func gigabytes(_ bytes: Int64, trimmed: Bool = false) -> String {
        let value = (Double(bytes) / 1_073_741_824 * 10).rounded() / 10
        return trimmed && value == value.rounded() ? String(Int(value)) : String(format: "%.1f", value)
    }
}

extension CreateService {
    func myStorage() async throws -> AccountStorage? {
        let rows: [AccountStorage] = try await get("rest/v1/rpc/my_storage", method: "POST", body: [String: Any]())
        return rows.first
    }

    var socialUserID: String? {
        session.flatMap { SocialFriends.userID(fromAccessToken: $0.accessToken) }
    }

    func findPeople(_ text: String) async throws -> [SocialFriends.Person] {
        guard let me = socialUserID else { throw APIError.signInFirst }
        return try await profileRows { SocialFriends.searchPath(for: text, me: me, avatar: $0) }
    }

    func people(ids: [String]) async throws -> [SocialFriends.Person] {
        try await profileRows { SocialFriends.profilesPath(ids: ids, avatar: $0) }
    }

    func socialProfile(_ id: String) async throws -> SocialFriends.Person? {
        try await profileRows { SocialFriends.profilePath(id: id, avatar: $0) }.first
    }

    private func profileRows(_ path: (Bool) -> String?) async throws -> [SocialFriends.Person] {
        if avatarsAvailable, let withAvatar = path(true) {
            do {
                let found: SocialFriends.People = try await get(withAvatar)
                return found.list
            } catch let failure as APIError where failure.status == 400 {
                avatarsAvailable = false
            }
        }
        guard let plain = path(false) else { return [] }
        let found: SocialFriends.People = try await get(plain)
        return found.list
    }

    func saveSocialProfile(favorites: [SocialFriends.Song]) async throws {
        guard let me = socialUserID else { throw APIError.signInFirst }
        _ = try await call(try Self.checked(SocialFriends.ownRowPath("profiles", column: "id", me: me)), method: "PATCH",
                           body: SocialFriends.profileChange(favorites: favorites))
    }

    func shareListening(title: String, artist: String) async throws {
        _ = try await call("rest/v1/listening_now?on_conflict=user_id",
                           body: ["title": String(title.prefix(300)), "artist": String(artist.prefix(300)),
                                  "started_at": SocialFriends.stamp(Date())],
                           extraHeaders: ["Prefer": "resolution=merge-duplicates"])
    }

    func chatRows(with person: String? = nil) async throws -> [ChatRow] {
        var path = "rest/v1/messages?order=created_at.desc&limit=200&select=id,sender,recipient,body,reaction,song_title,song_artist,created_at"
        if let person {
            guard let id = SocialFriends.checkedID(person) else { return [] }
            path += "&or=(sender.eq.\(id),recipient.eq.\(id))"
        }
        if chatSongIDsAvailable {
            do {
                return try await get(path + ",song_id")
            } catch let failure as APIError where failure.status == 400 {
                chatSongIDsAvailable = false
            }
        }
        return try await get(path)
    }

    func send(_ message: ChatOutgoing) async throws {
        do {
            if message.fields["client_key"] != nil {
                _ = try await call("rest/v1/messages?on_conflict=sender,client_key", body: message.fields,
                                   extraHeaders: ["Prefer": "resolution=ignore-duplicates"])
            } else {
                _ = try await call("rest/v1/messages", body: message.fields)
            }
        } catch let failure as APIError where failure.status == 409 && message.fields["reaction"] != nil {
            return
        } catch let failure as APIError where failure.status == 400 && message.fields["client_key"] != nil {
            var older = message.fields
            older["client_key"] = nil
            older["song_id"] = nil
            _ = try await call("rest/v1/messages", body: older)
        }
    }

    func inboxNotices() async throws -> [InboxNotice] {
        let base = "rest/v1/notifications?kind=in.(reaction,friend_request,friend_accept)&order=created_at.desc&limit=100&select=id,kind,created_at,seen_at,message:messages(sender,reaction,song_title,song_artist)"
        if inboxActorsAvailable {
            do {
                let rows: [InboxNoticeRow] = try await get(base + ",actor_id")
                return InboxNotices.notices(from: rows)
            } catch let failure as APIError where failure.status == 400 {
                inboxActorsAvailable = false
            }
        }
        let rows: [InboxNoticeRow] = try await get(base)
        return InboxNotices.notices(from: rows)
    }

    func inboxSeen(_ ids: [Int]) async throws {
        guard !ids.isEmpty else { return }
        let list = ids.map(String.init).joined(separator: ",")
        _ = try await call("rest/v1/notifications?id=in.(\(list))&seen_at=is.null", method: "PATCH",
                           body: ["seen_at": SocialFriends.stamp(Date())])
    }

    func sharePlay(_ play: PlayShare.Row) async throws {
        _ = try await call("rest/v1/plays",
                           body: ["title": play.title, "artist": play.artist, "seconds": play.seconds,
                                  "played_at": SocialFriends.stamp(play.playedAt), "local_hour": play.localHour])
    }

    func pastRecaps() async throws -> [PastRecap] {
        let rows: [PastRecapRow] = try await get("rest/v1/notifications?select=client_id,ready_at,payload&kind=eq.past_recap&order=ready_at.desc&limit=200")
        return rows.compactMap(\.recap)
    }

    func savePastRecaps(_ recaps: [PastRecap]) async throws {
        guard !recaps.isEmpty else { return }
        _ = try await call("rest/v1/notifications?on_conflict=user_id,client_id",
                           body: recaps.map(PastRecapRow.body),
                           extraHeaders: ["Prefer": "resolution=ignore-duplicates"])
    }

    func clearListening() async throws {
        guard let me = socialUserID else { throw APIError.signInFirst }
        _ = try await call(try Self.checked(SocialFriends.ownRowPath("listening_now", column: "user_id", me: me)),
                           method: "DELETE", body: nil)
    }

    func saveGhost(until: String?) async throws {
        _ = try await call("rest/v1/social_settings?on_conflict=user_id",
                           body: ["ghost_until": until.map { $0 as Any } ?? NSNull()],
                           extraHeaders: ["Prefer": "resolution=merge-duplicates"])
    }

    func socialSettings() async throws -> SocialFriends.Settings? {
        guard let me = socialUserID else { throw APIError.signInFirst }
        let rows: [SocialFriends.Settings] = try await get(try Self.checked(SocialFriends.settingsPath(me: me)))
        return rows.first
    }

    func saveSocialSettings(_ settings: SocialFriends.Settings) async throws {
        _ = try await call("rest/v1/social_settings?on_conflict=user_id", body: settings.row,
                           extraHeaders: ["Prefer": "resolution=merge-duplicates"])
    }

    func friendsListening() async throws -> [SocialFriends.Listen] {
        guard let me = socialUserID else { throw APIError.signInFirst }
        let all: [SocialFriends.Listen] = try await get(SocialFriends.friendsListeningPath)
        return all.filter { $0.userID != me }
    }

    func friendships() async throws -> [SocialFriends.Friendship] {
        try await get("rest/v1/friendships?select=requester,addressee,status")
    }

    func requestFriend(_ id: String) async throws {
        _ = try await call("rest/v1/friendships", body: ["addressee": id])
    }

    func acceptFriend(_ id: String) async throws {
        guard let me = socialUserID else { throw APIError.signInFirst }
        let now = ISO8601DateFormatter().string(from: Date())
        _ = try await call(try Self.checked(SocialFriends.acceptPath(from: id, me: me)), method: "PATCH",
                           body: ["status": "accepted", "accepted_at": now])
    }

    func endFriendship(_ id: String) async throws {
        guard let me = socialUserID else { throw APIError.signInFirst }
        _ = try await call(try Self.checked(SocialFriends.pairPath(me: me, other: id)), method: "DELETE", body: nil)
    }

    func avatarURL(_ path: String) -> URL? {
        guard SocialFriends.isAvatarPath(path) else { return nil }
        return URL(string: "storage/v1/object/public/avatars/\(path)", relativeTo: base)?.absoluteURL
    }

    func uploadAvatar(_ jpeg: Data) async throws -> String {
        guard let me = socialUserID else { throw APIError.signInFirst }
        let path = "\(me)/\(UUID().uuidString.replacingOccurrences(of: "-", with: "").lowercased()).jpg"
        _ = try await call("storage/v1/object/avatars/\(path)", body: nil, photo: jpeg)
        _ = try await call(try Self.checked(SocialFriends.ownRowPath("profiles", column: "id", me: me)), method: "PATCH",
                           body: ["avatar_path": path])
        return path
    }

    func deleteAvatar(_ path: String) async throws {
        guard socialUserID != nil, SocialFriends.isAvatarPath(path) else { throw APIError.signInFirst }
        _ = try await call("storage/v1/object/avatars/\(path)", method: "DELETE", body: nil)
    }

    func clearAvatarPath() async throws {
        guard let me = socialUserID else { throw APIError.signInFirst }
        _ = try await call(try Self.checked(SocialFriends.ownRowPath("profiles", column: "id", me: me)), method: "PATCH",
                           body: ["avatar_path": NSNull()])
    }

    private static func checked(_ path: String?) throws -> String {
        guard let path else { throw APIError(message: APIError.somethingWentWrong) }
        return path
    }
}

struct CleanMapRow: Decodable, Equatable, Sendable {
    let id: String
    let lengthMs: Int
    let print: String
    let fades: [CleanFade]
    let wordCount: Int
    let confirmations: Int
    let listVersion: Int

    enum CodingKeys: String, CodingKey {
        case id, print, fades, confirmations
        case lengthMs = "length_ms"
        case wordCount = "word_count"
        case listVersion = "list_version"
    }
}

extension CreateService {
    var canShareCleanMaps: Bool { session != nil }

    func findCleanMaps(isrc: String?, titleKey: String, lengthMs: Int) async throws -> [CleanMapRow] {
        try await get("rest/v1/rpc/find_clean_maps", method: "POST", body: [
            "p_isrc": isrc ?? NSNull(), "p_title_key": titleKey, "p_length_ms": lengthMs,
        ] as [String: Any])
    }

    func submitCleanMap(id: String?, isrc: String?, titleKey: String, lengthMs: Int, print: String,
                        fades: [CleanFade], wordCount: Int, listVersion: Int) async throws {
        let fadeRows = fades.map { ["start": $0.start, "end": $0.end] }
        _ = try await call("rest/v1/rpc/submit_clean_map", body: [
            "p_map": id ?? NSNull(), "p_isrc": isrc ?? NSNull(), "p_title_key": titleKey, "p_length_ms": lengthMs,
            "p_print": print, "p_fades": fadeRows, "p_word_count": wordCount, "p_list_version": listVersion,
        ] as [String: Any])
    }
}

struct PastRecapRow: Decodable {
    struct Payload: Decodable {
        let album: String
        let artist: String
        let plays: Int
        let time: String
    }

    let client_id: String?
    let ready_at: String?
    let payload: Payload?

    var recap: PastRecap? {
        guard let client_id, let ready_at, let date = SocialFriends.date(ready_at), let payload else { return nil }
        return PastRecap(id: client_id, readyAt: date, album: payload.album, artist: payload.artist, plays: payload.plays, time: payload.time)
    }

    static func body(_ recap: PastRecap) -> [String: Any] {
        ["client_id": recap.id, "kind": "past_recap", "ready_at": SocialFriends.stamp(recap.readyAt),
         "payload": ["album": String(recap.album.prefix(300)), "artist": String(recap.artist.prefix(300)),
                     "plays": recap.plays, "time": String(recap.time.prefix(50))]]
    }
}

extension CreateService {
    fileprivate func removePushDevice(_ token: String, accessToken: String) async {
        guard var req = request("rest/v1/rpc/remove_push_device", method: "POST", bearer: accessToken) else { return }
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try? JSONSerialization.data(withJSONObject: ["p_token": token])
        _ = try? await send(req)
    }

    func rpc(_ name: String, body: [String: Any], signedIn: Bool = true) async throws -> Data {
        try await call("rest/v1/rpc/\(name)", body: body, auth: signedIn)
    }
}
