import SwiftUI

struct MiniPlayerView: View {
    let song: Song
    let album: Album
    let onSelectSong: (Int) -> Void
    let onPresentNowPlaying: () -> Void

    @State private var carouselDirection = 1

    var body: some View {
        HStack(spacing: 12) {
            Image("CoverArt")
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: 36, height: 36)
                .clipShape(RoundedRectangle(cornerRadius: 8))

            ZStack(alignment: .leading) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(song.title)
                        .font(.system(size: 15, weight: .semibold))
                        .lineLimit(1)
                    Text(album.artists)
                        .font(.system(size: 13))
                        .foregroundStyle(.white.opacity(0.6))
                        .lineLimit(1)
                }
                .id(song.id)
                .transition(.asymmetric(
                    insertion: .move(edge: carouselDirection > 0 ? .trailing : .leading)
                        .combined(with: .opacity),
                    removal: .move(edge: carouselDirection > 0 ? .leading : .trailing)
                        .combined(with: .opacity)
                ))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .clipped()
            .foregroundStyle(.white)
            .animation(.easeInOut(duration: 0.25), value: song.id)

            HStack(spacing: 20) {
                Button {
                    selectSong(offset: -1)
                } label: {
                    Image(systemName: "backward.fill")
                }
                Button(action: {}) {
                    Image(systemName: "play.fill")
                        .font(.system(size: 22))
                }
                Button {
                    selectSong(offset: 1)
                } label: {
                    Image(systemName: "forward.fill")
                }
            }
            .font(.system(size: 17))
            .foregroundStyle(.white)
            .buttonStyle(.plain)
        }
        .padding(.leading, 10)
        .padding(.trailing, 16)
        .padding(.vertical, 6)
        .contentShape(Rectangle())
        .onTapGesture {
            onPresentNowPlaying()
        }
        .simultaneousGesture(
            DragGesture(minimumDistance: 12)
                .onEnded { value in
                    let horizontal = value.translation.width
                    let vertical = value.translation.height

                    if vertical < -60 && abs(vertical) > abs(horizontal) {
                        onPresentNowPlaying()
                    } else if abs(horizontal) > 50 && abs(horizontal) > abs(vertical) {
                        selectSong(offset: horizontal < 0 ? 1 : -1)
                    }
                }
        )
    }

    private func selectSong(offset: Int) {
        let songs = album.songs
        guard songs.count > 1,
              let currentIndex = songs.firstIndex(where: { $0.id == song.id }) else {
            return
        }

        let nextIndex = (currentIndex + offset + songs.count) % songs.count
        carouselDirection = offset >= 0 ? 1 : -1
        onSelectSong(nextIndex)
    }
}
