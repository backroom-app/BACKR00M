struct Bubble: View {
    var body: some View {
        Text(message)
            .onTapGesture(perform: onTap)
            .contextMenu {
                Button("Copy", icon: "doc.on.doc") { copy() }
                Button("Show Time", icon: "clock", action: onTap)
            }
    }
}
