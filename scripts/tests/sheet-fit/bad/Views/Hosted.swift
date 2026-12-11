import SwiftUI

enum Opener {
    static func open() {
        HostedSheet.present(BareSheet())
    }
}

struct BareSheet: View {
    var body: some View {
        List { Text("Playlists") }
    }
}
