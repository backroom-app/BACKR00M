struct A: View {
    var body: some View {
        Text("").toolbar {
            ToolbarItem(placement: .topBarLeading) {
                SocialAvatar(person: p, side: 30)
            }
        }
    }
}
