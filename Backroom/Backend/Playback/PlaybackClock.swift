import Foundation

@MainActor
final class PlaybackClock: ObservableObject {
    @Published var time: TimeInterval = 0 {
        didSet { stampedAt = Date() }
    }
    private(set) var stampedAt = Date()
}
