import SwiftUI

@main
struct BackroomApp: App {
    init() {
        TouchLog.begin()
        HandIcons.drawBackArrow()
    }

    var body: some Scene {
        WindowGroup { ContentView() }
    }
}
