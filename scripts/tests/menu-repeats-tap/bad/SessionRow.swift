struct SessionRow: View {
    var body: some View {
        Button { opened = id } label: { Text(title) }
            .contextMenu {
                Button("Show Session", icon: "info.circle") { opened = id }
                Button("Delete Session", icon: "trash", role: .destructive) { delete(id) }
            }
    }
}
