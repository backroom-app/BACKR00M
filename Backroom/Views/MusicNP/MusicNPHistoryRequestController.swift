import AVFoundation
import Combine
import UIKit

@MainActor
struct MusicNPHistoryRequest {
    // 0x1002fbd64
    let scopedContainer = MusicNPPlaybackHistoryPlaylist.shared
}

@MainActor
final class MusicNPPlaybackHistoryPlaylist {
    static let shared = MusicNPPlaybackHistoryPlaylist()

    // 0x1002fbd64
    var entries: AnyPublisher<[PlayHistoryEntry], Never> {
        PlayHistoryStore.shared.$entries.eraseToAnyPublisher()
    }

    // 0x1002e3dbc
    func removeEntry(_ entry: PlayHistoryEntry) {
        PlayHistoryStore.shared.removeEntries { $0.id == entry.id }
    }

    // 0x1002ed238
    func removeAllEntries() {
        PlayHistoryStore.shared.clear()
    }
}

struct MusicNPHistoryResponse {
    let entries: [PlayHistoryEntry]

    // 0x1002e70b4
    var itemIdentifiers: [(identifier: String, position: Int)] {
        entries.enumerated().map { ($0.element.id.uuidString, $0.offset) }
    }

    func entry(at position: Int) -> PlayHistoryEntry? {
        entries.indices.contains(position) ? entries[position] : nil
    }

    func item(at position: Int) -> MediaItem? {
        entry(at: position)?.item
    }
}

@MainActor
protocol MusicNPHistoryRequestControllerDelegate: AnyObject {
    func requestController(_ controller: MusicNPHistoryRequestController, didLoad response: MusicNPHistoryResponse)
}

@MainActor
final class MusicNPHistoryRequestController {
    weak var delegate: (any MusicNPHistoryRequestControllerDelegate)?
    var request: MusicNPHistoryRequest?
    private var subscription: AnyCancellable?

    // 0x1002d5c7c
    func beginAutomaticResponseLoading() {
        guard let request, subscription == nil else { return }
        subscription = request.scopedContainer.entries
            .map { Array($0.reversed()) }
            .sink { [weak self] entries in
                guard let self else { return }
                delegate?.requestController(self, didLoad: MusicNPHistoryResponse(entries: entries))
            }
    }

    // 0x1002dab94
    func endAutomaticResponseLoading() {
        subscription = nil
    }
}

enum MusicNPHistoryRoute {
    // 0x1002e70b4
    static var isDeviceRoute: Bool {
        guard let output = AVAudioSession.sharedInstance().currentRoute.outputs.first else { return false }
        return output.portType == .builtInSpeaker || output.portType == .builtInReceiver || output.portType == .headphones
    }
}
