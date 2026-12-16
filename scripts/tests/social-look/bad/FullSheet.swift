import SwiftUI

struct FullSheet: View {
    var body: some View {
        NavigationStack { Text("Profile") }
            .sheetHeights([.large])
    }
}
