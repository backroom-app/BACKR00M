struct Good: View {
    var body: some View {
        VStack {
            ArtworkView(url: url, size: 48)
            ArtistPhotoView(name: name, size: 56)
                .padding(Design.Space.xs)
                .background(medal, in: RoundedRectangle(cornerRadius: Picture.ring(around: 56, padding: Design.Space.xs)))
            Image(uiImage: face)
                .resizable()
                .picture(60)
            InitialPicture(name: name, fill: .gray, side: 32)
            Image(icon: "checkmark")
                .background(Circle().fill(.blue))
            Button("Go") {}.glassEffect(.regular, in: .circle)
        }
    }
}
