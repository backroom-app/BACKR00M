import SwiftUI

@main
struct BackroomApp: App {
    init() {
        TouchLog.begin()
    }

    var body: some Scene {
        WindowGroup { ContentView() }
    }
}
