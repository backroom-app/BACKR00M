import SwiftUI

struct ReportScreen: View {
    @State private var shown = false

    var body: some View {
        Text("Report")
            .sheet(isPresented: $shown) {
                List { Text("Why") }
                    .fittedSheetHeights()
                    .presentationBackground(Color(.systemBackground))
            }
    }
}
