import SwiftUI

struct HistorySongRow: View {
    let item: MediaItem?
    let fallbackTitle: String
    var detail: String?
    var available = true
    @ObservedObject private var mod = ModSettings.shared

    var body: some View {
        HStack(spacing: PictureCardLook.historyRow.spacing) {
            ArtworkView(url: available ? item?.artworkURL : nil, size: PictureCardLook.historyRow.side, fit: .card)
                .animatedCover(album: available && mod.animatedCovers ? PlayArt.motionAlbum(item) : nil, artist: item?.coverArtist,
                               side: PictureCardLook.historyRow.side, fit: .card)
            VStack(alignment: .leading, spacing: PictureCardLook.historyRow.textGap) {
                Text(item?.displayTitle ?? fallbackTitle)
                    .font(PictureCardLook.historyRow.title)
                    .foregroundStyle(available ? Color.primary : Color.secondary)
                    .lineLimit(1)
                Text(subtitle)
                    .font(PictureCardLook.historyRow.subtitle)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 8)
            if let length = SongLength.text(item?.duration) {
                Text(length)
                    .font(PictureCardLook.historyRow.detail)
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
        }
        .saturation(available ? 1 : 0)
        .accessibilityElement(children: .combine)
        .accessibilityHint(available ? "" : "Unavailable")
    }

    private var subtitle: String {
        var parts: [String] = []
        if let artist = item?.displayArtist, !artist.isEmpty { parts.append(artist) }
        if !available { parts.append("Unavailable") }
        if let detail { parts.append(detail) }
        return parts.isEmpty ? " " : parts.joined(separator: " · ")
    }
}

struct UndoToasts: ViewModifier {
    private let history = HistoryStore.shared
    private let library = LibraryState.shared

    func body(content: Content) -> some View {
        content.onChange(of: library.editUndo) { _, offer in
            guard let offer else { return }
            Toast.show(LibraryEditUndo.text(offer.kind), icon: "arrow.uturn.backward", action: Toast.Action(title: "Undo") {
                Task {
                    if !(await library.undoEdit(offer.id)) { Toast.show("Nothing left to undo.") }
                }
            })
        }
        .onChange(of: history.undoOffer) { _, offer in
            guard let offer else { return }
            Toast.show(offer.text, icon: "arrow.uturn.backward", action: Toast.Action(title: "Undo") {
                history.undoOffer = nil
                Task {
                    let outcome = await history.undo(offer.id)
                    if case .done = outcome {} else { Toast.show(outcome.message) }
                }
            })
        }
    }
}

extension View {
    func undoToasts() -> some View {
        modifier(UndoToasts())
    }
}

struct ShowAllButton: View {
    let count: Int
    @Binding var expanded: Bool

    var body: some View {
        Button(expanded ? "Show Less" : "Show All \(count)") { expanded.toggle() }
            .buttonStyle(.universalCompact)
    }
}

enum HistoryOutcomeAlert {
    static func title(_ outcome: HistoryStore.Outcome) -> String {
        switch outcome {
        case .done: "Done"
        case .nothing: "Nothing to Change"
        case .failed: "Couldn't Change It"
        }
    }
}
