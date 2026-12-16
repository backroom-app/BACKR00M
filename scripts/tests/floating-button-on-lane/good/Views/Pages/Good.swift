struct Good: View {
    var body: some View {
        List {}
            .overlay(alignment: .bottom) { Text("note") }
            .floatingRowOverContent { footer }
    }
    private var footer: some View {
        Button("Share") {}.buttonStyle(.universal)
    }
}
