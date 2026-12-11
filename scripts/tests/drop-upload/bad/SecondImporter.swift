import SwiftUI

struct SecondImporter: View {
    @State private var importing = false

    var body: some View {
        Text("Upload")
            .fileImporter(isPresented: $importing, allowedContentTypes: [.audio]) { _ in }
    }
}
