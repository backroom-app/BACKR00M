import SwiftUI

struct FriendWords: View {
    @State private var requested = false
    var body: some View {
        Button(requested ? "Requested" : "Add Friend") { requested.toggle() }
            .buttonStyle(.glassPillCompact)
    }
}
