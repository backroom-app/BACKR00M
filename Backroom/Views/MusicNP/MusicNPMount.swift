import SwiftUI
import UIKit

struct MusicNPMount: ViewModifier {
    let player: PlaybackCoordinator

    func body(content: Content) -> some View {
        content
            .tabViewBottomAccessory {
                TabBarControllerProbe { tabs in
                    MusicNPSources.install()
                    MusicNPSession.shared.attach(to: tabs, player: player)
                }
            }
    }
}
