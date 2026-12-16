struct OwnOverlay: View {
    var body: some View {
        List {}.overlay(alignment: .bottom) { footer }
    }
    private var footer: some View {
        Button("Share") {}.buttonStyle(.universal).padding(.bottom, 16)
    }
}
