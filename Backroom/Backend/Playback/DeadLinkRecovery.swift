import AVFoundation
import Combine

@MainActor
final class DeadLinkRecovery {
    private var watching: AnyCancellable?
    private var round = 0

    func follow(_ item: AVPlayerItem,
                freshLink: @escaping @MainActor () async throws -> URL?,
                play: @escaping @MainActor (URL) throws -> AVPlayerItem?,
                giveUp: @escaping @MainActor (Error) -> Void) {
        stop()
        let mine = round
        onDeath(of: item) { [weak self] cause in
            do {
                let url = try await freshLink()
                guard let self, mine == self.round else { return }
                guard let url else { return giveUp(cause) }
                guard let fresh = try play(url) else { return }
                self.onDeath(of: fresh) { giveUp($0) }
            } catch {
                guard let self, mine == self.round else { return }
                giveUp(error)
            }
        }
    }

    func stop() {
        round += 1
        watching = nil
    }

    private func onDeath(of item: AVPlayerItem, then act: @escaping @MainActor (Error) async -> Void) {
        let mine = round
        let failed = item.publisher(for: \.status, options: [.initial, .new])
            .receive(on: DispatchQueue.main)
            .filter { $0 == .failed }
            .map { [weak item] _ -> Error in item?.error ?? URLError(.badServerResponse) }
        let cutOff = NotificationCenter.default
            .publisher(for: AVPlayerItem.failedToPlayToEndTimeNotification, object: item)
            .receive(on: DispatchQueue.main)
            .map { note -> Error in
                note.userInfo?[AVPlayerItemFailedToPlayToEndTimeErrorKey] as? Error ?? URLError(.badServerResponse)
            }
        watching = failed.merge(with: cutOff)
            .first()
            .sink { [weak self] cause in
                Task { @MainActor [weak self] in
                    guard mine == self?.round else { return }
                    await act(cause)
                }
            }
    }
}
