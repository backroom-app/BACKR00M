import SwiftUI

struct ReportedBar: View {
    @State private var hidden = false

    var body: some View {
        ScrollView { Text("Rows") }
            .toastTopBarHidden(hidden)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Text("Title").opacity(hidden ? 0 : 1)
                }
            }
    }
}
