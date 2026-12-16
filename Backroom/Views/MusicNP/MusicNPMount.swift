import SwiftUI
import UIKit

struct MusicNPMount: ViewModifier {
    let player: PlaybackCoordinator

    func body(content: Content) -> some View {
        content
            .tabViewBottomAccessory {
                TabBarControllerProbe { tabs in
                    MusicNPSession.shared.attach(to: tabs, player: player)
                }
            }
    }
}
