private struct FloatingRowPlacement: ViewModifier {
    let insets: BottomStack.Insets?
    func body(content: Content) -> some View {
        content.padding(.leading, insets.leading).padding([.horizontal, .bottom])
    }
}
struct Other: View {
    var body: some View { Text("x").padding(.bottom, 8) }
}
