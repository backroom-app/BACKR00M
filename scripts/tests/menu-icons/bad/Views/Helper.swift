import SwiftUI

struct HelperScreen: View {
    var body: some View {
        Text("Row")
            .contextMenu { helperItems }
    }

    @ViewBuilder
    private var helperItems: some View {
        Button("Download Era") {}
    }
}
