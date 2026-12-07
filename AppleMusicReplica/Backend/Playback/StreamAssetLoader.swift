import AVFoundation
import Foundation
import os
import UniformTypeIdentifiers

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
final class StreamAssetLoader: NSObject, AVAssetResourceLoaderDelegate, Sendable {
    static let shared = StreamAssetLoader()

    private static let lane = Work.Lane("app.amr.stream-asset-loader")
    static var queue: DispatchQueue { lane.queue }

    private static let scheme = "amrstream"

    private static let gatedHostSuffixes = ["googlevideo.com"]

    private static let cdnPrefixCap: Int64 = 1024 * 1024

    private static let fallbackContentType = "public.mpeg-4-audio"

    private static let lengthCacheLimit = 64


    /// The URL travels as an opaque base64 token rather than being rebuilt
    /// through `URLComponents`: the CDN's signature covers the raw query
    /// string, and re-encoding it (`%2C` → `,` and back) invalidates that
    /// signature — a 403 that would look exactly like the bug being fixed
    /// here. The original string is therefore carried verbatim and decoded
    /// byte for byte on the way back.
    static func localURL(for remote: URL) -> URL? {
        guard isGated(remote) else { return nil }
        let token = base64URLToken(Data(remote.absoluteString.utf8))
        return URL(string: "\(scheme)://stream/\(token)")
    }

    static func remoteURL(for local: URL) -> URL? {
        guard local.scheme == scheme,
              let data = Data(base64URL: local.lastPathComponent),
              let original = String(data: data, encoding: .utf8) else { return nil }
        return URL(string: original)
    }

    private static func isGated(_ url: URL) -> Bool {
        gatedHostSuffixes.contains { AddressCheck.isWithin(url.host, $0) }
    }

    private static func base64URLToken(_ data: Data) -> String {
        data.base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }


    static func servesWholeFile(_ url: URL) async -> Bool {
        guard let total = await length(of: url) else { return false }
        guard total > cdnPrefixCap else { return true }
        var request = URLRequest(url: url, bytes: (total - 1)...(total - 1))
        request.timeoutInterval = 20
        guard let (_, response) = try? await URLSession.shared.data(for: request),
              let http = response as? HTTPURLResponse else { return false }
        let playable = http.statusCode == 206
        if !playable {
            os_log(.info, "[Stream] CDN capped %{private}@ at its first MiB (last byte → %d)",
                   url.host ?? "-", http.statusCode)
        }
        return playable
    }

    private static func length(of url: URL) async -> Int64? {
        if let cached = shared.cachedLength(url) { return cached }
        var request = URLRequest(url: url, bytes: 0...0)
        request.timeoutInterval = 20
        guard let (_, response) = try? await URLSession.shared.data(for: request),
              let http = response as? HTTPURLResponse,
              let total = totalLength(of: http), total > 0 else { return nil }
        let type = http.statusCode == 206 ? contentType(fromHeader: http.value(forHTTPHeaderField: "Content-Type")) : nil
        shared.remember(total, type: type, for: url)
        return total
    }


    private struct Head {
        let total: Int64
        let contentType: String?
    }

    private struct State {
        var feeds: [ObjectIdentifier: Feed] = [:]
        var pendingInfo: Set<ObjectIdentifier> = []
        var lengths: [String: Head] = [:]
        var lengthOrder: [String] = []
    }
    private let state = Locked(State())

    private let session: URLSession = {
        let config = URLSessionConfiguration.ephemeral
        config.timeoutIntervalForRequest = 30
        config.timeoutIntervalForResource = 3600
        config.requestCachePolicy = .reloadIgnoringLocalCacheData
        return URLSession(configuration: config)
    }()

    private override init() { super.init() }

    private func cachedHead(_ url: URL) -> Head? {
        state.withLock { $0.lengths[url.absoluteString] }
    }

    private func cachedLength(_ url: URL) -> Int64? {
        cachedHead(url)?.total
    }

    private func remember(_ total: Int64, type: String? = nil, for url: URL) {
        let key = url.absoluteString
        state.withLock { state in
            if state.lengths.index(forKey: key) == nil { state.lengthOrder.append(key) }
            state.lengths[key] = Head(total: total, contentType: type ?? state.lengths[key]?.contentType)
            while state.lengthOrder.count > Self.lengthCacheLimit {
                state.lengths.removeValue(forKey: state.lengthOrder.removeFirst())
            }
        }
    }


    private final class Feed {
        let loadingRequest: AVAssetResourceLoadingRequest
        let dataRequest: AVAssetResourceLoadingDataRequest
        let offset: Int64
        let limit: Int
        var total: Int64?
        var delivered = 0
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


    func resourceLoader(_ resourceLoader: AVAssetResourceLoader,
                        shouldWaitForLoadingOfRequestedResource loadingRequest: AVAssetResourceLoadingRequest) -> Bool {
        guard let local = loadingRequest.request.url,
              let remote = Self.remoteURL(for: local) else { return false }
        let key = ObjectIdentifier(loadingRequest)

        if let info = loadingRequest.contentInformationRequest {
            let box = ContentInfoRequest(request: loadingRequest, info: info)
            state.withLock { _ = $0.pendingInfo.insert(key) }
            Task { await fill(box, from: remote, key: key) }
            return true
        }

        guard let dataRequest = loadingRequest.dataRequest else {
            loadingRequest.finishLoading()
            return true
        }

        let feed = Feed(loadingRequest: loadingRequest, dataRequest: dataRequest)
        feed.total = cachedLength(remote)
        state.withLock { $0.feeds[key] = feed }
        Task { await stream(feed, from: remote) }
        return true
    }

    func resourceLoader(_ resourceLoader: AVAssetResourceLoader,
                        didCancel loadingRequest: AVAssetResourceLoadingRequest) {
        let key = ObjectIdentifier(loadingRequest)
        state.withLock { state in
            state.pendingInfo.remove(key)
            let feed = state.feeds.removeValue(forKey: key)
            feed?.cancelled = true
        }
    }


    private func fill(_ box: ContentInfoRequest,
                      from remote: URL,
                      key: ObjectIdentifier) async {
        let info = box.info
        let request = box.request
        if let known = cachedHead(remote), let type = known.contentType {
            info.contentType = type
            info.contentLength = known.total
            info.isByteRangeAccessSupported = true
            finish(request, key: key)
            return
        }
        do {
            var head = URLRequest(url: remote, bytes: 0...0)
            head.timeoutInterval = 20
            let (_, response) = try await session.data(for: head)
            guard let http = response as? HTTPURLResponse,
                  (200..<300).contains(http.statusCode) else {
                throw URLError(.badServerResponse)
            }
            let type = Self.contentType(fromHeader: http.value(forHTTPHeaderField: "Content-Type"))
            info.contentType = type
            if let total = Self.totalLength(of: http), total > 0 {
                info.contentLength = total
                remember(total, type: http.statusCode == 206 ? type : nil, for: remote)
            }
            info.isByteRangeAccessSupported = http.statusCode == 206
            finish(request, key: key)
        } catch {
            os_log(.error, "[Stream] content info failed: %{public}@ %{private}@",
                   SafeLog.error(error), error.localizedDescription)
            finish(request, key: key, error: error)
        }
    }

    private func finish(_ request: AVAssetResourceLoadingRequest,
                        key: ObjectIdentifier,
                        error: Error? = nil) {
        let stillPending = state.withLock { $0.pendingInfo.remove(key) != nil }
        guard stillPending else { return }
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


    private func stream(_ feed: Feed, from remote: URL) async {
        var cursor = feed.offset
        while feed.delivered < feed.limit, !isCancelled(feed) {
            if let total = feed.total, cursor >= total { break }
            var end = cursor + URLRequest.rangePiece - 1
            if let total = feed.total, total > cursor { end = min(end, total - 1) }
            var request = URLRequest(url: remote, bytes: cursor...end)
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
        let wasCancelled = state.withLock { state in
            state.feeds.removeValue(forKey: ObjectIdentifier(feed.loadingRequest))
            return feed.cancelled
        }
        guard !wasCancelled else { return }
        feed.loadingRequest.finishLoading()
    }

    private func fail(_ feed: Feed, error: Error) {
        os_log(.error, "[Stream] byte fetch failed: %{public}@ %{private}@", SafeLog.error(error), error.localizedDescription)
        let wasCancelled = state.withLock { state in
            state.feeds.removeValue(forKey: ObjectIdentifier(feed.loadingRequest))
            return feed.cancelled
        }
        guard !wasCancelled else { return }
        feed.loadingRequest.finishLoading(with: error)
    }

    private func isCancelled(_ feed: Feed) -> Bool {
        state.withLock { _ in feed.cancelled }
    }
}

private extension Data {
    init?(base64URL token: String) {
        var padded = token
            .replacingOccurrences(of: "-", with: "+")
            .replacingOccurrences(of: "_", with: "/")
        while padded.count % 4 != 0 { padded += "=" }
        self.init(base64Encoded: padded)
    }
}
