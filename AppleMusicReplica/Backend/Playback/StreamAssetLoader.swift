import AVFoundation
import Foundation
import os
import UniformTypeIdentifiers

/// Deals with what YouTube's CDN will actually serve — and serves AVFoundation
/// the bytes when it will not serve them to *it*.
///
/// Three measured facts drive this file. They were measured against live URLs,
/// not inferred:
///
/// 1. `googlevideo` answers **403 to any request without a `Range` header**.
///    AVFoundation's media loader issues its own probe requests before it will
///    play a resource, so an item built straight from such a URL never becomes
///    ready: `status` stays `.unknown` forever, `duration` is `NaN`, and the
///    player shows 0:00 with a dead scrubber and **no error** — exactly what a
///    user sees when a search result refuses to play. The source module's own
///    resolver reports success, because it validates the URL with a *ranged*
///    request, which the CDN serves happily.
/// 2. `googlevideo` also answers **403 to an open-ended range** (`bytes=N-`).
///    Only closed ranges are served, which is why every fetch here is chunked
///    into closed ranges rather than handed upstream as AVFoundation asked.
/// 3. The CDN **caps some module URLs to their first MiB**: the first MiB
///    answers `206`, every range past it `403`, on a fresh URL and however the
///    requests are ordered. `servesWholeFile(_:)` detects that, so the caller
///    can swap in a URL that is not capped instead of playing half a song.
///
/// `URLSession` is served normally when it asks for a closed byte range, so the
/// fix for (1) is to keep AVFoundation out of the fetch: it is handed a
/// private-scheme URL, and every byte it asks for is fetched here and handed
/// back as it arrives. Playback stays streaming — the first chunks play while
/// the rest downloads — and seeking keeps working, because each AVFoundation
/// byte request becomes a sequence of ranged upstream requests.
///
/// Only range-gated hosts are wrapped. Local files, Audius' whole-song streams
/// and the artist-grid links (R2/pillows) answer plain requests and play
/// natively, so they are passed through untouched.
final class StreamAssetLoader: NSObject, AVAssetResourceLoaderDelegate, @unchecked Sendable {
    static let shared = StreamAssetLoader()

    /// The queue AVFoundation runs the delegate on. The streaming tasks take
    /// `lock` before touching shared state.
    static let queue = DispatchQueue(label: "app.amr.stream-asset-loader")

    /// Scheme of the URLs this loader answers for.
    private static let scheme = "amrstream"

    /// Hosts whose media URLs are gated (see the type comment). Matched on the
    /// host's suffix so the CDN's rotating `rr1---sn-…` shards are all covered.
    private static let gatedHostSuffixes = ["googlevideo.com"]

    /// Bytes fetched per upstream request. Closed ranges only (fact 2), and
    /// comfortably under the cap in fact 3 so a request never trips it.
    private static let chunkSize: Int64 = 512 * 1024

    /// What fact 3 caps a URL at. A resource no longer than this cannot need
    /// anything past the cap, so it is trusted without a second request.
    private static let cappedLength: Int64 = 1024 * 1024

    /// Used when the CDN does not name a type. Every observed module stream is
    /// AAC in an MP4 container (`itag=140`).
    private static let fallbackContentType = "public.mpeg-4-audio"

    /// How many totals to remember (fact 3's probe asks twice; knowing the
    /// length up front turns the second ask into the only one). Bounded, FIFO.
    private static let lengthCacheLimit = 64

    // MARK: - URL mapping

    /// The URL to hand AVPlayer for `remote`, or `nil` when `remote` plays
    /// natively and should be passed through unchanged.
    ///
    /// The URL travels as an opaque base64 token rather than being rebuilt
    /// through `URLComponents`: the CDN's signature covers the raw query
    /// string, and re-encoding it (`%2C` → `,` and back) invalidates that
    /// signature — a 403 that would look exactly like the bug being fixed
    /// here. The original string is therefore carried verbatim and decoded
    /// byte for byte on the way back.
    static func localURL(for remote: URL) -> URL? {
        guard isGated(remote),
              let token = token(from: Data(remote.absoluteString.utf8)) else { return nil }
        return URL(string: "\(scheme)://stream/\(token)")
    }

    /// The upstream URL behind a private-scheme URL, or `nil` if `local` is not
    /// one of ours.
    static func remoteURL(for local: URL) -> URL? {
        guard local.scheme == scheme,
              let data = Data(base64URL: local.lastPathComponent),
              let original = String(data: data, encoding: .utf8) else { return nil }
        return URL(string: original)
    }

    private static func isGated(_ url: URL) -> Bool {
        guard let host = url.host?.lowercased() else { return false }
        return gatedHostSuffixes.contains { host.hasSuffix($0) }
    }

    private static func token(from data: Data) -> String? {
        data.base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }

    // MARK: - Will the CDN serve the whole thing?

    /// Whether `url` hands out its **entire** length to ranged requests.
    ///
    /// Only the last byte answers that question: a URL capped to its first MiB
    /// serves every range inside that MiB and 403s everything past it, so
    /// asking for the final byte is the one request a capped URL cannot
    /// satisfy. Resources at or under the cap are returned as playable without
    /// the second request.
    static func servesWholeFile(_ url: URL) async -> Bool {
        guard let total = await length(of: url) else { return false }
        guard total > cappedLength else { return true }
        var request = URLRequest(url: url)
        request.setValue("bytes=\(total - 1)-\(total - 1)", forHTTPHeaderField: "Range")
        request.timeoutInterval = 20
        guard let (_, response) = try? await URLSession.shared.data(for: request),
              let http = response as? HTTPURLResponse else { return false }
        let playable = http.statusCode == 206
        if !playable {
            os_log(.info, "[Stream] CDN capped %{public}@ at its first MiB (last byte → %d)",
                   url.host ?? "-", http.statusCode)
        }
        return playable
    }

    /// Total size of a remote resource, from a one-byte probe.
    private static func length(of url: URL) async -> Int64? {
        if let cached = shared.cachedLength(url) { return cached }
        var request = URLRequest(url: url)
        request.setValue("bytes=0-0", forHTTPHeaderField: "Range")
        request.timeoutInterval = 20
        guard let (_, response) = try? await URLSession.shared.data(for: request),
              let http = response as? HTTPURLResponse,
              let total = totalLength(of: http), total > 0 else { return nil }
        shared.remember(total, for: url)
        return total
    }

    // MARK: - State

    private let lock = NSLock()
    /// In-flight byte requests, by the loading request AVFoundation handed us.
    private var feeds: [ObjectIdentifier: Feed] = [:]
    /// Loading requests AVFoundation cancelled while their content info was
    /// still being probed, so the probe drops the request instead of finishing
    /// it late.
    private var cancelled: Set<ObjectIdentifier> = []
    /// Resource lengths learned so far, oldest first.
    private var lengths: [String: Int64] = [:]
    private var lengthOrder: [String] = []

    /// Fetches the byte ranges.
    private lazy var session: URLSession = {
        let config = URLSessionConfiguration.ephemeral
        config.timeoutIntervalForRequest = 30
        config.timeoutIntervalForResource = 3600
        config.requestCachePolicy = .reloadIgnoringLocalCacheData
        return URLSession(configuration: config)
    }()

    private override init() { super.init() }

    private func cachedLength(_ url: URL) -> Int64? {
        lock.lock()
        defer { lock.unlock() }
        return lengths[url.absoluteString]
    }

    private func remember(_ total: Int64, for url: URL) {
        lock.lock()
        let key = url.absoluteString
        if lengths.index(forKey: key) == nil { lengthOrder.append(key) }
        lengths[key] = total
        while lengthOrder.count > Self.lengthCacheLimit {
            lengths.removeValue(forKey: lengthOrder.removeFirst())
        }
        lock.unlock()
    }

    // MARK: - One AVFoundation byte request

    /// A single `AVAssetResourceLoadingDataRequest` in flight: where the stream
    /// has reached, and how much AVFoundation still wants.
    private final class Feed {
        let loadingRequest: AVAssetResourceLoadingRequest
        let dataRequest: AVAssetResourceLoadingDataRequest
        /// Upstream byte offset this request starts at.
        let offset: Int64
        /// Bytes to deliver before finishing (`Int.max` for to-end requests).
        let limit: Int
        /// Resource length, once known — it bounds the walk.
        var total: Int64?
        var delivered = 0
        /// Set by `didCancel` under the loader's lock.
        var cancelled = false

        init(loadingRequest: AVAssetResourceLoadingRequest,
             dataRequest: AVAssetResourceLoadingDataRequest) {
            self.loadingRequest = loadingRequest
            self.dataRequest = dataRequest
            self.offset = Int64(dataRequest.requestedOffset)
            self.limit = dataRequest.requestsAllDataToEndOfResource
                ? Int.max
                : dataRequest.requestedLength
        }
    }

    /// AVFoundation hands a loading request to this delegate and accepts
    /// `respond`/`finishLoading` from any queue, so carrying one across a
    /// concurrency boundary is safe; the box is how that is said in Swift 6,
    /// where the request types themselves are not `Sendable`.
    private final class ContentInfoRequest: @unchecked Sendable {
        let request: AVAssetResourceLoadingRequest
        let info: AVAssetResourceLoadingContentInformationRequest

        init(request: AVAssetResourceLoadingRequest,
             info: AVAssetResourceLoadingContentInformationRequest) {
            self.request = request
            self.info = info
        }
    }

    // MARK: - AVAssetResourceLoaderDelegate

    func resourceLoader(_ resourceLoader: AVAssetResourceLoader,
                        shouldWaitForLoadingOfRequestedResource loadingRequest: AVAssetResourceLoadingRequest) -> Bool {
        guard let local = loadingRequest.request.url,
              let remote = Self.remoteURL(for: local) else { return false }
        let key = ObjectIdentifier(loadingRequest)

        if let info = loadingRequest.contentInformationRequest {
            let box = ContentInfoRequest(request: loadingRequest, info: info)
            Task { await fill(box, from: remote, key: key) }
            return true
        }

        guard let dataRequest = loadingRequest.dataRequest else {
            loadingRequest.finishLoading()
            return true
        }

        let feed = Feed(loadingRequest: loadingRequest, dataRequest: dataRequest)
        feed.total = cachedLength(remote)
        lock.lock()
        feeds[key] = feed
        lock.unlock()
        Task { await stream(feed, from: remote) }
        return true
    }

    func resourceLoader(_ resourceLoader: AVAssetResourceLoader,
                        didCancel loadingRequest: AVAssetResourceLoadingRequest) {
        let key = ObjectIdentifier(loadingRequest)
        lock.lock()
        cancelled.insert(key)
        let feed = feeds.removeValue(forKey: key)
        feed?.cancelled = true
        lock.unlock()
    }

    // MARK: - Content information

    /// Answer AVFoundation's "what is this, and how big" question.
    private func fill(_ box: ContentInfoRequest,
                      from remote: URL,
                      key: ObjectIdentifier) async {
        let info = box.info
        let request = box.request
        do {
            var head = URLRequest(url: remote)
            head.setValue("bytes=0-0", forHTTPHeaderField: "Range")
            head.timeoutInterval = 20
            let (_, response) = try await session.data(for: head)
            guard let http = response as? HTTPURLResponse,
                  (200..<300).contains(http.statusCode) else {
                throw URLError(.badServerResponse)
            }
            info.contentType = Self.contentType(fromHeader: http.value(forHTTPHeaderField: "Content-Type"))
            if let total = Self.totalLength(of: http), total > 0 {
                info.contentLength = total
                remember(total, for: remote)
            }
            info.isByteRangeAccessSupported = http.statusCode == 206
            finish(request, key: key)
        } catch {
            os_log(.error, "[Stream] content info failed: %{public}@",
                   error.localizedDescription)
            finish(request, key: key, error: error)
        }
    }

    /// Finish a content-info request unless AVFoundation already cancelled it.
    private func finish(_ request: AVAssetResourceLoadingRequest,
                        key: ObjectIdentifier,
                        error: Error? = nil) {
        lock.lock()
        let wasCancelled = cancelled.remove(key) != nil
        lock.unlock()
        guard !wasCancelled else { return }
        if let error {
            request.finishLoading(with: error)
        } else {
            request.finishLoading()
        }
    }

    private static func contentType(fromHeader header: String?) -> String {
        guard let header, let mime = header.split(separator: ";").first else {
            return fallbackContentType
        }
        // `UTType` knows the common ones (audio/mp4 → public.mpeg-4-audio,
        // video/mp4 → public.mpeg-4, audio/mpeg → public.mp3).
        let bare = mime.trimmingCharacters(in: .whitespaces).lowercased()
        return UTType(mimeType: bare)?.identifier ?? fallbackContentType
    }

    /// Total size of the resource: a `206` reports it after the slash in
    /// `Content-Range`, a `200` that ignored the range as its length.
    private static func totalLength(of response: HTTPURLResponse) -> Int64? {
        if let range = response.value(forHTTPHeaderField: "Content-Range"),
           let total = range.split(separator: "/").last,
           let value = Int64(total) {
            return value
        }
        let expected = response.expectedContentLength
        return expected > 0 ? expected : nil
    }

    // MARK: - Byte delivery

    /// Walk the byte range AVFoundation asked for, in closed chunks, handing
    /// each one over as it lands.
    ///
    /// Two rules from the top of this file are enforced here: every upstream
    /// request carries a **closed** range (an open-ended one is 403'd — fact
    /// 2), and the walk is chunked rather than sent as one huge range (which
    /// would trip the cap in fact 3 on capped URLs and waste a full-file
    /// download on the rest).
    private func stream(_ feed: Feed, from remote: URL) async {
        var cursor = feed.offset
        while feed.delivered < feed.limit, !isCancelled(feed) {
            var end = cursor + Self.chunkSize - 1
            if let total = feed.total, total > cursor { end = min(end, total - 1) }
            var request = URLRequest(url: remote)
            request.setValue("bytes=\(cursor)-\(end)", forHTTPHeaderField: "Range")
            request.timeoutInterval = 30

            do {
                let (data, response) = try await session.data(for: request)
                guard let http = response as? HTTPURLResponse,
                      (200..<300).contains(http.statusCode) else {
                    throw URLError(.badServerResponse)
                }
                if let total = Self.totalLength(of: http), total > 0 {
                    feed.total = total
                    remember(total, for: remote)
                }
                var body = data
                // A server that ignores `Range` answers 200 with the file from
                // byte zero; the bytes before `cursor` are not ours to deliver.
                if http.statusCode != 206, cursor > 0 {
                    body = body.dropFirst(Int(min(cursor, Int64(body.count))))
                }
                let wanted = feed.limit - feed.delivered
                if body.count > wanted { body = body.prefix(wanted) }
                guard !body.isEmpty else { break }
                guard !isCancelled(feed) else { return }

                feed.dataRequest.respond(with: body)
                feed.delivered += body.count
                cursor += Int64(body.count)
            } catch {
                fail(feed, error: error)
                return
            }
        }
        finish(feed)
    }

    /// Finish a byte request, unless AVFoundation cancelled it (it does this
    /// constantly while seeking, and a late `finishLoading` on a cancelled
    /// request is not free).
    private func finish(_ feed: Feed) {
        lock.lock()
        feeds.removeValue(forKey: ObjectIdentifier(feed.loadingRequest))
        let wasCancelled = feed.cancelled
        lock.unlock()
        guard !wasCancelled else { return }
        feed.loadingRequest.finishLoading()
    }

    private func fail(_ feed: Feed, error: Error) {
        os_log(.error, "[Stream] byte fetch failed: %{public}@", error.localizedDescription)
        lock.lock()
        feeds.removeValue(forKey: ObjectIdentifier(feed.loadingRequest))
        let wasCancelled = feed.cancelled
        lock.unlock()
        guard !wasCancelled else { return }
        feed.loadingRequest.finishLoading(with: error)
    }

    private func isCancelled(_ feed: Feed) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        return feed.cancelled
    }
}

private extension Data {
    /// Decode a base64url token (no padding, `-`/`_` alphabet).
    init?(base64URL token: String) {
        var padded = token
            .replacingOccurrences(of: "-", with: "+")
            .replacingOccurrences(of: "_", with: "/")
        while padded.count % 4 != 0 { padded += "=" }
        self.init(base64Encoded: padded)
    }
}
