private struct FloatingBottomRow<Row: View>: ViewModifier {
    func body(content: Content) -> some View {
        content.padding(.bottom, 16)
    }
}
