import SwiftUI

struct PopoverScreen: View {
    @State private var editing = false

    var body: some View {
        Text("Song")
            .popover(isPresented: $editing) {
                NavigationStack { Form { Text("Title") } }
            }
    }
}
