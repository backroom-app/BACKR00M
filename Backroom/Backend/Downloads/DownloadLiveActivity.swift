import ActivityKit
import UIKit

@MainActor
final class DownloadLiveActivity {
    private let activity: Activity<DownloadActivityAttributes>
    private var state: DownloadActivityAttributes.ContentState

    init?(label: String, total: Int, automatic: Bool) {
        guard DownloadLive.shows(total: total, automatic: automatic),
              ActivityAuthorizationInfo().areActivitiesEnabled else { return nil }
        let first = DownloadActivityAttributes.ContentState(title: label, artist: "", done: 0, failed: 0, total: total,
                                                            art: nil, ending: nil)
        guard let started = try? Activity.request(attributes: DownloadActivityAttributes(label: label),
                                                  content: ActivityContent(state: first, staleDate: nil),
                                                  pushType: nil) else { return nil }
        activity = started
        state = first
    }

    func songFinished(_ item: MediaItem, saved: Bool) {
        if saved { state.done += 1 } else { state.failed += 1 }
        state.title = item.title
        state.artist = item.artistName
        if let art = Self.thumbnail(item.artworkURL) { state.art = art }
        send()
    }

    func end() {
        state.ending = DownloadLive.ending(done: state.done, failed: state.failed, of: state.total)
        let activity = activity
        let content = ActivityContent(state: state, staleDate: nil)
        Task { await activity.end(content, dismissalPolicy: .default) }
    }

    private func send() {
        let activity = activity
        let content = ActivityContent(state: state, staleDate: nil)
        Task { await activity.update(content) }
    }

    private static func thumbnail(_ url: URL?) -> Data? {
        let side = DownloadLive.artSide
        guard let image = Covers.image(url, pixels: side * 2)?.payload.object as? UIImage else { return nil }
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let small = UIGraphicsImageRenderer(size: CGSize(width: side, height: side), format: format).image { _ in
            image.draw(in: CGRect(x: 0, y: 0, width: side, height: side))
        }
        for quality in [0.7, 0.5, 0.3] {
            if let data = small.jpegData(compressionQuality: quality), DownloadLive.keepsArt(bytes: data.count) { return data }
        }
        return nil
    }
}
