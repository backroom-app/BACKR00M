import SwiftUI

struct FocusAlbumSheet: View {
    let album: LocalAlbum
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            HStack(spacing: 14) {
                Image(systemName: "lock.fill")
                    .font(.title)
                    .foregroundStyle(.white)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Focus album")
                        .font(.title2.weight(.bold))
                    Text(album.title)
                        .font(.headline)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            VStack(alignment: .leading, spacing: 14) {
                point("music.note.list", "For the next hour, only songs from this album can play.")
                point("nosign", "Playing, queueing or skipping to anything else is blocked until the hour is up.")
                point("hourglass", "It can't be turned off early. The lock ends on its own after an hour, even if you close the app.")
            }
            Spacer(minLength: 0)
            Button("Lock for 1 Hour") {
                AlbumFocus.shared.start(album)
                dismiss()
            }
            .buttonStyle(.universal)
        }
        .padding(24)
        .sheetHeights([.medium])
        .glassPresentationBackground()
        .preferredColorScheme(.dark)
    }

    private func point(_ symbol: String, _ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Image(systemName: symbol)
                .font(.body)
                .foregroundStyle(.secondary)
                .frame(width: 24)
            Text(text)
                .font(.body)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

extension View {
    func albumFocusPrompts() -> some View {
        modifier(AlbumFocusPrompts())
    }
}

private struct AlbumFocusPrompts: ViewModifier {
    @ObservedObject private var focus = AlbumFocus.shared

    func body(content: Content) -> some View {
        content
            .sheet(item: $focus.confirming) { album in
                FocusAlbumSheet(album: album)
            }
            .alert("Album focus is on", isPresented: Binding(
                get: { focus.refused != nil },
                set: { if !$0 { focus.refused = nil } }),
                   presenting: focus.refused) { _ in
                Button("OK", role: .cancel) {}
            } message: { lock in
                Text("Only songs from “\(lock.title)” can play until \(lock.endTime).")
            }
    }
}
