struct OwnInset: View {
    var body: some View {
        List {}.safeAreaInset(edge: .bottom) {
            Button("Email a Takedown Notice") {}.buttonStyle(.universal)
        }
    }
}
