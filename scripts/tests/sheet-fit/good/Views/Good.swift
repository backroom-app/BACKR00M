import SwiftUI

struct GoodScreen: View {
    @State private var merging = false
    @State private var doc: String?

    var body: some View {
        Text("Album")
            .sheet(isPresented: $merging) { MergePicker() }
            .sheet(item: $doc) { doc in
                NavigationStack { Text(doc) }
                    .sheetHeights([.large])
            }
            .onAppear { HostedSheet.present(SmallSheet()) }
    }
}

struct MergePicker: View {
    var body: some View {
        NavigationStack {
            List { Text("One album") }
                .fittedSheetHeights()
        }
    }
}

struct SmallSheet: View {
    var body: some View {
        Text("Name").sheetHeights([.medium])
    }
}

struct ArrowScreen: View {
    @State private var help = false

    var body: some View {
        Text("?")
            .popover(isPresented: $help) {
                Text("What the icons mean")
                    .arrowPopoverStyle(width: 300)
            }
    }
}
