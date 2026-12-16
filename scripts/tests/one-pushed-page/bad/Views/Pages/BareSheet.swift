struct BareSheet: View {
    var body: some View { Text("a").sheet(isPresented: $a) { Text("b") } }
}
