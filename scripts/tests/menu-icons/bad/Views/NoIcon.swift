import SwiftUI

struct NoIconScreen: View {
    var body: some View {
        Text("Row")
            .contextMenu {
                Button("Play") {}
            }
    }
}
