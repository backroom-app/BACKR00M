import SwiftUI

struct AccountCard: View {
    @State private var shown = false

    var body: some View {
        Text("Account")
            .sheet(isPresented: $shown) { AccountSheet().fittedSheetHeights() }
    }
}

struct AccountSheet: View {
    var body: some View {
        NavigationStack { SignedInDrops() }
    }
}

struct SignedInDrops: View {
    var body: some View {
        ScrollView { Text("Drops") }
            .background { Color.black.ignoresSafeArea() }
    }
}
