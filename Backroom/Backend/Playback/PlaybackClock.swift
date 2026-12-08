import Foundation

@MainActor
final class PlaybackClock: ObservableObject {
    @Published var time: TimeInterval = 0
}
