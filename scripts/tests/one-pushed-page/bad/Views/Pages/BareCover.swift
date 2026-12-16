struct BareCover: View {
    var body: some View { Text("a").fullScreenCover(isPresented: $a) { Text("b") } }
}
