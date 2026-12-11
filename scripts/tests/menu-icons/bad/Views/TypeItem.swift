import SwiftUI

struct TypeItemScreen: View {
    var body: some View {
        Text("Row")
            .contextMenu { TypeItemRow() }
    }
}

struct TypeItemRow: View {
    var body: some View {
        Button {
        } label: {
            Text("Also in")
        }
    }
}
