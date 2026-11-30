struct A: View {
    var body: some View {
        Text("").toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                TopBarButton(systemName: "magnifyingglass", label: "Find", look: .clearGlass) {}
            }
        }
    }
}
