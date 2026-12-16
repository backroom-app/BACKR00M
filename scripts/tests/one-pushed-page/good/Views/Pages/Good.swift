struct Good: View {
    var body: some View {
        // A NavigationLink in a comment is fine.
        PageLink { Text("a") } label: { Text("b") }
        NavigationLink(value: 3) { Text("c") }
            .pageDestination(isPresented: $shown) { Text("d") }
    }
    func push() {
        PushedPage.prepare(host)
        nav.pushViewController(host, animated: true)
    }
}
