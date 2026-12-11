import SwiftUI

struct HistorySongRow: View {
    let item: MediaItem?
    let fallbackTitle: String
    var detail: String?
    var available = true

    var body: some View {
        HStack(spacing: 12) {
            ArtworkView(url: available ? item?.artworkURL : nil, size: VersionRow.side, cornerRadius: ArtworkView.corner(VersionRow.side, inBox: VersionRow.inset))
            VStack(alignment: .leading, spacing: 2) {
                Text(item?.displayTitle ?? fallbackTitle)
                    .font(.body)
                    .foregroundStyle(available ? Color.primary : Color.secondary)
                    .lineLimit(1)
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 8)
            if let length = SongLength.text(item?.duration) {
                Text(length)
                    .font(.caption)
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

struct SessionRow: View {
    let header: SessionHeader
    let artwork: MediaItem?
    let continuedFrom: String?
    var isNow = false
    @ObservedObject private var mod = ModSettings.shared

    var body: some View {
        HStack(spacing: 12) {
            ArtworkView(url: artwork?.artworkURL, size: 56)
            VStack(alignment: .leading, spacing: 2) {
                Text(isNow ? "Listening Now" : SessionCalendar.title(header, places: mod.sessionPlaces))
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                Text(HistoryText.sessionLine(header))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                if let continuedFrom {
                    HStack(spacing: 4) {
                        Image(icon: "arrow.clockwise")
                            .font(.footnote.weight(.semibold))
                        Text(continuedFrom)
                            .font(.subheadline)
                    }
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                }
            }
            Spacer(minLength: 0)
        }
        .contentShape(Rectangle())
    }
}

struct UndoToasts: ViewModifier {
    private let history = HistoryStore.shared

    func body(content: Content) -> some View {
        content.onChange(of: history.undoOffer) { _, offer in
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
