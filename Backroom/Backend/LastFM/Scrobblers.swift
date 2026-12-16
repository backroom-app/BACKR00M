import Foundation

@MainActor
final class Scrobblers {
    let services: [ScrobbleService]
    private var playing: [ScrobbleService] = []

    init(_ services: [ScrobbleService]) {
        self.services = services
    }

    func service(_ destination: ScrobbleDestination) -> ScrobbleService? {
        services.first { $0.destination == destination }
    }

    private var targets: [ScrobbleDestination] {
        let lastFM = service(.lastFM)
        return ScrobbleTargets.destinations(
            lastFMReady: lastFM.map { $0.isConfigured && $0.isAuthenticated } ?? false,
            backroomSignedIn: CreateService.shared.isSignedIn,
            backroomOn: ModSettings.shared.scrobbleToBackroom
        )
    }

    func playbackStarted(track: MediaItem) {
        let picked = targets
        playing = services.filter { picked.contains($0.destination) }
        for service in services {
            if picked.contains(service.destination) {
                service.playbackStarted(track: track)
            } else {
                service.playbackEnded()
            }
        }
    }

    func playbackProgress(secondsPlayed: TimeInterval) {
        for service in playing { service.playbackProgress(secondsPlayed: secondsPlayed) }
    }

    func playbackEnded() {
        playing = []
        for service in services { service.playbackEnded() }
    }

    func flushCache() async {
        for service in services { await service.flushCache() }
    }
}
