struct OwnStack: View {
    var body: some View {
        ZStack(alignment: .bottom) {
            List {}
            ShareLink(item: "x") { Text("Share") }
        }
    }
}
