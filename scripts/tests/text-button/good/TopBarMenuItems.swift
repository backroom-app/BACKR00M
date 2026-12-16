import SwiftUI

struct SampleMoreMenu: View {
    @State private var sharing = false

    var body: some View {
        TopBarMenu(systemName: "ellipsis", label: "More") {
            Button("Share Profile", menuIcon: "square.and.arrow.up") { sharing = true }
        }
    }
}
