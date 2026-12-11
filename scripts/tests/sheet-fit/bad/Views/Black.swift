import SwiftUI

struct BlackScreen: View {
    @State private var shown = false

    var body: some View {
        Text("Era")
            .sheet(isPresented: $shown) {
                Text("Download")
                    .sheetHeights([.medium])
                    .background(Color.black)
            }
    }
}
