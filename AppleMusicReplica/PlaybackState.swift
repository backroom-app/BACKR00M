import SwiftUI

// Shared playback state: owned by ContentView, read by the popup bar
// transport buttons and the Now Playing screen so play/pause and the
// song index stay in sync across both.
@MainActor
final class PlaybackState: ObservableObject {
    @Published var isPlaying = true
    @Published var currentSongIndex = 0
}
