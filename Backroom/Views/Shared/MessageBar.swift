import SwiftUI

struct MessageBar<Trailing: View>: View {
    let placeholder: String
    @Binding var draft: String
    let send: () -> Void
    @ViewBuilder var trailing: () -> Trailing

    var body: some View {
        HStack(spacing: Design.Space.m) {
            TextField(placeholder, text: $draft)
                .submitLabel(.send)
                .onSubmit(send)
            trailing()
        }
        .padding(.leading, Design.Space.xl)
        .padding(.trailing, Trailing.self == EmptyView.self ? Design.Space.xl : Design.Space.s)
        .frame(minHeight: Design.Control.tap)
        .glassEffect(.regular.interactive(), in: .capsule)
    }
}

extension MessageBar where Trailing == EmptyView {
    init(placeholder: String, draft: Binding<String>, send: @escaping () -> Void) {
        self.init(placeholder: placeholder, draft: draft, send: send) { EmptyView() }
    }
}
