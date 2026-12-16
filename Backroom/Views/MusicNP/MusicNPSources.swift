import UIKit

@MainActor
enum MusicNPSources {
    private static var installed = false

    static func install() {
        guard !installed else { return }
        installed = true
        installPlayer()
        installControls()
        installQueue()
        installLyrics()
    }
}
