struct LinkRow: View {
    var body: some View {
        Button(action: copy) { Text(link) }
            .contextMenu {
                Button("Open Link", icon: "safari") { openURL(link) }
                Button("Copy Link", icon: "doc.on.doc", action: copy)
            }
    }
}
