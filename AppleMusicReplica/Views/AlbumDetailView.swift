import SwiftUI

struct AlbumDetailView: View {
    let album: Album
    @State private var artScale: CGFloat = 1

    var body: some View {
        List {
            Section {
                header
            }
            .listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)

            Section {
                ForEach(album.songs) { song in
                    SongRow(song: song)
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                }
                SongFooter(text: album.footerText)
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
            }
            .listSectionSpacing(0)
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .contentMargins(.top, 64, for: .scrollContent)
        .scrollBounceBehavior(.always, axes: .vertical)
        .onScrollGeometryChange(for: CGFloat.self) { geometry in
            geometry.contentOffset.y
        } action: { _, offsetY in
            let overscroll = max(0, -offsetY)
            artScale = min(1 + overscroll / 300, 350.0 / 190)
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button(action: {}) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 17, weight: .semibold))
                }
                .foregroundStyle(.white)
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button(action: {}) {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 17, weight: .semibold))
                }
                .foregroundStyle(.white)
            }
        }
    }

    private var header: some View {
        VStack(spacing: 0) {
            artwork
                .padding(.top, 12)

            VStack(spacing: 0) {
                Text(album.title)
                    .font(.system(size: 23, weight: .bold))
                    .padding(.top, 23)
                Text(album.artists)
                    .font(.system(size: 21))
                    .foregroundStyle(Palette.secondaryText)
                    .padding(.top, 3)
                Text(album.metadata)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Palette.secondaryText)
                    .padding(.top, 3)
            }
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)

            HStack(spacing: 16) {
                ActionPill(icon: "play.fill", title: "Play")
                ActionPill(icon: "shuffle", title: "Shuffle")
            }
            .padding(.top, 15)
            .padding(.horizontal, 20)
            .padding(.bottom, 23)
        }
        .frame(maxWidth: .infinity)
    }

    private var artwork: some View {
        Image("CoverArt")
            .resizable()
            .aspectRatio(contentMode: .fill)
            .frame(width: 190, height: 190)
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .shadow(color: .black.opacity(0.5), radius: 20, y: 8)
            .scaleEffect(x: artScale, y: artScale, anchor: .bottom)
            .animation(.spring(response: 0.35, dampingFraction: 0.72), value: artScale)
    }
}

private struct ActionPill: View {
    let icon: String
    let title: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .semibold))
            Text(title)
                .font(.system(size: 18, weight: .semibold))
        }
        .foregroundStyle(Color(hex: 0xFA2D48))
        .frame(maxWidth: .infinity)
        .frame(height: 48)
        .background(Palette.controlBackground)
        .clipShape(Capsule())
    }
}

private struct SongRow: View {
    let song: Song

    var body: some View {
        VStack(spacing: 0) {
            hairline()
            HStack(spacing: 8) {
                Text("\(song.number)")
                    .font(.system(size: 16))
                    .frame(width: 20, alignment: .leading)
                Text(song.title)
                    .font(.system(size: 17))
                Spacer(minLength: 8)
                Button(action: {}) {
                    Image(systemName: "ellipsis")
                        .foregroundStyle(Palette.secondaryText)
                        .frame(width: 32, height: 32)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 12)
        }
    }
}

private struct SongFooter: View {
    let text: String

    var body: some View {
        VStack(spacing: 0) {
            hairline()
            Text(text)
                .font(.system(size: 15))
                .foregroundStyle(Palette.secondaryText)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 8)
        }
    }
}

private func hairline() -> some View {
    Rectangle()
        .fill(Color(hex: 0x2A2A2B))
        .frame(height: 1)
        .padding(.horizontal, 20)
}

#Preview {
    NavigationStack {
        AlbumDetailView(album: .sample)
    }
    .preferredColorScheme(.dark)
}