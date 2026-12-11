import SwiftUI

struct GearScreen: View {
    @State private var shown = false

    var body: some View {
        Text("Gear")
            .sheet(isPresented: $shown) { SettingsSheet() }
    }
}

struct SettingsSheet: View {
    @State private var signing = false

    var body: some View {
        List { Text("Account") }
            .sheet(isPresented: $signing) { Text("Sign In").fittedSheetHeights() }
    }
}
