struct RawDestination: View {
    var body: some View { List {}.navigationDestination(isPresented: $a) { Text("b") } }
}
