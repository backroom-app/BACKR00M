import SwiftUI

struct ClosureForms: View {
    var body: some View {
        VStack {
            Button(action: save) { Text("Save") }
            Button {
                cancel()
            } label: {
                Text("Cancel")
            }
        }
    }

    func save() {}
    func cancel() {}
}
